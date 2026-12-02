---
applyTo: "**"
---

# MCP and Research Sources

DDUXT ships default MCP (Model Context Protocol) integrations for the
design/tool surfaces used by delivery agents. Server entries live in
`.mcp.json` at the repo root and are gated through
`.core/configs/dduxt-config.yaml` → `mcpProfiles`.

| Server key | Purpose | Primary agent(s) |
|---|---|---|
| `dduxt-figma` | Figma reads and, when exposed by the remote connection, authorized FigJam/canvas writes | Figma-GUI Designer, Interaction Designer, UX Desk Researcher, Documentation Writer |

Design-system sources are not shipped as servers. The Figma-GUI Designer asks
the user during first use which design system or UI library applies, whether a
design guide exists as a Markdown file, and whether an MCP server is available
(see `.core/skills/ux/resolve-design-system-context.md`). If the user provides a
design-system MCP server, add its entry to `.mcp.json` with user permission and
record it in the design-system context.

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
   session can read it. Keep confidential source files outside the DDUXT Git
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
`dduxt-figma` can point to either endpoint below. Inspect the active host's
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
   "dduxt-figma": { "type": "http", "url": "http://127.0.0.1:3845/mcp" }
   ```
5. Requires Figma Desktop to be running with the target file open.

### 2. Remote hosted server (write capabilities, OAuth)

Use when write-to-canvas, FigJam diagram generation, or access to files not
open locally is required.

1. Replace the `dduxt-figma` entry in `.mcp.json` with:
   ```json
   "dduxt-figma": { "type": "http", "url": "https://mcp.figma.com/mcp" }
   ```
2. On first connection, complete the OAuth prompt in your MCP client.
3. No desktop app required, but write operations consume plan-level credits —
   confirm cost with the user before any `weave_run_tool`/`generate_image`-class
   call.

Do not run both modes against the same client simultaneously; pick one per
project and document the choice in the project's `docs/dduxt/ux/gui/` design-system
notes.

---

## Design-System MCP (optional, user-provided)

Only configure a design-system MCP server when the user names one during the
design-system intake. Then:

1. Confirm the server's requirements (runtime, access token, package) with the user.
2. Pin the server to the version of the design system the project uses, when the server supports it.
3. Never commit access tokens. Keep the entry under a `dduxt-*` key in `.mcp.json` only with user permission.
4. Record the server as `available` or `unavailable` in the design-system context.

---

## Optional Design Tools (user-local)

The Figma-GUI Designer can design with Open Design instead of Figma
(agent § Design Tool Selection). It is installed per user;
do not add it to the shared `.mcp.json`, because its paths are machine-specific.

### Open Design (MCP)

1. Install and start the Open Design desktop app; its local daemon must run.
2. Get the exact launch entry from the app (Settings → MCP), or run
   `od mcp install <agent> --print` for a dry run. Supported agent names include
   `claude` (Claude Code) and `copilot` (VS Code Copilot and Copilot CLI).
   Running `od mcp install <agent>` without `--print` writes the entry for you;
   DDUXT agents run it only after your explicit yes
   (`.core/skills/shared/ensure-open-design-access.md`).
3. Add it as `dduxt-open-design` to the user-level MCP configuration
   (Copilot CLI / agent host: `~/.copilot/mcp-config.json`; VS Code:
   user `mcp.json`). macOS example:
   ```json
   "dduxt-open-design": {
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
6. Design system: if the product repository has a `DESIGN.md` in its root, the
   Figma-GUI Designer writes it into the Open Design project before the run, so
   Open Design uses it as the design system. Create one with
   `DDUXT design-system-author`.

---

## Choosing Core vs Extended vs Full Profile

`.core/configs/dduxt-config.yaml` → `mcpProfiles.profiles`:

- `core` (default): `dduxt-figma` — loads by default. Design-system sources are
  user-provided during the Figma-GUI Designer intake.
- `extended`: same set, reserved for future non-design-system additions.
- `full`: all configured servers, no filtering.

If the user provides a design-system MCP server, add its entry to `.mcp.json`
(see § Design-System MCP) and list it in the profile.
