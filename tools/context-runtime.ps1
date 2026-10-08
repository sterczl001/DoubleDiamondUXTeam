param(
    [ValidateSet('run', 'retrieve', 'filter-output', 'memory-get', 'memory-put', 'cache-clear')]
    [string]$Action = 'run',
    [string]$Prompt = '',
    [string]$Route = 'default',
    [string]$InputText = '',
    [string]$InputFile = '',
    [string]$SessionId = 'default',
    [string]$MemoryScope = 'session',
    [string]$MemoryText = '',
    [string]$MemoryTag = '',
    [int]$TopK = 0,
    [string]$Root = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
& node (Join-Path $PSScriptRoot 'check-ux-core.js') $Root
if ($LASTEXITCODE -ne 0) { throw 'TARS-UX selected-Core verification failed' }

Set-Location $Root

function Ensure-Dir {
    param([string]$Path)
    if (-not (Test-Path $Path)) {
        New-Item -ItemType Directory -Path $Path -Force | Out-Null
    }
}

function Parse-YamlScalar {
    param([string]$Value)

    $v = $Value.Trim()
    if ($v -eq '') { return '' }

    if ($v -match '^(true|false)$') {
        return [System.Convert]::ToBoolean($v)
    }

    if ($v -match '^-?[0-9]+$') {
        return [int]$v
    }

    if ($v.StartsWith('[') -and $v.EndsWith(']')) {
        $inner = $v.Substring(1, $v.Length - 2)
        if ($inner.Trim() -eq '') { return @() }
        return @($inner.Split(',') | ForEach-Object { $_.Trim().Trim('"').Trim("'") })
    }

    return $v.Trim('"').Trim("'")
}

function ConvertFrom-SimpleYaml {
    param([string]$Text)

    $root = @{}
    $stack = New-Object System.Collections.ArrayList
    [void]$stack.Add(@{ Indent = -1; Node = $root })

    foreach ($rawLine in ($Text -split "`r?`n")) {
        $line = $rawLine
        if ($line -match '^\s*$') { continue }
        if ($line -match '^\s*#') { continue }

        if ($line -notmatch '^(\s*)([^:]+):\s*(.*)$') { continue }

        $indent = $matches[1].Length
        $key = $matches[2].Trim()
        $value = $matches[3]

        while ($stack.Count -gt 0 -and $stack[$stack.Count - 1].Indent -ge $indent) {
            $stack.RemoveAt($stack.Count - 1)
        }

        $parent = $stack[$stack.Count - 1].Node

        if ($value.Trim() -eq '') {
            $child = @{}
            $parent[$key] = $child
            [void]$stack.Add(@{ Indent = $indent; Node = $child })
        }
        else {
            $parent[$key] = Parse-YamlScalar -Value $value
        }
    }

    return $root
}

function Get-Nested {
    param(
        [hashtable]$Object,
        [string[]]$Path,
        $Default = $null
    )

    $node = $Object
    foreach ($segment in $Path) {
        if ($node -isnot [hashtable]) { return $Default }
        if (-not $node.ContainsKey($segment)) { return $Default }
        $node = $node[$segment]
    }

    return $node
}

function ConvertTo-OneLine {
    param([string]$Text)

    if ([string]::IsNullOrWhiteSpace($Text)) { return '' }
    return (($Text -replace '\s+', ' ').Trim())
}

function Compress-Context {
    param(
        [string]$Text,
        [hashtable]$Config
    )

    $enabled = [bool](Get-Nested -Object $Config -Path @('compression', 'enabled') -Default $true)
    $maxChars = [int](Get-Nested -Object $Config -Path @('compression', 'maxChars') -Default 2400)
    $collapseWhitespace = [bool](Get-Nested -Object $Config -Path @('compression', 'collapseWhitespace') -Default $true)

    $original = $Text
    $compressed = $Text

    if ($collapseWhitespace) {
        $compressed = ConvertTo-OneLine -Text $compressed
    }

    if ($enabled -and $compressed.Length -gt $maxChars) {
        $compressed = $compressed.Substring(0, $maxChars)
    }

    $saved = $original.Length - $compressed.Length
    $savingPercent = if ($original.Length -eq 0) { 0 } else { [math]::Round(($saved / $original.Length) * 100, 2) }

    return [ordered]@{
        text = $compressed
        originalChars = $original.Length
        compressedChars = $compressed.Length
        savingPercent = $savingPercent
    }
}

function Filter-ToolOutput {
    param(
        [string]$Text,
        [hashtable]$Config
    )

    $enabled = [bool](Get-Nested -Object $Config -Path @('toolOutputFilter', 'enabled') -Default $true)
    if (-not $enabled) { return $Text }

    $maxLines = [int](Get-Nested -Object $Config -Path @('toolOutputFilter', 'maxLines') -Default 120)
    $trimLongLinesAt = [int](Get-Nested -Object $Config -Path @('toolOutputFilter', 'trimLongLinesAt') -Default 280)
    $dropPatterns = Get-Nested -Object $Config -Path @('toolOutputFilter', 'dropPatterns') -Default @()

    $lines = @($Text -split "`r?`n")
    $filtered = New-Object System.Collections.Generic.List[string]

    foreach ($line in $lines) {
        $drop = $false
        foreach ($pattern in $dropPatterns) {
            if ($line -match $pattern) {
                $drop = $true
                break
            }
        }
        if ($drop) { continue }

        $safeLine = $line
        if ($safeLine.Length -gt $trimLongLinesAt) {
            $safeLine = $safeLine.Substring(0, $trimLongLinesAt) + ' ...'
        }

        $filtered.Add($safeLine)
    }

    if ($filtered.Count -gt $maxLines) {
        $headCount = [math]::Floor($maxLines / 2)
        $tailCount = $maxLines - $headCount
        $head = $filtered.GetRange(0, $headCount)
        $tail = $filtered.GetRange($filtered.Count - $tailCount, $tailCount)

        $out = New-Object System.Collections.Generic.List[string]
        $head | ForEach-Object { $out.Add($_) }
        $out.Add('... output truncated by context runtime filter ...')
        $tail | ForEach-Object { $out.Add($_) }
        return ($out -join "`n")
    }

    return ($filtered -join "`n")
}

function Get-RuntimeConfig {
    param([string]$RepoRoot)

    $path = Join-Path $RepoRoot '.core/configs/tars-config.yaml'
    if (-not (Test-Path $path)) {
        throw 'Missing .core/configs/tars-config.yaml'
    }

    $raw = Get-Content $path -Raw
    $config = ConvertFrom-SimpleYaml -Text $raw
    $runtime = Get-Nested -Object $config -Path @('contextRuntime') -Default $null
    if ($runtime -isnot [hashtable]) {
        throw 'Missing contextRuntime section in .core/configs/tars-config.yaml'
    }

    return $runtime
}

function Read-JsonFile {
    param([string]$Path, $Default)

    if (-not (Test-Path $Path)) { return $Default }
    try {
        return (Get-Content $Path -Raw | ConvertFrom-Json)
    } catch {
        return $Default
    }
}

function Write-JsonFile {
    param([string]$Path, $Value)

    $dir = Split-Path -Parent $Path
    Ensure-Dir -Path $dir
    $Value | ConvertTo-Json -Depth 8 | Set-Content -Path $Path
}

function Get-MemoryPath {
    param([string]$RepoRoot, [string]$Scope, [string]$CurrentSessionId)

    $base = Join-Path $RepoRoot '.core/runtime/tars-ux/memory-store'
    Ensure-Dir -Path $base

    if ($Scope -eq 'repo') {
        return Join-Path $base 'repo-memory.json'
    }

    return (Join-Path $base ("session-{0}.json" -f $CurrentSessionId))
}

function Add-MemoryEntry {
    param(
        [string]$RepoRoot,
        [string]$Scope,
        [string]$CurrentSessionId,
        [string]$Text,
        [string]$Tag,
        [hashtable]$Config
    )

    $path = Get-MemoryPath -RepoRoot $RepoRoot -Scope $Scope -CurrentSessionId $CurrentSessionId
    $doc = Read-JsonFile -Path $path -Default @()
    if ($doc -is [System.Array]) {
        $doc = @($doc)
    }
    elseif ($null -eq $doc) {
        $doc = @()
    }
    else {
        $doc = @($doc)
    }

    $maxEntries = if ($Scope -eq 'repo') {
        [int](Get-Nested -Object $Config -Path @('memory', 'maxRepoEntries') -Default 500)
    } else {
        [int](Get-Nested -Object $Config -Path @('memory', 'maxEntriesPerSession') -Default 200)
    }

    $entry = [ordered]@{
        timestamp = (Get-Date).ToString('o')
        tag = $Tag
        text = $Text
    }

    $next = @($doc + $entry)
    if ($next.Count -gt $maxEntries) {
        $next = @($next | Select-Object -Last $maxEntries)
    }

    Write-JsonFile -Path $path -Value $next
    return $entry
}

function Get-MemoryEntries {
    param(
        [string]$RepoRoot,
        [string]$Scope,
        [string]$CurrentSessionId,
        [int]$Take = 20
    )

    $path = Get-MemoryPath -RepoRoot $RepoRoot -Scope $Scope -CurrentSessionId $CurrentSessionId
    $doc = Read-JsonFile -Path $path -Default @()
    if ($doc -is [System.Array]) {
        $doc = @($doc)
    }
    elseif ($null -eq $doc) {
        return @()
    }
    else {
        $doc = @($doc)
    }

    return @($doc | Select-Object -Last $Take)
}

function Get-TokenSet {
    param(
        [string]$Text,
        [int]$MinLength = 3
    )

    if ([string]::IsNullOrWhiteSpace($Text)) {
        return @{}
    }

    $set = @{}
    $parts = ($Text.ToLowerInvariant() -split '[^a-z0-9\-_/]+') | Where-Object { $_.Length -ge $MinLength }
    foreach ($p in $parts) {
        if (-not $set.ContainsKey($p)) {
            $set[$p] = $true
        }
    }
    return $set
}

function Get-KeywordScore {
    param(
        [string]$LowerContent,
        [string[]]$Terms
    )

    $score = 0
    foreach ($term in $Terms) {
        if ($LowerContent.Contains($term)) {
            $score++
        }
    }
    return [double]$score
}

function Get-SemanticScore {
    param(
        [hashtable]$QueryTokenSet,
        [hashtable]$DocTokenSet
    )

    if ($QueryTokenSet.get_Count() -eq 0 -or $DocTokenSet.get_Count() -eq 0) {
        return 0.0
    }

    $intersection = 0
    foreach ($k in $QueryTokenSet.Keys) {
        if ($DocTokenSet.ContainsKey($k)) {
            $intersection++
        }
    }

    $union = $QueryTokenSet.get_Count() + $DocTokenSet.get_Count() - $intersection
    if ($union -le 0) {
        return 0.0
    }

    return [math]::Round(($intersection / $union), 5)
}

function Get-FilenameHintBonus {
    param(
        [string]$RelativePath,
        [string[]]$Terms,
        [bool]$Enabled
    )

    if (-not $Enabled) {
        return 0.0
    }

    $pathLower = $RelativePath.ToLowerInvariant()
    $bonus = 0.0
    foreach ($term in $Terms) {
        if ($pathLower.Contains($term)) {
            $bonus += 0.2
        }
    }

    return [math]::Round($bonus, 5)
}

function Invoke-Retrieval {
    param(
        [string]$RepoRoot,
        [hashtable]$Config,
        [string]$Query,
        [int]$Limit
    )

    $enabled = [bool](Get-Nested -Object $Config -Path @('retrieval', 'enabled') -Default $true)
    if (-not $enabled) { return @() }

    $files = Get-Nested -Object $Config -Path @('retrieval', 'includeFiles') -Default @()
    $mode = [string](Get-Nested -Object $Config -Path @('retrieval', 'mode') -Default 'keyword')
    $semanticWeight = [double](Get-Nested -Object $Config -Path @('retrieval', 'semanticWeight') -Default 0.45)
    $keywordWeight = [double](Get-Nested -Object $Config -Path @('retrieval', 'keywordWeight') -Default 0.55)
    $rerankByFileHint = [bool](Get-Nested -Object $Config -Path @('retrieval', 'rerankByFileHint') -Default $true)
    $minTermLength = [int](Get-Nested -Object $Config -Path @('retrieval', 'minTermLength') -Default 3)
    $top = if ($Limit -gt 0) { $Limit } else { [int](Get-Nested -Object $Config -Path @('retrieval', 'topK') -Default 8) }

    $terms = @($Query.ToLowerInvariant().Split(' ') | Where-Object { $_.Length -ge $minTermLength } | Select-Object -Unique)
    if ($terms.Count -eq 0) { return @() }

    $queryTokenSet = Get-TokenSet -Text $Query -MinLength $minTermLength

    $results = New-Object System.Collections.Generic.List[object]

    foreach ($relative in $files) {
        $path = Join-Path $RepoRoot $relative
        if (-not (Test-Path $path)) { continue }

        $content = Get-Content $path -Raw
        $lower = $content.ToLowerInvariant()
        $keywordScore = Get-KeywordScore -LowerContent $lower -Terms $terms
        $semanticScore = if ($mode -eq 'hybrid') {
            Get-SemanticScore -QueryTokenSet $queryTokenSet -DocTokenSet (Get-TokenSet -Text $content -MinLength $minTermLength)
        }
        else {
            0.0
        }
        $fileHintBonus = Get-FilenameHintBonus -RelativePath $relative -Terms $terms -Enabled $rerankByFileHint

        $compositeScore = if ($mode -eq 'hybrid') {
            ([math]::Round((($keywordScore * $keywordWeight) + ($semanticScore * $semanticWeight) + $fileHintBonus), 5))
        }
        else {
            ([math]::Round(($keywordScore + $fileHintBonus), 5))
        }

        if ($compositeScore -gt 0) {
            $results.Add([pscustomobject]@{
                file = $relative
                score = $compositeScore
                keywordScore = $keywordScore
                semanticScore = $semanticScore
                fileHintBonus = $fileHintBonus
                mode = $mode
            })
        }
    }

    return @($results | Sort-Object -Property score -Descending | Select-Object -First $top)
}

function Resolve-OutputCap {
    param(
        [string]$RepoRoot,
        [hashtable]$Config,
        [string]$CurrentRoute
    )

    $fallback = [int](Get-Nested -Object $Config -Path @('policy', 'fallbackOutputCap') -Default 240)

    $routingRel = [string](Get-Nested -Object $Config -Path @('policy', 'routingMapPath') -Default '.core/registry/routing-map.yaml')
    $budgetRel = [string](Get-Nested -Object $Config -Path @('policy', 'promptBudgetPath') -Default '.core/configs/tars-config.yaml')
    $routingPath = Join-Path $RepoRoot $routingRel
    $budgetPath = Join-Path $RepoRoot $budgetRel

    if (Test-Path $routingPath) {
        $raw = Get-Content $routingPath -Raw
        $pattern = '(?ms)-\s+intent:\s*' + [regex]::Escape($CurrentRoute) + '\s+.*?outputCap:\s*([0-9]+)'
        $m = [regex]::Match($raw, $pattern)
        if ($m.Success) {
            return [int]$m.Groups[1].Value
        }
    }

    if (Test-Path $budgetPath) {
        $raw = Get-Content $budgetPath -Raw
        $m = [regex]::Match($raw, '(?ms)routeOutputTokenCaps:\s+.*?default:\s*([0-9]+)')
        if ($m.Success) {
            return [int]$m.Groups[1].Value
        }
    }

    return $fallback
}

function Get-CachePath {
    param([string]$RepoRoot, [string]$Key)

    $base = Join-Path $RepoRoot '.core/runtime/tars-ux/cache'
    Ensure-Dir -Path $base
    return Join-Path $base ($Key + '.json')
}

function Get-CacheKey {
    param(
        [string]$CurrentRoute,
        [string]$PromptText,
        [string]$RepoRoot,
        [string]$CurrentSessionId,
        [string]$ToolText,
        [string]$ToolInputFile,
        [int]$Limit,
        [hashtable]$Config
    )

    $relativePaths = @('.core/configs/tars-config.yaml')
    $relativePaths += @(Get-Nested -Object $Config -Path @('retrieval', 'includeFiles') -Default @())
    $relativePaths += [string](Get-Nested -Object $Config -Path @('policy', 'routingMapPath') -Default '.core/registry/routing-map.yaml')
    $relativePaths += [string](Get-Nested -Object $Config -Path @('policy', 'promptBudgetPath') -Default '.core/configs/tars-config.yaml')
    $dependencyPaths = @($relativePaths | ForEach-Object { Join-Path $RepoRoot $_ })
    $dependencyPaths += Get-MemoryPath -RepoRoot $RepoRoot -Scope 'session' -CurrentSessionId $CurrentSessionId
    $dependencyPaths += Get-MemoryPath -RepoRoot $RepoRoot -Scope 'repo' -CurrentSessionId $CurrentSessionId
    $dependencyPaths += $PSCommandPath
    $dependencies = @(
        foreach ($path in ($dependencyPaths | Sort-Object -Unique)) {
            $fullPath = [System.IO.Path]::GetFullPath($path)
            $contentHash = if (Test-Path -LiteralPath $fullPath -PathType Leaf) {
                (Get-FileHash -LiteralPath $fullPath -Algorithm SHA256).Hash
            } else {
                'missing'
            }
            [ordered]@{ path = $fullPath; hash = $contentHash }
        }
    )
    $identity = [ordered]@{
        version = 2
        root = [System.IO.Path]::GetFullPath($RepoRoot)
        route = $CurrentRoute
        prompt = $PromptText
        session = $CurrentSessionId
        toolText = $ToolText
        toolInputFile = $ToolInputFile
        topK = $Limit
        dependencies = $dependencies
    }
    $bytes = [System.Text.Encoding]::UTF8.GetBytes(($identity | ConvertTo-Json -Depth 8 -Compress))
    $sha = [System.Security.Cryptography.SHA256]::Create()
    try {
        $hashBytes = $sha.ComputeHash($bytes)
        return ([BitConverter]::ToString($hashBytes) -replace '-', '').ToLowerInvariant()
    }
    finally {
        $sha.Dispose()
    }
}

function Get-CachedPacket {
    param(
        [string]$RepoRoot,
        [string]$Key,
        [int]$TtlSeconds
    )

    $path = Get-CachePath -RepoRoot $RepoRoot -Key $Key
    if (-not (Test-Path $path)) { return $null }

    $packet = Read-JsonFile -Path $path -Default $null
    if ($null -eq $packet) { return $null }

    $created = Get-Date $packet.created
    if (((Get-Date) - $created).TotalSeconds -gt $TtlSeconds) {
        Remove-Item $path -Force -ErrorAction SilentlyContinue
        return $null
    }

    return $packet
}

function Set-CachedPacket {
    param(
        [string]$RepoRoot,
        [string]$Key,
        $Packet
    )

    $path = Get-CachePath -RepoRoot $RepoRoot -Key $Key
    Write-JsonFile -Path $path -Value $Packet
}

function Enforce-OutputCap {
    param(
        [hashtable]$Packet,
        [int]$OutputCap,
        [bool]$HardStopOnCapExceeded
    )

    $maxChars = [math]::Max(200, ($OutputCap * 4))
    $json = $Packet | ConvertTo-Json -Depth 8
    if ($json.Length -le $maxChars) {
        $Packet.policy.capExceeded = $false
        $Packet.policy.finalChars = $json.Length
        return $Packet
    }

    $Packet.policy.capExceeded = $true

    if ($Packet.Contains('retrieval') -and $Packet.retrieval -is [System.Array]) {
        $Packet.retrieval = @($Packet.retrieval | Select-Object -First 3)
    }

    if ($Packet.Contains('memory')) {
        if ($Packet.memory.Contains('session') -and $Packet.memory.session -is [System.Array]) {
            $Packet.memory.session = @($Packet.memory.session | Select-Object -Last 3)
        }
        if ($Packet.memory.Contains('repo') -and $Packet.memory.repo -is [System.Array]) {
            $Packet.memory.repo = @($Packet.memory.repo | Select-Object -Last 3)
        }
    }

    if ($Packet.Contains('toolOutput') -and $Packet.toolOutput.Contains('filtered')) {
        $filtered = [string]$Packet.toolOutput.filtered
        if ($filtered.Length -gt 400) {
            $Packet.toolOutput.filtered = $filtered.Substring(0, 400) + ' ...'
            $Packet.toolOutput.filteredChars = $Packet.toolOutput.filtered.Length
        }
    }

    $final = $Packet | ConvertTo-Json -Depth 8
    $Packet.policy.finalChars = $final.Length

    if ($HardStopOnCapExceeded -and $final.Length -gt $maxChars) {
        throw ("Context runtime policy hard stop: packet length {0} exceeds cap chars {1}." -f $final.Length, $maxChars)
    }

    return $Packet
}

$config = Get-RuntimeConfig -RepoRoot $Root

switch ($Action) {
    'memory-put' {
        if ([string]::IsNullOrWhiteSpace($MemoryText)) {
            throw 'MemoryText is required for memory-put action.'
        }

        $entry = Add-MemoryEntry -RepoRoot $Root -Scope $MemoryScope -CurrentSessionId $SessionId -Text $MemoryText -Tag $MemoryTag -Config $config
        $entry | ConvertTo-Json -Depth 5
        break
    }

    'memory-get' {
        $entries = Get-MemoryEntries -RepoRoot $Root -Scope $MemoryScope -CurrentSessionId $SessionId
        $entries | ConvertTo-Json -Depth 5
        break
    }

    'retrieve' {
        $retrieval = Invoke-Retrieval -RepoRoot $Root -Config $config -Query $Prompt -Limit $TopK
        $retrieval | ConvertTo-Json -Depth 5
        break
    }

    'filter-output' {
        $text = $InputText
        if ($InputFile -and (Test-Path $InputFile)) {
            $text = Get-Content $InputFile -Raw
        }

        $filtered = Filter-ToolOutput -Text $text -Config $config
        Write-Output $filtered
        break
    }

    'cache-clear' {
        $cacheDir = Join-Path $Root '.core/runtime/tars-ux/cache'
        if (Test-Path $cacheDir) {
            Get-ChildItem $cacheDir -File | Remove-Item -Force
        }
        Write-Output 'cache-cleared'
        break
    }

    default {
        $policyEnabled = [bool](Get-Nested -Object $config -Path @('policy', 'enabled') -Default $true)
        $enforceOutputCap = [bool](Get-Nested -Object $config -Path @('policy', 'enforceOutputCap') -Default $true)
        $hardStopOnCapExceeded = [bool](Get-Nested -Object $config -Path @('policy', 'hardStopOnCapExceeded') -Default $false)
        $cacheEnabled = [bool](Get-Nested -Object $config -Path @('cache', 'enabled') -Default $true)
        $cacheTtl = [int](Get-Nested -Object $config -Path @('cache', 'ttlSeconds') -Default 300)

        $compressed = Compress-Context -Text $Prompt -Config $config
        $toolText = $InputText
        if ($InputFile -and (Test-Path $InputFile)) {
            $toolText = Get-Content $InputFile -Raw
        }
        $cacheKey = Get-CacheKey -CurrentRoute $Route -PromptText $Prompt -RepoRoot $Root -CurrentSessionId $SessionId -ToolText $toolText -ToolInputFile $InputFile -Limit $TopK -Config $config

        if ($cacheEnabled) {
            $cached = Get-CachedPacket -RepoRoot $Root -Key $cacheKey -TtlSeconds $cacheTtl
            if ($null -ne $cached) {
                $cached.cache = @{ hit = $true; key = $cacheKey }
                $cached | ConvertTo-Json -Depth 8
                break
            }
        }

        $filteredToolText = Filter-ToolOutput -Text $toolText -Config $config

        $retrieval = Invoke-Retrieval -RepoRoot $Root -Config $config -Query $Prompt -Limit $TopK
        $sessionMemory = Get-MemoryEntries -RepoRoot $Root -Scope 'session' -CurrentSessionId $SessionId -Take 10
        $repoMemory = Get-MemoryEntries -RepoRoot $Root -Scope 'repo' -CurrentSessionId $SessionId -Take 10

        $outputCap = if ($policyEnabled) {
            Resolve-OutputCap -RepoRoot $Root -Config $config -CurrentRoute $Route
        } else {
            [int](Get-Nested -Object $config -Path @('policy', 'fallbackOutputCap') -Default 240)
        }

        $packet = [ordered]@{
            version = '1.0'
            created = (Get-Date).ToString('o')
            route = $Route
            policy = [ordered]@{
                outputCap = $outputCap
                enforceOutputCap = $enforceOutputCap
            }
            compression = $compressed
            retrieval = $retrieval
            memory = [ordered]@{
                session = $sessionMemory
                repo = $repoMemory
            }
            toolOutput = [ordered]@{
                filtered = $filteredToolText
                filteredChars = $filteredToolText.Length
            }
            cache = [ordered]@{
                hit = $false
                key = $cacheKey
                ttlSeconds = $cacheTtl
            }
        }

        if ($policyEnabled -and $enforceOutputCap) {
            $packet = Enforce-OutputCap -Packet $packet -OutputCap $outputCap -HardStopOnCapExceeded $hardStopOnCapExceeded
        }

        if ($cacheEnabled) {
            Set-CachedPacket -RepoRoot $Root -Key $cacheKey -Packet $packet
        }

        $packet | ConvertTo-Json -Depth 8
        break
    }
}
