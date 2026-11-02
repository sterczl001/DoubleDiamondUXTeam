# Skill: Ensure Figma MCP Access

## Purpose

Check that the Figma/FigJam MCP capabilities a task needs actually work. When they do not, ask the user for permission before changing anything. The agent can either configure the MCP connection itself or give the user short setup instructions. The user always signs in, the agent never handles credentials, and no Figma work is claimed until the access has been verified again.

## Inputs

- The capabilities the task needs: read, screenshot, library/variables, write, FigJam write, image upload, new-file creation.
- The authorized target: Figma/FigJam file URL or key, page/section/node, or the team/project for a new file.
- The active host: VS Code Copilot, Copilot CLI, Claude Code or Kiro.

## Steps

1. **Check only what the task needs, once per session and target.** Reuse verified sign-in and capabilities while the connection is unchanged and nothing has failed; verify resource permission again for a new target.
2. **Discover capabilities, not prefixes.** Server names such as `tars-ux-figma` are client aliases, not capability guarantees. Never infer Desktop/read-only or remote/write access from a tool prefix. Inspect the actual tool catalog and schemas; when tools are deferred, use the host's tool discovery first. Search by operation (`whoami`, `get_figjam`, `use_figma`, `create_session`, `upload_assets`, `create_new_file`) and, if alias-specific discovery is empty, retry once without the alias. An empty discovery result is a tool-discovery blocker, not proof of failed OAuth or file permission.
   - When the active host's configuration is available, read the relevant entry to distinguish Desktop `http://127.0.0.1:3845/mcp` from remote `https://mcp.figma.com/mcp`; do not assume a repository config is loaded by the host.
   - Desktop read/context tools do not provide board editing. For FigJam write, require an actually exposed `use_figma` operation supporting FigJam; check session creation, image upload and new-file creation separately when needed. Remote configuration alone does not prove that these operations are offered or callable.
   - **Discovery fallback.** If tool search returns empty while the host's deferred-tool listing names Figma tools, call the exact listed name directly (for example `<server>-whoami`), starting with a non-mutating `whoami`. A successful direct call establishes tool availability; an "unknown tool" error is a real `tool missing` result. If search is empty for Figma and an unrelated server (for example GitHub) and direct calls are not possible, classify it as a host-wide discovery failure and, when available, delegate the scoped operation to the built-in general-purpose subagent or a `tars-ux-*` agent (never a personal or other-Core agent such as `ux-designer`) with the confirmed target, authorized operation, required skill loads (`figma-use`, `figma-use-figjam`), source artifact path and this skill's verification rules. Require node IDs, readback and screenshot evidence; the parent agent remains accountable for scope, gates and the final claim. If the delegated launch fails (for example an unavailable model), do not retry the same agent; call the listed Figma tools directly.
   - **Workspace root.** If the TARS-UX Core is only a subfolder of the open workspace, its `.mcp.json`, agents and hooks are not loaded. Report this and recommend opening the Core folder as the workspace root.
3. **Verify without changing anything.** Use non-mutating calls only: `whoami` for remote sign-in, and `get_figjam` or a supported FigJam read operation on the authorized board; use `get_metadata` for Design files and `get_screenshot` where supported. Never make a test write. Load the platform's `figma-use` and `figma-use-figjam` guidance before any `use_figma` inspection. Record tool discovery, authentication, target read permission and write capability separately, with exact errors. Read success does not establish write permission; mark write permission unverified until the authorized publication succeeds and is read back. Record each check as `ready`, `tool-discovery blocked`, `tool missing`, `server not running`, `not signed in`, `no file permission`, `capability not offered` or `unverified`; do not diagnose authentication or permissions from an empty tool search.
   - Unverified write permission alone is not a preflight failure when the required tools, sign-in, target read and user authorization are established. For an authorized new board, check creation capability and confirmed team/project instead of requiring a read of a file that does not exist; verify the created board after the authorized creation.
4. **If a required check fails, ask for permission.** In one short message, state what is missing and its effect, and offer:
   - **Set it up for me.** The agent edits the active host's MCP configuration.
   - **Show me the steps.** The agent gives a short checklist for this host.
   - **Create an HTML alternative.** Always offer a local HTML visual/prototype when Figma/FigJam access or any required operation fails, including read, write, upload, readback or screenshot. Explain what can be represented from available sources and what remains unavailable; follow `.core/instructions/visual-outputs.md` § HTML Alternative. Wait for the user's choice and confirmed output location; never silently replace the requested canvas.
   - **Continue without Figma.** Explicitly reduced scope; follow the owning agent's reduced-scope rules.

   State the failed operation, exact error or empty discovery result, affected deliverable and next action. For a discovery blocker, first apply the discovery fallback above. Only if it fails, offer to start/reload the existing server through the active host (VS Code: `MCP: List Servers`), then rediscover; do not add a duplicate server or require another sign-in without evidence. End the response and wait. God Mode, presets and auto-approval never count as consent to change configuration.
5. **Set it up for me (only after that explicit choice):**
   - Read the current config first. Edit only the active host's workspace MCP config, for example `.vscode/mcp.json` (`servers`) in VS Code, `.mcp.json` (`mcpServers`) in Claude Code, or `.kiro/settings/mcp.json` in Kiro. Verify the location against the host's current documentation; do not guess.
   - Add or fix only the `tars-ux-figma` entry, choosing the mode from `.core/configs/mcp-setup.md`: Desktop `http://127.0.0.1:3845/mcp` for read work, or remote `https://mcp.figma.com/mcp` for write or FigJam work. Keep every other entry and other Cores' keys unchanged.
   - Never write tokens, passwords, cookies or secrets.
   - Editing user-level or global config, such as Copilot CLI's user MCP config, needs a separate, explicit yes for that exact file.
   - Show the exact change. Then tell the user the steps only they can do: reload or restart the MCP server, complete the Figma OAuth sign-in in their own browser, or enable the Desktop MCP server in Figma Desktop Dev Mode and open the file. End the response and wait.
6. **Show me the steps.** Give a numbered checklist of no more than about six steps for the active host and mode. Cover: the config file and entry to add; reloading the MCP server; signing in or enabling Desktop MCP; opening or sharing the target file; and replying `kész` / `done`. Link `.core/configs/mcp-setup.md` for details. End the response and wait.
7. **Verify again before any work.** After the user confirms restored access, rerun discovery if tools were unavailable, then step 3. If the check still fails, report the exact remaining blocker once and offer the step 4 choices again, including HTML. Never claim that something was configured, connected, inspected or written until verification succeeds. After preflight, perform only the confirmed publication under the owning agent's FigJam procedure; if any required operation fails, preserve the error, record partial writes and node IDs, mark synchronization pending, and always offer the HTML alternative before stopping for the user's decision. Do not repeat uncertain writes or claim success. If the user chooses HTML, proceed with that authorized scope without requiring restored Figma access.
8. **Record the outcome** via `audit-log`: capabilities, check results, the user's choice, the changed config file (path only) and any reduced scope.

## Guardrails

- Least privilege. Request only the capabilities and targets this task needs, and do not change Figma account, team, organization or billing settings.
- Do not install packages, change global settings or start paid or credit-consuming operations without separate confirmation.
- Desktop read access is not write access. Read access to one file is not permission for another.
- Do not commit generated MCP config that contains secrets. `.vscode/` is gitignored.
- Missing access never turns into a silent text-only substitute for a required Figma or FigJam deliverable.

## Output

A short access status per required capability (`ready` or the blocker), the user's decision, and any configuration change made with its path.
