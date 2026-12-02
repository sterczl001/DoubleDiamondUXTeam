param(
    [string]$Root = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path,
    [switch]$UpdateNotice
)
Set-Location $Root

$passed = 0
$failed = 0
$total = 0

function Check {
    param([bool]$Condition, [string]$Message)
    $script:total++
    if ($Condition) {
        $script:passed++
        Write-Host ("OK: {0}" -f $Message)
    } else {
        $script:failed++
        Write-Host ("FAIL: {0}" -f $Message) -ForegroundColor Red
    }
}

function Get-PreferredPowerShell {
    if (Get-Command pwsh -ErrorAction SilentlyContinue) {
        return 'pwsh'
    }
    return 'powershell'
}

function Get-VersionMatch {
    param([string]$Text, [string]$Pattern)
    $match = [regex]::Match($Text, $Pattern)
    if ($match.Success) {
        return $match.Groups[1].Value
    }
    return ''
}

function Get-DduxtCurrentVersion {
    $entrypointPath = '.github/copilot-instructions.md'
    if (-not (Test-Path $entrypointPath)) {
        return ''
    }

    $entrypoint = Get-Content $entrypointPath -Raw
    return Get-VersionMatch -Text $entrypoint -Pattern 'System version:\*\* `([0-9]+\.[0-9]+\.[0-9]+)`'
}

function Get-DduxtLatestRemoteVersion {
    if (-not (Get-Command git -ErrorAction SilentlyContinue)) {
        return ''
    }

    $originExists = & git remote 2>$null | Where-Object { $_ -eq 'origin' }
    if (-not $originExists) {
        return ''
    }

    $tagLines = & git ls-remote --tags --refs origin 'v*' 2>$null
    if (-not $tagLines) {
        return ''
    }

    $versions = @()
    foreach ($line in $tagLines) {
        if ($line -match 'refs/tags/v([0-9]+\.[0-9]+\.[0-9]+)$') {
            try {
                $versions += [version]$matches[1]
            }
            catch {
                # Ignore malformed tags.
            }
        }
    }

    if ($versions.Count -eq 0) {
        return ''
    }

    return (($versions | Sort-Object -Descending | Select-Object -First 1).ToString())
}

if ($UpdateNotice) {
    $currentVersionText = Get-DduxtCurrentVersion
    if ($currentVersionText -eq '') {
        exit 0
    }

    $latestVersionText = Get-DduxtLatestRemoteVersion
    if ($latestVersionText -eq '') {
        exit 0
    }

    try {
        $currentVersion = [version]$currentVersionText
        $latestVersion = [version]$latestVersionText
    }
    catch {
        exit 0
    }

    if ($latestVersion -gt $currentVersion) {
        Write-Output ("Update available: v{0}" -f $latestVersion)
        exit 10
    }

    exit 0
}


$healthValidationParts = @(
    'validation/health-core-gates.ps1',
    'validation/health-configuration.ps1',
    'validation/health-git-gate.ps1',
    'validation/health-metadata-docs.ps1',
    'validation/health-consistency.ps1',
    'validation/health-reference-integrity.ps1',
    'validation/health-registry-final.ps1'
)

foreach ($healthValidationPart in $healthValidationParts) {
    . (Join-Path $PSScriptRoot $healthValidationPart)
}
