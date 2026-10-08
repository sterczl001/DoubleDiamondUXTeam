#!/usr/bin/env pwsh
<#
.SYNOPSIS
    Measures the estimated token weight of TARS-UX system files for a standard workflow.
    Run before and after optimizations to validate token savings.

.DESCRIPTION
    Calculates three metrics:
    1. Always-Loaded Weight  - files loaded on every conversation turn (system prompt)
    2. Per-Workflow Weight   - total context loaded across all 8 UX phases (all agent + skill loads)
    3. Conditional Weight    - files that could be lazy-loaded (potential savings)

    Token estimation: 1 token ~ 4 bytes (rough GPT/Claude average for English prose/markdown).

.PARAMETER GithubPath
    Path to the .github folder. Defaults to the TARS-UX repo .github folder.

.EXAMPLE
    .\tools\measure-tars-weight.ps1
    .\tools\measure-tars-weight.ps1 -GithubPath C:\repos\tars\.github
#>

param(
    [string]$GithubPath = "$PSScriptRoot\..\github",
    [switch]$DomainActive,
    [switch]$Distributed,
    # Platform profile for always-loaded accounting.
    # cross-platform keeps the current behavior (includes both Copilot + Claude entrypoints).
    [ValidateSet("cross-platform", "vscode", "claude")]
    [string]$Platform = "cross-platform",
    # Broad-context regression ceiling: max tokens for always-loaded files (every turn).
    # Headroom over the current measured baseline; raise only after reviewing for
    # accidental duplication or overly broad applyTo scoping.
    [int]$AlwaysLoadedCeiling = 13000,
    # When set, exit non-zero if the always-loaded total exceeds the ceiling (CI guard).
    [switch]$CheckCeiling
)

$script:ceilingExceeded = $false

# Resolve to absolute path relative to this script
$root = Split-Path $PSScriptRoot -Parent
$ghPath = Join-Path $root ".github"
$corePath = Join-Path $root ".core"
if (!(Test-Path $ghPath)) { Write-Error "Cannot find .github at $ghPath"; exit 1 }
if (!(Test-Path $corePath)) { Write-Error "Cannot find .core at $corePath"; exit 1 }

function Get-FileWeight {
    param([string]$Path)
    if (!(Test-Path $Path)) { return @{ lines = 0; bytes = 0; tokens = 0; exists = $false } }
    $info = Get-Item $Path
    $lines = (Get-Content $Path).Count
    return @{
        lines  = $lines
        bytes  = $info.Length
        tokens = [math]::Round($info.Length / 4)
        exists = $true
    }
}

function Format-Tokens($t) { "{0,8:N0}" -f $t }
function Format-KB($b) { "{0,7:N1} KB" -f ($b / 1KB) }

# -----------------------------------------------------------------------------
# FILE MANIFEST
# -----------------------------------------------------------------------------

$files = @{

    # --- Always loaded (system prompt / session init) ---
    "always_copilot_instructions" = "$ghPath\copilot-instructions.md"
    "always_CLAUDE_md"            = "$root\CLAUDE.md"

    # --- Always loaded (applyTo: "**" instruction files - injected every conversation turn) ---
    "always_inst_workflow"        = "$corePath\instructions\workflow.md"
    "always_inst_repo_rules"      = "$corePath\instructions\repository-rules.md"
    "always_inst_tars_activation" = "$corePath\instructions\tars-activation.md"

    # --- Agent files (loaded per agent mode / role switch) ---
    "agent_product_owner"           = "$corePath\agents\product-owner.agent.md"
    "agent_ux_desk_researcher"      = "$corePath\agents\ux-desk-researcher.agent.md"
    "agent_ux_requirements_engineer" = "$corePath\agents\ux-requirements-engineer.agent.md"
    "agent_ux_architect"            = "$corePath\agents\ux-architect.agent.md"
    "agent_interaction_designer"    = "$corePath\agents\interaction-designer.agent.md"
    "agent_figma_gui_designer"            = "$corePath\agents\figma-gui-designer.agent.md"
    "agent_ux_writer"                = "$corePath\agents\ux-writer.agent.md"
    "agent_usability_qa"            = "$corePath\agents\usability-qa.agent.md"
    "agent_documentation_writer"    = "$corePath\agents\documentation-writer.agent.md"
    "agent_maintainer"              = "$corePath\agents\maintainer.agent.md"
    "agent_prompt_writer"           = "$corePath\agents\prompt-writer.agent.md"
    "agent_system_optimizer"        = "$corePath\agents\agent-system-optimizer.agent.md"
    "agent_orchestration"           = "$corePath\agents\orchestration.agent.md"

    # --- Core instruction files (loaded per phase / agent) ---
    # Note: workflow.md, repository-rules.md, and tars-activation.md are applyTo:"**" files
    # and are now tracked under always_inst_* keys above. Only coding-guidelines.md remains
    # here as it has a scoped applyTo pattern (*.cs, *.ts, etc.) and is NOT always-loaded.
    "inst_coding_guidelines"      = "$corePath\instructions\coding-guidelines.md"

    # --- Shared skills (loaded on every domain context load, ALL 14 agents) ---
    "skill_domain_context"        = "$corePath\skills\shared\domain-context.md"

    # --- Shared skills (loaded by 5 doc-producing agents per save) ---
    "skill_resolve_docs_path"     = "$corePath\skills\shared\resolve-docs-path.md"

    # --- Critical-path workflow skills (loaded once per phase) ---
    "skill_create_feature_brief"   = "$corePath\skills\workflow\create-feature-brief.md"
    "skill_plan_ux_desk_research"  = "$corePath\skills\ux\plan-ux-desk-research.md"
    "skill_synthesize_ux_research" = "$corePath\skills\ux\synthesize-ux-research.md"
    "skill_elicit_ux_requirements" = "$corePath\skills\ux\elicit-ux-requirements.md"
    "skill_define_ux_acceptance_criteria" = "$corePath\skills\ux\define-ux-acceptance-criteria.md"
    "skill_design_information_architecture" = "$corePath\skills\ux\design-information-architecture.md"
    "skill_model_user_journeys"    = "$corePath\skills\ux\model-user-journeys.md"
    "skill_model_ui_states"        = "$corePath\skills\ux\model-ui-states-and-transitions.md"
    "skill_apply_design_system_patterns" = "$corePath\skills\ux\apply-design-system-patterns.md"
    "skill_write_ux_content"       = "$corePath\skills\ux\write-ux-content.md"
    "skill_review_accessibility"   = "$corePath\skills\ux\review-accessibility.md"
    "skill_validate_design_system_conformance" = "$corePath\skills\ux\validate-design-system-conformance.md"
    "skill_write_documentation"    = "$corePath\skills\workflow\write-documentation.md"

    # --- Templates ---
    "templates"                   = "$corePath\templates\templates.md"

    # --- CLI bootstrap (loaded in CLI mode) ---
    "tars_cli"                    = "$ghPath\TARS-UX-CLI.md"
}

# -----------------------------------------------------------------------------
# MEASURE
# -----------------------------------------------------------------------------

$weights = @{}
foreach ($key in $files.Keys) {
    $weights[$key] = Get-FileWeight $files[$key]
}

# -----------------------------------------------------------------------------
# REPORT
# -----------------------------------------------------------------------------

$domainLoad = $DomainActive.IsPresent
$docsLoad = $Distributed.IsPresent -or $domainLoad
$domainTokens = if ($domainLoad) { $weights["skill_domain_context"].tokens } else { 0 }
$resolveTokens = if ($docsLoad) { $weights["skill_resolve_docs_path"].tokens } else { 0 }

$sep = "-" * 78

Write-Host ""
Write-Host "TARS-UX Token Weight Report - $(Get-Date -Format 'yyyy-MM-dd HH:mm')"
Write-Host $sep
Write-Host ("Mode: platform={0}" -f $Platform)

# 1. Always-loaded (every turn)
Write-Host ""
Write-Host "1. ALWAYS-LOADED FILES (every conversation turn)"
Write-Host $sep
$alwaysTotal = 0
$alwaysKeys = @($weights.Keys | Where-Object { $_ -like "always_*" })
if ($Platform -eq "vscode") {
    # VS Code chat does not load Claude bootstrap docs.
    $alwaysKeys = @($alwaysKeys | Where-Object { $_ -ne "always_CLAUDE_md" })
} elseif ($Platform -eq "claude") {
    # Claude Code does not load Copilot bootstrap docs.
    $alwaysKeys = @($alwaysKeys | Where-Object { $_ -ne "always_copilot_instructions" })
}

foreach ($key in ($alwaysKeys | Sort-Object)) {
    $w = $weights[$key]
    $name = $files[$key] | Split-Path -Leaf
    $status = if ($w.exists) { "" } else { " [MISSING]" }
    Write-Host ("  {0,-40} {1}  {2,5} lines  ~{3} tokens{4}" -f $name, (Format-KB $w.bytes), $w.lines, (Format-Tokens $w.tokens), $status)
    $alwaysTotal += $w.tokens
}
Write-Host ("  {0,-40} {1,17} ~{2} tokens  <- loaded every turn" -f "SUBTOTAL", "", (Format-Tokens $alwaysTotal))

# Broad-context ceiling regression guard
$script:ceilingExceeded = ($alwaysTotal -gt $AlwaysLoadedCeiling)
$ceilingStatus = if ($script:ceilingExceeded) { "EXCEEDED" } else { "OK" }
$ceilingColor = if ($script:ceilingExceeded) { "Red" } else { "Green" }
Write-Host ("  {0,-40} {1,17} ceiling ~{2} tokens  [{3}]" -f "BROAD-CONTEXT CEILING", "", (Format-Tokens $AlwaysLoadedCeiling), $ceilingStatus) -ForegroundColor $ceilingColor

# 2. Per-workflow breakdown
Write-Host ""
Write-Host "2. PER-WORKFLOW LOADS (full 8-phase UX workflow)"
Write-Host $sep
Write-Host ("  Assumptions: domain={0}, docs={1}" -f ($(if ($domainLoad) { 'active' } else { 'none' }), $(if ($Distributed.IsPresent) { 'distributed' } else { 'centralized' })))
Write-Host ""

# Phase 0: Feature Brief
Write-Host "  Phase 0 - Feature Brief (Prompt Writer + Product Owner)"
$ph0 = $weights["agent_prompt_writer"].tokens + $weights["agent_product_owner"].tokens + $weights["skill_create_feature_brief"].tokens
Write-Host ("    prompt-writer.agent.md          ~{0} tokens" -f (Format-Tokens $weights["agent_prompt_writer"].tokens))
Write-Host ("    product-owner.agent.md          ~{0} tokens" -f (Format-Tokens $weights["agent_product_owner"].tokens))
Write-Host ("    create-feature-brief.md         ~{0} tokens" -f (Format-Tokens $weights["skill_create_feature_brief"].tokens))
Write-Host ("    domain-context.md x 2 loads     ~{0} tokens" -f (Format-Tokens ($domainTokens * 2)))
Write-Host ("    resolve-docs-path.md x 1 load   ~{0} tokens" -f (Format-Tokens $resolveTokens))
$ph0 += ($domainTokens * 2) + $resolveTokens
Write-Host ("    PHASE 0 SUBTOTAL ~{0} tokens" -f (Format-Tokens $ph0))

Write-Host ""
Write-Host "  Phase 1 - Desk Research (UX Desk Researcher)"
$ph1 = $weights["agent_ux_desk_researcher"].tokens + $weights["skill_plan_ux_desk_research"].tokens + $weights["skill_synthesize_ux_research"].tokens + $domainTokens + $resolveTokens
Write-Host ("    ux-desk-researcher.agent.md     ~{0} tokens" -f (Format-Tokens $weights["agent_ux_desk_researcher"].tokens))
Write-Host ("    plan-ux-desk-research.md        ~{0} tokens" -f (Format-Tokens $weights["skill_plan_ux_desk_research"].tokens))
Write-Host ("    synthesize-ux-research.md       ~{0} tokens" -f (Format-Tokens $weights["skill_synthesize_ux_research"].tokens))
Write-Host ("    domain-context.md               ~{0} tokens" -f (Format-Tokens $domainTokens))
Write-Host ("    resolve-docs-path.md            ~{0} tokens" -f (Format-Tokens $resolveTokens))
Write-Host ("    PHASE 1 SUBTOTAL ~{0} tokens" -f (Format-Tokens $ph1))

Write-Host ""
Write-Host "  Phase 2 - UX Requirements (UX Requirements Engineer)"
$ph2 = $weights["agent_ux_requirements_engineer"].tokens + $weights["skill_elicit_ux_requirements"].tokens + $weights["skill_define_ux_acceptance_criteria"].tokens + $domainTokens + $resolveTokens
Write-Host ("    ux-requirements-engineer.agent.md ~{0} tokens" -f (Format-Tokens $weights["agent_ux_requirements_engineer"].tokens))
Write-Host ("    elicit-ux-requirements.md       ~{0} tokens" -f (Format-Tokens $weights["skill_elicit_ux_requirements"].tokens))
Write-Host ("    define-ux-acceptance-criteria.md ~{0} tokens" -f (Format-Tokens $weights["skill_define_ux_acceptance_criteria"].tokens))
Write-Host ("    domain-context.md               ~{0} tokens" -f (Format-Tokens $domainTokens))
Write-Host ("    resolve-docs-path.md            ~{0} tokens" -f (Format-Tokens $resolveTokens))
Write-Host ("    PHASE 2 SUBTOTAL ~{0} tokens" -f (Format-Tokens $ph2))

Write-Host ""
Write-Host "  Phase 3 - UX Architecture (UX Architect)"
$ph3 = $weights["agent_ux_architect"].tokens + $weights["skill_design_information_architecture"].tokens + $weights["skill_model_user_journeys"].tokens + $domainTokens + $resolveTokens
Write-Host ("    ux-architect.agent.md           ~{0} tokens" -f (Format-Tokens $weights["agent_ux_architect"].tokens))
Write-Host ("    design-information-architecture.md ~{0} tokens" -f (Format-Tokens $weights["skill_design_information_architecture"].tokens))
Write-Host ("    model-user-journeys.md          ~{0} tokens" -f (Format-Tokens $weights["skill_model_user_journeys"].tokens))
Write-Host ("    domain-context.md               ~{0} tokens" -f (Format-Tokens $domainTokens))
Write-Host ("    resolve-docs-path.md (ADR)      ~{0} tokens" -f (Format-Tokens $resolveTokens))
Write-Host ("    PHASE 3 SUBTOTAL ~{0} tokens" -f (Format-Tokens $ph3))

Write-Host ""
Write-Host "  Phase 4 - Interaction Design (Interaction Designer)"
$ph4 = $weights["agent_interaction_designer"].tokens + $weights["skill_model_ui_states"].tokens + $domainTokens
Write-Host ("    interaction-designer.agent.md   ~{0} tokens" -f (Format-Tokens $weights["agent_interaction_designer"].tokens))
Write-Host ("    model-ui-states-and-transitions.md ~{0} tokens" -f (Format-Tokens $weights["skill_model_ui_states"].tokens))
Write-Host ("    domain-context.md               ~{0} tokens" -f (Format-Tokens $domainTokens))
Write-Host ("    PHASE 4 SUBTOTAL ~{0} tokens" -f (Format-Tokens $ph4))

Write-Host ""
Write-Host "  Phase 5 - GUI Design + Content (Figma-GUI Designer + UX Writer)"
$ph5 = $weights["agent_figma_gui_designer"].tokens + $weights["skill_apply_design_system_patterns"].tokens + $weights["agent_ux_writer"].tokens + $weights["skill_write_ux_content"].tokens + $domainTokens
Write-Host ("    figma-gui-designer.agent.md           ~{0} tokens" -f (Format-Tokens $weights["agent_figma_gui_designer"].tokens))
Write-Host ("    apply-design-system-patterns.md ~{0} tokens" -f (Format-Tokens $weights["skill_apply_design_system_patterns"].tokens))
Write-Host ("    ux-writer.agent.md              ~{0} tokens" -f (Format-Tokens $weights["agent_ux_writer"].tokens))
Write-Host ("    write-ux-content.md             ~{0} tokens" -f (Format-Tokens $weights["skill_write_ux_content"].tokens))
Write-Host ("    domain-context.md               ~{0} tokens" -f (Format-Tokens $domainTokens))
Write-Host ("    PHASE 5 SUBTOTAL ~{0} tokens" -f (Format-Tokens $ph5))

Write-Host ""
Write-Host "  Phase 6 - Usability QA (Usability QA)"
$ph6 = $weights["agent_usability_qa"].tokens + $weights["skill_review_accessibility"].tokens + $weights["skill_validate_design_system_conformance"].tokens + $domainTokens
Write-Host ("    usability-qa.agent.md           ~{0} tokens" -f (Format-Tokens $weights["agent_usability_qa"].tokens))
Write-Host ("    review-accessibility.md         ~{0} tokens" -f (Format-Tokens $weights["skill_review_accessibility"].tokens))
Write-Host ("    validate-design-system-conformance.md ~{0} tokens" -f (Format-Tokens $weights["skill_validate_design_system_conformance"].tokens))
Write-Host ("    domain-context.md               ~{0} tokens" -f (Format-Tokens $domainTokens))
Write-Host ("    PHASE 6 SUBTOTAL ~{0} tokens" -f (Format-Tokens $ph6))

Write-Host ""
Write-Host "  Phase 7 - Documentation (Documentation Writer)"
$ph7 = $weights["agent_documentation_writer"].tokens + $weights["skill_write_documentation"].tokens + $domainTokens + $resolveTokens
Write-Host ("    documentation-writer.agent.md   ~{0} tokens" -f (Format-Tokens $weights["agent_documentation_writer"].tokens))
Write-Host ("    write-documentation.md          ~{0} tokens" -f (Format-Tokens $weights["skill_write_documentation"].tokens))
Write-Host ("    domain-context.md               ~{0} tokens" -f (Format-Tokens $domainTokens))
Write-Host ("    resolve-docs-path.md            ~{0} tokens" -f (Format-Tokens $resolveTokens))
Write-Host ("    PHASE 7 SUBTOTAL ~{0} tokens" -f (Format-Tokens $ph7))

$workflowTotal = $ph0 + $ph1 + $ph2 + $ph3 + $ph4 + $ph5 + $ph6 + $ph7
Write-Host ""
Write-Host ("  FULL WORKFLOW TOTAL (excl. always-loaded) ~{0} tokens" -f (Format-Tokens $workflowTotal))
Write-Host ("  FULL WORKFLOW TOTAL (incl. always-loaded) ~{0} tokens" -f (Format-Tokens ($workflowTotal + $alwaysTotal)))

# 3. Conditional weight breakdown (optimization targets)
Write-Host ""
Write-Host "3. CONDITIONAL LOADS - OPTIMIZATION TARGETS"
Write-Host $sep

$resolveTotal = $weights["skill_resolve_docs_path"].tokens * 5  # 5 doc-producing agents load it
$domainTotal  = $weights["skill_domain_context"].tokens * 14    # 14 agents can load it per full workflow
$cliWeight    = 0
foreach ($key in ($weights.Keys | Where-Object { $_ -like "agent_*" })) {
    $cliWeight += [math]::Round($weights[$key].tokens * 0.20)  # ~20% = CLI sections
}

Write-Host ("  resolve-docs-path.md (5 loads/workflow)  ~{0} tokens  [lazy-loadable: save ~{1}T if centralized]" -f (Format-Tokens $resolveTotal), (Format-Tokens ([math]::Round($resolveTotal * 0.95))))
Write-Host ("  domain-context.md (11 loads/workflow)    ~{0} tokens  [conditional: save ~{1}T if domain:none]" -f (Format-Tokens ($weights["skill_domain_context"].tokens * 14)), (Format-Tokens ($weights["skill_domain_context"].tokens * 14)))
Write-Host ("  CLI sections in agent files (~20% bloat)  ~{0} tokens  [mode-gated: save ~{1}T in VS Code mode]" -f (Format-Tokens $cliWeight), (Format-Tokens $cliWeight))

$totalConditional = $resolveTotal + ($weights["skill_domain_context"].tokens * 14) + $cliWeight
$pctOfWorkflow = [math]::Round($totalConditional / $workflowTotal * 100)
Write-Host ""
Write-Host ("  TOTAL CONDITIONAL OVERHEAD: ~{0} tokens = {1}% of full-workflow load" -f (Format-Tokens $totalConditional), $pctOfWorkflow)
Write-Host ("  WAVE 1 TARGET SAVING (95% of resolve-docs + 100% of domain): ~{0} tokens" -f (Format-Tokens ([math]::Round($resolveTotal * 0.95 + $weights["skill_domain_context"].tokens * 14))))

# 4. Top 10 heaviest files
Write-Host ""
Write-Host "4. HEAVIEST FILES (top 10 by estimated token count)"
Write-Host $sep
$weights.GetEnumerator() | Where-Object { $_.Value.exists } | Sort-Object { $_.Value.tokens } -Descending | Select-Object -First 10 | ForEach-Object {
    $name = $files[$_.Key] | Split-Path -Leaf
    Write-Host ("  {0,-45} {1,5} lines  ~{2} tokens" -f $name, $_.Value.lines, (Format-Tokens $_.Value.tokens))
}

Write-Host ""
Write-Host $sep
Write-Host "Run this script before and after applying optimizations to validate savings."
Write-Host ("Current measured full-workflow total (incl. always-loaded): ~{0} tokens" -f (Format-Tokens ($workflowTotal + $alwaysTotal)))
Write-Host "Use simulate-tars-workflow.ps1 for scenario-based before/after comparisons."
Write-Host $sep
Write-Host ""

if ($CheckCeiling -and $script:ceilingExceeded) {
    Write-Host ("BROAD-CONTEXT CEILING EXCEEDED: always-loaded ~{0} tokens > ceiling {1} tokens" -f (Format-Tokens $alwaysTotal), (Format-Tokens $AlwaysLoadedCeiling)) -ForegroundColor Red
    exit 1
}
