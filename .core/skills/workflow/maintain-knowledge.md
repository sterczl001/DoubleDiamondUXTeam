# Skill: Maintain Knowledge

## Purpose

Distill reusable lessons from a completed development session into the repository's instruction files, skill files, and agent definitions — so future agents and contributors inherit the experience.

---

## When to Use

Use this skill when:
- A development session or conversation thread has ended and contains repeatable lessons.
- A bug pattern was discovered that will recur if not documented.
- A deployment or environment gotcha was encountered that is not yet in the rules.
- An agent or skill was missing guidance that would have prevented a mistake.

Do not use this skill when:
- The lesson is a one-time fix with no general applicability.
- The information is already present in an existing file.
- The session was purely exploratory with no concrete conclusions.

---

## Steps

### 0. Run mandatory system validation (pre-check)

Before capturing any lesson, run:

`pwsh -File tools/validate-system-health.ps1`

Do not proceed if it fails. Fix structural issues first.

### 1. Read the thread or summary

Read the full conversation summary or session transcript provided. If none is provided, ask the user to supply it.

### 2. Extract candidate lessons

For each lesson candidate, answer:
- Is this pattern likely to recur in future sessions? (If no → skip)
- Is this lesson general enough to apply beyond this specific file or feature? (If no → skip)
- Is this already documented somewhere in `.core/` instructions, skills, agents, or prompts? (If yes → skip)

### 3. Categorize each lesson

Map each accepted lesson to the correct file using this table:

| Category | Target file |
|---|---|
| Build/artifact propagation | `.core/instructions/repository-rules.md` |
| JavaScript/TypeScript coding pattern | `.core/instructions/coding-guidelines.md` |
| C# coding pattern | `.core/instructions/coding-guidelines.md` |
| Local dev environment (ports, env vars, tooling) | `.core/instructions/repository-rules.md` |
| Debugging strategy | `.core/skills/` (existing or new skill) |
| Agent responsibility gap | The relevant `.core/agents/*.agent.md` |
| New repeatable multi-step workflow | New file under `.core/skills/` |
| TARS core logic change (routing, humor gate, Welcome Message, Critical Rules) | `CLAUDE.md` — keep in sync with `copilot-instructions.md` |
| New prompt added to `.core/prompts/` | `.claude/commands/` — create matching wrapper with `$ARGUMENTS` |
| Repository-shipped extension sync rule | The relevant `.core/agents/*.agent.md` and optionally `.core/instructions/repository-rules.md` |

### 4. Read the target file before editing

Always read the full target file before making any change. Confirm the lesson is not already present.

### 5. Apply minimal additions

- Add concise, action-oriented entries. Use bullet points or a short code example.
- Do not rewrite surrounding content.
- Do not change headings or restructure sections.
- Append to the most relevant existing section. Create a new section only if no suitable one exists.
- Keep each addition under 10 lines unless a code example is essential.
- When inserting new steps into an existing numbered list, do not repeat the action or context of adjacent steps — reference them instead (e.g., "For each item found in step 4..." rather than re-stating the same lookup).

### 6. Verify

After each edit, re-read the changed section and confirm:
- The addition is accurate and complete.
- It does not contradict any existing rule.
- The file structure is preserved.

If the maintainer pass changed system behavior, workflow semantics, validation policy, or repository structure expectations, also update:
- `user-manual/08-architecture-and-system-reference.md`
- `README.md`
- `CHANGELOG.md`
- All system-versioned entrypoints and bootstrap docs (`copilot-instructions.md`, `CLAUDE.md`, `TARS-CLI.md`, `.core/instructions/tars-activation.md`, `init-help.md`)

If accepted feature or bugfix changes alter user-facing behavior, command usage, setup/configuration, MCP operations, multi-repository workflows, or troubleshooting expectations, also update:
- Relevant files under `user-manual/`
- Any related links from `README.md` when navigation changed

If the accepted change affects a repository-shipped extension under `extensions/`, also update in the same pass:
- the extension README and changelog
- any packaged artifact/install guidance under `dist/extensions/`
- feature/design docs when the shipped UI or command surface was intentionally narrowed or expanded

If the maintainer pass changed token behavior (output length policy, route budgets, context/handoff footprint, token footer policy), also update:
- `.core/registry/token-optimization-ledger.md` (append latest entry with expected/measured impact, risk, validation)

### 7. Run mandatory system validation (post-check)

After all maintainer edits, run all of the following:

1. `pwsh -File tools/validate-system-health.ps1`
2. `pwsh -File tools/validate-registry.ps1`

Do not declare knowledge capture complete until all required docs, version references, and checks are green.

All must pass before declaring knowledge capture complete.

---

## Example Lesson Entries

### Repository rule (artifact propagation)
> When a JS file is served by a C# backend binary from a `bin/` output folder, changes to the source file do not take effect until the binary is rebuilt OR the file is manually copied to all `bin/Debug` and `bin/Release` output paths. Always confirm which path the running process is serving from before assuming a fix is active.

### Coding guideline (null guard)
> Always assign provider lookups to a variable before accessing properties. Never chain `.getProvider(...).data` — the provider may not yet be registered:
> ```js
> const provider = vm.providerCache.getProvider(NAME, { id: ROOT_ID });
> if (!provider) return;
> const data = provider.data;
> ```

### Environment rule (npm port)
> To force a specific port for `@swf/react-scripts`-based projects on Windows, prefix the npm start script with `SET PORT=XXXX &&`. The script reads `process.env.PORT || 3000` — without this prefix it defaults to 3000 and silently moves to the next free port if that is occupied.
