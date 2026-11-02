---
applyTo: "**"
---

# MCP Setup — Figma, Siemens iX, Siemens Element

TARS-UX ships default MCP (Model Context Protocol) integrations for the three
design-system/tool surfaces used by the delivery agents (primarily Figma-GUI Designer
and Interaction Designer, with read access available to other UX agents).
Server entries live in `.mcp.json` at the repo root and are gated through
`.core/configs/tars-config.yaml` → `mcpProfiles`.

| Server key | Purpose | Primary agent(s) |
|---|---|---|
| `tars-ux-figma` | Figma reads and, when exposed by the remote connection, authorized FigJam/canvas writes | Figma-GUI Designer, Interaction Designer, UX Desk Researcher, Documentation Writer |
| `tars-ux-siemens-ix` | Siemens iX design system component/token/pattern lookup | Figma-GUI Designer |
| `tars-ux-siemens-element` | Siemens Element design system component/token/pattern lookup | Figma-GUI Designer |

Use `resolve-design-system-context` (`.core/skills/ux/resolve-design-system-context.md`)
to decide which design-system server (`tars-ux-siemens-ix`, `tars-ux-siemens-element`, neither,
or both) is authoritative for a given project before invoking either.

---

## Figma MCP

### Missing Figma access

Agents that use Figma/FigJam MCP first run
`.core/skills/shared/ensure-figma-mcp-access.md`. If access is missing, they
ask whether to set up the connection for you (only after you allow it, without
writing secrets), give you short setup steps, or continue without Figma. They
always offer a local HTML alternative if Figma/FigJam access or an operation
fails, and create it only after you choose it and confirm the output location. You
always complete sign-in yourself; the agent re-verifies access before working.

Server keys and tool prefixes are aliases, not capability indicators:
`tars-ux-figma` can point to either endpoint below. Inspect the active host's
loaded tools and supported operations, not just the repository config. Discover
deferred tools by operation; if an alias-specific search is empty, retry once
without the alias. An empty result is a discovery blocker, not evidence of
failed OAuth or file permission. In VS Code, start/reload the existing connection
through `MCP: List Servers` and rediscover before proposing configuration changes.
If search is empty but the host lists deferred Figma tools, call the exact listed
name directly (start with `whoami`) before reconnecting; see the discovery
fallback in `ensure-figma-mcp-access.md`. Avoid connecting the same Figma endpoint
under several server names; duplicates multiply the tool count and can push tools
into deferred loading.
Check sign-in, target read permission and write capability independently; only
the authorized write and readback verify publication. Do not make test writes.

### Usability QA browser capabilities

Usability QA also uses host-provided browser navigation, snapshots, clicks, typing,
screenshots, and Playwright for authorized prototype/runtime UX tests. Its GitHub
adapter intentionally has no restrictive `tools` allowlist, so available host tools
can be inherited. The canonical `browser`, `playwright`, and `terminal` entries are
capability categories, not platform-specific tool IDs or permission grants.

Check tools, host approvals, application authentication and target permissions
independently at execution time. No browser MCP server is bundled or installed by
this declaration. If unavailable, request an authorized browser/Playwright integration
or an explicitly limited review; never silently replace runtime tests with screenshots.
Use the browser execution procedure in `design-test-plan.md`; it preserves test-data,
side-effect and evidence-privacy boundaries. Real runtime testing needs an actual
authorized target, not merely Figma read access.

Two supported modes — pick one per project:

### 1. Desktop local server (read/context)

1. Open Figma Desktop, enable Dev Mode.
2. In Dev Mode settings, toggle **Enable desktop MCP server**.
3. No token/auth step — the server listens locally.
4. Desktop entry:
   ```json
   "tars-ux-figma": { "type": "http", "url": "http://127.0.0.1:3845/mcp" }
   ```
5. Requires Figma Desktop to be running with the target file open.

### 2. Remote hosted server (write capabilities, OAuth)

Use when write-to-canvas, FigJam diagram generation, or access to files not
open locally is required.

1. Replace the `tars-ux-figma` entry in `.mcp.json` with:
   ```json
   "tars-ux-figma": { "type": "http", "url": "https://mcp.figma.com/mcp" }
   ```
2. On first connection, complete the OAuth prompt in your MCP client.
3. No desktop app required, but write operations consume plan-level credits —
   confirm cost with the user before any `weave_run_tool`/`generate_image`-class
   call.

Do not run both modes against the same client simultaneously; pick one per
project and document the choice in the project's `docs/tars-ux/ux/gui/` design-system
notes.

---

## Siemens iX MCP (`@siemens/ix-mcp`)

1. Requires Node.js 20+.
2. Requires an `llm`-scope personal access token from `my.siemens.com`.
3. Pin the MCP package version to match the project's installed `@siemens/ix`
   version using the matching dist-tag, e.g.:
   ```bash
   npx @siemens/ix-mcp@ix5.0.0 init
   ```
4. Run the interactive setup once per project:
   ```bash
   npx @siemens/ix-mcp init
   ```
   This writes its own client-specific config (e.g. `.vscode/mcp.json`) with
   the token reference. **Do not commit the generated token.**
   Review generated entries before use: keep UX instance keys `tars-ux-*` and
   do not overwrite another Core's server configuration. Package/tool names do
   not change. An installer may generate generic keys; that is not coexistence-safe.
5. Default `.mcp.json` entry (unpinned, uses the latest matching release):
   ```json
   "tars-ux-siemens-ix": { "command": "npx", "args": ["-y", "@siemens/ix-mcp"] }
   ```
   Replace `@siemens/ix-mcp` in `args` with the pinned dist-tag
   (`@siemens/ix-mcp@ix5.0.0`) once the project's `@siemens/ix` version is known.

---

## Siemens Element MCP (`@siemens/element-mcp`)

Same install/version-pinning pattern as Siemens iX (sibling design-system
package):

1. Requires Node.js 20+ and an `llm`-scope token from `my.siemens.com`.
2. Pin to the project's installed `@siemens/element` version via dist-tag.
3. Default `.mcp.json` entry:
   ```json
   "tars-ux-siemens-element": { "command": "npx", "args": ["-y", "@siemens/element-mcp"] }
   ```

---

## Choosing Core vs Extended vs Full Profile

`.core/configs/tars-config.yaml` → `mcpProfiles.profiles`:

- `core` (default): `tars-ux-figma`, `tars-ux-siemens-ix`, `tars-ux-siemens-element` — all three load
  by default; Figma-GUI Designer resolves which design-system server is authoritative
  per project via `resolve-design-system-context`.
- `extended`: same set, reserved for future non-design-system additions.
- `full`: all configured servers, no filtering.

If a project uses neither Siemens design system, leave the unused server
entries in `.mcp.json` — they are inert until invoked, and `resolve-design-system-context`
will simply not route to them.
