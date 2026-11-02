---
applyTo: "**"
---

# MCP and Internal Research Sources

TARS-UX ships default MCP (Model Context Protocol) integrations for the
design-system/tool surfaces used by delivery agents. Server entries live in
`.mcp.json` at the repo root and are gated through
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

## SharePoint Research Sources (OneDrive Sync)

For Desk Research on existing SharePoint document libraries, the preferred
lightweight option is to read a user-authorized local OneDrive sync. This is a
local-file workflow, not an MCP integration. It requires the user to already
have authorized SharePoint/OneDrive access, OneDrive sync to be available under
organization policy, and the selected files to be locally readable. It does not
add a separate AI connector, grant access, or guarantee that the user's existing
Microsoft 365 plan includes SharePoint/OneDrive.

1. In the authorized SharePoint document library, use the organization's
   supported OneDrive **Sync** or **Add shortcut to OneDrive** option and sign
   in with the account that already has access.
2. Wait for the selected folder and requested files to appear in the local
   OneDrive folder. If a file is online-only, make it available locally only
   when permitted by organizational policy.
3. In VS Code, add only that authorized local folder to the current workspace
   (**File → Add Folder to Workspace**) or provide its exact path if the active
   session can read it. Keep confidential source files outside the TARS-UX Git
   repository; do not copy them into the Core.
4. Tell UX Desk Researcher the exact folder, research question, and permitted
   file scope. The agent must verify actual content access before treating files
   as reviewed, retain the original SharePoint links when available, and report
   any provenance or access gaps.

The agent reads only the user-selected scope; this does not provide tenant-wide
search. A locally synced copy remains governed by company data-handling,
sensitivity, retention, and AI policies. If sync or local access is unavailable,
record SharePoint as blocked and agree on a different authorized source; do not
silently install Work IQ or another connector.

The SharePoint Embedded VS Code extension is a developer tool for creating and
managing SharePoint Embedded applications and containers. It does not connect an
agent to ordinary SharePoint sites or libraries, and must not be used to create
resources for Desk Research.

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

## Optional Design Tools (user-local)

The Figma-GUI Designer can design with Open Design or the Siemens iX Agent
instead of Figma (agent § Design Tool Selection). Both are installed per user;
do not add them to the shared `.mcp.json`, because their paths are machine-specific.

### Open Design (MCP)

1. Install and start the Open Design desktop app; its local daemon must run.
2. Get the exact launch entry from the app (Settings → MCP), or run
   `od mcp install <agent> --print` for a dry run.
3. Add it as `tars-ux-open-design` to the user-level MCP configuration
   (Copilot CLI / agent host: `~/.copilot/mcp-config.json`; VS Code:
   user `mcp.json`). macOS example:
   ```json
   "tars-ux-open-design": {
     "type": "local",
     "command": "/Applications/Open Design.app/Contents/Frameworks/Open Design Helper.app/Contents/MacOS/Open Design Helper",
     "args": ["/Applications/Open Design.app/Contents/Resources/app/prebundled/daemon/daemon-cli.mjs", "mcp"],
     "env": {
       "OD_DATA_DIR": "<home>/Library/Application Support/Open Design/namespaces/release-stable/data",
       "OD_SIDECAR_IPC_PATH": "/tmp/open-design/ipc/release-stable/daemon.sock",
       "ELECTRON_RUN_AS_NODE": "1"
     },
     "tools": ["*"]
   }
   ```
4. Start a new session and verify with `list_projects`. Tools include
   `create_project`, `start_run`, `get_run`, `get_artifact`, `write_file` and
   destructive `delete_file`/`delete_project`.
5. Open Design runs its own agent CLI and sends telemetry; confirm data handling
   for confidential projects before use.

### Siemens iX Agent (CLI)

The iX Agent desktop app has no MCP or HTTP API for other agents; it consumes
MCP servers itself. Use its CLI:

1. Binary (macOS): `/Applications/iX Agent Angular.app/Contents/Resources/backend/simpl-agent-backend`
   (`--help`, `--version`). It generates Angular code with Siemens iX components.
2. Interactive: `--cli --model <copilot|siemens|siemens-fast|siemens-fastest> "<brief>"`
   in the target folder; Copilot models need GitHub Copilot sign-in.
3. Headless: `--ci --generate` requires `OPENAI_API_KEY`, set by the user in the
   shell, and uses a Siemens model.
4. `--figma` enables its own Figma integration; `--experimental-design` starts
   its Open Design mode.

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
