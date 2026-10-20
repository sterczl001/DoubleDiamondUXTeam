param(
    [ValidateSet('show', 'status', 'presets', 'preview', 'set', 'configure', 'upsert', 'validate-status')]
    [string]$Action = 'show',
    [string]$Root = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path,
    [string]$PresetName,
    [string]$Description,
    [string[]]$GateModes = @(),
    [string]$PresetJson,
    [string]$ProjectRoot,
    [string]$ProjectId,
    [string[]]$WorkspaceRoot = @(),
    [switch]$ConfirmCreate,
    [switch]$ConfirmOverwrite,
    [ValidateSet('approval', 'rejection')]
    [string]$StatusKind = 'approval',
    [ValidateSet('written', 'verbal', 'automatic', 'git-authoritative')]
    [string]$Mode = 'written',
    [string]$Status
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

& node (Join-Path $PSScriptRoot 'check-ux-core.js') $Root
if ($LASTEXITCODE -ne 0) { throw 'TARS-UX selected-Core verification failed' }


$registryPath = Join-Path $Root '.core/configs/approval-presets.json'
$localConfigPath = Join-Path $Root '.core/configs/approval.config.json'
$templateRoot = Join-Path $Root '.core/templates'
$mutatingActions = @('set', 'configure', 'upsert')

. (Join-Path $PSScriptRoot 'approval-config-lib.ps1')

function ConvertTo-MarkdownCell { param([object]$Value) return ([string]$Value).Replace('|', '\|').Replace("`r", ' ').Replace("`n", ' ') }

function Format-Template {
    param([string]$Path, [System.Collections.IDictionary]$Values)
    $content = (Get-Content -LiteralPath $Path -Raw) -replace "`r`n", "`n"
    foreach ($entry in $Values.GetEnumerator()) { $content = $content.Replace(('{{' + $entry.Key + '}}'), [string]$entry.Value) }
    $contentWithoutCount = $content.Replace('{{token_count}}', '0').TrimEnd()
    $tokenCount = [math]::Max(1, [math]::Ceiling($contentWithoutCount.Length / 4.0))
    $content = $content.Replace('{{token_count}}', [string]$tokenCount).TrimEnd()
    if ($content -match '{{[a-z_]+}}') { throw ("Unresolved approval template placeholder: {0}" -f $matches[0]) }
    Write-Output $content
}

function Format-ApprovalDetails {
    param([System.Collections.IDictionary]$Selected, [System.Collections.IDictionary]$PresetIndex, [System.Collections.IDictionary]$Config, [System.Collections.IDictionary]$Context, [string]$State)
    $settings = @(
        @('Active preset', $Selected.preset.name), @('Source', $Context.source), @('Scope', $Context.scope),
        @('Storage path', [IO.Path]::GetFullPath([string]$Context.path)), @('Custom configuration', $Config.custom_presets.Count),
        @('Resolution status', $(if ($Context.diagnostic) { $Context.diagnostic } else { $State }))
    )
    $effectiveRows = [System.Collections.Generic.List[string]]::new()
    for ($index = 0; $index -lt $Selected.preset.gates.Count; $index++) {
        $gate = $Selected.preset.gates[$index]
        $effectiveRows.Add(('| {0} | {1} | {2} | `{3}` | {4} | {5} |' -f ($index + 1), (ConvertTo-MarkdownCell $gate.gate), (ConvertTo-MarkdownCell $gate.applies_to), $gate.mode, (ConvertTo-MarkdownCell $gate.recorded), (ConvertTo-MarkdownCell $gate.condition)))
    }
    $availableRows = [System.Collections.Generic.List[string]]::new()
    $row = 1
    foreach ($entry in $PresetIndex.GetEnumerator()) {
        $entryState = if ($entry.Key -eq $Config.active_preset.ToLowerInvariant()) { 'Active' } else { 'Available' }
        $availableRows.Add(('| {0} | `{1}` | {2} | {3} | {4} |' -f $row, $entry.Value.preset.name, $entry.Value.origin, $entryState, (ConvertTo-MarkdownCell $entry.Value.preset.description))); $row++
    }
    Format-Template (Join-Path $templateRoot 'approval-configuration-message.md') ([ordered]@{
        preset = $Selected.preset.name; source = $Context.source; scope = $Context.scope; storage_path = [IO.Path]::GetFullPath([string]$Context.path)
        custom_count = $Config.custom_presets.Count; resolution_status = $(if ($Context.diagnostic) { $Context.diagnostic } else { $State })
        effective_rule_rows = ($effectiveRows -join "`n"); available_preset_rows = ($availableRows -join "`n")
    })
}

function Format-ApprovalPresets {
    param([System.Collections.IDictionary]$PresetIndex, [System.Collections.IDictionary]$Config)
    $availableRows = [System.Collections.Generic.List[string]]::new()
    $row = 1
    $builtInEntries = @($PresetIndex.GetEnumerator() | Where-Object { $_.Value.origin -eq 'TARS-UX Core' })
    $activeKey = $Config.active_preset.ToLowerInvariant()
    $activeEntry = $PresetIndex[$activeKey]
    foreach ($entry in $builtInEntries) {
        $state = if ($entry.Key -eq $Config.active_preset.ToLowerInvariant()) { 'Active' } else { 'Available' }
        $availableRows.Add(('| {0} | `{1}` | {2} | {3} |' -f $row, $entry.Value.preset.name, $state, (ConvertTo-MarkdownCell $entry.Value.preset.description))); $row++
    }
    $headers = @($builtInEntries | ForEach-Object { $_.Value.preset.name })
    $matrixHeader = '| # | Approval point | ' + (($headers | ForEach-Object { '`' + $_ + '`' }) -join ' | ') + ' |'
    $matrixSeparator = '|---:|---|' + (($headers | ForEach-Object { ':---:' }) -join '|') + '|'
    $firstKey = @($PresetIndex.Keys)[0]
    $firstPreset = $PresetIndex[$firstKey].preset
    $approvalPoints = @{
        'feature-brief-approval' = 'Feature Brief'
        'prd-approval' = 'PRD'
        'architecture-approval' = 'Architecture Design'
        'documentation-approval' = 'Feature Documentation'
        'phase-entry' = 'Phase Entry'
        'phase-skip' = 'Phase Skip'
        'rejection-decision' = 'Rejection Decision'
        'rejection-status' = 'Rejection Status'
        'quality-approval' = 'Tests and Code Review'
        'security-approval' = 'Security Review'
        'deployment-approval' = 'Deployment Verification'
        'benchmark-approval' = 'Benchmark Artifacts'
    }
    $matrixRows = [System.Collections.Generic.List[string]]::new()
    for ($index = 0; $index -lt $firstPreset.gates.Count; $index++) {
        $cells = foreach ($entry in $builtInEntries) { @{ written = 'W'; verbal = 'V'; automatic = 'A'; 'git-authoritative' = 'G' }[$entry.Value.preset.gates[$index].mode] }
        $approvalPoint = $approvalPoints[$firstPreset.gates[$index].id]
        $matrixRows.Add(('| {0} | {1} | {2} |' -f ($index + 1), (ConvertTo-MarkdownCell $approvalPoint), ($cells -join ' | ')))
    }
    Format-Template (Join-Path $templateRoot 'approval-presets-message.md') ([ordered]@{
        active_preset = $activeEntry.preset.name; active_origin = $activeEntry.origin
        available_preset_rows = ($availableRows -join "`n"); configuration_matrix_header = $matrixHeader
        configuration_matrix_separator = $matrixSeparator; configuration_matrix_rows = ($matrixRows -join "`n")
    })
}

function Get-ConfiguredGate {
    param([System.Collections.IDictionary]$Source, [string]$SelectedMode)
    $gate = [ordered]@{ id = $Source.id; gate = $Source.gate; applies_to = $Source.applies_to; mode = $SelectedMode; recorded = ''; condition = '' }
    $isRejection = $Source.id -in @('rejection-decision', 'rejection-status')
    switch ($SelectedMode) {
        'written' {
            $gate.recorded = if ($isRejection) { 'Rejected' } else { 'Approved' }
            $gate.condition = 'Human records the decision in the applicable artifact or workflow state'
        }
        'verbal' {
            $gate.recorded = if ($isRejection) { 'Rejected (verbal)' } else { 'Approved (verbal)' }
            $gate.condition = 'Human explicitly decides in conversation; TARS-UX records the decision'
        }
        'automatic' {
            $gate.recorded = if ($isRejection) { 'Rejected (automatic)' } else { 'Approved (automatic)' }
            $gate.condition = 'TARS-UX self-reviews, resolves correctable issues, and records the decision without asking'
        }
        'git-authoritative' {
            $gate.recorded = if ($isRejection) { 'Rejected' } else { 'Approved' }
            $gate.condition = 'Human records the decision in the applicable artifact; the edit must reach the configured remote default branch, confirmed by verify-authoritative-approval.md'
        }
    }
    return $gate
}

function New-GuidedPreset {
    param([System.Collections.IDictionary]$Registry)
    $name = $PresetName
    if ([string]::IsNullOrWhiteSpace($name)) { $name = Read-Host 'Preset name' }
    $descriptionValue = $Description
    if ([string]::IsNullOrWhiteSpace($descriptionValue)) { $descriptionValue = Read-Host 'Short description' }
    $modes = @($GateModes)
    if ($modes.Count -eq 0) {
        foreach ($gate in $Registry.presets[0].gates) {
            do { $answer = (Read-Host ("{0} ({1}) [written/verbal/automatic/git-authoritative]" -f $gate.gate, $gate.applies_to)).Trim().ToLowerInvariant() } while ($answer -notin @('written', 'verbal', 'automatic', 'git-authoritative'))
            $modes += $answer
        }
    }
    if ($modes.Count -ne $Registry.gate_order.Count) { throw 'Configure requires one mode for every canonical gate.' }
    $gates = @()
    for ($index = 0; $index -lt $Registry.gate_order.Count; $index++) {
        $modeValue = ([string]$modes[$index]).Trim().ToLowerInvariant()
        if ($modeValue -notin @('written', 'verbal', 'automatic', 'git-authoritative')) { throw ("Invalid mode at row {0}: {1}" -f ($index + 1), $modes[$index]) }
        $gates += Get-ConfiguredGate $Registry.presets[0].gates[$index] $modeValue
    }
    return [ordered]@{ name = $name.Trim().ToLowerInvariant(); description = $descriptionValue.Trim(); gates = $gates }
}

$registry = Get-ApprovalRegistry $registryPath
if ($Action -eq 'validate-status') {
    $rank = @{ automatic = 1; verbal = 2; written = 3; 'git-authoritative' = 4 }
    $statusRanks = if ($StatusKind -eq 'approval') { @{ 'approved (automatic)' = 1; 'approved (verbal)' = 2; approved = 3 } } else { @{ 'rejected (automatic)' = 1; 'rejected (verbal)' = 2; rejected = 3 } }
    $normalized = ([string]$Status).Trim().ToLowerInvariant()
    $valid = $statusRanks.ContainsKey($normalized) -and $statusRanks[$normalized] -ge $rank[$Mode]
    [ordered]@{ valid = $valid; kind = $StatusKind; configured_mode = $Mode; normalized_status = $normalized } | ConvertTo-Json -Compress
    exit $(if ($valid) { 0 } else { 2 })
}

$mutation = $mutatingActions -contains $Action
$context = Resolve-ConfigContext $Root $localConfigPath $ProjectRoot $ProjectId $WorkspaceRoot $mutation
if ($mutation) { Assert-ProjectConfigTrackable $context }
$config = Read-ApprovalConfig $context $registry $mutation
$index = Get-PresetIndex $registry $config
$validPresetNames = @($index.Keys) -join ', '

switch ($Action) {
    'status' {
        $key = $config.active_preset.ToLowerInvariant()
        [ordered]@{
            active_preset = $index[$key].preset.name
            resolution_status = $(if ($context.diagnostic) { $context.diagnostic } else { 'Valid' })
        } | ConvertTo-Json -Compress
        break
    }
    'presets' { Format-ApprovalPresets $index $config; break }
    'preview' {
        $key = $PresetName.ToLowerInvariant(); if (-not $index.Contains($key)) { throw ("Unknown preset: {0}. Valid presets: {1}" -f $PresetName, $validPresetNames) }
        Format-ApprovalDetails $index[$key] $index $config $context 'Preview'; break
    }
    'set' {
        $key = $PresetName.ToLowerInvariant(); if (-not $index.Contains($key)) { throw ("Unknown preset: {0}. Valid presets: {1}" -f $PresetName, $validPresetNames) }
        $config.active_preset = $index[$key].preset.name; Write-ConfigAtomic $context.path $config
        Format-ApprovalDetails $index[$key] $index $config $context 'Valid'; break
    }
    'configure' {
        $candidate = New-GuidedPreset $registry
        Assert-Keys $candidate @('name', 'description', 'gates') 'Custom preset input'
        Assert-Preset $candidate ([string[]]$registry.gate_order) -BuiltIn
        $name = $candidate.name
        if (@($registry.presets.name | ForEach-Object { $_.ToLowerInvariant() }) -contains $name) { throw ("Built-in preset name is reserved: {0}" -f $name) }
        $exists = $config.custom_presets.Contains($name)
        if ($exists -and -not $ConfirmOverwrite) {
            $previewIndex = [ordered]@{ $name = [ordered]@{ preset = $candidate; origin = 'Custom replacement preview' } }
            Format-ApprovalDetails $previewIndex[$name] $previewIndex ([ordered]@{ active_preset = $name; custom_presets = @{} }) $context 'Awaiting overwrite confirmation'
            throw ("Custom preset exists; explicit overwrite confirmation required: {0}" -f $name)
        }
        if (-not $exists -and -not $ConfirmCreate) {
            $previewIndex = [ordered]@{ $name = [ordered]@{ preset = $candidate; origin = 'Custom preview' } }
            Format-ApprovalDetails $previewIndex[$name] $previewIndex ([ordered]@{ active_preset = $name; custom_presets = @{} }) $context 'Awaiting create confirmation'
            throw 'Explicit create confirmation required.'
        }
        $config.custom_presets[$name] = [ordered]@{ description = $candidate.description; gates = $candidate.gates }
        $config.active_preset = $name; Assert-ApprovalConfig $config $registry; Write-ConfigAtomic $context.path $config
        $index = Get-PresetIndex $registry $config; Format-ApprovalDetails $index[$name] $index $config $context 'Valid'; break
    }
    'upsert' {
        if ([string]::IsNullOrWhiteSpace($PresetJson)) { throw 'PresetJson is required.' }
        $candidate = ConvertTo-Map ($PresetJson | ConvertFrom-Json)
        Assert-Keys $candidate @('name', 'description', 'gates') 'Custom preset input'
        $name = ([string]$candidate.name).ToLowerInvariant()
        if (@($registry.presets.name | ForEach-Object { $_.ToLowerInvariant() }) -contains $name) { throw ("Built-in preset name is reserved: {0}" -f $candidate.name) }
        Assert-Preset ([System.Collections.IDictionary]$candidate) ([string[]]$registry.gate_order) -BuiltIn
        if ($config.custom_presets.Contains($name) -and -not $ConfirmOverwrite) {
            $previewIndex = [ordered]@{ $name = [ordered]@{ preset = $candidate; origin = 'Custom replacement preview' } }
            Format-ApprovalDetails $previewIndex[$name] $previewIndex ([ordered]@{ active_preset = $name; custom_presets = @{} }) $context 'Awaiting overwrite confirmation'
            throw ("Custom preset exists; explicit overwrite confirmation required: {0}" -f $name)
        }
        $config.custom_presets[$name] = [ordered]@{ description = $candidate.description; gates = $candidate.gates }
        $config.active_preset = $name; Assert-ApprovalConfig $config $registry; Write-ConfigAtomic $context.path $config
        $index = Get-PresetIndex $registry $config; Format-ApprovalDetails $index[$name] $index $config $context 'Valid'; break
    }
    default {
        $key = $config.active_preset.ToLowerInvariant(); Format-ApprovalDetails $index[$key] $index $config $context 'Valid'
    }
}

exit 0
