param(
    [string]$Root = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path,
    [switch]$Check
)
& node (Join-Path $PSScriptRoot 'check-ux-core.js') $Root
if ($LASTEXITCODE -ne 0) { throw 'TARS-UX selected-Core verification failed' }

Set-Location $Root

function Read-Field($text, $field, $default = '') {
    if ($text -match ('(?m)^' + [regex]::Escape($field) + ':\s*"?([^\r\n"]+)"?')) {
        return $matches[1].Trim()
    }
    return $default
}

function Normalize-Compare($text) {
    if ($null -eq $text) { return '' }
    $normalized = ($text -replace "`r`n", "`n")
    $normalized = $normalized -replace '^[\uFEFF]', ''
    return $normalized.Trim()
}

$changes = 0

# Ensure folders
$folders = @(
    '.github/agents', '.github/instructions', '.claude/commands'
)
foreach ($f in $folders) {
    if (-not (Test-Path $f)) {
        $changes++
        if (-not $Check) { New-Item -ItemType Directory -Path $f -Force | Out-Null }
    }
}

# Remove only UX-owned deprecated prompt stubs; never delete another Core's prompts.
if (Test-Path '.github/prompts') {
    foreach ($file in (Get-ChildItem '.github/prompts/tars-ux-*.prompt.md')) {
        $changes++
        if (-not $Check) { Remove-Item -LiteralPath $file.FullName -Force }
        Write-Host "REMOVED UX PROMPT: $($file.Name)"
    }
}

# Agent stubs
$agents = Get-ChildItem '.core/agents/*.agent.yaml' | Sort-Object Name
foreach ($a in $agents) {
    $content = Get-Content $a.FullName -Raw
    $name = Read-Field $content 'name' $a.BaseName
    $displayName = Read-Field $content 'displayName'
    if ([string]::IsNullOrWhiteSpace($displayName)) {
        $displayName = 'tars-ux-' + $name
        $nameLine = "name: $displayName"
    } else {
        $nameLine = 'name: "' + $displayName + '"'
    }
    $descriptionMatch = [regex]::Match($content, '(?m)^description:\s*([^\r\n]+)')
    if (-not $descriptionMatch.Success) { throw "Missing description: $($a.FullName)" }
    $description = $descriptionMatch.Groups[1].Value.Trim()
    $mdName = [IO.Path]::GetFileNameWithoutExtension($a.Name) + '.md'
    $target = Join-Path '.github/agents' ('tars-ux-' + $mdName)
    $corePath = '.core/agents/' + $mdName

    $stub = @"
---
$nameLine
description: $description
---

> Read $corePath before proceeding.
"@

    $needsChange = $false
    if (-not (Test-Path $target)) {
        $needsChange = $true
    } else {
        $expected = Normalize-Compare ($stub.TrimStart() + "`n")
        $current = Normalize-Compare (Get-Content $target -Raw)
        if ($current -ne $expected) { $needsChange = $true }
    }
    if ($needsChange) {
        $changes++
        if (-not $Check) { [IO.File]::WriteAllText($target, ($stub.TrimStart() + "`n")) }
        Write-Host "AGENT: $mdName"
    }
}

# Instruction stubs
$instructions = Get-ChildItem '.core/instructions/*.md' | Sort-Object Name
foreach ($i in $instructions) {
    $name = $i.Name
    $target = Join-Path '.github/instructions' ('tars-ux-' + $name)
    $corePath = '.core/instructions/' + $name

    $applyTo = '**'
    if ($name -eq 'coding-guidelines.md') { $applyTo = '**/*.cs,**/*.ts,**/*.tsx,**/*.js,**/*.jsx' }

    $stub = @"
---
applyTo: "$applyTo"
---

> Read $corePath.
"@

    $needsChange = $false
    if (-not (Test-Path $target)) {
        $needsChange = $true
    } else {
        $expected = Normalize-Compare ($stub.TrimStart() + "`n")
        $current = Normalize-Compare (Get-Content $target -Raw)
        if ($current -ne $expected) { $needsChange = $true }
    }
    if ($needsChange) {
        $changes++
        if (-not $Check) { [IO.File]::WriteAllText($target, ($stub.TrimStart() + "`n")) }
        Write-Host "INSTR: $name"
    }
}

# Claude wrappers from canonical .core prompts
$prompts = Get-ChildItem '.core/prompts/*/*.yaml' -Recurse | Sort-Object FullName

$claudeNameMap = @{
    'learn-and-update' = 'learn'
    'system-evolution' = 'evolve'
    'system-optimizer' = 'optimize'
    'documentation-writer' = 'documentation'
    'orchestration' = 'orchestrate'
    'full-workflow' = 'full-workflow'
    'product-owner' = 'product-owner'
}

$expectedClaude = @()
foreach ($p in $prompts) {
    $meta = Get-Content $p.FullName -Raw
    $mode = Read-Field $meta 'mode' $p.Directory.Name

    $mdName = [IO.Path]::GetFileNameWithoutExtension($p.Name) + '.md'

    # Claude command mapping
    $cmdName = $mdName.Replace('init-', '').Replace('.md', '')
    if ($claudeNameMap.ContainsKey($cmdName)) {
        $cmdName = $claudeNameMap[$cmdName]
    }
    $cmdName = 'tars-ux-' + $cmdName
    $expectedClaude += ($cmdName + '.md')
    $claudeTarget = Join-Path '.claude/commands' ($cmdName + '.md')
    $corePromptForWrapper = '.core/prompts/' + $mode + '/' + $mdName
    $wrapper = "Load and follow CLAUDE.md and all agents, skills, and instructions referenced therein.`n`nExecute the workflow using the prompt defined in ``$corePromptForWrapper``.`n`nRequest: `$ARGUMENTS`n"

    $needsChange = $false
    if (-not (Test-Path $claudeTarget)) {
        $needsChange = $true
    } else {
        $expectedWrapper = Normalize-Compare $wrapper
        $currentWrapper = Normalize-Compare (Get-Content $claudeTarget -Raw)
        if ($currentWrapper -ne $expectedWrapper) { $needsChange = $true }
    }
    if ($needsChange) {
        $changes++
        if (-not $Check) { [IO.File]::WriteAllText($claudeTarget, $wrapper) }
        Write-Host "CLAUDE: $cmdName.md"
    }
}

# Remove orphan Claude wrappers generated by old naming rules
$existingClaude = Get-ChildItem '.claude/commands/tars-ux-*.md'
foreach ($file in $existingClaude) {
    if ($expectedClaude -notcontains $file.Name) {
        $changes++
        if (-not $Check) { Remove-Item $file.FullName -Force }
        Write-Host "CLAUDE ORPHAN REMOVED: $($file.Name)"
    }
}

if ($Check) {
    Write-Host "`nCheck mode complete. Changes required: $changes"
    if ($changes -gt 0) { exit 1 }
} else {
    Write-Host "`nSync complete. Files changed: $changes"
}
