param(
    [string]$Root = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path,
    [switch]$Interactive,
    [switch]$Audit,
    [switch]$Quick,
    [string]$ConfigName
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

& node (Join-Path $PSScriptRoot 'check-ux-core.js') $Root
if ($LASTEXITCODE -ne 0) { throw 'TARS-UX selected-Core verification failed' }


$configRoot = Join-Path $Root '.core/configs'

function Write-Section {
    param([string]$Text)
    Write-Host ''
    Write-Host $Text -ForegroundColor Cyan
}

function Read-MenuChoice {
    param(
        [string]$Prompt,
        [array]$Options,
        [int]$DefaultChoice = 0
    )

    while ($true) {
        Write-Host ''
        for ($index = 0; $index -lt $Options.Count; $index++) {
            Write-Host ('{0}. {1}' -f ($index + 1), $Options[$index])
        }

        $suffix = ''
        if ($DefaultChoice -gt 0) {
            $suffix = ' [{0}]' -f $DefaultChoice
        }

        $raw = Read-Host ("{0}{1}" -f $Prompt, $suffix)
        if ([string]::IsNullOrWhiteSpace($raw) -and $DefaultChoice -gt 0) {
            return $DefaultChoice
        }

        $value = 0
        if ([int]::TryParse($raw, [ref]$value) -and $value -ge 1 -and $value -le $Options.Count) {
            return $value
        }

        Write-Host 'Enter one of the listed numbers.' -ForegroundColor Yellow
    }
}

function Read-TextValue {
    param(
        [string]$Prompt,
        [string]$DefaultValue = '',
        [switch]$AllowEmpty
    )

    while ($true) {
        $suffix = ''
        if (-not [string]::IsNullOrWhiteSpace($DefaultValue)) {
            $suffix = ' [{0}]' -f $DefaultValue
        }

        $value = Read-Host ("{0}{1}" -f $Prompt, $suffix)
        if ([string]::IsNullOrWhiteSpace($value)) {
            if (-not [string]::IsNullOrWhiteSpace($DefaultValue)) {
                return $DefaultValue
            }

            if ($AllowEmpty) {
                return ''
            }
        } else {
            return $value.Trim()
        }

        Write-Host 'A value is required.' -ForegroundColor Yellow
    }
}

function Backup-File {
    param([string]$Path)

    if (-not (Test-Path $Path)) {
        return $null
    }

    $timestamp = Get-Date -Format 'yyyyMMddHHmmss'
    $backupPath = '{0}.bak.{1}' -f $Path, $timestamp
    Copy-Item -LiteralPath $Path -Destination $backupPath -Force
    return $backupPath
}

function Set-ConfigValue {
    param(
        [string]$Content,
        [string]$Key,
        [string]$Value
    )

    $pattern = "(?m)^(?<indent>\s*)#?\s*{0}:.*$" -f [regex]::Escape($Key)
    $replacement = '${indent}' + ('{0}: {1}' -f $Key, $Value)
    if ([regex]::IsMatch($Content, $pattern)) {
        return [regex]::Replace($Content, $pattern, $replacement, 1)
    }

    return $Content
}

function Remove-ConfigSection {
    param(
        [string]$Content,
        [string]$Section
    )

    $pattern = "(?ms)^\s*{0}:\s*\r?\n(?:^[ \t]+.*(?:\r?\n|$))*" -f [regex]::Escape($Section)
    return [regex]::Replace($Content, $pattern, '', 1).TrimEnd()
}

function Read-PositiveInteger {
    param([string]$Prompt)

    while ($true) {
        $raw = Read-TextValue -Prompt $Prompt
        $value = 0
        if ([int]::TryParse($raw, [ref]$value) -and $value -gt 0) {
            return $value
        }

        Write-Host 'Enter a positive integer.' -ForegroundColor Yellow
    }
}

function Get-ConfigScalar {
    param(
        [string]$Content,
        [string]$Key
    )

    $scalarValues = [regex]::Matches($Content, ("(?m)^\s*{0}:\s*([^#\r\n]*?)\s*(?:#.*)?$" -f [regex]::Escape($Key)))
    if ($scalarValues.Count -eq 0) {
        return $null
    }

    if ($scalarValues.Count -gt 1) {
        throw ('Configuration key appears more than once: {0}' -f $Key)
    }

    return $scalarValues[0].Groups[1].Value.Trim().Trim('"', "'")
}

function Get-TarsWideGitGateDefault {
    $configPath = Join-Path $configRoot 'tars-config.yaml'
    if (-not (Test-Path $configPath)) {
        return [pscustomobject]@{ Present = $false; Valid = $true; Enabled = $false }
    }

    $content = Get-Content -LiteralPath $configPath -Raw
    $match = [regex]::Match($content, '(?ms)^phaseGates:\s*\r?\n(?:(?:  ).*\r?\n)*?  gitAuthoritative:\s*\r?\n(?:(?:    ).*\r?\n)*?    defaultEnabled:\s*([^#\r\n]+)')
    if (-not $match.Success) {
        return [pscustomobject]@{ Present = $false; Valid = $true; Enabled = $false }
    }

    $value = $match.Groups[1].Value.Trim()
    if ($value -notin @('true', 'false')) {
        return [pscustomobject]@{ Present = $true; Valid = $false; Enabled = $false }
    }

    return [pscustomobject]@{ Present = $true; Valid = $true; Enabled = ($value -eq 'true') }
}

function Get-GitGatePolicyStatus {
    $globalDefault = Get-TarsWideGitGateDefault
    if (-not $globalDefault.Valid) {
        return 'effective=unresolved source=tars-wide-default status=invalid reason=default-enabled-invalid'
    }

    $workspacePath = Join-Path $configRoot 'git-gate.config.md'
    $workspaceContent = if (Test-Path $workspacePath) { Get-Content -LiteralPath $workspacePath -Raw } else { '' }

    try {
        $workspaceValue = Get-ConfigScalar -Content $workspaceContent -Key 'enabled'
    }
    catch {
        return 'effective=unresolved source=workspace-override status=invalid reason=workspace-enabled-ambiguous'
    }

    if ($workspaceValue -and $workspaceValue -notin @('inherit', 'true', 'false')) {
        return 'effective=unresolved source=workspace-override status=invalid reason=workspace-enabled-invalid'
    }

    if ($workspaceValue -in @('true', 'false')) {
        $enabled = $workspaceValue -eq 'true'
        $source = 'workspace-override'
    } elseif ($globalDefault.Present) {
        $enabled = $globalDefault.Enabled
        $source = 'tars-wide-default'
    } else {
        $enabled = $false
        $source = 'built-in-default'
    }

    $effective = $enabled.ToString().ToLowerInvariant()
    if (-not $enabled) {
        return ('effective={0} source={1} status=valid' -f $effective, $source)
    }

    try {
        $rootValue = Get-ConfigScalar -Content $workspaceContent -Key 'root'
        $remoteValue = Get-ConfigScalar -Content $workspaceContent -Key 'remote'
        $expectedUrl = Get-ConfigScalar -Content $workspaceContent -Key 'expected-url'
        $timeoutValue = Get-ConfigScalar -Content $workspaceContent -Key 'timeout-seconds'
    }
    catch {
        return ('effective=true source={0} status=invalid reason=repository-binding-ambiguous' -f $source)
    }

    if ([string]::IsNullOrWhiteSpace($rootValue)) {
        return ('effective=true source={0} status=invalid reason=repository-root-required' -f $source)
    }

    if ([string]::IsNullOrWhiteSpace($remoteValue)) {
        return ('effective=true source={0} status=invalid reason=repository-remote-required' -f $source)
    }

    if ($expectedUrl -match '^[a-z][a-z0-9+.-]*://[^/@\s]+@') {
        return ('effective=true source={0} status=invalid reason=expected-url-credentials-forbidden' -f $source)
    }

    $timeout = 0
    if (-not [int]::TryParse($timeoutValue, [ref]$timeout) -or $timeout -le 0) {
        return ('effective=true source={0} status=invalid reason=positive-timeout-required' -f $source)
    }

    return ('effective=true source={0} status=valid' -f $source)
}

function Set-TemplatePlaceholder {
    param(
        [string]$Content,
        [string]$Placeholder,
        [string]$Value
    )

    return $Content.Replace($Placeholder, $Value)
}

function Remove-OptionalConfigLine {
    param(
        [string]$Content,
        [string]$Key
    )

    $pattern = "(?m)^\s*#?\s*{0}:.*(?:\r?\n)?" -f [regex]::Escape($Key)
    return [regex]::Replace($Content, $pattern, '', 1)
}

function Get-FixedConfigDefinitions {
    return @(
        [pscustomobject]@{
            Name = 'domain'
            DisplayName = 'Domain configuration'
            TemplatePath = Join-Path $configRoot 'templates/domain-config.template.md'
            TargetPath = Join-Path $configRoot 'domain-config.md'
            Kind = 'fixed'
        },
        [pscustomobject]@{
            Name = 'docs-location'
            DisplayName = 'Documentation placement'
            TemplatePath = Join-Path $configRoot 'templates/docs-location.config.template.md'
            TargetPath = Join-Path $configRoot 'docs-location.config.md'
            Kind = 'fixed'
        },
        [pscustomobject]@{
            Name = 'execution-mode'
            DisplayName = 'Execution mode'
            TemplatePath = Join-Path $configRoot 'templates/execution-mode.config.template.md'
            TargetPath = Join-Path $configRoot 'execution-mode.config.md'
            Kind = 'fixed'
        },
        [pscustomobject]@{
            Name = 'reasoning'
            DisplayName = 'Reasoning configuration'
            TemplatePath = Join-Path $configRoot 'templates/reasoning.config.template.md'
            TargetPath = Join-Path $configRoot 'reasoning.config.md'
            Kind = 'fixed'
        },
        [pscustomobject]@{
            Name = 'git-gate'
            DisplayName = 'Git-authoritative phase gates'
            TemplatePath = Join-Path $configRoot 'templates/git-gate.config.template.md'
            TargetPath = Join-Path $configRoot 'git-gate.config.md'
            Kind = 'fixed'
        },
        [pscustomobject]@{
            Name = 'licensing-governance'
            DisplayName = 'Licensing governance'
            TemplatePath = Join-Path $configRoot 'templates/licensing-governance.config.template.md'
            TargetPath = Join-Path $configRoot 'licensing-governance.config.md'
            Kind = 'fixed'
        },
        [pscustomobject]@{
            Name = 'prompt-lint'
            DisplayName = 'Prompt linting'
            TemplatePath = Join-Path $configRoot 'templates/prompt-lint.config.template.md'
            TargetPath = Join-Path $configRoot 'prompt-lint.config.md'
            Kind = 'fixed'
        },
        [pscustomobject]@{
            Name = 'platform'
            DisplayName = 'Platform starter configuration'
            TemplatePath = Join-Path $configRoot 'templates/platform.config.template.md'
            TargetPath = $null
            Kind = 'platform'
        }
    )
}

function Get-ExistingPlatformConfigs {
    $exclude = @(
        'tars-config.yaml',
        'domain-config.md',
        'docs-location.config.md',
        'execution-mode.config.md',
        'reasoning.config.md',
        'git-gate.config.md',
        'licensing-governance.config.md',
        'prompt-lint.config.md',
        'templates'
    )

    return @(
        Get-ChildItem -Path $configRoot -Filter '*.config.md' |
            Where-Object { $exclude -notcontains $_.Name } |
            Sort-Object Name
    )
}

function Test-LicensingGovernanceConfigContent {
    param([string]$Content)

    $yamlBlocks = [regex]::Matches($Content, '(?ms)```yaml\s*\r?\n(.*?)\r?\n```')
    $fenceLines = [regex]::Matches($Content, '(?m)^```[^\r\n]*\s*$')
    if ($fenceLines.Count -ne 2 -or $yamlBlocks.Count -ne 1) {
        return $false
    }

    $yamlLines = @(
        $yamlBlocks[0].Groups[1].Value -split '\r?\n' |
            Where-Object { $_ -notmatch '^\s*(#|$)' }
    )
    if ($yamlLines.Count -ne 4) {
        return $false
    }

    $validModes = @('first-party-only', 'permissive-only', 'limited-copyleft', 'strong-copyleft', 'network-copyleft')
    return (
        $yamlLines[0] -eq 'schema_version: 1' -and
        $yamlLines[1] -eq 'capabilities:' -and
        $yamlLines[2] -eq '  licensing_governance:' -and
        $yamlLines[3] -match '^    mode: ([^\s#]+)\s*$' -and
        $validModes -contains $matches[1]
    )
}

function Get-TargetSummary {
    param([pscustomobject]$Definition)

    if ($Definition.Kind -eq 'platform') {
        $platformFiles = @(Get-ExistingPlatformConfigs)
        if ($platformFiles.Count -eq 0) {
            return 'dynamic target (no platform instances found yet)'
        }

        return 'dynamic target ({0} existing instance{1})' -f $platformFiles.Count, $(if ($platformFiles.Count -eq 1) { '' } else { 's' })
    }

    if (Test-Path $Definition.TargetPath) {
        if ($Definition.Name -eq 'licensing-governance') {
            $content = Get-Content -LiteralPath $Definition.TargetPath -Raw
            if (-not (Test-LicensingGovernanceConfigContent -Content $content)) {
                return 'invalid (using default permissive-only)'
            }
        }
        return 'present'
    }

    return 'missing'
}

function Build-DomainContent {
    param([string]$TemplateContent)

    $domainChoice = Read-MenuChoice -Prompt 'Select domain value' -Options @('Use none', 'Enter a custom domain key') -DefaultChoice 1
    $domainValue = 'none'
    if ($domainChoice -eq 2) {
        $domainValue = Read-TextValue -Prompt 'Custom domain key'
    }

    $sourceChoice = Read-MenuChoice -Prompt 'Select glossary source' -Options @('local', 'external') -DefaultChoice 1
    $sourceValue = if ($sourceChoice -eq 1) { 'local' } else { 'external' }

    $safetyChoice = Read-MenuChoice -Prompt 'Safety-critical override' -Options @('Infer from glossary', 'Force true', 'Force false') -DefaultChoice 1

    $content = Set-ConfigValue -Content $TemplateContent -Key 'domain' -Value $domainValue
    $content = Set-ConfigValue -Content $content -Key 'source' -Value $sourceValue

    if ($sourceValue -eq 'external') {
        $glossaryPath = Read-TextValue -Prompt 'Glossary path or URL'
        $cachePath = Read-TextValue -Prompt 'Optional cache path (blank to omit)' -AllowEmpty
        $branch = Read-TextValue -Prompt 'Optional branch (blank to omit)' -AllowEmpty
        $content = Set-ConfigValue -Content $content -Key 'glossary-path' -Value $glossaryPath

        if (-not [string]::IsNullOrWhiteSpace($cachePath)) {
            $content = Set-ConfigValue -Content $content -Key 'cache-path' -Value $cachePath
        } else {
            $content = Remove-OptionalConfigLine -Content $content -Key 'cache-path'
        }

        if (-not [string]::IsNullOrWhiteSpace($branch)) {
            $content = Set-ConfigValue -Content $content -Key 'branch' -Value $branch
        } else {
            $content = Remove-OptionalConfigLine -Content $content -Key 'branch'
        }
    } else {
        $content = Remove-OptionalConfigLine -Content $content -Key 'glossary-path'
        $content = Remove-OptionalConfigLine -Content $content -Key 'cache-path'
        $content = Remove-OptionalConfigLine -Content $content -Key 'branch'
    }

    switch ($safetyChoice) {
        1 { $content = Remove-OptionalConfigLine -Content $content -Key 'safety_critical' }
        2 { $content = Set-ConfigValue -Content $content -Key 'safety_critical' -Value 'true' }
        3 { $content = Set-ConfigValue -Content $content -Key 'safety_critical' -Value 'false' }
    }

    return $content
}

function Build-DocsLocationContent {
    param([string]$TemplateContent)

    $modeChoice = Read-MenuChoice -Prompt 'Select documentation placement mode' -Options @('centralized', 'distributed') -DefaultChoice 1
    $modeValue = if ($modeChoice -eq 1) { 'centralized' } else { 'distributed' }
    $resolutionChoice = Read-MenuChoice -Prompt 'Select repository resolution' -Options @('none', 'heuristic', 'registry') -DefaultChoice 1
    $resolutionValue = @('none', 'heuristic', 'registry')[$resolutionChoice - 1]
    $fallbackValue = 'tars'

    if ($resolutionValue -eq 'registry') {
        $fallbackChoice = Read-MenuChoice -Prompt 'Select registry fallback' -Options @('tars', 'current-path', 'error') -DefaultChoice 1
        $fallbackValue = @('tars', 'current-path', 'error')[$fallbackChoice - 1]
    }

    $content = Set-ConfigValue -Content $TemplateContent -Key 'mode' -Value $modeValue
    $content = Set-ConfigValue -Content $content -Key 'repository-resolution' -Value $resolutionValue
    $content = Set-ConfigValue -Content $content -Key 'fallback' -Value $fallbackValue
    return $content
}

function Build-ExecutionModeContent {
    param([string]$TemplateContent)

    $modeChoice = Read-MenuChoice -Prompt 'Select execution mode' -Options @('0 - Sequential', '1 - Scrum 3+3', '2 - Scrum 5+5', '3 - Large 10+10') -DefaultChoice 1
    $modeValue = @('0', '1', '2', '3')[$modeChoice - 1]
    return Set-ConfigValue -Content $TemplateContent -Key 'mode' -Value $modeValue
}

function Build-ReasoningContent {
    param([string]$TemplateContent)

    $modeChoice = Read-MenuChoice -Prompt 'Select reasoning mode' -Options @('off', 'normal', 'strict') -DefaultChoice 2
    $sourceScopeChoice = Read-MenuChoice -Prompt 'Select source scope' -Options @('official-only', 'official-and-quasi', 'project-adopted-only') -DefaultChoice 2
    $escalationChoice = Read-MenuChoice -Prompt 'Select safety source escalation' -Options @('ask', 'marker-only', 'off') -DefaultChoice 1

    $content = Set-ConfigValue -Content $TemplateContent -Key 'mode' -Value @('off', 'normal', 'strict')[$modeChoice - 1]
    $content = Set-ConfigValue -Content $content -Key 'source_scope' -Value @('official-only', 'official-and-quasi', 'project-adopted-only')[$sourceScopeChoice - 1]
    $content = Set-ConfigValue -Content $content -Key 'safety_source_escalation' -Value @('ask', 'marker-only', 'off')[$escalationChoice - 1]
    return $content
}

function Build-GitGateContent {
    param([string]$TemplateContent)

    $policyChoice = Read-MenuChoice -Prompt 'Select workspace policy' -Options @('inherit TARS-UX-wide default', 'false - disable in this workspace', 'true - enable in this workspace') -DefaultChoice 1
    $policyValue = @('inherit', 'false', 'true')[$policyChoice - 1]
    $content = Set-ConfigValue -Content $TemplateContent -Key 'enabled' -Value $policyValue

    if ($policyValue -eq 'false') {
        return Remove-ConfigSection -Content $content -Section 'repository'
    }

    if ($policyValue -eq 'true') {
        $rootValue = Read-TextValue -Prompt 'Repository root' -DefaultValue '.'
        $remoteValue = Read-TextValue -Prompt 'Named Git remote' -DefaultValue 'origin'
        $expectedUrl = Read-TextValue -Prompt 'Expected repository URL (blank to omit)' -AllowEmpty
        if ($expectedUrl -match '^[a-z][a-z0-9+.-]*://[^/@\s]+@') {
            throw 'Expected repository URL must not contain credentials.'
        }

        $timeoutValue = Read-PositiveInteger -Prompt 'Git timeout in seconds'
        $quotedExpectedUrl = '"' + $expectedUrl.Replace('\', '\\').Replace('"', '\"') + '"'
        $content = Set-ConfigValue -Content $content -Key 'root' -Value $rootValue
        $content = Set-ConfigValue -Content $content -Key 'remote' -Value $remoteValue
        $content = Set-ConfigValue -Content $content -Key 'expected-url' -Value $quotedExpectedUrl
        $content = Set-ConfigValue -Content $content -Key 'timeout-seconds' -Value $timeoutValue
    }

    return $content
}

function Build-LicensingGovernanceContent {
    param([string]$TemplateContent)

    $modes = @(
        'first-party-only',
        'permissive-only',
        'limited-copyleft',
        'strong-copyleft',
        'network-copyleft'
    )
    $modeChoice = Read-MenuChoice -Prompt 'Select licensing governance mode' -Options $modes -DefaultChoice 2
    return [regex]::Replace($TemplateContent, '(?m)^\s{4}mode:\s*.*$', ('    mode: {0}' -f $modes[$modeChoice - 1]), 1)
}

function Build-PromptLintContent {
    param([string]$TemplateContent)

    $modes = @('off', 'auto', 'on')
    $modeChoice = Read-MenuChoice -Prompt 'Select prompt linting mode' -Options $modes -DefaultChoice 2
    return [regex]::Replace($TemplateContent, '(?m)^\s{4}mode:\s*.*$', ('    mode: {0}' -f $modes[$modeChoice - 1]), 1)
}

function Build-PlatformContent {
    param([string]$TemplateContent)

    $platformKey = Read-TextValue -Prompt 'Platform file name (without .config.md)'
    $displayName = Read-TextValue -Prompt 'Platform display name' -DefaultValue $platformKey

    $content = Set-TemplatePlaceholder -Content $TemplateContent -Placeholder '<Your Platform Name>' -Value $displayName
    $content = Set-TemplatePlaceholder -Content $content -Placeholder '<your-platform>' -Value $platformKey.ToLowerInvariant()

    return [pscustomobject]@{
        TargetPath = Join-Path $configRoot ('{0}.config.md' -f $platformKey)
        Content = $content
    }
}

function Remove-TemplatePreamble {
    param([string]$Content)

    # Templates with a SETUP section follow: preamble → --- → ## SETUP → ... → ---
    # Strip everything up to and including the second --- (end of SETUP section).
    if ($Content -match '(?m)^## SETUP\s*$') {
        $separatorMatches = [regex]::Matches($Content, '(?m)^---\s*$')
        if ($separatorMatches.Count -ge 2) {
            $end = $separatorMatches[1].Index + $separatorMatches[1].Length
            return $Content.Substring($end).TrimStart("`r", "`n")
        }
    }

    # Platform template has no SETUP section. Strip only the blockquote template notice lines
    # (lines starting with '>'), keeping the title and all config content intact so that
    # Set-TemplatePlaceholder can replace placeholders in the title line.
    $lines = $Content -split '(?:\r?\n)'
    $filtered = $lines | Where-Object { $_ -notmatch '^>' }
    return ($filtered -join "`n").Trim()
}

function Build-ConfiguredContent {
    param([pscustomobject]$Definition)

    $rawTemplate = Get-Content -LiteralPath $Definition.TemplatePath -Raw
    $templateContent = Remove-TemplatePreamble -Content $rawTemplate

    switch ($Definition.Name) {
        'domain' { return [pscustomobject]@{ TargetPath = $Definition.TargetPath; Content = Build-DomainContent -TemplateContent $templateContent } }
        'docs-location' { return [pscustomobject]@{ TargetPath = $Definition.TargetPath; Content = Build-DocsLocationContent -TemplateContent $templateContent } }
        'execution-mode' { return [pscustomobject]@{ TargetPath = $Definition.TargetPath; Content = Build-ExecutionModeContent -TemplateContent $templateContent } }
        'reasoning' { return [pscustomobject]@{ TargetPath = $Definition.TargetPath; Content = Build-ReasoningContent -TemplateContent $templateContent } }
        'git-gate' { return [pscustomobject]@{ TargetPath = $Definition.TargetPath; Content = Build-GitGateContent -TemplateContent $templateContent } }
        'licensing-governance' { return [pscustomobject]@{ TargetPath = $Definition.TargetPath; Content = Build-LicensingGovernanceContent -TemplateContent $templateContent } }
        'prompt-lint' { return [pscustomobject]@{ TargetPath = $Definition.TargetPath; Content = Build-PromptLintContent -TemplateContent $templateContent } }
        'platform' { return Build-PlatformContent -TemplateContent $templateContent }
        default { throw ('Unsupported config definition: {0}' -f $Definition.Name) }
    }
}

function Show-DefinitionDetails {
    param([pscustomobject]$Definition)

    Write-Host ''
    Write-Host ('Name:     {0}' -f $Definition.Name)
    Write-Host ('Template: {0}' -f (Resolve-Path $Definition.TemplatePath))
    if ($Definition.TargetPath) {
        Write-Host ('Target:   {0}' -f $Definition.TargetPath)
    } else {
        Write-Host 'Target:   dynamic (<platform>.config.md)'
    }
}

function Invoke-DefinitionFlow {
    param([pscustomobject]$Definition)

    $status = Get-TargetSummary -Definition $Definition
    Write-Section ('{0} [{1}]' -f $Definition.DisplayName, $status)

    if ($Definition.Kind -eq 'platform') {
        $choice = Read-MenuChoice -Prompt 'Choose an action' -Options @('Create a new platform config', 'Refresh an existing platform config from template', 'Show details', 'Skip') -DefaultChoice 4
        if ($choice -eq 3) {
            Show-DefinitionDetails -Definition $Definition
            return Invoke-DefinitionFlow -Definition $Definition
        }

        if ($choice -eq 4) {
            return $null
        }

        if ($choice -eq 2) {
            $existing = @(Get-ExistingPlatformConfigs)
            if ($existing.Count -eq 0) {
                Write-Host 'No existing platform configs were found. Falling back to new config creation.' -ForegroundColor Yellow
            } else {
                $selectedIndex = Read-MenuChoice -Prompt 'Select platform config to refresh' -Options ($existing.Name) -DefaultChoice 1
                $selected = $existing[$selectedIndex - 1]
                $displayName = Read-TextValue -Prompt 'Platform display name' -DefaultValue $selected.BaseName.Replace('.config', '')
                $rawTemplate = Get-Content -LiteralPath $Definition.TemplatePath -Raw
                $cleanTemplate = Remove-TemplatePreamble -Content $rawTemplate
                $content = Set-TemplatePlaceholder -Content $cleanTemplate -Placeholder '<Your Platform Name>' -Value $displayName
                $content = Set-TemplatePlaceholder -Content $content -Placeholder '<your-platform>' -Value $selected.BaseName.Replace('.config', '').ToLowerInvariant()
                return [pscustomobject]@{
                    Name = $Definition.Name
                    TargetPath = $selected.FullName
                    Content = $content
                }
            }
        }

        $platformResult = Build-ConfiguredContent -Definition $Definition
        return [pscustomobject]@{
            Name = $Definition.Name
            TargetPath = $platformResult.TargetPath
            Content = $platformResult.Content
        }
    }

    $exists = Test-Path $Definition.TargetPath
    $options = if ($exists) {
        @('Keep current file', 'Regenerate from template and configure', 'Show details', 'Skip')
    } else {
        @('Create from template and configure', 'Show details', 'Skip')
    }
    $defaultChoice = if ($exists) { 1 } else { 3 }
    $choice = Read-MenuChoice -Prompt 'Choose an action' -Options $options -DefaultChoice $defaultChoice

    if ($exists) {
        switch ($choice) {
            1 { return $null }
            2 {
                $result = Build-ConfiguredContent -Definition $Definition
                return [pscustomobject]@{
                    Name = $Definition.Name
                    TargetPath = $result.TargetPath
                    Content = $result.Content
                }
            }
            3 {
                Show-DefinitionDetails -Definition $Definition
                return Invoke-DefinitionFlow -Definition $Definition
            }
            4 { return $null }
        }
    } else {
        switch ($choice) {
            1 {
                $result = Build-ConfiguredContent -Definition $Definition
                return [pscustomobject]@{
                    Name = $Definition.Name
                    TargetPath = $result.TargetPath
                    Content = $result.Content
                }
            }
            2 {
                Show-DefinitionDetails -Definition $Definition
                return Invoke-DefinitionFlow -Definition $Definition
            }
            3 { return $null }
        }
    }

    return $null
}

function Save-ConfiguredFile {
    param([pscustomobject]$PlannedChange)

    $fileExisted = Test-Path -LiteralPath $PlannedChange.TargetPath -PathType Leaf
    $priorBytes = if ($fileExisted) { [IO.File]::ReadAllBytes($PlannedChange.TargetPath) } else { $null }
    $priorMode = 'Core default'
    if ($fileExisted) {
        $priorContent = [IO.File]::ReadAllText($PlannedChange.TargetPath)
        $priorModeMatch = [regex]::Match($priorContent, '(?m)^\s{4}mode:\s*([^\s#]+)\s*$')
        if ($priorModeMatch.Success) {
            $priorMode = $priorModeMatch.Groups[1].Value
        }
    }

    $backup = Backup-File -Path $PlannedChange.TargetPath
    Set-Content -LiteralPath $PlannedChange.TargetPath -Value $PlannedChange.Content -Encoding UTF8

    if ($PlannedChange.Name -eq 'licensing-governance') {
        try {
            $newModeMatch = [regex]::Match($PlannedChange.Content, '(?m)^\s{4}mode:\s*([^\s#]+)\s*$')
            if (-not $newModeMatch.Success) {
                throw 'Configured licensing mode is missing.'
            }

            $auditPath = Join-Path $Root 'docs/tars-ux/state/audit-log.md'
            $auditDirectory = Split-Path -Parent $auditPath
            if (-not (Test-Path -LiteralPath $auditDirectory)) {
                New-Item -ItemType Directory -Path $auditDirectory -Force | Out-Null
            }

            $timestamp = [DateTimeOffset]::UtcNow.ToString('o')
            $dateHeading = '## {0}' -f ([DateTimeOffset]::UtcNow.ToString('yyyy-MM-dd'))
            if (-not (Test-Path -LiteralPath $auditPath)) {
                Set-Content -LiteralPath $auditPath -Value "# TARS-UX Audit Log`n`n$dateHeading" -Encoding utf8
            }
            elseif ((Get-Content -LiteralPath $auditPath -Raw) -notmatch ("(?m)^" + [regex]::Escape($dateHeading) + '$')) {
                Add-Content -LiteralPath $auditPath -Value "`n$dateHeading" -Encoding utf8
            }

            $newMode = $newModeMatch.Groups[1].Value
            $auditEntry = '[TARS-UX | Orchestration] DECISION | Licensing mode change | timestamp={0}; actor=unavailable; source=TARS-UX config setup; old={1}; new={2} | Explicit user configuration workflow | HIGH' -f $timestamp, $priorMode, $newMode
            Add-Content -LiteralPath $auditPath -Value $auditEntry -Encoding utf8
        }
        catch {
            if ($fileExisted) {
                [IO.File]::WriteAllBytes($PlannedChange.TargetPath, $priorBytes)
            }
            else {
                Remove-Item -LiteralPath $PlannedChange.TargetPath -Force -ErrorAction SilentlyContinue
            }
            throw
        }
    }

    if ($backup) {
        Write-Host ('Updated {0} (backup: {1})' -f $PlannedChange.TargetPath, $backup) -ForegroundColor Green
    } else {
        Write-Host ('Created {0}' -f $PlannedChange.TargetPath) -ForegroundColor Green
    }
}

$definitions = Get-FixedConfigDefinitions
if ($ConfigName) {
    $definitions = $definitions | Where-Object { $_.Name -eq $ConfigName }
    if (-not $definitions) {
        throw ('Unknown config name: {0}. Valid values: {1}' -f $ConfigName, ((Get-FixedConfigDefinitions).Name -join ', '))
    }
}

if ($Audit -or (-not $Interactive -and -not $Quick)) {
    Write-Section 'Configuration Readiness Audit'
    Write-Host ''
    Write-Host 'Scanning template-backed configurations under .core/configs/templates/' -ForegroundColor Gray
    Write-Host ''
    foreach ($definition in $definitions) {
        $status = Get-TargetSummary -Definition $definition
        $statusColor = if ($status -match 'missing') { 'Yellow' } else { 'Green' }
        Write-Host ('  {0,-20} {1}' -f $definition.Name, $status) -ForegroundColor $statusColor
        if ($definition.Name -eq 'git-gate') {
            Write-Host ('  {0,-20} {1}' -f 'git-gate-policy', (Get-GitGatePolicyStatus)) -ForegroundColor Gray
        }
    }

    if (-not $Interactive -and -not $Quick) {
        return
    }
}

$interactiveDefinitions = $definitions
if ($Quick) {
    $interactiveDefinitions = $interactiveDefinitions | Where-Object {
        $_.Kind -eq 'platform' -or -not (Test-Path $_.TargetPath)
    }
}

if ($interactiveDefinitions.Count -eq 0) {
    Write-Host ''
    Write-Host 'Status: All template-backed configurations are properly configured.' -ForegroundColor Green
    return
}

$changes = New-Object System.Collections.Generic.List[object]
foreach ($definition in $interactiveDefinitions) {
    $plannedChange = Invoke-DefinitionFlow -Definition $definition
    if ($plannedChange) {
        $changes.Add($plannedChange)
    }
}

if ($changes.Count -eq 0) {
    Write-Host ''
    Write-Host 'Setup cancelled: No configuration changes selected.' -ForegroundColor Yellow
    return
}

Write-Section 'Review Changes'
Write-Host ''
Write-Host 'The following configurations will be created or updated:' -ForegroundColor Gray
Write-Host ''
for ($index = 0; $index -lt $changes.Count; $index++) {
    Write-Host ('  {0}. {1}' -f ($index + 1), $changes[$index].TargetPath)
}

Write-Host ''
$confirmChoice = Read-MenuChoice -Prompt 'Proceed with these changes' -Options @('Yes, apply changes', 'No, cancel') -DefaultChoice 2
if ($confirmChoice -ne 1) {
    Write-Host ''
    Write-Host 'Setup cancelled.' -ForegroundColor Yellow
    return
}

foreach ($change in $changes) {
    Save-ConfiguredFile -PlannedChange $change
}

Write-Host ''
Write-Host 'Configuration setup completed successfully.' -ForegroundColor Green
Write-Host ''
Write-Host 'Next steps:' -ForegroundColor Cyan
Write-Host '  1. Review the created .core/configs/*.md files'
Write-Host '  2. Use TARS-UX config audit to verify settings'
Write-Host '  3. Proceed with your development workflow'