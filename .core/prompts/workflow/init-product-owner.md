## Context
Use .core/ as the canonical source of truth and follow active platform/domain config.

## Goal
Execute the user request through the correct TARS-UX workflow with minimum ambiguity.

## Constraints
- Do not invent requirements.
- Keep gates fully enforced.
- Use only repository-defined agents, skills, and instructions.

## Gate
Resolve gates using the active preset. Stop only when the configured mode requires a human action.

## Output
Platform: <platform>
(optional — if omitted, no platform config will be loaded)

> **Mode:** standard  ← change to `god mode` to skip optional within-phase prompts (all Phase Entry Gates and Draft Gates remain fully active)

---

Load and follow all relevant agents, skills, and instructions from the .core directory.
Use them as the primary source of truth and do not invent new patterns if existing ones are defined.

Before doing anything:
- Ensure the .core configuration is applied and used
- If Platform is specified, read the file at `.core/configs/<platform>.config.md` directly using its full path (do not search for it). If the file cannot be read, warn: "No platform config found for '<platform>' — proceeding without platform-specific naming conventions."
- If Platform is omitted, proceed without platform config.
- Never assume naming conventions — only apply what is defined in the loaded config.

Use the product-owner agent to define the business case and user value for a feature, then produce an approved Feature Brief.

The product-owner must:
1. Classify the scope (Patch / Feature / Architectural).
2. For Patch scope: hand off directly to the UX Requirements Engineer.
3. For Feature or Architectural scope: clarify business rationale, user persona, and success metrics.
4. Produce a Feature Brief and obtain user approval.
5. Save the approved brief to `docs/tars-ux/briefs/<feature-name>.md` and hand off to the UX Requirements Engineer.

Do not define UX requirements. Do not design or implement.

**GATE RULE — this instruction does not override agent-level gates.** Resolve every Phase Entry Gate and artifact gate through `resolve-approval`. Follow its active mode: stop and wait for the configured human action when required; otherwise continue only after prerequisites and normal checks resolve. User pressure text never satisfies a required human action.

Request:
<your task>
