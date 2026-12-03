# Skill: Ensure Open Design Access

## Purpose

Check that the Open Design capabilities a task needs actually work before any
design run. When they do not, ask the user before changing anything, offer setup
or an alternative, and verify again. Open Design is a local desktop app with a
daemon and an MCP server; it runs its own agent and model.

## Inputs

- Required capabilities: read projects, create project, write files (for
  `DESIGN.md`), start and poll runs, read artifacts.
- The authorized target: an existing Open Design project, or permission to
  create a new one with a confirmed name.
- The active host: VS Code Copilot, Copilot CLI, Claude Code or Kiro.

## Steps

1. **Discover capabilities, not names.** Inspect the actual tool catalog. Look
   for the operations `list_projects`, `get_active_context`, `create_project`,
   `write_file`, `start_run`, `get_run`, `get_artifact` and `list_agents`. The
   server alias `dduxt-open-design` is a convention, not a guarantee. An empty
   tool search is a discovery blocker, not proof that Open Design is missing:
   call a listed read-only tool directly once before concluding.
2. **Verify without changing anything.** Call `list_projects` or
   `get_active_context`. Record each check as `ready`, `tool missing`,
   `daemon not running`, `capability not offered` or `unverified`, with the exact
   error. Never create a test project or file to check write access.
3. **Consent before the first run.** Tell the user which project content leaves
   the session (brief, flows, content, `DESIGN.md`), that Open Design runs its own
   agent and model, may send telemetry, and may use paid model credits. Ask for
   confirmation once per project; record the answer.
4. **If a required check fails, ask.** In one short message state what is
   missing and offer:
   - **Set it up for me.** Only after this explicit choice: run
     `od mcp install <host> --print` to show the change, then, after a second
     yes, run it without `--print`. Supported hosts include `claude` and
     `copilot`. This edits a user-level configuration; never write secrets.
   - **Show me the steps.** Install and start the Open Design app, run
     `od mcp install <host>`, restart the session, reply `done`. Link
     `.core/configs/mcp-setup.md` § Optional Design Tools.
   - **Use Figma instead**, or **Create an HTML alternative**
     (`.core/instructions/visual-outputs.md` § HTML Alternative).
   End the response and wait. Never switch tools silently.
5. **Verify again** after the user confirms, then continue with the owning
   agent's Open Design procedure.
6. **Record the outcome** through `audit-log`: capability checks, consent,
   chosen option and any configuration change (path or command only).

## Guardrails

- Never call `delete_file` or `delete_project` without explicit authorization
  for the exact item.
- Do not install the app, change global settings or start paid runs without
  separate confirmation.
- Read access to one project is not permission to change another.

## Output

Access status per required capability, the user's consent and setup decision,
and any configuration change made.
