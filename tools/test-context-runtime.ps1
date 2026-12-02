param(
    [string]$Root = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
Set-Location $Root

$runtime = Join-Path $PSScriptRoot 'context-runtime.ps1'
if (-not (Test-Path $runtime)) {
    throw 'Missing tools/context-runtime.ps1'
}

$failed = 0

function Assert-True {
    param([bool]$Condition, [string]$Message)
    if ($Condition) {
        Write-Host ("OK: {0}" -f $Message)
    }
    else {
        Write-Host ("FAIL: {0}" -f $Message) -ForegroundColor Red
        $script:failed++
    }
}

$unifiedConfig = Join-Path $Root '.core/configs/dduxt-config.yaml'
Assert-True (Test-Path $unifiedConfig) 'unified dduxt-config exists'
Assert-True (-not (Test-Path (Join-Path $Root '.core/configs/context-runtime.config.yaml'))) 'legacy context-runtime split config removed'

# Cache and memory clean start
& $runtime -Action cache-clear | Out-Null

# 1) run packet shape
$packetRaw = (& $runtime -Action run -Prompt 'context runtime packet test prompt' -Route analysis -SessionId test-session | Out-String)
Assert-True ($packetRaw -match '"route"\s*:\s*"analysis"') 'run packet contains route'
Assert-True ($packetRaw -match '"outputCap"\s*:\s*[0-9]+') 'run packet contains policy outputCap'
Assert-True ($packetRaw -match '"compressedChars"\s*:\s*[0-9]+') 'run packet contains compression metrics'
Assert-True ($packetRaw -match '"enforceOutputCap"\s*:\s*true') 'run packet includes policy cap enforcement flag'

# 2) filter-output behavior
$filtered = (& $runtime -Action filter-output -InputText "OK: should drop`nDEBUG: should drop`nERROR: keep" | Out-String).Trim()
Assert-True ($filtered -notmatch '^OK:') 'filter-output drops OK lines'
Assert-True ($filtered -notmatch '^DEBUG:') 'filter-output drops DEBUG lines'
Assert-True ($filtered -match 'ERROR: keep') 'filter-output keeps important lines'

# 3) memory put/get
& $runtime -Action memory-put -MemoryScope session -SessionId test-session -MemoryText 'memory-session-item' -MemoryTag 'smoke' | Out-Null
$memRaw = (& $runtime -Action memory-get -MemoryScope session -SessionId test-session | Out-String)
Assert-True ($memRaw -match 'memory-session-item') 'memory-get returns inserted session item'

# 4) retrieval basic
$retRaw = (& $runtime -Action retrieve -Prompt 'routing prompt budget context runtime' -TopK 5 | Out-String)
Assert-True ($retRaw -match 'skills.yaml|knowledge-map.md') 'retrieve returns registry-backed matches'
Assert-True ($retRaw -match '"semanticScore"\s*:') 'retrieve returns semantic score metadata'
Assert-True ($retRaw -match '"mode"\s*:\s*"hybrid"') 'retrieve runs in hybrid mode'

# 5) cache hit on repeated run
[void](& $runtime -Action run -Prompt 'cache behavior prompt' -Route analysis -SessionId test-session | Out-String)
$secondRaw = (& $runtime -Action run -Prompt 'cache behavior prompt' -Route analysis -SessionId test-session | Out-String)
Assert-True ($secondRaw -match '"hit"\s*:\s*true') 'second run returns cache hit'

# 6) workflow coverage
$workflowDoc = Get-Content (Join-Path $Root '.core/instructions/workflow.md') -Raw
Assert-True ($workflowDoc -match 'Context Runtime as shared middleware') 'workflow documents shared context runtime usage'
Assert-True ($workflowDoc -match 'every downstream agent consumes the packet') 'workflow tells downstream agents to consume the packet'

# 7) agent coverage
$agentFiles = Get-ChildItem (Join-Path $Root '.core/agents') -Filter '*.agent.md' -File
Assert-True ($agentFiles.Count -eq 14) 'all 14 agent markdown files exist'
foreach ($agentFile in $agentFiles) {
    $agentText = Get-Content $agentFile.FullName -Raw
    Assert-True ($agentText -match 'shared runtime packet from Orchestration/Prompt Writer') ("{0} documents shared context runtime usage" -f $agentFile.Name)
}

$fixtureRoot = Join-Path ([System.IO.Path]::GetTempPath()) ('dduxt-context-isolation-' + [guid]::NewGuid().ToString('N'))
$originalLocation = Get-Location
try {
    New-Item -ItemType Directory -Path (Join-Path $fixtureRoot '.core/configs') -Force | Out-Null
    New-Item -ItemType Directory -Path (Join-Path $fixtureRoot '.core/registry') -Force | Out-Null
    Copy-Item -LiteralPath $unifiedConfig -Destination (Join-Path $fixtureRoot '.core/configs/dduxt-config.yaml')
    $encoding = New-Object System.Text.UTF8Encoding($false)
    $sourcePath = Join-Path $fixtureRoot '.core/registry/skills.yaml'
    [System.IO.File]::WriteAllText($sourcePath, 'alpha beta gamma count', $encoding)

    $matches = @((& $runtime -Root $fixtureRoot -Action retrieve -Prompt 'alpha beta gamma delta' | Out-String) | ConvertFrom-Json)
    Assert-True ($matches.Count -eq 1 -and $matches[0].semanticScore -eq 0.6) 'literal count token cannot shadow token-set cardinality'

    & $runtime -Root $fixtureRoot -Action memory-put -MemoryScope session -SessionId isolated-a -MemoryText 'session-a-only' | Out-Null
    $sessionA = (& $runtime -Root $fixtureRoot -Action run -Prompt 'isolation alpha' -Route analysis -SessionId isolated-a | Out-String) | ConvertFrom-Json
    $sessionB = (& $runtime -Root $fixtureRoot -Action run -Prompt 'isolation alpha' -Route analysis -SessionId isolated-b | Out-String) | ConvertFrom-Json
    Assert-True (-not $sessionB.cache.hit -and $sessionB.cache.key -ne $sessionA.cache.key) 'sessions cannot share cached packets'
    Assert-True (($sessionB.memory.session | ConvertTo-Json -Depth 8) -notmatch 'session-a-only') 'session A memory does not appear in session B'
    $repeatB = (& $runtime -Root $fixtureRoot -Action run -Prompt 'isolation alpha' -Route analysis -SessionId isolated-b | Out-String) | ConvertFrom-Json
    Assert-True $repeatB.cache.hit 'identical session and inputs still reuse the cache'

    & $runtime -Root $fixtureRoot -Action memory-put -MemoryScope session -SessionId isolated-b -MemoryText 'session-b-new' | Out-Null
    $updatedMemory = (& $runtime -Root $fixtureRoot -Action run -Prompt 'isolation alpha' -Route analysis -SessionId isolated-b | Out-String) | ConvertFrom-Json
    Assert-True (-not $updatedMemory.cache.hit -and ($updatedMemory.memory.session | ConvertTo-Json -Depth 8) -match 'session-b-new') 'session memory changes invalidate cached packets'
    & $runtime -Root $fixtureRoot -Action memory-put -MemoryScope repo -MemoryText 'repo-memory-new' | Out-Null
    $updatedRepoMemory = (& $runtime -Root $fixtureRoot -Action run -Prompt 'isolation alpha' -Route analysis -SessionId isolated-b | Out-String) | ConvertFrom-Json
    Assert-True (-not $updatedRepoMemory.cache.hit -and ($updatedRepoMemory.memory.repo | ConvertTo-Json -Depth 8) -match 'repo-memory-new') 'repository memory changes invalidate cached packets'

    $firstInput = (& $runtime -Root $fixtureRoot -Action run -Prompt 'tool input' -SessionId isolated-b -InputText 'first result' | Out-String) | ConvertFrom-Json
    $secondInput = (& $runtime -Root $fixtureRoot -Action run -Prompt 'tool input' -SessionId isolated-b -InputText 'second result' | Out-String) | ConvertFrom-Json
    Assert-True (-not $secondInput.cache.hit -and $secondInput.toolOutput.filtered -eq 'second result') 'tool text changes invalidate cached packets'
    $inputPath = Join-Path $fixtureRoot 'tool-output.txt'
    [System.IO.File]::WriteAllText($inputPath, 'first file result', $encoding)
    $firstFile = (& $runtime -Root $fixtureRoot -Action run -Prompt 'tool file' -SessionId isolated-b -InputFile $inputPath | Out-String) | ConvertFrom-Json
    [System.IO.File]::WriteAllText($inputPath, 'second file result', $encoding)
    $secondFile = (& $runtime -Root $fixtureRoot -Action run -Prompt 'tool file' -SessionId isolated-b -InputFile $inputPath | Out-String) | ConvertFrom-Json
    Assert-True (-not $secondFile.cache.hit -and $secondFile.toolOutput.filtered -eq 'second file result') 'tool file changes invalidate cached packets'

    $firstSource = (& $runtime -Root $fixtureRoot -Action run -Prompt 'alpha beta gamma' -SessionId isolated-b | Out-String) | ConvertFrom-Json
    [System.IO.File]::WriteAllText($sourcePath, 'unrelated words only', $encoding)
    $secondSource = (& $runtime -Root $fixtureRoot -Action run -Prompt 'alpha beta gamma' -SessionId isolated-b | Out-String) | ConvertFrom-Json
    Assert-True (-not $secondSource.cache.hit -and @($secondSource.retrieval | Where-Object { $null -ne $_ }).Count -eq 0) 'retrieval source changes invalidate cached packets'
    [System.IO.File]::WriteAllText($sourcePath, 'alpha beta gamma', $encoding)
    $firstLimit = (& $runtime -Root $fixtureRoot -Action run -Prompt 'alpha beta gamma' -SessionId isolated-b -TopK 1 | Out-String) | ConvertFrom-Json
    $secondLimit = (& $runtime -Root $fixtureRoot -Action run -Prompt 'alpha beta gamma' -SessionId isolated-b -TopK 2 | Out-String) | ConvertFrom-Json
    Assert-True (-not $secondLimit.cache.hit -and $secondLimit.cache.key -ne $firstLimit.cache.key) 'retrieval limit participates in cache identity'

    $prefix = 'x' * 2400
    $firstLong = (& $runtime -Root $fixtureRoot -Action run -Prompt ($prefix + ' alpha') -SessionId isolated-b | Out-String) | ConvertFrom-Json
    $secondLong = (& $runtime -Root $fixtureRoot -Action run -Prompt ($prefix + ' unrelated') -SessionId isolated-b | Out-String) | ConvertFrom-Json
    Assert-True (-not $secondLong.cache.hit -and $secondLong.cache.key -ne $firstLong.cache.key) 'distinct full prompts cannot collide after compression'
    Assert-True (@($firstLong.retrieval | Where-Object { $null -ne $_ }).Count -gt 0) 'retrieval considers terms after the compression boundary'

    $configPath = Join-Path $fixtureRoot '.core/configs/dduxt-config.yaml'
    $firstConfig = (& $runtime -Root $fixtureRoot -Action run -Prompt 'config alpha' -SessionId isolated-b | Out-String) | ConvertFrom-Json
    $configBefore = [System.IO.File]::ReadAllText($configPath)
    $configAfter = $configBefore.Replace('maxChars: 2400', 'maxChars: 1200')
    Assert-True ($configBefore -ne $configAfter) 'configuration fixture changes the compression limit'
    [System.IO.File]::WriteAllText($configPath, $configAfter, $encoding)
    $changedConfig = (& $runtime -Root $fixtureRoot -Action run -Prompt 'config alpha' -SessionId isolated-b | Out-String) | ConvertFrom-Json
    Assert-True (-not $changedConfig.cache.hit -and $changedConfig.cache.key -ne $firstConfig.cache.key) 'configuration changes invalidate cached packets'

    $routingPath = Join-Path $fixtureRoot '.core/registry/routing-map.yaml'
    [System.IO.File]::WriteAllText($routingPath, "- intent: analysis`n  outputCap: 900", $encoding)
    $firstPolicy = (& $runtime -Root $fixtureRoot -Action run -Prompt 'policy alpha' -Route analysis -SessionId isolated-b | Out-String) | ConvertFrom-Json
    [System.IO.File]::WriteAllText($routingPath, "- intent: analysis`n  outputCap: 1200", $encoding)
    $secondPolicy = (& $runtime -Root $fixtureRoot -Action run -Prompt 'policy alpha' -Route analysis -SessionId isolated-b | Out-String) | ConvertFrom-Json
    Assert-True (-not $secondPolicy.cache.hit -and $secondPolicy.policy.outputCap -eq 1200) 'routing policy changes invalidate cached packets'
}
finally {
    Set-Location $originalLocation
    if (Test-Path -LiteralPath $fixtureRoot) { Remove-Item -LiteralPath $fixtureRoot -Recurse -Force }
}

if ($failed -gt 0) {
    Write-Host ("FAILED: {0}" -f $failed) -ForegroundColor Red
    exit 1
}

Write-Host 'FAILED: 0'
exit 0
