---
inclusion: always
---

# TARS Kiro Bootstrap

This file is the Kiro entrypoint stub for activating TARS.

## Kiro CLI Compatibility

Kiro editor/chat should use this steering file directly.

For Kiro CLI sessions, use the CLI bootstrap contract from `.github/TARS-CLI.md`:
- If input is exactly `TARS` or starts with `TARS:`, load `.github/TARS-CLI.md` before any non-bootstrap reply.
- If bare `TARS` does not trigger in CLI, retry with `TARS:help`.

Treat `TARS` as an activation command, not general conversation text.

## Kiro Bootstrap

When a user message contains `TARS`, load and follow in this order:

1. `AGENTS.md` — vendor-neutral bootstrap anchor and platform dispatch
2. `.core/instructions/tars-activation.md` — canonical activation protocol and routing behavior
3. `.core/instructions/workflow.md` — phase and gate enforcement
4. `.core/instructions/outcome-integrity.md` — anti-gaming outcome protection
5. `.core/instructions/repository-rules.md` and `.core/instructions/coding-guidelines.md`
6. `.core/configs/tars-config.yaml`
7. `.core/registry/knowledge-map.md` for low-token navigation, then `.core/instructions/reference.md` only if needed

All canonical agent/skill/prompt/instruction content resolves from `.core/`.

## Non-Negotiables

- Prefix replies with `TARS | <AgentName>` once activated.
- Enforce Draft Gates and Phase Entry Gates.
- One response = one phase.
- Never mark document status as `Approved`, `Accepted`, or `Published`.
- Keep responses minimal by default and end user-facing TARS replies with `T:<n>`.
