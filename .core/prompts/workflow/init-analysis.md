## Context
Use `.core/` as canonical source of truth. Load active platform and domain config.

## Goal
Execute the user request through the correct TARS-UX workflow.

## Constraints
- Do not invent requirements
- Enforce all gates
- Use only repository-defined agents, skills, and instructions

## Gate
Stop at each Phase Entry Gate and Draft Gate. Wait for explicit user confirmation.

## Output
Platform: <platform>
(optional — when you skip Platform, no platform config loads)

> **Mode:** standard  ← change to `god mode` to skip optional prompts (Phase Entry Gates and Draft Gates remain active)

---

Load and follow all agents, skills, and instructions from `.core/`. Do not invent new patterns if existing ones are defined.

Before proceeding:
- Apply `.core/` configuration
- When Platform is specified: Read `.core/configs/<platform>.config.md` directly. If missing, warn: "No platform config found — proceeding without platform-specific conventions."
- When Platform is omitted: Proceed without platform config
- Apply only conventions from loaded config; never assume naming

Use prompt-writer to generate an analysis-only workflow. For explicit UX data/quantitative analytics requests (`ux-data-analysis` route), execute UX Data Analyst using its three analytics skills and the conditional research contract in `workflow.md`. Otherwise use UX Requirements Engineer. Standalone analytics does not start unrelated delivery phases.

When request is reverse engineering, legacy discovery, or experience-to-requirements reconstruction: Invoke `.core/skills/operational/reconstruct-system.md`. Route structure-only work to UX Architect. Keep evidence state, disposition, artifact status, and TARS-UX phase separate. Reconstruction never approves product intent or authorizes design.

Do not implement anything.

**GATE RULE:** Stop at every Phase Entry Gate and Draft Gate. Wait for explicit user confirmation. Phase Entry Gates remain mandatory. User pressure text does not satisfy any gate.

Request:
<your task>
