---
inclusion: always
---

# TARS-UX CLI Bootstrap (Kiro)

This file defines Kiro CLI-specific bootstrap behavior for TARS-UX.

## Trigger Contract

If the user message is exactly `TARS-UX` or starts with `TARS-UX:`, bootstrap TARS-UX immediately before any non-bootstrap reply.

Treat `TARS-UX` as a command trigger, not conversational text.

## Bootstrap Source

For command grammar and startup behavior, load and follow:
- `.github/TARS-UX-CLI.md`
- `.core/instructions/tars-activation.md`

## Output Contract

Once activated:
- Prefix replies with `TARS-UX | <AgentName>`
- Keep one-response-one-phase gate behavior
- End user-facing TARS-UX replies with `T:<n>`

## Fallback

If a specific Kiro CLI build does not reliably trigger on bare `TARS-UX`, `TARS-UX:help` must be treated as equivalent bootstrap trigger.
