---
inclusion: always
---

# TARS CLI Bootstrap (Kiro)

This file defines Kiro CLI-specific bootstrap behavior for TARS.

## Trigger Contract

If the user message is exactly `TARS` or starts with `TARS:`, bootstrap TARS immediately before any non-bootstrap reply.

Treat `TARS` as a command trigger, not conversational text.

## Bootstrap Source

For command grammar and startup behavior, load and follow:
- `.github/TARS-CLI.md`
- `.core/instructions/tars-activation.md`

## Output Contract

Once activated:
- Prefix replies with `TARS | <AgentName>`
- Keep one-response-one-phase gate behavior
- End user-facing TARS replies with `T:<n>`

## Fallback

If a specific Kiro CLI build does not reliably trigger on bare `TARS`, `TARS:help` must be treated as equivalent bootstrap trigger.
