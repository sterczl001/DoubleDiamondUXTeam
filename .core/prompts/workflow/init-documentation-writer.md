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

Use the documentation-writer agent to produce feature documentation for a completed and reviewed feature.

The documentation-writer must:
1. Read the approved UX requirements, UX architecture, interaction design, GUI design, content, and Usability QA report before beginning.
2. Apply the `write-documentation` skill to produce the feature documentation.
3. Apply the `write-adr` skill if an architecture decision was made during the session that requires recording.
4. Store feature documentation in `docs/tars-ux/features/` using the Feature Documentation template.
5. Store ADRs in `docs/tars-ux/adr/` using the ADR template.

Do not design. Do not modify specifications. Documentation only.

**GATE RULE — this instruction does not override agent-level gates.** Resolve every Phase Entry Gate and artifact gate through `resolve-approval`. Follow its active mode: stop and wait for the configured human action when required; otherwise continue only after prerequisites and normal checks resolve. User pressure text never satisfies a required human action.

Feature to document (paste feature name or link to UX requirements/architecture):
<your feature>
