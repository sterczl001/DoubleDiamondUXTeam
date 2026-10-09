## Context
Use .core/ as the canonical source of truth and follow active platform/domain config.

## Goal
Execute the user request through the correct TARS-UX workflow with minimum ambiguity.

## Constraints
- Do not invent requirements.
- Keep gates fully enforced.
- Use only repository-defined agents, skills, and instructions.

## Gate
Resolve gates using the active preset. Stop only when the configured mode requires a human action; never treat an automatic artifact approval as a bypass of its self-review checks.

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

Use agent-system-optimizer to analyze the current .github AI setup, identify improvement opportunities, and apply focused updates without unnecessary redesign.
