#!/usr/bin/env pwsh
<#
.SYNOPSIS
    TARS-UX self-repair: a compound integrity-check, auto-repair, and re-verify command.

.DESCRIPTION
    Bundles the operations that are almost always used together after system
    changes, modeled on a check -> auto-repair -> re-check -> report flow:

      Phase 1  Integrity check (read-only)
               - validate-registry.ps1      (registry drift, governance, lint, stub check)
               - sync-platform-stubs -Check (platform stub/wrapper drift)
               - validate-system-health.ps1 (full system health)
               - measure-tars-weight -CheckCeiling (broad-context token ceiling)

      Phase 2  Auto-repair (writes; skipped in -Check mode)
               Regenerates ONLY deterministic projections from canonical .core source.
               These are safe and reversible:
               - build-registry.ps1         (rebuild aggregated registry + knowledge map)
               - sync-platform-stubs.ps1    (regenerate .github/.claude projections)

      Phase 3  Re-check (read-only) - re-runs Phase 1 checks.

      Phase 4  Report - lists what was auto-repaired and any REMAINING findings
               that regeneration cannot fix (they require manual review / approval).

    Auto-repair never edits canonical .core policy, agent, or skill content. It
    only regenerates generated projections. Anything else is reported, not fixed.

.PARAMETER Check
    Audit only. Runs Phase 1 and reports findings without writing any files.

.EXAMPLE
    .\tools\self-repair.ps1 -Check
    .\tools\self-repair.ps1
#>

param(
    [string]$Root = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path,
    [switch]$Check
)

& node (Join-Path $PSScriptRoot 'check-ux-core.js') $Root
if ($LASTEXITCODE -ne 0) { throw 'TARS-UX selected-Core verification failed' }

Set-Location $Root

$tools = Join-Path $Root 'tools'
$sep = '=' * 70

function Get-RequiredPowerShell {
    $command = Get-Command pwsh -ErrorAction SilentlyContinue
    if (-not $command) {
        throw 'PowerShell 7+ (pwsh) is required for TARS-UX self-repair. Install PowerShell 7, restart the terminal, and retry.'
    }

    return $command.Source
}

$powerShellExecutable = Get-RequiredPowerShell

function Invoke-Stage {
    param([string]$Title, [string]$Script, [string[]]$ScriptArgs = @())
    $path = Join-Path $tools $Script
    if (-not (Test-Path $path)) {
        Write-Host ("  [SKIP] {0} (missing: {1})" -f $Title, $Script) -ForegroundColor Yellow
        return @{ title = $Title; ok = $true; skipped = $true }
    }
    & $powerShellExecutable -NoProfile -ExecutionPolicy Bypass -File $path @ScriptArgs | Out-Null
    $ok = ($LASTEXITCODE -eq 0)
    $label = if ($ok) { 'OK' } else { 'FAIL' }
    $color = if ($ok) { 'Green' } else { 'Red' }
    Write-Host ("  [{0}] {1}" -f $label, $Title) -ForegroundColor $color
    return @{ title = $Title; ok = $ok; skipped = $false }
}

function Invoke-IntegrityChecks {
    param([string]$Phase)
    Write-Host ""
    Write-Host ("{0} - Integrity checks" -f $Phase) -ForegroundColor Cyan
    Write-Host $sep
    $results = @()
    $results += Invoke-Stage 'Registry validation'      'validate-registry.ps1'
    $results += Invoke-Stage 'Platform stub sync'       'sync-platform-stubs.ps1' @('-Check')
    $results += Invoke-Stage 'System health'            'validate-system-health.ps1'
    $results += Invoke-Stage 'Broad-context ceiling'    'measure-tars-weight.ps1' @('-CheckCeiling')
    return $results
}

Write-Host ""
Write-Host "TARS-UX Self-Repair - $(Get-Date -Format 'yyyy-MM-dd HH:mm')" -ForegroundColor Cyan
Write-Host ("Mode: {0}" -f $(if ($Check) { 'check (audit only, no writes)' } else { 'repair (auto-fix deterministic projections)' }))

# -- Phase 1: Integrity check --------------------------------------------------
$phase1 = Invoke-IntegrityChecks 'Phase 1'
$phase1Failing = @($phase1 | Where-Object { -not $_.ok })

if ($Check) {
    Write-Host ""
    Write-Host $sep
    if ($phase1Failing.Count -eq 0) {
        Write-Host "VERDICT: sound - no findings." -ForegroundColor Green
        exit 0
    }
    Write-Host ("VERDICT: {0} finding(s) - run without -Check to auto-repair regenerable items:" -f $phase1Failing.Count) -ForegroundColor Yellow
    foreach ($f in $phase1Failing) { Write-Host ("  - {0}" -f $f.title) -ForegroundColor Yellow }
    exit 1
}

if ($phase1Failing.Count -eq 0) {
    Write-Host ""
    Write-Host "No findings. Nothing to repair." -ForegroundColor Green
    exit 0
}

# -- Phase 2: Auto-repair (deterministic projections only) ---------------------
Write-Host ""
Write-Host "Phase 2 - Auto-repair (regenerate deterministic projections)" -ForegroundColor Cyan
Write-Host $sep
$repaired = @()
$repaired += Invoke-Stage 'Rebuild registry'          'build-registry.ps1'
$repaired += Invoke-Stage 'Regenerate platform stubs' 'sync-platform-stubs.ps1'

# -- Phase 3: Re-check ---------------------------------------------------------
$phase3 = Invoke-IntegrityChecks 'Phase 3'
$remaining = @($phase3 | Where-Object { -not $_.ok })

# -- Phase 4: Report -----------------------------------------------------------
Write-Host ""
Write-Host $sep
Write-Host ("Auto-repaired: {0}" -f (($repaired | ForEach-Object { $_.title }) -join ', '))

if ($remaining.Count -eq 0) {
    Write-Host "VERDICT: repaired - all integrity checks pass." -ForegroundColor Green
    exit 0
}

Write-Host ("VERDICT: {0} remaining finding(s) require manual review / approval:" -f $remaining.Count) -ForegroundColor Red
foreach ($r in $remaining) { Write-Host ("  - {0}" -f $r.title) -ForegroundColor Red }
Write-Host "Regeneration cannot fix these - inspect the named check's own output." -ForegroundColor Red
exit 1
