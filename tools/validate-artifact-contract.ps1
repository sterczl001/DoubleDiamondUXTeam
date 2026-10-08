param(
    [Parameter(Mandatory = $true)][string]$SkillYaml,
    [Parameter(Mandatory = $true)][string]$ArtifactPath,
    [string]$Root = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path
)

# Tier 1 prototype: checks a produced artifact against the `contract:` block
# declared in a skill's yaml, instead of trusting the skill's prose to be followed.
Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
Set-Location $Root

function Get-YamlBlock {
    param([string]$Content, [string]$Key)
    $m = [regex]::Match($Content, "(?m)^$Key`:[ \t]*\r?\n((?:^[ \t]+[^\r\n]*\r?\n?)*)")
    if (-not $m.Success) { return '' }
    return $m.Groups[1].Value
}

function Get-YamlList {
    param([string]$BlockContent, [string]$Key)
    $m = [regex]::Match($BlockContent, "(?m)^[ \t]*$Key`:[ \t]*\r?\n((?:^[ \t]*-[ \t]*[^\r\n]*\r?\n?)*)")
    if (-not $m.Success) { return @() }
    return [regex]::Matches($m.Groups[1].Value, '(?m)^[ \t]*-[ \t]*([^\r\n]+?)\s*$') |
        ForEach-Object { $_.Groups[1].Value.Trim().Trim('"') }
}

function Get-YamlScalar {
    param([string]$BlockContent, [string]$Key)
    $m = [regex]::Match($BlockContent, "(?m)^[ \t]*$Key`:[ \t]*([^\r\n]+)")
    if ($m.Success) { return $m.Groups[1].Value.Trim().Trim('"') }
    return ''
}

if (-not (Test-Path -LiteralPath $SkillYaml)) { throw "Skill yaml not found: $SkillYaml" }
if (-not (Test-Path -LiteralPath $ArtifactPath)) { throw "Artifact not found: $ArtifactPath" }

$skillContent = Get-Content -LiteralPath $SkillYaml -Raw
$contractBlock = Get-YamlBlock -Content $skillContent -Key 'contract'
if ([string]::IsNullOrWhiteSpace($contractBlock)) {
    throw "No 'contract:' block in $SkillYaml — this skill has not opted into contract validation."
}

$frontmatterRequired = Get-YamlList -BlockContent $contractBlock -Key 'frontmatter_required'
$sectionsRequired = Get-YamlList -BlockContent $contractBlock -Key 'sections_required'
$statusField = Get-YamlScalar -BlockContent $contractBlock -Key 'status_field'
$statusAllowed = Get-YamlList -BlockContent $contractBlock -Key 'status_allowed'

$artifact = Get-Content -LiteralPath $ArtifactPath -Raw
$results = @()

foreach ($field in $frontmatterRequired) {
    $m = [regex]::Match($artifact, '(?m)^\*\*' + [regex]::Escape($field) + ':\*\*\s*(.*)$')
    $results += [pscustomobject]@{
        Check = "frontmatter: $field"
        Pass  = $m.Success
        Detail = if ($m.Success) { $m.Groups[1].Value.Trim() } else { 'missing' }
    }
}

foreach ($section in $sectionsRequired) {
    $ok = $artifact -match ('(?m)^##\s+' + [regex]::Escape($section) + '\s*$')
    $results += [pscustomobject]@{
        Check = "section: $section"
        Pass  = $ok
        Detail = if ($ok) { 'present' } else { 'missing' }
    }
}

if ($statusField -and $statusAllowed.Count -gt 0) {
    $m = [regex]::Match($artifact, '(?m)^\*\*' + [regex]::Escape($statusField) + ':\*\*\s*(.*)$')
    $value = if ($m.Success) { $m.Groups[1].Value.Trim() } else { '' }
    # prefix match: "Draft" allows "Draft (amended — ...)" annotations, not just exact enum values
    $matched = $false
    foreach ($allowed in $statusAllowed) {
        if ($value -match ('^' + [regex]::Escape($allowed) + '(\s*\(.*\))?$')) { $matched = $true; break }
    }
    $results += [pscustomobject]@{
        Check = "status value: $statusField"
        Pass  = $matched
        Detail = "value='$value' allowed=[$($statusAllowed -join ', ')] (prefix match)"
    }
}

$failed = 0
foreach ($r in $results) {
    if ($r.Pass) {
        Write-Host ("OK:   {0}" -f $r.Check)
    } else {
        Write-Host ("FAIL: {0} ({1})" -f $r.Check, $r.Detail) -ForegroundColor Red
        $failed++
    }
}

Write-Host ""
Write-Host ("Contract check: {0}/{1} passed against {2}" -f ($results.Count - $failed), $results.Count, $ArtifactPath)

if ($failed -gt 0) { exit 1 }
exit 0
