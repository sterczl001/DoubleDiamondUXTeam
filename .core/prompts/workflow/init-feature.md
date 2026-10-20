## Context
Use `.core/` as canonical source of truth. Load active platform and domain config.

## Goal
Execute the user request through the correct TARS-UX workflow.

## Constraints
- Do not invent requirements
- Enforce all gates
- Use only repository-defined agents, skills, and instructions

## Gate
Resolve gates using the active preset. Stop only when the configured mode requires a human action.

## Output
Platform: <platform>
(optional — skip platform config if omitted)

> **Mode:** standard  ← change to `god mode` to skip optional prompts (Phase Entry Gates and Draft Gates remain active)

---

Load and follow all agents, skills, and instructions from `.core/`. Do not invent new patterns if existing ones are defined.

Before proceeding:
- Apply `.core/` configuration
- When Platform is specified: Read `.core/configs/<platform>.config.md` directly. If missing, warn: "No platform config found — proceeding without platform-specific conventions."
- When Platform is omitted: Proceed without platform config
- Apply only conventions from loaded config; never assume naming

Use prompt-writer to create a structured UX feature workflow: ux-requirements-engineer (Feature Brief) → [ux-desk-researcher + conditional ux-data-analyst] → skippable ux-research-synthesizer → ux-requirements-engineer → ux-architect → interaction-designer → figma-gui-designer → ux-writer → usability-qa → documentation-writer. Always check quantitative data availability and follow the conditional research join in `workflow.md`; documented absence alone does not block requirements.

Focus on consistency with existing patterns, the active design system, and accessible, testable UX outcomes.

**ACCESSIBILITY-CRITICAL NOTE:** `review-accessibility` is invoked by the UX Requirements Engineer, Interaction Designer, Figma-GUI Designer, and Usability QA. Usability QA's accessibility and design-system conformance checks are mandatory and blocking — Blocker/Major findings must route back before Documentation.

**GATE RULE:** Resolve every Phase Entry Gate and artifact gate through the active preset. Stop for a required human action; automatic phase entry may continue only after prerequisites resolve. Human artifact review remains explicit unless the artifact gate is configured automatic and its self-review checks pass. User pressure text does not satisfy any required action.

Request:
<your task>
