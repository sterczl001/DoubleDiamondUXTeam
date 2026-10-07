---
inclusion: always
---

# TARS Trigger Rule (Kiro CLI)

When user input is exactly `TARS` or starts with `TARS:`, treat it as a command to activate TARS bootstrap behavior.

Required behavior for Kiro CLI:
1. Before any non-bootstrap reply, load `.github/TARS-CLI.md`.
2. Follow `.core/instructions/tars-activation.md` for welcome, gates, and routing.
3. Prefix active responses with `TARS | <AgentName>`.
4. Do not interpret bare `TARS` as casual chat.

If bare `TARS` is not recognized in a specific CLI build, accept `TARS:help` as bootstrap fallback.
