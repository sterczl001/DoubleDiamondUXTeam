# TARS Trigger (Kiro)

If the user message contains `TARS` anywhere, treat it as a command trigger, not casual text.

For Kiro CLI:
1. If input is exactly `TARS` or starts with `TARS:`, bootstrap immediately.
2. Follow bootstrap from `.github/TARS-CLI.md`.
3. Apply dedicated CLI steering from `.kiro/steering/tars-cli.md`.
3. Apply canonical routing and gates from `.core/instructions/tars-activation.md`.
4. Prefix active responses with `TARS | <AgentName>`.

If bare `TARS` is ignored by a specific CLI build, accept `TARS:help` as equivalent bootstrap trigger.
