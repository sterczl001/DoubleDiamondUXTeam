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
| `tars-ux-figma` | Read Figma design files, components, variables, styles; capture screenshots; inspect design tokens | Figma-GUI Designer, Interaction Designer |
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
writing secrets), give you short setup steps, or continue without Figma. You
always complete sign-in yourself; the agent re-verifies access before working.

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

### 1. Desktop local server (default in `.mcp.json`)

1. Open Figma Desktop, enable Dev Mode.
2. In Dev Mode settings, toggle **Enable desktop MCP server**.
3. No token/auth step — the server listens locally.
4. Default entry (already in `.mcp.json`):
   ```json
   "tars-ux-figma": { "type": "http", "url": "http://127.0.0.1:3845/mcp" }
   ```
5. Requires Figma Desktop to be running with the target file open.

### 2. Remote hosted server (optional, OAuth)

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
