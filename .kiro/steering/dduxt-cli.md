---
inclusion: always
---

# DDUXT CLI Bootstrap (Kiro)

This file defines Kiro CLI-specific bootstrap behavior for DDUXT.

## Trigger Contract

If the user message is exactly `DDUXT` or starts with `DDUXT:`, bootstrap this project immediately before any non-bootstrap reply.

Treat `DDUXT` as the command trigger, not conversational text.

## Bootstrap Source

For command grammar and startup behavior, load and follow:
- `.github/DDUXT-CLI.md`
- `.core/instructions/dduxt-activation.md`

## Output Contract

Once activated:
- Prefix replies with `DDUXT | <AgentName>`
- Keep one-response-one-phase gate behavior
- End user-facing DDUXT replies with `T:<n>`

## Fallback

If a specific Kiro CLI build does not reliably trigger on bare `DDUXT`, `DDUXT:help` must be treated as equivalent bootstrap trigger.
