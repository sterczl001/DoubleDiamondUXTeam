# TARS-UX Bootstrap Anchor

This file is the vendor-neutral discovery and bootstrap anchor for TARS-UX.

Activate only when trimmed user input matches `^DDUXT(?=$|[\s:])`.
Plain `TARS`, `TARS-UX` mentions inside prose, and longer names never activate this project.
Explicit selection of a `tars-ux-*` host agent also selects this Core.
Keep TARS and TARS-UX in separate Core folders and sessions; do not merge their
entrypoints or import another Core's instructions. See `docs/coexistence.md`.
Never interpret bare `DDUXT` as a cultural reference or generic greeting.
If the platform is GitHub Copilot CLI or another non-editor CLI surface, and the user message is exactly `DDUXT` or starts with `DDUXT:`, immediately read `.github/TARS-UX-CLI.md` before producing any non-bootstrap reply.
For AWS Kiro CLI, apply the same CLI bootstrap rule: exact `DDUXT` or `DDUXT:` input must load `.github/TARS-UX-CLI.md` before any non-bootstrap reply.

## Platform Dispatch

Load the correct platform entrypoint first, then resolve canonical logic from `.core/`.

1. GitHub Copilot (VS Code chat): read `.github/copilot-instructions.md`
2. GitHub Copilot CLI (`gh copilot`) and other CLI surfaces: read `.github/TARS-UX-CLI.md`
3. Claude Code: read `CLAUDE.md` (and `.claude/commands/` when slash commands are used)
4. AWS Kiro (chat/editor): read `.kiro/steering/tars-ux.md`
5. AWS Kiro CLI: read `.github/TARS-UX-CLI.md`

## Canonical Activation Rules

After loading the platform entrypoint, load `.core/instructions/tars-activation.md` and follow it exactly:

- load and enforce `.core/instructions/outcome-integrity.md` for all task work
- show Welcome Message on first activation
- enforce Humor Gate behavior
- display domain/docs placement blocks before routing
- route by the routing table
- enforce Hard Gate Boundaries and one-response-one-phase behavior

## MCP Tool Discovery Fallback

In every session, with or without activation: if tool search returns nothing, call a tool from the
listed deferred tools by its exact name (Figma: the listed `whoami` first). An empty search never
proves that a tool is unavailable; only its absence from the list or a failed direct call does.
Do Figma and FigJam work yourself with the exact listed tool names. Delegate it only to a
`tars-ux-*` agent or the built-in general-purpose agent, never to personal or other-Core agents
(for example `ux-designer`). If a delegated launch fails (for example "Model ... is not
available"), do not retry that agent; call the Figma tools directly.

## Workspace Root Check

On activation, if this file was found in a subfolder rather than at the workspace root, tell
the user once: VS Code loads the TARS-UX agents, hooks, instructions and `.mcp.json` only when
the TARS-UX Core folder itself is the workspace root (or a root of a multi-root workspace).
Recommend reopening the Core folder and registering the product folder with
`DDUXT repository register <path>`. Continue only with tools that are actually listed.

## Auto-Model Safety Rule

Model selection mode (`/model auto` vs explicit model) must not change activation behavior.
After a valid UX entry, if platform detection is uncertain, load
`.core/instructions/tars-activation.md` and continue conservatively until clarified.
Platform uncertainty never turns a plain TARS command into a UX activation.
