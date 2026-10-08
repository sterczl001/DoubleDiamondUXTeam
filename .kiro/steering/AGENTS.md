# TARS-UX Trigger (Kiro)

Activate only when trimmed user input matches `^TARS-UX(?=$|[\s:])`.
Plain `TARS`, prose mentions and longer names must not select this Core.
Use separate Core sessions as described in `docs/coexistence.md`.

For Kiro CLI:
1. If input is exactly `TARS-UX` or starts with `TARS-UX:`, bootstrap immediately.
2. Follow bootstrap from `.github/TARS-UX-CLI.md`.
3. Apply dedicated CLI steering from `.kiro/steering/tars-ux-cli.md`.
3. Apply canonical routing and gates from `.core/instructions/tars-activation.md`.
4. Prefix active responses with `TARS-UX | <AgentName>`.

If bare `TARS-UX` is ignored by a specific CLI build, accept `TARS-UX:help` as equivalent bootstrap trigger.
