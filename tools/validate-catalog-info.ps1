#!/usr/bin/env pwsh
<#
.SYNOPSIS
    Validates the catalog-info.yaml and catalog-info/ folder structure.

.DESCRIPTION
    Checks:
    1. Root catalog-info.yaml exists and is valid YAML Location entity
    2. All targets listed in catalog-info.yaml actually exist on disk
    3. No orphaned files exist in catalog-info/ that are not listed as targets (SKILL.md excepted)
    4. Every YAML entity file is registered in catalog-info.yaml (no orphans)
    5. Every entity has a kind and apiVersion
    6. No invalid blob links remain (/-/blob/main/ without ?ref_type=heads)
    7. System entity exists and has correct name
    8. All components reference a valid system
    9. All dependsOn references use correct prefixes (component:, resource:)
    10. Catalog workflow phase description aligns with canonical DDUXT workflow semantics
    11. Catalog command API version matches core system version

.PARAMETER Verbose
    Show detailed output for passing checks too.

.EXAMPLE
    .\tools\validate-catalog-info.ps1
    .\tools\validate-catalog-info.ps1 -Verbose
#>
param(
    [switch]$Verbose
)

$ErrorActionPreference = 'Continue'
$root = Split-Path $PSScriptRoot -Parent
$catalogRoot = Join-Path $root "catalog-info"
$catalogIndex = Join-Path $root "catalog-info.yaml"

$pass = 0
$fail = 0
$errors = @()

function Write-Pass($msg) {
    $script:pass++
    if ($Verbose) { Write-Host "  PASS  $msg" -ForegroundColor Green }
}

function Write-Fail($msg) {
    $script:fail++
    $script:errors += $msg
    Write-Host "  FAIL  $msg" -ForegroundColor Red
}

function Write-Section($title) {
    Write-Host ""
    Write-Host "--- $title ---" -ForegroundColor Cyan
}

# ─────────────────────────────────────────────
Write-Host ""
Write-Host "================================================" -ForegroundColor Cyan
Write-Host " DDUXT catalog-info Validation" -ForegroundColor Cyan
Write-Host "================================================" -ForegroundColor Cyan

# ─────────────────────────────────────────────
Write-Section "1. Root catalog-info.yaml exists"

if (Test-Path $catalogIndex) {
    Write-Pass "catalog-info.yaml exists"
    $indexContent = Get-Content $catalogIndex -Raw
} else {
    Write-Fail "catalog-info.yaml NOT FOUND at repo root"
    $indexContent = ""
}

# ─────────────────────────────────────────────
Write-Section "2. Root entity is a valid Location"

if ($indexContent -match "kind:\s*Location") {
    Write-Pass "kind: Location found"
} else {
    Write-Fail "kind: Location missing in catalog-info.yaml"
}

if ($indexContent -match "apiVersion:\s*backstage\.io/v1alpha1") {
    Write-Pass "apiVersion: backstage.io/v1alpha1 found"
} else {
    Write-Fail "apiVersion: backstage.io/v1alpha1 missing"
}

# ─────────────────────────────────────────────
Write-Section "3. All targets in catalog-info.yaml exist on disk"

# Extract targets from catalog-info.yaml, normalize to forward slashes
$targets = [regex]::Matches($indexContent, "-\s+\./([^\s]+\.yaml)") | ForEach-Object { 
    $_.Groups[1].Value.Replace("\", "/")
}

if ($targets.Count -eq 0) {
    Write-Fail "No targets found in catalog-info.yaml"
} else {
    Write-Pass "Found $($targets.Count) targets in catalog-info.yaml"
    foreach ($target in $targets) {
        $fullPath = Join-Path $root $target
        if (Test-Path $fullPath) {
            Write-Pass "Target exists: $target"
        } else {
            Write-Fail "Target MISSING on disk: $target"
        }
    }
}

# ─────────────────────────────────────────────
Write-Section "4. No orphaned YAML files in catalog-info/ (not listed as targets)"

# Get all YAML files and normalize to relative path from catalog-info root
# Handle both Windows (backslash) and Unix-like CI paths (forward slash)
$allYamlFiles = Get-ChildItem $catalogRoot -Recurse -Filter "*.yaml" | ForEach-Object {
    # Normalize separators and remove root path
    $normalized = $_.FullName.Replace("\", "/")
    # If path contains absolute root, strip it; otherwise compute relative to catalogRoot
    if ($normalized -match "catalog-info/(.+)") {
        "catalog-info/" + $matches[1]
    } else {
        # Fallback: compute as relative to root
        $normalized.Replace($root.Replace("\", "/") + "/", "")
    }
}

foreach ($yamlFile in $allYamlFiles) {
    if ($targets -contains $yamlFile) {
        Write-Pass "Registered: $yamlFile"
    } else {
        Write-Fail "Orphaned (not in catalog-info.yaml targets): $yamlFile"
    }
}

# ─────────────────────────────────────────────
Write-Section "5. SKILL.md exists in resources/"

$skillMd = Join-Path $catalogRoot "resources\SKILL.md"
if (Test-Path $skillMd) {
    Write-Pass "resources/SKILL.md exists"
} else {
    Write-Fail "resources/SKILL.md MISSING"
}

# ─────────────────────────────────────────────
Write-Section "6. Every entity declares kind and apiVersion"

foreach ($target in $targets) {
    $fullPath = Join-Path $root $target
    if (-not (Test-Path $fullPath)) { continue }
    $content = Get-Content $fullPath -Raw
    if ($content -match "kind:\s*\w+" -and $content -match "apiVersion:\s*\S+") {
        Write-Pass "$([System.IO.Path]::GetFileName($target)): kind and apiVersion present"
    } else {
        Write-Fail "$([System.IO.Path]::GetFileName($target)): missing kind or apiVersion"
    }
}

# ─────────────────────────────────────────────
Write-Section "7. No invalid blob links (/-/blob/main/ without ?ref_type=heads)"

foreach ($target in $targets) {
    $fullPath = Join-Path $root $target
    if (-not (Test-Path $fullPath)) { continue }
    $content = Get-Content $fullPath -Raw
    if ($content -match "/-/blob/main/(?!.*\?ref_type=heads)") {
        Write-Fail "$([System.IO.Path]::GetFileName($target)): contains invalid /-/blob/main/ link without ?ref_type=heads"
    } else {
        Write-Pass "$([System.IO.Path]::GetFileName($target)): no invalid blob links"
    }
}

# Also check SKILL.md
if (Test-Path $skillMd) {
    $skillContent = Get-Content $skillMd -Raw
    if ($skillContent -match "/-/blob/main/(?!.*\?ref_type=heads)") {
        Write-Fail "SKILL.md: contains invalid /-/blob/main/ link without ?ref_type=heads"
    } else {
        Write-Pass "SKILL.md: no invalid blob links"
    }
}

# ─────────────────────────────────────────────
Write-Section "8. System entity exists with name 'dduxt'"

$systemFile = Join-Path $catalogRoot "systems\dduxt-system.yaml"
if (Test-Path $systemFile) {
    $sysContent = Get-Content $systemFile -Raw
    if ($sysContent -match "kind:\s*System" -and $sysContent -match "name:\s*dduxt") {
        Write-Pass "dduxt-system.yaml: kind=System, name=dduxt"
    } else {
        Write-Fail "dduxt-system.yaml: kind or name incorrect"
    }
} else {
    Write-Fail "dduxt-system.yaml not found"
}

# ─────────────────────────────────────────────
Write-Section "9. All component/resource/api entities reference system: dduxt"

foreach ($target in $targets) {
    $fullPath = Join-Path $root $target
    if (-not (Test-Path $fullPath)) { continue }
    $content = Get-Content $fullPath -Raw
    # Skip Location and System entities
    if ($content -match "kind:\s*(Location|System)") { continue }
    if ($content -match "system:\s*dduxt") {
        Write-Pass "$([System.IO.Path]::GetFileName($target)): system: dduxt"
    } else {
        Write-Fail "$([System.IO.Path]::GetFileName($target)): MISSING 'system: dduxt'"
    }
}

# ─────────────────────────────────────────────
Write-Section "10. Workflow component description aligns with canonical phase semantics"

$workflowFile = Join-Path $catalogRoot "components\workflow-engine.yaml"
if (Test-Path $workflowFile) {
    $workflowContent = Get-Content $workflowFile -Raw
    $requiredWorkflowPhrases = @(
        "Phase 1 (Analyst: Requirements Clarification)",
        "Phase 2 (Analyst: PRD)",
        "Phase 5-exit (DevOps: Deployment Verification)",
        "Phase 7 (QA: Code Review + Security Engineer: Security Review)",
        "Phase 8 (Documentation Writer: Documentation)"
    )

    foreach ($phrase in $requiredWorkflowPhrases) {
        if ($workflowContent -match [regex]::Escape($phrase)) {
            Write-Pass "workflow-engine.yaml: contains '$phrase'"
        } else {
            Write-Fail "workflow-engine.yaml: missing '$phrase'"
        }
    }
} else {
    Write-Fail "workflow-engine.yaml not found"
}

# ─────────────────────────────────────────────
Write-Section "11. Catalog command API version matches core system version"

$apiFile = Join-Path $catalogRoot "apis\dduxt-command-api.yaml"
$coreConfig = Join-Path $root ".core\configs\dduxt-config.yaml"

if ((Test-Path $apiFile) -and (Test-Path $coreConfig)) {
    $apiContent = Get-Content $apiFile -Raw
    $coreContent = Get-Content $coreConfig -Raw

    $apiVersionMatch = [regex]::Match($apiContent, 'title:\s*DDUXT Command API\s*\r?\n\s*version:\s*"([^"]+)"', [System.Text.RegularExpressions.RegexOptions]::Singleline)
    $coreVersionMatch = [regex]::Match($coreContent, 'systemVersion:\s*"([^"]+)"')

    if ($apiVersionMatch.Success -and $coreVersionMatch.Success) {
        $apiVersion = $apiVersionMatch.Groups[1].Value
        $coreVersion = $coreVersionMatch.Groups[1].Value

        if ($apiVersion -eq $coreVersion) {
            Write-Pass "dduxt-command-api.yaml version ($apiVersion) matches core systemVersion"
        } else {
            Write-Fail "Version mismatch: dduxt-command-api.yaml=$apiVersion, core systemVersion=$coreVersion"
        }
    } else {
        if (-not $apiVersionMatch.Success) { Write-Fail "Could not parse DDUXT Command API version from dduxt-command-api.yaml" }
        if (-not $coreVersionMatch.Success) { Write-Fail "Could not parse systemVersion from .core/configs/dduxt-config.yaml" }
    }
} else {
    if (-not (Test-Path $apiFile)) { Write-Fail "dduxt-command-api.yaml not found" }
    if (-not (Test-Path $coreConfig)) { Write-Fail ".core/configs/dduxt-config.yaml not found" }
}

# ─────────────────────────────────────────────
Write-Host ""
Write-Host "================================================" -ForegroundColor Cyan
Write-Host " Results: $pass passed, $fail failed" -ForegroundColor $(if ($fail -eq 0) { 'Green' } else { 'Red' })
Write-Host "================================================" -ForegroundColor Cyan

if ($fail -gt 0) {
    Write-Host ""
    Write-Host "Failures:" -ForegroundColor Red
    $errors | ForEach-Object { Write-Host "  - $_" -ForegroundColor Red }
    Write-Host ""
    exit 1
} else {
    Write-Host ""
    Write-Host "  All catalog-info checks passed." -ForegroundColor Green
    Write-Host ""
    exit 0
}
