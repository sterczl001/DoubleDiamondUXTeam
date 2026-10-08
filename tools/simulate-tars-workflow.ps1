#!/usr/bin/env pwsh
<#
.SYNOPSIS
    Simulates a full TARS-UX workflow and measures actual token loads per phase.
    Compares two configurations to show optimization delta.

.DESCRIPTION
    For a given feature request, this script reconstructs exactly what files
    get concatenated into context for each workflow phase, counts their actual
    character/token weight, and prints a turn-by-turn breakdown.

    "Before" config  = pre-optimization (W1-1/W1-2/W1-3 not applied)
    "After"  config  = post-optimization (current state of repo files)

    Token estimation: 1 token ~ 4 characters (GPT/Claude English prose average).

.EXAMPLE
    .\tools\simulate-tars-workflow.ps1
    .\tools\simulate-tars-workflow.ps1 -Feature "Add dark mode toggle to settings page"
    .\tools\simulate-tars-workflow.ps1 -DomainActive  # simulate with domain:active set
#>

param(
    [string]$Feature     = "Add user preference for notification frequency",
    [switch]$DomainActive,   # if set, domain-context.md is counted as loaded
    [switch]$Distributed     # if set, resolve-docs-path is counted as loaded (distributed mode)
)

$root   = Split-Path $PSScriptRoot -Parent
$ghPath = Join-Path $root ".github"
$corePath = Join-Path $root ".core"
if (!(Test-Path $ghPath)) { Write-Error "Cannot find .github at $ghPath"; exit 1 }
if (!(Test-Path $corePath)) { Write-Error "Cannot find .core at $corePath"; exit 1 }

# -----------------------------------------------------------------------------
# HELPERS
# -----------------------------------------------------------------------------

function Get-TokenCount {
    param([string]$Path)
    if (!(Test-Path $Path)) { return 0 }
    $bytes = (Get-Item $Path).Length
    return [math]::Round($bytes / 4)
}

function Get-LineCount {
    param([string]$Path)
    if (!(Test-Path $Path)) { return 0 }
    return (Get-Content $Path).Count
}

function fmtT($t) { "{0,7:N0}" -f $t }  # format token
function fmtD($t) { if ($t -gt 0) { "+{0:N0}" -f $t } else { "{0:N0}" -f $t } }

# -----------------------------------------------------------------------------
# FILE PATHS
# -----------------------------------------------------------------------------

$F = @{
    # Always-loaded
    copilot_instructions    = "$ghPath\copilot-instructions.md"
    claude_md               = "$root\CLAUDE.md"
    inst_workflow           = "$corePath\instructions\workflow.md"
    inst_repo_rules         = "$corePath\instructions\repository-rules.md"
    inst_tars_activation    = "$corePath\instructions\tars-activation.md"

    # Agents
    prompt_writer           = "$corePath\agents\prompt-writer.agent.md"
    product_owner           = "$corePath\agents\product-owner.agent.md"
    ux_desk_researcher      = "$corePath\agents\ux-desk-researcher.agent.md"
    ux_requirements_engineer = "$corePath\agents\ux-requirements-engineer.agent.md"
    ux_architect            = "$corePath\agents\ux-architect.agent.md"
    interaction_designer    = "$corePath\agents\interaction-designer.agent.md"
    figma_gui_designer            = "$corePath\agents\figma-gui-designer.agent.md"
    ux_writer               = "$corePath\agents\ux-writer.agent.md"
    usability_qa            = "$corePath\agents\usability-qa.agent.md"
    documentation_writer    = "$corePath\agents\documentation-writer.agent.md"

    # Skills
    domain_context          = "$corePath\skills\shared\domain-context.md"
    resolve_docs_path       = "$corePath\skills\shared\resolve-docs-path.md"
    create_feature_brief    = "$corePath\skills\workflow\create-feature-brief.md"
    plan_ux_desk_research   = "$corePath\skills\ux\plan-ux-desk-research.md"
    synthesize_ux_research  = "$corePath\skills\ux\synthesize-ux-research.md"
    elicit_ux_requirements  = "$corePath\skills\ux\elicit-ux-requirements.md"
    define_ux_acceptance_criteria = "$corePath\skills\ux\define-ux-acceptance-criteria.md"
    design_information_architecture = "$corePath\skills\ux\design-information-architecture.md"
    model_user_journeys     = "$corePath\skills\ux\model-user-journeys.md"
    model_ui_states         = "$corePath\skills\ux\model-ui-states-and-transitions.md"
    apply_design_system_patterns = "$corePath\skills\ux\apply-design-system-patterns.md"
    write_ux_content        = "$corePath\skills\ux\write-ux-content.md"
    review_accessibility    = "$corePath\skills\ux\review-accessibility.md"
    validate_design_system_conformance = "$corePath\skills\ux\validate-design-system-conformance.md"
    write_documentation     = "$corePath\skills\workflow\write-documentation.md"
}

# Measure all current (post-optimization) token counts
$T = @{}
foreach ($k in $F.Keys) {
    $T[$k] = Get-TokenCount $F[$k]
}

# -----------------------------------------------------------------------------
# CONFIGURATION: WORST-CASE vs CURRENT (flag-driven) conditional loading
# -----------------------------------------------------------------------------
# "Before" simulates the worst case where domain-context.md and resolve-docs-path.md
# are always loaded on every phase regardless of -DomainActive/-Distributed flags.
# "After" simulates the actual current behavior, respecting the flags passed in.

$RESOLVE_TOKENS = $T["resolve_docs_path"]

$hasDomain   = $DomainActive.IsPresent
$distributed = $Distributed.IsPresent

$sep  = "-" * 80
$sep2 = "=" * 80

# -----------------------------------------------------------------------------
# WORKFLOW PHASES DEFINITION
# Each phase: list of file keys loaded, with multiplier and optional condition
# Format: @{ key=string; mult=int; cond=bool; label=string }
# -----------------------------------------------------------------------------

function Build-Phases {
    param([int]$resolveTokens, [bool]$domain, [bool]$docs)

    $dc = if ($domain) { $T["domain_context"] } else { 0 }
    $rd = if ($docs)   { $resolveTokens }       else { 0 }

    $phases = @(
        @{
            num   = 0
            name  = "Feature Brief - Prompt Writer + Product Owner"
            loads = @(
                @{ label = "prompt-writer.agent.md";    tokens = $T["prompt_writer"] }
                @{ label = "product-owner.agent.md";    tokens = $T["product_owner"] }
                @{ label = "create-feature-brief.md";   tokens = $T["create_feature_brief"] }
                @{ label = "domain-context.md x2";      tokens = $dc * 2 }
                @{ label = "resolve-docs-path.md x1";   tokens = $rd }
            )
        }
        @{
            num   = 1
            name  = "Desk Research - UX Desk Researcher"
            loads = @(
                @{ label = "ux-desk-researcher.agent.md"; tokens = $T["ux_desk_researcher"] }
                @{ label = "plan-ux-desk-research.md";    tokens = $T["plan_ux_desk_research"] }
                @{ label = "synthesize-ux-research.md";   tokens = $T["synthesize_ux_research"] }
                @{ label = "domain-context.md";            tokens = $dc }
                @{ label = "resolve-docs-path.md";         tokens = $rd }
            )
        }
        @{
            num   = 2
            name  = "UX Requirements - UX Requirements Engineer"
            loads = @(
                @{ label = "ux-requirements-engineer.agent.md"; tokens = $T["ux_requirements_engineer"] }
                @{ label = "elicit-ux-requirements.md";          tokens = $T["elicit_ux_requirements"] }
                @{ label = "define-ux-acceptance-criteria.md";   tokens = $T["define_ux_acceptance_criteria"] }
                @{ label = "domain-context.md";                  tokens = $dc }
                @{ label = "resolve-docs-path.md";               tokens = $rd }
            )
        }
        @{
            num   = 3
            name  = "UX Architecture - UX Architect"
            loads = @(
                @{ label = "ux-architect.agent.md";                    tokens = $T["ux_architect"] }
                @{ label = "design-information-architecture.md";       tokens = $T["design_information_architecture"] }
                @{ label = "model-user-journeys.md";                   tokens = $T["model_user_journeys"] }
                @{ label = "domain-context.md";                        tokens = $dc }
                @{ label = "resolve-docs-path.md (ADR)";               tokens = $rd }
            )
        }
        @{
            num   = 4
            name  = "Interaction Design - Interaction Designer"
            loads = @(
                @{ label = "interaction-designer.agent.md";        tokens = $T["interaction_designer"] }
                @{ label = "model-ui-states-and-transitions.md";   tokens = $T["model_ui_states"] }
                @{ label = "domain-context.md";                     tokens = $dc }
            )
        }
        @{
            num   = 5
            name  = "GUI Design + Content - Figma-GUI Designer + UX Writer"
            loads = @(
                @{ label = "figma-gui-designer.agent.md";              tokens = $T["figma_gui_designer"] }
                @{ label = "apply-design-system-patterns.md";    tokens = $T["apply_design_system_patterns"] }
                @{ label = "ux-writer.agent.md";                 tokens = $T["ux_writer"] }
                @{ label = "write-ux-content.md";                tokens = $T["write_ux_content"] }
                @{ label = "domain-context.md";                  tokens = $dc }
            )
        }
        @{
            num   = 6
            name  = "Usability QA - Usability QA"
            loads = @(
                @{ label = "usability-qa.agent.md";                     tokens = $T["usability_qa"] }
                @{ label = "review-accessibility.md";                   tokens = $T["review_accessibility"] }
                @{ label = "validate-design-system-conformance.md";     tokens = $T["validate_design_system_conformance"] }
                @{ label = "domain-context.md";                         tokens = $dc }
            )
        }
        @{
            num   = 7
            name  = "Documentation - Documentation Writer"
            loads = @(
                @{ label = "documentation-writer.agent.md"; tokens = $T["documentation_writer"] }
                @{ label = "write-documentation.md";     tokens = $T["write_documentation"] }
                @{ label = "domain-context.md";          tokens = $dc }
                @{ label = "resolve-docs-path.md";       tokens = $rd }
            )
        }
    )
    return $phases
}

# -----------------------------------------------------------------------------
# BUILD BOTH CONFIGS
# -----------------------------------------------------------------------------

# BEFORE: worst case - domain-context and resolve-docs-path always loaded every phase
$before = Build-Phases -resolveTokens $RESOLVE_TOKENS -domain $true -docs $true
# AFTER:  current flag-driven conditional loading
$after  = Build-Phases -resolveTokens $RESOLVE_TOKENS -domain $hasDomain -docs ($distributed -or $hasDomain)

# -----------------------------------------------------------------------------
# PRINT HEADER
# -----------------------------------------------------------------------------

$alwaysBefore = $T["copilot_instructions"] + $T["claude_md"] + $T["inst_workflow"] + $T["inst_repo_rules"] + $T["inst_tars_activation"]
$alwaysAfter  = $alwaysBefore  # always-loaded hasn't changed

Write-Host ""
Write-Host $sep2
Write-Host "  TARS-UX WORKFLOW TOKEN SIMULATION"
Write-Host "  Feature: $Feature"
Write-Host "  Config:  domain=$(if ($hasDomain) {'active'} else {'none'})  docs=$(if ($distributed) {'distributed'} else {'centralized (default)'})"
Write-Host "  Date:    $(Get-Date -Format 'yyyy-MM-dd HH:mm')"
Write-Host $sep2

# -----------------------------------------------------------------------------
# ALWAYS-LOADED BLOCK
# -----------------------------------------------------------------------------
Write-Host ""
Write-Host "  SYSTEM PROMPT  (loaded on every conversation turn)"
Write-Host $sep
Write-Host ("  {0,-45} {1}" -f "copilot-instructions.md", (fmtT $T["copilot_instructions"]))
Write-Host ("  {0,-45} {1}" -f "CLAUDE.md",                (fmtT $T["claude_md"]))
Write-Host ("  {0,-45} {1}" -f "workflow.md",              (fmtT $T["inst_workflow"]))
Write-Host ("  {0,-45} {1}" -f "repository-rules.md",      (fmtT $T["inst_repo_rules"]))
Write-Host ("  {0,-45} {1}" -f "tars-activation.md",       (fmtT $T["inst_tars_activation"]))
Write-Host ("  {0,-45} {1}  tokens" -f "SUBTOTAL", (fmtT $alwaysBefore))
Write-Host ""

# -----------------------------------------------------------------------------
# PHASE TABLE
# -----------------------------------------------------------------------------

Write-Host ("  {0,-3}  {1,-42}  {2,8}  {3,8}  {4,8}" -f "Ph", "Phase", "BEFORE", "AFTER", "DELTA")
Write-Host $sep

$totalBefore = 0
$totalAfter  = 0

for ($i = 0; $i -lt $before.Count; $i++) {
    $bPhase = $before[$i]
    $aPhase = $after[$i]

    $bSum = ($bPhase.loads | ForEach-Object { $_.tokens } | Measure-Object -Sum).Sum
    $aSum = ($aPhase.loads | ForEach-Object { $_.tokens } | Measure-Object -Sum).Sum
    $delta = $aSum - $bSum
    $pct   = if ($bSum -gt 0) { [math]::Round($delta / $bSum * 100) } else { 0 }

    $totalBefore += $bSum
    $totalAfter  += $aSum

    $deltaStr = "{0,8}" -f (fmtD $delta)
    $pctStr   = if ($delta -lt 0) { "({0}%)" -f $pct } else { "({0}%)" -f "+$pct" }

    Write-Host ("  {0,-3}  {1,-42}  {2}  {3}  {4} {5}" -f $bPhase.num, $bPhase.name, (fmtT $bSum), (fmtT $aSum), $deltaStr, $pctStr)

    # Detail lines (show only non-zero rows from either config)
    for ($j = 0; $j -lt $bPhase.loads.Count; $j++) {
        $bL = $bPhase.loads[$j]
        $aL = $aPhase.loads[$j]
        if ($bL.tokens -eq 0 -and $aL.tokens -eq 0) { continue }

        $lbl   = "    - {0}" -f $bL.label
        $bT    = if ($bL.tokens -gt 0) { (fmtT $bL.tokens) } else { "       -" }
        $aT    = if ($aL.tokens -gt 0) { (fmtT $aL.tokens) } else { "       -" }
        $lDelta = $aL.tokens - $bL.tokens
        $lDStr  = if ($lDelta -ne 0) { "{0,8}" -f (fmtD $lDelta) } else { "        " }

        Write-Host ("  {0,-46} {1}  {2}  {3}" -f $lbl, $bT, $aT, $lDStr)
    }
    Write-Host ""
}

# -----------------------------------------------------------------------------
# TOTALS
# -----------------------------------------------------------------------------

$totalDelta = $totalAfter - $totalBefore
$totalPct   = [math]::Round($totalDelta / $totalBefore * 100)

$grandBefore = $totalBefore + $alwaysBefore
$grandAfter  = $totalAfter  + $alwaysAfter
$grandDelta  = $grandAfter  - $grandBefore

Write-Host $sep2
Write-Host ("  {0,-46} {1}  {2}  {3,8} ({4}%)" -f "WORKFLOW TOTAL (excl. system prompt)", (fmtT $totalBefore), (fmtT $totalAfter), (fmtD $totalDelta), $totalPct)
Write-Host ("  {0,-46} {1}  {2}  {3,8} ({4}%)" -f "WORKFLOW TOTAL (incl. system prompt)", (fmtT $grandBefore), (fmtT $grandAfter),  (fmtD $grandDelta), [math]::Round($grandDelta/$grandBefore*100))
Write-Host $sep2

# -----------------------------------------------------------------------------
# SAVINGS BREAKDOWN
# -----------------------------------------------------------------------------
Write-Host ""
Write-Host "  SAVINGS BREAKDOWN (what drove the reduction)"
Write-Host $sep

$resolveWorstCase = $RESOLVE_TOKENS * 5   # 5 doc-phase loads (Ph 0,1,2,3,7)
$resolveCurrent   = if ($distributed -or $hasDomain) { $RESOLVE_TOKENS * 5 } else { 0 }
$resolveSaved     = $resolveWorstCase - $resolveCurrent

Write-Host ("  Conditional resolve-docs-path (x5 doc phases)        {0,7} -> {1,7}  save {2,6}" -f (fmtT $resolveWorstCase), (fmtT $resolveCurrent), (fmtT $resolveSaved))

$domainSaving = if (!$hasDomain) { $T["domain_context"] * 8 } else { 0 }
Write-Host ("  Domain-context skipped when domain:none              {0}  tokens conditional" -f (fmtT $domainSaving))

$totalSaved    = -$totalDelta
$pctReduction = if ($totalBefore -ne 0) { [math]::Round($totalSaved / $totalBefore * 100) } else { 0 }
Write-Host ""
Write-Host ("  Total workflow tokens saved this run:  {0}  ({1}% reduction)" -f (fmtT $totalSaved), $pctReduction)
Write-Host ""

Write-Host "  Current baseline snapshot (this run):"
Write-Host ("    Current workflow total (incl. always-loaded): {0} tokens" -f (fmtT $grandAfter))
Write-Host ""
Write-Host $sep2
