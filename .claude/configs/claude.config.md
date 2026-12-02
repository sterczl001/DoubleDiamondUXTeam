# Platform Configuration: Claude Code

> **Status: BETA** — Claude Code support is under active validation. Full Phase 0–7 workflow testing is required before this is marked stable.

This file defines Claude Code-specific behavior overrides for the TARS-UX system, activated with the `DDUXT` command prefix. All agents, skills, and instructions defined under `.github/` apply in Claude Code sessions — only the tool invocation layer differs.

---

## Tool Name Mapping

GHCP tool names appear in `.agent.md` YAML frontmatter (`tools:` list). These names are GitHub Copilot-specific. When operating in Claude Code, use the following equivalents:

| GHCP Tool | Claude Code Equivalent | Notes |
|---|---|---|
| `codebase` | `Read`, `Glob`, `Grep` | Use `Glob` for structure, `Grep` for search, `Read` for file contents |
| `editFiles` | `Write`, `Edit`, `MultiEdit` | `MultiEdit` for multiple edits in one file |
| `fetch` | `WebFetch` | Same HTTP fetch semantics |
| `runCommands` | `Bash` | Full shell access |
| `runTests` | `Bash` | Run test commands via shell |
| `search` | `Grep`, `Glob` | Pattern search across files |
| `workspaceStructure` | `Glob`, `LS` | Directory listing and file discovery |
| `terminalLastCommand` | `Bash` | Re-run or inspect via shell |
| `terminalSelection` | *(not available)* | No equivalent — UI-specific feature |
| `githubRepo` | `Bash` | Use `git` CLI commands |
| `problems` | `Bash` | Run linter/compiler and parse output |
| `usages` | `Grep` | Text-based symbol search across codebase |
| `changes` | `Bash` | `git diff`, `git status` |
| `findTestFiles` | `Glob` | Pattern match test file naming conventions |
| `new` | `Write` | Create new files |

---

## Agent Frontmatter — Behavior in Claude Code

The YAML frontmatter in `.agent.md` files (`name`, `model`, `tools`) is **GitHub Copilot-specific** and should be **ignored** in Claude Code sessions.

- The `model:` field is irrelevant — Claude Code uses the active Claude model.
- The `tools:` list is irrelevant — apply the mapping table above instead.
- The `name:` and `description:` fields are informational only.

**Follow only the Markdown body** of each agent file (role, responsibilities, rules, workflow).

---

## Multi-Agent Simulation

Claude Code runs as a single session — there is no UI-level agent mode switching. TARS-UX multi-agent behavior is simulated within the session:

- Each agent's context is injected textually before that agent begins work.
- The `TARS-UX | AgentName` prefix convention applies as normal.
- Phase gates and handoffs work identically — the session pauses at each gate awaiting human approval.

---

## Known Limitations (BETA)

| Feature | GHCP | Claude Code |
|---|---|---|
| Visual agent mode switching (`@developer`) | ✅ | ❌ — text-based only |
| VS Code diagnostics panel (`problems` tool) | ✅ | ⚠️ — via `Bash` + linter |
| Terminal selection (`terminalSelection`) | ✅ | ❌ — no equivalent |
| `copilot-skill://` URI scheme | ✅ | ❌ — load skill files via `Read` instead |

These are platform constraints, not TARS-UX deficiencies. The workflow itself is unaffected.

---

## Removing BETA Status

Beta classification may be removed when:
1. A complete TARS-UX workflow (Phase 0–7) has been successfully executed end-to-end in Claude Code.
2. Tool mapping compensations have been validated in practice.
3. No phase gate failures or agent context loss observed across at least 3 separate sessions.

Update this file and `CLAUDE.md` header, then record in `CHANGELOG.md`.
