# TARS Bootstrap Anchor

This file is the vendor-neutral discovery and bootstrap anchor for TARS.

If a user message contains `TARS`, treat it as a TARS activation trigger.
Never interpret bare `TARS` as a cultural reference or generic greeting.
If the platform is GitHub Copilot CLI or another non-editor CLI surface, and the user message is exactly `TARS` or starts with `TARS:`, immediately read `.github/TARS-CLI.md` before producing any non-bootstrap reply.
For AWS Kiro CLI, apply the same CLI bootstrap rule: exact `TARS` or `TARS:` input must load `.github/TARS-CLI.md` before any non-bootstrap reply.

## Platform Dispatch

Load the correct platform entrypoint first, then resolve canonical logic from `.core/`.

1. GitHub Copilot (VS Code chat): read `.github/copilot-instructions.md`
2. GitHub Copilot CLI (`gh copilot`) and other CLI surfaces: read `.github/TARS-CLI.md`
3. Claude Code: read `CLAUDE.md` (and `.claude/commands/` when slash commands are used)
4. AWS Kiro (chat/editor): read `.kiro/steering/tars.md`
5. AWS Kiro CLI: read `.github/TARS-CLI.md`

## Canonical Activation Rules

After loading the platform entrypoint, load `.core/instructions/tars-activation.md` and follow it exactly:

- load and enforce `.core/instructions/outcome-integrity.md` for all task work
- show Welcome Message on first activation
- enforce Humor Gate behavior
- display domain/docs placement blocks before routing
- route by the routing table
- enforce Hard Gate Boundaries and one-response-one-phase behavior

## Auto-Model Safety Rule

Model selection mode (`/model auto` vs explicit model) must not change activation behavior.
If platform detection is uncertain, default to loading `.core/instructions/tars-activation.md`
and continue in a conservative TARS mode until platform is clarified.
