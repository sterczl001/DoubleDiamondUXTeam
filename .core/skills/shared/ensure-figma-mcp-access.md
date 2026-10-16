# Skill: Ensure Figma MCP Access

## Purpose

Check that the Figma/FigJam MCP capabilities a task needs actually work. When they do not, ask the user for permission before changing anything. The agent can either configure the MCP connection itself or give the user short setup instructions. The user always signs in, the agent never handles credentials, and no Figma work is claimed until the access has been verified again.

## Inputs

- The capabilities the task needs: read, screenshot, library/variables, write, FigJam write, image upload, new-file creation.
- The authorized target: Figma/FigJam file URL or key, page/section/node, or the team/project for a new file.
- The active host: VS Code Copilot, Copilot CLI, Claude Code or Kiro.

## Steps

1. **Check only what the task needs, once per session.** If this session has already verified a capability and nothing has failed since, reuse that result instead of asking again.
2. **Inspect the actual tool catalog.** `tars-ux-figma-*` tools come from the Figma Desktop server, which provides read, screenshot and context only. The official `figma-*` tools include `whoami`, `use_figma`, `create_new_file` and `upload_assets`. Writing, FigJam board edits, image upload and file creation need the remote server's write tools. A declared server or tool name does not prove that access works.
3. **Verify without changing anything.** Use non-mutating calls only: `whoami` for remote sign-in, and `get_metadata`, `get_figjam` or `get_screenshot` on the authorized target for file permission. Never make a test write. Record each check as `ready`, `tool missing`, `server not running`, `not signed in`, `no file permission` or `capability not offered`.
4. **If a required check fails, ask for permission.** In one short message, state what is missing and its effect, and offer:
   - **Set it up for me.** The agent edits the active host's MCP configuration.
   - **Show me the steps.** The agent gives a short checklist for this host.
   - **Continue without Figma.** Explicitly reduced scope; follow the owning agent's reduced-scope rules.

   End the response and wait. God Mode, presets and auto-approval never count as consent to change configuration.
5. **Set it up for me (only after that explicit choice):**
   - Read the current config first. Edit only the active host's workspace MCP config, for example `.vscode/mcp.json` (`servers`) in VS Code, `.mcp.json` (`mcpServers`) in Claude Code, or `.kiro/settings/mcp.json` in Kiro. Verify the location against the host's current documentation; do not guess.
   - Add or fix only the `tars-ux-figma` entry, choosing the mode from `.core/configs/mcp-setup.md`: Desktop `http://127.0.0.1:3845/mcp` for read work, or remote `https://mcp.figma.com/mcp` for write or FigJam work. Keep every other entry and other Cores' keys unchanged.
   - Never write tokens, passwords, cookies or secrets.
   - Editing user-level or global config, such as Copilot CLI's user MCP config, needs a separate, explicit yes for that exact file.
   - Show the exact change. Then tell the user the steps only they can do: reload or restart the MCP server, complete the Figma OAuth sign-in in their own browser, or enable the Desktop MCP server in Figma Desktop Dev Mode and open the file. End the response and wait.
6. **Show me the steps.** Give a numbered checklist of no more than about six steps for the active host and mode. Cover: the config file and entry to add; reloading the MCP server; signing in or enabling Desktop MCP; opening or sharing the target file; and replying `kész` / `done`. Link `.core/configs/mcp-setup.md` for details. End the response and wait.
7. **Verify again before any work.** After the user confirms, rerun step 3. If the check still fails, report the exact remaining blocker once and offer the step 4 choices again. Never claim that something was configured, connected, inspected or written until verification succeeds.
8. **Record the outcome** via `audit-log`: capabilities, check results, the user's choice, the changed config file (path only) and any reduced scope.

## Guardrails

- Least privilege. Request only the capabilities and targets this task needs, and do not change Figma account, team, organization or billing settings.
- Do not install packages, change global settings or start paid or credit-consuming operations without separate confirmation.
- Desktop read access is not write access. Read access to one file is not permission for another.
- Do not commit generated MCP config that contains secrets. `.vscode/` is gitignored.
- Missing access never turns into a silent text-only substitute for a required Figma or FigJam deliverable.

## Output

A short access status per required capability (`ready` or the blocker), the user's decision, and any configuration change made with its path.
