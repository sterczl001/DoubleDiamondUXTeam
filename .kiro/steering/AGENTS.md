# TARS-UX Trigger (Kiro)

Activate only when trimmed user input matches `^DDUXT(?=$|[\s:])`.
Plain `TARS`, `TARS-UX`, prose mentions and longer names must not select this project.
Use separate Core sessions as described in `docs/coexistence.md`.

For Kiro CLI:
1. If input is exactly `DDUXT` or starts with `DDUXT:`, bootstrap immediately.
2. Follow bootstrap from `.github/TARS-UX-CLI.md`.
3. Apply dedicated CLI steering from `.kiro/steering/tars-ux-cli.md`.
3. Apply canonical routing and gates from `.core/instructions/tars-activation.md`.
4. Prefix active responses with `TARS-UX | <AgentName>`.

If bare `DDUXT` is ignored by a specific CLI build, accept `DDUXT:help` as equivalent bootstrap trigger.
