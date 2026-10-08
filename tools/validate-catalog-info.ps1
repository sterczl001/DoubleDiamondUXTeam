#!/usr/bin/env pwsh
<#
.SYNOPSIS
    Validates the TARS-UX catalog-info.yaml and catalog-info/ folder structure.

.DESCRIPTION
    Checks:
    1. Root catalog-info.yaml exists and is valid YAML Location entity
    2. All targets listed in catalog-info.yaml actually exist on disk
    3. No orphaned files exist in catalog-info/ that are not listed as targets (SKILL.md excepted)
    4. Every YAML entity file has required OSES annotations
    5. Every entity uses the correct owner group ID
    6. No invalid blob links remain (/-/blob/main/ without ?ref_type=heads)
    7. System entity exists and has correct name
    8. All components reference a valid system
    9. All dependsOn references use correct prefixes (component:, resource:)
    10. Catalog workflow phase description aligns with canonical TARS-UX workflow semantics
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
Write-Host " TARS-UX catalog-info Validation" -ForegroundColor Cyan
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
Write-Section "6. Required OSES annotations present in all entity YAML files"

$requiredAnnotations = @(
    "oses.siemens.com/business-unit",
    "oses.siemens.com/hosting-environment",
    "oses.siemens.com/source-control-system",
    "oses.siemens.com/code-repository",
    "oses.siemens.com/acp-level",
    "oses.siemens.com/code-repository-access"
)

foreach ($target in $targets) {
    $fullPath = Join-Path $root $target
    if (-not (Test-Path $fullPath)) { continue }
    $content = Get-Content $fullPath -Raw
    foreach ($annotation in $requiredAnnotations) {
        if ($content -match [regex]::Escape($annotation)) {
            Write-Pass "$([System.IO.Path]::GetFileName($target)): $annotation"
        } else {
            Write-Fail "$([System.IO.Path]::GetFileName($target)): MISSING annotation '$annotation'"
        }
    }
}

# ─────────────────────────────────────────────
Write-Section "7. Correct owner group ID in all entity YAML files"

$expectedOwner = "group:default/f5d6f59b-cff1-4f02-8a6c-3727decd0353"

foreach ($target in $targets) {
    $fullPath = Join-Path $root $target
    if (-not (Test-Path $fullPath)) { continue }
    $content = Get-Content $fullPath -Raw
    if ($content -match [regex]::Escape($expectedOwner)) {
        Write-Pass "$([System.IO.Path]::GetFileName($target)): correct owner"
    } else {
        Write-Fail "$([System.IO.Path]::GetFileName($target)): MISSING or wrong owner (expected $expectedOwner)"
    }
}

# ─────────────────────────────────────────────
Write-Section "8. No invalid blob links (/-/blob/main/ without ?ref_type=heads)"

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
Write-Section "9. System entity exists with name 'tars'"

$systemFile = Join-Path $catalogRoot "systems\tars-system.yaml"
if (Test-Path $systemFile) {
    $sysContent = Get-Content $systemFile -Raw
    if ($sysContent -match "kind:\s*System" -and $sysContent -match "name:\s*tars") {
        Write-Pass "tars-system.yaml: kind=System, name=tars"
    } else {
        Write-Fail "tars-system.yaml: kind or name incorrect"
    }
} else {
    Write-Fail "tars-system.yaml not found"
}

# ─────────────────────────────────────────────
Write-Section "10. All component/resource/api entities reference system: tars"

foreach ($target in $targets) {
    $fullPath = Join-Path $root $target
    if (-not (Test-Path $fullPath)) { continue }
    $content = Get-Content $fullPath -Raw
    # Skip Location and System entities
    if ($content -match "kind:\s*(Location|System)") { continue }
    if ($content -match "system:\s*tars") {
        Write-Pass "$([System.IO.Path]::GetFileName($target)): system: tars"
    } else {
        Write-Fail "$([System.IO.Path]::GetFileName($target)): MISSING 'system: tars'"
    }
}

# ─────────────────────────────────────────────
Write-Section "11. No old siemens.ghe.com URLs remain"

$allFiles = Get-ChildItem $catalogRoot -Recurse -File
$allFiles += Get-Item $catalogIndex

foreach ($file in $allFiles) {
    $content = Get-Content $file.FullName -Raw
    if ($content -match "siemens\.ghe\.com") {
        Write-Fail "$($file.Name): contains old siemens.ghe.com URL"
    } else {
        Write-Pass "$($file.Name): no old GHE URLs"
    }
}

# ─────────────────────────────────────────────
Write-Section "12. No old owner group ID remains"

$oldOwner = "6c0376d7-67b2-4a28-b29b-1f6d2a71e60f"

foreach ($file in $allFiles) {
    $content = Get-Content $file.FullName -Raw
    if ($content -match [regex]::Escape($oldOwner)) {
        Write-Fail "$($file.Name): contains OLD owner group ID $oldOwner"
    } else {
        Write-Pass "$($file.Name): no old owner group ID"
    }
}

# ─────────────────────────────────────────────
Write-Section "13. Workflow component description aligns with canonical phase semantics"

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
Write-Section "14. Catalog command API version matches core system version"

$apiFile = Join-Path $catalogRoot "apis\tars-command-api.yaml"
$coreConfig = Join-Path $root ".core\configs\tars-config.yaml"

if ((Test-Path $apiFile) -and (Test-Path $coreConfig)) {
    $apiContent = Get-Content $apiFile -Raw
    $coreContent = Get-Content $coreConfig -Raw

    $apiVersionMatch = [regex]::Match($apiContent, 'title:\s*TARS-UX Command API\s*\r?\n\s*version:\s*"([^"]+)"', [System.Text.RegularExpressions.RegexOptions]::Singleline)
    $coreVersionMatch = [regex]::Match($coreContent, 'systemVersion:\s*"([^"]+)"')

    if ($apiVersionMatch.Success -and $coreVersionMatch.Success) {
        $apiVersion = $apiVersionMatch.Groups[1].Value
        $coreVersion = $coreVersionMatch.Groups[1].Value

        if ($apiVersion -eq $coreVersion) {
            Write-Pass "tars-command-api.yaml version ($apiVersion) matches core systemVersion"
        } else {
            Write-Fail "Version mismatch: tars-command-api.yaml=$apiVersion, core systemVersion=$coreVersion"
        }
    } else {
        if (-not $apiVersionMatch.Success) { Write-Fail "Could not parse TARS-UX Command API version from tars-command-api.yaml" }
        if (-not $coreVersionMatch.Success) { Write-Fail "Could not parse systemVersion from .core/configs/tars-config.yaml" }
    }
} else {
    if (-not (Test-Path $apiFile)) { Write-Fail "tars-command-api.yaml not found" }
    if (-not (Test-Path $coreConfig)) { Write-Fail ".core/configs/tars-config.yaml not found" }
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
