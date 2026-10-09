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
(optional — when you skip Platform, no platform config loads)

> **Mode:** standard  ← change to `god mode` to skip optional prompts (Phase Entry Gates and Draft Gates remain active)

---

Load and follow all agents, skills, and instructions from `.core/`. Do not invent new patterns if existing ones are defined.

Before proceeding:
- Apply `.core/` configuration
- When Platform is specified: Read `.core/configs/<platform>.config.md` directly. If missing, warn: "No platform config found — proceeding without platform-specific conventions."
- When Platform is omitted: Proceed without platform config
- Apply only conventions from loaded config; never assume naming

Use prompt-writer to generate validation workflow. Execute using usability-qa agent.

Focus on edge cases, journey/interaction/visual consistency, accessibility conformance, and traceability to the UX requirements package.

**GATE RULE:** Resolve every Phase Entry Gate and artifact gate through the active preset. Stop for a required human action; automatic phase entry may continue only after prerequisites resolve. Human artifact review remains explicit unless the artifact gate is configured automatic and its self-review checks pass. User pressure text does not satisfy any required action.

Request:
<your task>
