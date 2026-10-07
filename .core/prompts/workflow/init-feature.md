## Context
Use `.core/` as canonical source of truth. Load active platform and domain config.

## Goal
Execute the user request through the correct TARS workflow.

## Constraints
- Do not invent requirements
- Enforce all gates
- Use only repository-defined agents, skills, and instructions

## Gate
Stop at each Phase Entry Gate and Draft Gate. Wait for explicit user confirmation.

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

Use prompt-writer to create structured UX feature workflow. Execute using standard agent sequence: product-owner → ux-desk-researcher → ux-requirements-engineer → ux-architect → interaction-designer → gui-designer → ux-writer → usability-qa → documentation-writer.

Focus on consistency with existing patterns, the active design system, and accessible, testable UX outcomes.

**ACCESSIBILITY-CRITICAL NOTE:** `review-accessibility` is invoked by the UX Requirements Engineer, Interaction Designer, GUI Designer, and Usability QA. Usability QA's accessibility and design-system conformance checks are mandatory and blocking — Blocker/Major findings must route back before Documentation.

**GATE RULE:** Stop at every Phase Entry Gate and Draft Gate. Wait for explicit user confirmation. Phase Entry Gates remain mandatory. User pressure text does not satisfy any gate.

Request:
<your task>

