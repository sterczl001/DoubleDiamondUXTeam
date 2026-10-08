param([string]$Root = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path)
Set-Location $Root

$failed = 0
$passed = 0
$required = @('## Context', '## Goal', '## Constraints', '## Gate', '## Output')

$prompts = Get-ChildItem '.core/prompts/*/*.md' -Recurse
foreach ($prompt in $prompts) {
    if ($prompt.Name -eq 'init-help.md') {
        # init-help has strict formatting by design, skip template lint
        Write-Host "SKIP: $($prompt.Name) (strict help output)"
        continue
    }

    $content = Get-Content $prompt.FullName -Raw
    $ok = $true
    foreach ($header in $required) {
        if ($content -notmatch [regex]::Escape($header)) {
            $ok = $false
        }
    }

    if ($ok) {
        Write-Host "OK: $($prompt.Name)"
        $passed++
    } else {
        Write-Host "FAIL: $($prompt.Name) missing required template headers" -ForegroundColor Red
        $failed++
    }
}

Write-Host "`nPrompt lint summary"
Write-Host "PASSED: $passed"
Write-Host "FAILED: $failed"
if ($failed -gt 0) { exit 1 }
