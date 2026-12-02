---
inclusion: always
---

# TARS-UX Trigger Rule (Kiro CLI)

When trimmed input matches `^DDUXT(?=$|[\s:])`, activate this project's UX bootstrap behavior.
Plain `TARS`, `TARS-UX`, and prose mentions must not activate this project. Keep Core sessions separate.

Required behavior for Kiro CLI:
1. Before any non-bootstrap reply, load `.github/TARS-UX-CLI.md`.
2. Follow `.core/instructions/tars-activation.md` for welcome, gates, and routing.
3. Prefix active responses with `TARS-UX | <AgentName>`.
4. Do not interpret bare `DDUXT` as casual chat.

If bare `DDUXT` is not recognized in a specific CLI build, accept `DDUXT:help` as bootstrap fallback.
