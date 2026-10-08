param(
    [string]$Root = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path,
    [string]$BaselinePath = 'docs/tars-ux/state/token-benchmark-baseline.json',
    [switch]$ResetBaseline
)

Set-Location $Root

function Get-Tokens {
    param([string]$Path)
    if (!(Test-Path $Path)) { return 0 }
    return [math]::Round((Get-Item $Path).Length / 4)
}

function Get-Metrics {
    param([bool]$DomainActive)

    $gh = Join-Path $Root '.github'
    $core = Join-Path $Root '.core'

    $t = @{}
    $t.copilot = Get-Tokens (Join-Path $gh 'copilot-instructions.md')
    $t.claude = Get-Tokens (Join-Path $Root 'CLAUDE.md')
    $t.workflow = Get-Tokens (Join-Path $core 'instructions/workflow.md')
    $t.repo = Get-Tokens (Join-Path $core 'instructions/repository-rules.md')
    $t.activation = Get-Tokens (Join-Path $core 'instructions/tars-activation.md')

    $t.prompt_writer = Get-Tokens (Join-Path $core 'agents/prompt-writer.agent.md')
    $t.product_owner = Get-Tokens (Join-Path $core 'agents/product-owner.agent.md')
    $t.ux_desk_researcher = Get-Tokens (Join-Path $core 'agents/ux-desk-researcher.agent.md')
    $t.ux_requirements_engineer = Get-Tokens (Join-Path $core 'agents/ux-requirements-engineer.agent.md')
    $t.ux_architect = Get-Tokens (Join-Path $core 'agents/ux-architect.agent.md')
    $t.interaction_designer = Get-Tokens (Join-Path $core 'agents/interaction-designer.agent.md')
    $t.figma_gui_designer = Get-Tokens (Join-Path $core 'agents/figma-gui-designer.agent.md')
    $t.ux_writer = Get-Tokens (Join-Path $core 'agents/ux-writer.agent.md')
    $t.usability_qa = Get-Tokens (Join-Path $core 'agents/usability-qa.agent.md')
    $t.doc_writer = Get-Tokens (Join-Path $core 'agents/documentation-writer.agent.md')

    $t.create_feature_brief = Get-Tokens (Join-Path $core 'skills/workflow/create-feature-brief.md')
    $t.plan_ux_desk_research = Get-Tokens (Join-Path $core 'skills/ux/plan-ux-desk-research.md')
    $t.synthesize_ux_research = Get-Tokens (Join-Path $core 'skills/ux/synthesize-ux-research.md')
    $t.elicit_ux_requirements = Get-Tokens (Join-Path $core 'skills/ux/elicit-ux-requirements.md')
    $t.define_ux_acceptance_criteria = Get-Tokens (Join-Path $core 'skills/ux/define-ux-acceptance-criteria.md')
    $t.design_information_architecture = Get-Tokens (Join-Path $core 'skills/ux/design-information-architecture.md')
    $t.model_user_journeys = Get-Tokens (Join-Path $core 'skills/ux/model-user-journeys.md')
    $t.model_ui_states = Get-Tokens (Join-Path $core 'skills/ux/model-ui-states-and-transitions.md')
    $t.apply_design_system_patterns = Get-Tokens (Join-Path $core 'skills/ux/apply-design-system-patterns.md')
    $t.write_ux_content = Get-Tokens (Join-Path $core 'skills/ux/write-ux-content.md')
    $t.review_accessibility = Get-Tokens (Join-Path $core 'skills/ux/review-accessibility.md')
    $t.validate_design_system_conformance = Get-Tokens (Join-Path $core 'skills/ux/validate-design-system-conformance.md')
    $t.write_doc = Get-Tokens (Join-Path $core 'skills/workflow/write-documentation.md')

    $t.domain_context = Get-Tokens (Join-Path $core 'skills/shared/domain-context.md')
    $t.resolve_docs = Get-Tokens (Join-Path $core 'skills/shared/resolve-docs-path.md')

    $alwaysLoaded = $t.copilot + $t.claude + $t.workflow + $t.repo + $t.activation
    $domain = if ($DomainActive) { $t.domain_context } else { 0 }
    $resolve = if ($DomainActive) { $t.resolve_docs } else { 0 }

    $ph0 = $t.prompt_writer + $t.product_owner + $t.create_feature_brief + ($domain * 2) + $resolve
    $ph1 = $t.ux_desk_researcher + $t.plan_ux_desk_research + $t.synthesize_ux_research + $domain + $resolve
    $ph2 = $t.ux_requirements_engineer + $t.elicit_ux_requirements + $t.define_ux_acceptance_criteria + $domain + $resolve
    $ph3 = $t.ux_architect + $t.design_information_architecture + $t.model_user_journeys + $domain
    $ph4 = $t.interaction_designer + $t.model_ui_states + $domain
    $ph5 = $t.figma_gui_designer + $t.apply_design_system_patterns + $t.ux_writer + $t.write_ux_content + $domain
    $ph6 = $t.usability_qa + $t.review_accessibility + $t.validate_design_system_conformance + $domain
    $ph7 = $t.doc_writer + $t.write_doc + $domain + $resolve

    $workflowExclAlways = $ph0 + $ph1 + $ph2 + $ph3 + $ph4 + $ph5 + $ph6 + $ph7

    return [ordered]@{
        alwaysLoaded = $alwaysLoaded
        workflowExclAlways = $workflowExclAlways
        workflowInclAlways = $workflowExclAlways + $alwaysLoaded
    }
}

function Show-Delta {
    param([string]$Name, [int]$Before, [int]$After)
    $delta = $After - $Before
    $pct = if ($Before -eq 0) { 0 } else { [math]::Round(($delta / $Before) * 100, 1) }
    $sign = if ($delta -gt 0) { '+' } else { '' }
    Write-Host ("- {0}: {1:N0} -> {2:N0} ({3}{4:N0}; {5}{6}%)" -f $Name, $Before, $After, $sign, $delta, $sign, $pct)
}

$current = [ordered]@{
    timestamp = (Get-Date).ToString('yyyy-MM-dd HH:mm:ss')
    domainNone = Get-Metrics -DomainActive $false
    domainActive = Get-Metrics -DomainActive $true
}

if ($ResetBaseline -or !(Test-Path $BaselinePath)) {
    $dir = Split-Path -Parent $BaselinePath
    if ($dir -and !(Test-Path $dir)) {
        New-Item -ItemType Directory -Path $dir -Force | Out-Null
    }

    $current | ConvertTo-Json -Depth 6 | Set-Content -Path $BaselinePath
    Write-Host "Token benchmark baseline saved."
    Write-Host ("- Baseline file: {0}" -f $BaselinePath)
    Write-Host ("- domain:none incl always-loaded: {0:N0}" -f $current.domainNone.workflowInclAlways)
    Write-Host ("- domain:active incl always-loaded: {0:N0}" -f $current.domainActive.workflowInclAlways)
    Write-Host "Run the same command again after changes to see deltas."
    exit 0
}

$baseline = Get-Content $BaselinePath -Raw | ConvertFrom-Json

Write-Host "Token benchmark delta"
Write-Host ("- Baseline: {0}" -f $baseline.timestamp)
Write-Host ("- Current:  {0}" -f $current.timestamp)

Show-Delta -Name 'Always-loaded' -Before $baseline.domainNone.alwaysLoaded -After $current.domainNone.alwaysLoaded
Show-Delta -Name 'Workflow incl always (domain:none)' -Before $baseline.domainNone.workflowInclAlways -After $current.domainNone.workflowInclAlways
Show-Delta -Name 'Workflow incl always (domain:active)' -Before $baseline.domainActive.workflowInclAlways -After $current.domainActive.workflowInclAlways
