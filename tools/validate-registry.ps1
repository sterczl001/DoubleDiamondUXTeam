param([string]$Root = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path)
Set-Location $Root
Write-Host "Validating registry structure..." -ForegroundColor Cyan

$passed = 0
$failed = 0

function Check($condition, $msg) {
    if ($condition) {
        Write-Host "OK: $msg" -ForegroundColor Green
        $script:passed++
    } else {
        Write-Host "FAIL: $msg" -ForegroundColor Red
        $script:failed++
    }
}

function Count-Names($path) {
    if (-not (Test-Path $path)) { return 0 }
    return ((Get-Content $path -Raw | Select-String -AllMatches -Pattern '  - name:').Matches.Count)
}

function Get-PreferredPowerShell {
    if (Get-Command pwsh -ErrorAction SilentlyContinue) {
        return 'pwsh'
    }
    return 'powershell'
}

Write-Host "`n[Registry Files]"
Check (Test-Path '.core/registry/agents.yaml') 'agents.yaml exists'
Check (Test-Path '.core/registry/skills.yaml') 'skills.yaml exists'
Check (Test-Path '.core/registry/prompts.yaml') 'prompts.yaml exists'
Check (Test-Path '.core/registry/dependencies.yaml') 'dependencies.yaml exists'
Check (Test-Path '.core/registry/routing-map.yaml') 'routing-map.yaml exists'
Check (Test-Path '.core/registry/knowledge-map.md') 'knowledge-map.md exists'

$agentYaml = Count-Names '.core/registry/agents.yaml'
$skillYaml = Count-Names '.core/registry/skills.yaml'
$promptYaml = Count-Names '.core/registry/prompts.yaml'

$agentPairs = (Get-ChildItem '.core/agents/*.agent.yaml' | Measure-Object).Count
$skillPairs = (Get-ChildItem '.core/skills/*/*.yaml' | Measure-Object).Count
$promptPairs = (Get-ChildItem '.core/prompts/*/*.yaml' -Recurse | Measure-Object).Count

Write-Host "`n[Entry Counts]"
Check ($agentYaml -eq $agentPairs) "agents registry count matches files ($agentYaml)"
Check ($skillYaml -eq $skillPairs) "skills registry count matches files ($skillYaml)"
Check ($promptYaml -eq $promptPairs) "prompts registry count matches files ($promptYaml)"

Write-Host "`n[Governance Fields]"
$allYaml = @()
$allYaml += Get-ChildItem '.core/agents/*.agent.yaml'
$allYaml += Get-ChildItem '.core/skills/*/*.yaml'
$allYaml += Get-ChildItem '.core/prompts/*/*.yaml'

$missingOwner = 0
$missingStatus = 0
$missingBreaking = 0
$missingDate = 0
foreach ($f in $allYaml) {
    $c = Get-Content $f.FullName -Raw
    if ($c -notmatch '(?m)^owner:\s*') { $missingOwner++ }
    if ($c -notmatch '(?m)^status:\s*(draft|active|deprecated)') { $missingStatus++ }
    if ($c -notmatch '(?m)^breakingChange:\s*(true|false)') { $missingBreaking++ }
    if ($c -notmatch '(?m)^lastModified:\s*"?[0-9]{4}-[0-9]{2}-[0-9]{2}"?') { $missingDate++ }
}

Check ($missingOwner -eq 0) "owner present in all yaml"
Check ($missingStatus -eq 0) "status valid in all yaml"
Check ($missingBreaking -eq 0) "breakingChange present in all yaml"
Check ($missingDate -eq 0) "lastModified date format valid in all yaml"

Write-Host "`n[Budget + Routing]"
Check (Test-Path '.core/configs/dduxt-config.yaml') 'dduxt-config exists'
if (Test-Path '.core/configs/dduxt-config.yaml') {
    $budget = Get-Content '.core/configs/dduxt-config.yaml' -Raw
    Check ($budget -match '(?ms)promptBudget:\s*') 'dduxt-config: promptBudget section exists'
    Check ($budget -match 'maxAgentHops:') 'budget defines maxAgentHops'
    Check ($budget -match 'maxToolCalls:') 'budget defines maxToolCalls'
    Check ($budget -match 'maxFileReads:') 'budget defines maxFileReads'
}

if (Test-Path '.core/registry/routing-map.yaml') {
    $routing = Get-Content '.core/registry/routing-map.yaml' -Raw
    Check ($routing -match 'defaultRoute:') 'routing map has defaultRoute'
    Check ($routing -match 'fastPath:\s*true') 'routing map contains fastPath routes'
}

if (Test-Path '.core/registry/knowledge-map.md') {
    $knowledgeMap = Get-Content '.core/registry/knowledge-map.md' -Raw
    Check ($knowledgeMap -match 'Navigational only') 'knowledge map declares navigational-only role'
    Check ($knowledgeMap -match 'Do not use this file to satisfy mandatory instruction loads') 'knowledge map protects mandatory instruction loads'
    Check ($knowledgeMap -match 'Canonical status-bearing files must still be read from disk') 'knowledge map protects canonical approval checks'
}

Write-Host "`n[Prompt Template Lint]"
$psExe = Get-PreferredPowerShell
& $psExe -NoProfile -ExecutionPolicy Bypass -File 'tools/lint-prompts.ps1' | Out-Null
Check ($LASTEXITCODE -eq 0) 'prompt templates pass lint'

Write-Host "`n[Platform Stub Sync Check]"
& $psExe -NoProfile -ExecutionPolicy Bypass -File 'tools/sync-platform-stubs.ps1' -Check | Out-Null
Check ($LASTEXITCODE -eq 0) 'platform stubs are in sync'

Write-Host "`n=========="
Write-Host "PASSED: $passed" -ForegroundColor Green
Write-Host "FAILED: $failed" -ForegroundColor Red
if ($failed -gt 0) { exit 1 }
