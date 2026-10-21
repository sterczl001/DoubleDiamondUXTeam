param([string]$Root = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path)
& node (Join-Path $PSScriptRoot 'check-ux-core.js') $Root
if ($LASTEXITCODE -ne 0) { throw 'TARS-UX selected-Core verification failed' }

Set-Location $Root

Write-Host 'Building aggregated registry...' -ForegroundColor Cyan

$Utf8NoBom = [System.Text.UTF8Encoding]::new($false)

function Read-Utf8Text {
    param([string]$Path)
    return [System.IO.File]::ReadAllText($Path, $Utf8NoBom)
}

function Write-Utf8Text {
    param([string]$Path, [string]$Content)
    [System.IO.File]::WriteAllText($Path, $Content, $Utf8NoBom)
}

function Read-Field {
    param([string]$Text, [string]$Field, [string]$Default = '')
    $pattern = '(?m)^' + [regex]::Escape($Field) + ':\s*"?([^\r\n"]+)"?'
    if ($Text -match $pattern) { return $matches[1].Trim() }
    return $Default
}

function Read-List {
    param([string]$Text, [string]$Field)
    $items = @()
    $pattern = '(?ms)^' + [regex]::Escape($Field) + ':\s*\n((?:\s*-\s*[^\r\n]+\n?)*)'
    if ($Text -match $pattern) {
        foreach ($line in ($matches[1] -split "`n")) {
            if ($line -match '^\s*-\s*(.+)$') {
                $items += $matches[1].Trim()
            }
        }
    }
    return $items
}

function Esc {
    param([string]$Value)
    if ($null -eq $Value) { return '' }
    return ($Value -replace '"', "''")
}

$today = (Get-Date).ToString('yyyy-MM-dd')

# Agents
$agents = Get-ChildItem '.core/agents/*.agent.yaml' | Sort-Object Name
$agentsLines = [System.Collections.Generic.List[string]]::new()
$agentsLines.Add('agents:')
$depAgentLines = [System.Collections.Generic.List[string]]::new()
$depAgentLines.Add('dependencies:')
$depAgentLines.Add('  agentInvokes:')

foreach ($file in $agents) {
    $text = Read-Utf8Text $file.FullName
    $name = Read-Field $text 'name' $file.BaseName
    $displayName = Read-Field $text 'displayName' ''
    $version = Read-Field $text 'version' '1.0'
    $owner = Read-Field $text 'owner' 'tars-core-team'
    $status = Read-Field $text 'status' 'active'
    $breaking = Read-Field $text 'breakingChange' 'false'
    $lastModified = Read-Field $text 'lastModified' $today
    $description = Esc (Read-Field $text 'description' '')
    $invokes = Read-List $text 'invokes'

    $agentsLines.Add(('  - name: {0}' -f $name))
    if ($displayName -ne '') { $agentsLines.Add(('    displayName: "{0}"' -f (Esc $displayName))) }
    $agentsLines.Add(('    version: "{0}"' -f $version))
    $agentsLines.Add(('    owner: "{0}"' -f (Esc $owner)))
    $agentsLines.Add(('    status: {0}' -f $status))
    $agentsLines.Add(('    breakingChange: {0}' -f $breaking))
    $agentsLines.Add(('    lastModified: "{0}"' -f $lastModified))
    $agentsLines.Add(('    description: "{0}"' -f $description))

    $depAgentLines.Add(('    {0}:' -f $name))
    if ($invokes.Count -gt 0) {
        $depAgentLines.Add(('      invokes: [{0}]' -f ($invokes -join ', ')))
    } else {
        $depAgentLines.Add('      invokes: []')
    }
}
Write-Utf8Text '.core/registry/agents.yaml' (($agentsLines -join "`n") + "`n")
Write-Host ("OK: agents.yaml ({0} entries)" -f $agents.Count)

# Skills
$skills = Get-ChildItem '.core/skills/*/*.yaml' | Sort-Object FullName
$skillLines = [System.Collections.Generic.List[string]]::new()
$skillLines.Add('skills:')
$depSkillLines = [System.Collections.Generic.List[string]]::new()
$depSkillLines.Add('')
$depSkillLines.Add('  skillInvokedBy:')

foreach ($file in $skills) {
    $text = Read-Utf8Text $file.FullName
    $name = Read-Field $text 'name' $file.BaseName
    $group = Read-Field $text 'group' $file.Directory.Name
    $phase = Read-Field $text 'phase' ''
    $version = Read-Field $text 'version' '1.0'
    $owner = Read-Field $text 'owner' 'tars-core-team'
    $status = Read-Field $text 'status' 'active'
    $breaking = Read-Field $text 'breakingChange' 'false'
    $lastModified = Read-Field $text 'lastModified' $today
    $description = Esc (Read-Field $text 'description' '')
    $invokedBy = Read-List $text 'invokedBy'

    $skillLines.Add(('  - name: {0}' -f $name))
    $skillLines.Add(('    group: {0}' -f $group))
    if ($phase -ne '') { $skillLines.Add(('    phase: "{0}"' -f $phase)) }
    $skillLines.Add(('    version: "{0}"' -f $version))
    $skillLines.Add(('    owner: "{0}"' -f (Esc $owner)))
    $skillLines.Add(('    status: {0}' -f $status))
    $skillLines.Add(('    breakingChange: {0}' -f $breaking))
    $skillLines.Add(('    lastModified: "{0}"' -f $lastModified))
    $skillLines.Add(('    description: "{0}"' -f $description))

    if ($invokedBy.Count -gt 0) {
        $depSkillLines.Add(('    {0}: [{1}]' -f $name, ($invokedBy -join ', ')))
    } else {
        $depSkillLines.Add(('    {0}: []' -f $name))
    }
}
Write-Utf8Text '.core/registry/skills.yaml' (($skillLines -join "`n") + "`n")
Write-Host ("OK: skills.yaml ({0} entries)" -f $skills.Count)

# Prompts
$prompts = Get-ChildItem '.core/prompts/*/*.yaml' -Recurse | Sort-Object FullName
$promptLines = [System.Collections.Generic.List[string]]::new()
$promptLines.Add('prompts:')

foreach ($file in $prompts) {
    $text = Read-Utf8Text $file.FullName
    $name = Read-Field $text 'name' $file.BaseName
    $mode = Read-Field $text 'mode' $file.Directory.Name
    $version = Read-Field $text 'version' '1.0'
    $owner = Read-Field $text 'owner' 'tars-core-team'
    $status = Read-Field $text 'status' 'active'
    $breaking = Read-Field $text 'breakingChange' 'false'
    $lastModified = Read-Field $text 'lastModified' $today
    $description = Esc (Read-Field $text 'description' '')

    $promptLines.Add(('  - name: {0}' -f $name))
    $promptLines.Add(('    mode: {0}' -f $mode))
    $promptLines.Add(('    version: "{0}"' -f $version))
    $promptLines.Add(('    owner: "{0}"' -f (Esc $owner)))
    $promptLines.Add(('    status: {0}' -f $status))
    $promptLines.Add(('    breakingChange: {0}' -f $breaking))
    $promptLines.Add(('    lastModified: "{0}"' -f $lastModified))
    $promptLines.Add(('    description: "{0}"' -f $description))
}
Write-Utf8Text '.core/registry/prompts.yaml' (($promptLines -join "`n") + "`n")
Write-Host ("OK: prompts.yaml ({0} entries)" -f $prompts.Count)

Write-Utf8Text '.core/registry/dependencies.yaml' (((($depAgentLines + $depSkillLines) -join "`n") + "`n"))
Write-Host 'OK: dependencies.yaml'

# Knowledge map
$routingText = ''
if (Test-Path '.core/registry/routing-map.yaml') {
    $routingText = Read-Utf8Text '.core/registry/routing-map.yaml'
}

$routeIntents = [regex]::Matches($routingText, '(?m)^\s*-\s+intent:\s+([^\r\n]+)') |
    ForEach-Object { $_.Groups[1].Value.Trim() }

$agentNames = @()
foreach ($file in $agents) {
    $text = Read-Utf8Text $file.FullName
    $agentNames += Read-Field $text 'name' $file.BaseName
}

$knowledgeLines = [System.Collections.Generic.List[string]]::new()
$knowledgeLines.Add('# TARS-UX Knowledge Map')
$knowledgeLines.Add('')
$knowledgeLines.Add('Generated artifact. Navigational only.')
$knowledgeLines.Add('Do not use this file to satisfy mandatory instruction loads, Draft Gates, Phase Entry Gates, or canonical status checks.')
$knowledgeLines.Add('')
$knowledgeLines.Add(('Generated: {0}' -f $today))
$knowledgeLines.Add('')
$knowledgeLines.Add('## What This Is For')
$knowledgeLines.Add('- First-stop index for repo exploration with minimal token cost')
$knowledgeLines.Add('- Pointer layer over canonical sources in `.core/` and platform entrypoints')
$knowledgeLines.Add('- Safe discovery aid for multi-domain and multi-platform sessions')
$knowledgeLines.Add('')
$knowledgeLines.Add('## Read This First')
$knowledgeLines.Add('- Bootstrap: `AGENTS.md` for vendor-neutral dispatch')
$knowledgeLines.Add('- Active platform entrypoint: `.github/copilot-instructions.md`, `.github/TARS-UX-CLI.md`, or `CLAUDE.md`')
$knowledgeLines.Add('- Mandatory core rules: `.core/instructions/workflow.md`, `.core/instructions/repository-rules.md`, `.core/instructions/tars-activation.md`')
$knowledgeLines.Add('- Repo catalog: `.core/instructions/reference.md` only after this map if more detail is needed')
$knowledgeLines.Add('')
$knowledgeLines.Add('## Canonical Sources')
$knowledgeLines.Add('- Agents: `.core/agents/`')
$knowledgeLines.Add('- Skills: `.core/skills/`')
$knowledgeLines.Add('- Prompts: `.core/prompts/`')
$knowledgeLines.Add('- Instructions: `.core/instructions/`')
$knowledgeLines.Add('- Generated metadata: `.core/registry/`')
$knowledgeLines.Add('- User and architecture documentation: `README.md`, `docs/ux-practitioner-guide.md`, `.core/instructions/reference.md`')
$knowledgeLines.Add('- Release history and token ledger: `CHANGELOG.md`, `.core/registry/token-optimization-ledger.md`')
$knowledgeLines.Add('')
$knowledgeLines.Add('## Fast Navigation')
$knowledgeLines.Add('- Repo structure or agent system overview: `AGENTS.md` -> platform entrypoint -> this file -> `.core/instructions/reference.md`')
$knowledgeLines.Add('- Routing or token policy: this file -> `.core/registry/routing-map.yaml` -> `.core/configs/tars-config.yaml` -> `.core/registry/token-optimization-ledger.md`')
$knowledgeLines.Add('- Agent or skill change: this file -> owning `.agent.md`/`.agent.yaml` or skill pair -> `tools/build-registry.ps1` -> validators')
$knowledgeLines.Add('- Domain-aware work: this file -> `.core/configs/domain-config.md` -> active domain glossary if domain is not `none`')
$knowledgeLines.Add('')
$knowledgeLines.Add(('## Current Snapshot'))
$knowledgeLines.Add(('- Agents: {0}' -f $agentNames.Count))
$knowledgeLines.Add(('- Skills: {0}' -f $skills.Count))
$knowledgeLines.Add(('- Prompts: {0}' -f $prompts.Count))
$knowledgeLines.Add(('- Routed intents: {0}' -f $routeIntents.Count))
$knowledgeLines.Add(('  - {0}' -f (($routeIntents -join ', '))))
$knowledgeLines.Add('')
$knowledgeLines.Add('## Agent Index')
$knowledgeLines.Add(('- {0}' -f ($agentNames -join ', ')))
$knowledgeLines.Add('')
$knowledgeLines.Add('## Guardrails')
$knowledgeLines.Add('- This file is an index, not a control surface')
$knowledgeLines.Add('- Gates always resolve from workflow and agent instructions, never from this file')
$knowledgeLines.Add('- Canonical status-bearing files must still be read from disk for approval checks')
$knowledgeLines.Add('- Keep this generated from source metadata; do not hand-maintain it')

Write-Utf8Text '.core/registry/knowledge-map.md' (($knowledgeLines -join "`n") + "`n")
Write-Host 'OK: knowledge-map.md'

Write-Host 'Registry complete' -ForegroundColor Green
