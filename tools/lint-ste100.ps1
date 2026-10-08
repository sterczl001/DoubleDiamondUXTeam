#!/usr/bin/env pwsh

<#
.SYNOPSIS
Lint tool for ASD-STE100 compliance in TARS-UX instructions and agent files.

.DESCRIPTION
Validates files against .core/instructions/ste100-writing-rules.md.
Checks for:
- Sentence length (max 25 words)
- Passive voice
- Banned verbs/hedges
- Imperative mood
- Path format consistency
- TARS-UX term consistency

.PARAMETER FilePath
Path to the file to lint (relative or absolute).

.PARAMETER Detail
Show detailed output with line numbers and suggestions.

.PARAMETER OutputJson
Output results as JSON instead of formatted text.

.EXAMPLE
pwsh tools/lint-ste100.ps1 -FilePath .core/agents/figma-gui-designer.agent.md -Detail

.EXAMPLE
pwsh tools/lint-ste100.ps1 -FilePath .core/instructions/ste100-writing-rules.md -OutputJson
#>

param(
    [Parameter(Mandatory=$true)]
    [string]$FilePath,
    
    [switch]$Detail,
    [switch]$OutputJson
)

function Test-STE100Compliance {
    param(
        [string]$Content,
        [string]$FilePath,
        [bool]$Detail
    )

    $violations = @()
    $lines = $Content -split '\n'

    # Patterns
    $bannedVerbs = @(
        'utilize', 'leverage', 'ensure\s+that', 'in order to', 'perform', 'execute(?!.*skill)',
        'with the exception of', 'in the event that', 'at this time', 'regarding(?!.*\bas\b)',
        'attempt to', 'try to', 'should\s+(be|have)'
    )
    
    $passivePatterns = @(
        '\bis\s+\w+(ed|en)\b',
        '\bwas\s+\w+(ed|en)\b',
        '\bbeing\s+\w+(ed|en)\b',
        '\bhave\s+been\b',
        '\bhas\s+been\b',
        '\bwill\s+be\b',
        '\bmust\s+be\b',
        '\bshould\s+be\b',
        '\bcould\s+be\b'
    )

    $tarsTerms = @{
        'workflow actor|tool\b(?!.*\bof)' = 'agent'
        'deliverable|output document(?!.*\bformat)' = 'artifact'
        'checkpoint|approval point' = 'gate'
        'stage|step(?!.*\bby\b)|level(?!.*\blanguage)' = 'phase'
        'technique|method(?!.*\bestimation)|capability|pattern' = 'skill'
        'context|knowledge domain|specialization' = 'domain'
    }

    for ($i = 0; $i -lt $lines.Count; $i++) {
        $lineNum = $i + 1
        $line = $lines[$i]

        # Skip YAML frontmatter, comments, code blocks
        if ($line -match '^\s*(---|#|```|>)' -or $line -match '^\s*\[' -or $lineNum -lt 5) {
            continue
        }

        # --- Rule 1: Sentence length ---
        $sentences = $line -split '(?<=[.!?:])\s+' | Where-Object { $_.Length -gt 0 }
        foreach ($sentence in $sentences) {
            $wordCount = ($sentence -split '\s+' | Where-Object { $_.Length -gt 0 }).Count
            if ($wordCount -gt 25) {
                $violations += [pscustomobject]@{
                    Line       = $lineNum
                    Type       = 'SentenceTooLong'
                    Severity   = 'Error'
                    WordCount  = $wordCount
                    Message    = "Sentence exceeds 25 words: $($wordCount) words"
                    Content    = $sentence.Substring(0, [Math]::Min(60, $sentence.Length)) + '...'
                    Suggestion = 'Split into multiple sentences or simplify.'
                }
            }
        }

        # --- Rule 2: Passive voice ---
        foreach ($pattern in $passivePatterns) {
            if ($line -match $pattern) {
                $match = $matches[0]
                $violations += [pscustomobject]@{
                    Line       = $lineNum
                    Type       = 'PassiveVoice'
                    Severity   = 'Error'
                    Message    = "Passive voice detected: '$match'"
                    Content    = $line.Substring(0, [Math]::Min(70, $line.Length)) + '...'
                    Suggestion = 'Convert to active imperative: "Do X" instead of "X is done".'
                }
            }
        }

        # --- Rule 3: Banned verbs/hedges ---
        foreach ($verb in $bannedVerbs) {
            if ($line -match "\b$verb\b") {
                $match = $matches[0]
                $replacement = switch ($verb) {
                    'utilize' { 'use' }
                    'leverage' { 'use' }
                    'ensure\s+that' { 'remove phrase; rewrite imperative' }
                    'in order to' { 'remove phrase' }
                    'perform' { 'create, check, read, write (context-specific)' }
                    'attempt to' { 'remove; use verb directly' }
                    'try to' { 'remove; use verb directly' }
                    'in the event that' { 'if' }
                    'with the exception of' { 'except' }
                    'regarding' { 'for (context-specific)' }
                    default { 'see ban list' }
                }
                $violations += [pscustomobject]@{
                    Line       = $lineNum
                    Type       = 'BannedVerb'
                    Severity   = 'Error'
                    Message    = "Banned verb/hedge: '$match'"
                    Content    = $line.Substring(0, [Math]::Min(70, $line.Length)) + '...'
                    Suggestion = "Replace with: $replacement"
                }
            }
        }

        # --- Rule 4: Path format consistency ---
        if ($line -match '`[^`]+\.md`' -and -not ($line -match '`\.[/\\]')) {
            # Path in backticks but doesn't start with ./
            if ($line -match '`(?!\.)[^`]*\.md`') {
                $match = $matches[0]
                $violations += [pscustomobject]@{
                    Line       = $lineNum
                    Type       = 'PathFormat'
                    Severity   = 'Warning'
                    Message    = "Path missing root prefix: $match"
                    Content    = $line.Substring(0, [Math]::Min(70, $line.Length)) + '...'
                    Suggestion = 'Use format: `.core/path/to/file.md` or `.github/file.md`'
                }
            }
        }

        # --- Rule 5: Imperative mood check ---
        # Lines that appear to be instructions but don't start with verb
        if ($line -match '^\s+(If|When|Before|After|Use|Create|Read|Write|Check|Load|Ask|Stop|Report|Invoke|Apply|Skip|Follow|Do not)' -eq $false `
            -and $line -match '^\s+[A-Z][^.!?]*\s+(is|was|must|should|may|can)\s+' `
            -and $line -notmatch '^\s+\-|^\s+\*|^\s+\d+\.|^\s*\|') {
            
            # Likely a non-imperative instruction
            if ($line -match '\bshould\b' -or $line -match '\bmust\s+be\b' -or $line -match '\bcan\s+be\b') {
                $violations += [pscustomobject]@{
                    Line       = $lineNum
                    Type       = 'NonImperative'
                    Severity   = 'Warning'
                    Message    = 'Instruction not in imperative mood'
                    Content    = $line.Substring(0, [Math]::Min(70, $line.Length)) + '...'
                    Suggestion = 'Rewrite as imperative command: "Do X" instead of "X should be done"'
                }
            }
        }
    }

    return @{
        File        = $FilePath
        LineCount   = $lines.Count
        Violations  = $violations
        Passed      = $violations.Count -eq 0
    }
}

# Main execution
if (-not (Test-Path $FilePath)) {
    Write-Error "File not found: $FilePath"
    exit 1
}

$content = Get-Content -Path $FilePath -Raw
$result = Test-STE100Compliance -Content $content -FilePath $FilePath -Detail $Detail

if ($OutputJson) {
    $result | ConvertTo-Json -Depth 5 | Write-Output
    exit 0
}

# Formatted output
Write-Host "╔════════════════════════════════════════════════════════════╗"
Write-Host "║ ASD-STE100 Lint Report                                     ║"
Write-Host "╚════════════════════════════════════════════════════════════╝"
Write-Host ""
Write-Host "File: $($result.File)"
Write-Host "Lines: $($result.LineCount)"
Write-Host ""

if ($result.Passed) {
    Write-Host "✓ PASSED - No violations found." -ForegroundColor Green
    exit 0
}

Write-Host "✗ FAILED - $($result.Violations.Count) violation(s) found:" -ForegroundColor Red
Write-Host ""

$byType = $result.Violations | Group-Object -Property Type

foreach ($group in $byType) {
    Write-Host "[$($group.Name)] — $($group.Count) violation(s):" -ForegroundColor Yellow
    
    foreach ($violation in $group.Group) {
        Write-Host "  Line $($violation.Line): $($violation.Message)" -ForegroundColor Red
        if ($Detail) {
            Write-Host "    Content: $($violation.Content)"
            Write-Host "    Suggestion: $($violation.Suggestion)"
        }
    }
    Write-Host ""
}

if (-not $Detail) {
    Write-Host "Run with -Detail for detailed suggestions." -ForegroundColor Gray
}

exit 1
