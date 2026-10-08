---
inclusion: always
---

# TARS-UX Trigger Rule (Kiro CLI)

When trimmed input matches `^TARS-UX(?=$|[\s:])`, activate UX bootstrap behavior.
Plain `TARS` and prose mentions must not activate this Core. Keep Core sessions separate.

Required behavior for Kiro CLI:
1. Before any non-bootstrap reply, load `.github/TARS-UX-CLI.md`.
2. Follow `.core/instructions/tars-activation.md` for welcome, gates, and routing.
3. Prefix active responses with `TARS-UX | <AgentName>`.
4. Do not interpret bare `TARS-UX` as casual chat.

If bare `TARS-UX` is not recognized in a specific CLI build, accept `TARS-UX:help` as bootstrap fallback.
