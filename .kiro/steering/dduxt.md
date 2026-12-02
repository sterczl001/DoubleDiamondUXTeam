---
inclusion: always
---

# DDUXT Kiro Bootstrap

This file is the Kiro entrypoint stub for activating DDUXT.

## Kiro CLI Compatibility

Kiro editor/chat should use this steering file directly.

For Kiro CLI sessions, use the CLI bootstrap contract from `.github/DDUXT-CLI.md`:
- If input is exactly `DDUXT` or starts with `DDUXT:`, load `.github/DDUXT-CLI.md` before any non-bootstrap reply.
- If bare `DDUXT` does not trigger in CLI, retry with `DDUXT:help`.

Treat `DDUXT` as this project's activation command, not general conversation text.

## Kiro Bootstrap

When trimmed user input matches `^DDUXT(?=$|[\s:])`, load and follow in this order.
Prose mentions of the project name do not activate this project; use separate sessions.

1. `AGENTS.md` — vendor-neutral bootstrap anchor and platform dispatch
2. `.core/instructions/dduxt-activation.md` — canonical activation protocol and routing behavior
3. `.core/instructions/workflow.md` — phase and gate enforcement
4. `.core/instructions/outcome-integrity.md` — anti-gaming outcome protection
5. `.core/instructions/repository-rules.md` and `.core/instructions/coding-guidelines.md`
6. `.core/configs/dduxt-config.yaml`
7. `.core/registry/knowledge-map.md` for low-token navigation, then `.core/instructions/reference.md` only if needed

All canonical agent/skill/prompt/instruction content resolves from `.core/`.

## Non-Negotiables

- Prefix replies with `DDUXT | <AgentName>` once activated.
- Enforce Draft Gates and Phase Entry Gates.
- Explicitly requested, bounded single-agent tasks follow `.core/instructions/standalone-tasks.md`; their outputs stay Draft and resolve no gate.
- One response = one phase.
- Never mark document status as `Approved`, `Accepted`, or `Published`.
- Keep responses minimal by default and end user-facing DDUXT replies with `T:<n>`.
