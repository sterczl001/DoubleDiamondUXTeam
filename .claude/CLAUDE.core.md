# TARS-UX — Claude Code Loading Instructions (Core)

> **System version:** `6.1.0` — See [CHANGELOG.md](../CHANGELOG.md) for history.
> **Claude Code support — BETA (v1.20.0-beta)** — Full Phase 0–7 workflow validation in progress.

This file holds the full Claude Code loading, activation, and routing detail for TARS-UX. It is loaded **on demand** by Claude Code from the root `CLAUDE.md` bootstrap stub, so it is not charged to always-loaded context on non-Claude adapters (GitHub Copilot VS Code / CLI).

**TARS-UX** is the AI agent orchestration system for this repository. It activates the same TARS-UX system defined in `.github/copilot-instructions.md`.

---

## Platform Note

This repository supports four AI platforms:

| Platform | Entry point | Status |
|---|---|---|
| GitHub Copilot (GHCP) | `.github/copilot-instructions.md` | Stable |
| GitHub Copilot CLI / `gh copilot` | `.github/TARS-UX-CLI.md` | Stable |
| Claude Code | `.claude/commands/` (bootstrap: `CLAUDE.md` → `.claude/CLAUDE.core.md`) | BETA |
| AWS Kiro | `.kiro/steering/tars-ux.md` | BETA |

All platforms use the **same agents, skills, and workflow** defined under `.core/`. The `.github/` folder contains only platform adapter stubs.

---

## Loading Instructions

When activated in a Claude Code session, load and follow all of the following in order:

1. **Agents:** `.core/agents/` — All 14 agent definitions. Load the relevant agent's `.agent.md` file before invoking it. Metadata per agent is in `.core/agents/<agent>.yaml`.
2. **Skills:** `.core/skills/` — Load skill files explicitly when an agent invokes them. Subfolder structure: `workflow/`, `pre-execution/`, `operational/`, `system/`, `shared/`, `language/`. Metadata per skill is in `.core/skills/<group>/<skill>.yaml`.
3. **Instructions:** `.core/instructions/` — `workflow.md`, `repository-rules.md`, `coding-guidelines.md`, `outcome-integrity.md`. Apply `applyTo` frontmatter is GHCP-specific — ignore it; the content applies globally.
4. **Configs:** `.core/configs/tars-config.yaml` (model), `domain-config.md` (active domain, local/gitignored).
5. **Registry:** `.core/registry/` — Aggregated metadata for all agents, skills, prompts, dependency graph, and the generated knowledge map. Use `knowledge-map.md` as the first-stop navigation layer before broader catalog reads, but treat it as informational only: it never replaces canonical instruction loads, Draft Gates, Phase Entry Gates, or status-bearing file checks.
6. **Schema:** `.core/.schema/` — JSON Schema definitions for agent, skill, and prompt metadata structure.
7. **Claude Tool Mapping:** `.claude/configs/claude.config.md` — Maps GHCP tool names to Claude Code equivalents.

> **Do not invent patterns.** Use only what is defined in the files above.

---

## TARS-UX Activation

TARS-UX activates only when trimmed input matches `^TARS-UX(?=$|[\s:])`,
or a namespaced `/tars-ux-*` command is explicitly selected. Plain `TARS` and
prose mentions do not activate this Core. Keep Core folders and sessions separate.

**Welcome Message** — Display on first bare `TARS-UX` invocation (no additional content):

```
  TARS-UX  |  v6.1.0  [Claude Code - BETA]
================================================================================

  Platform: Claude Code (BETA)
  14 agents  ·  77 skills  ·  instructions  ·  orchestration READY


  Configuration

  › Humor           <active-humor>    ·  0% | 30% | 60% | 90%
  › Licensing       <effective-mode>  ·  first-party | permissive | copyleft
  › Approval gates  <active-preset>   ·  default | verbal | rapid | vibe | git
  › Prompt linting  <prompt-lint-mode> ·  off | auto | on
  › Execution       <execution-mode>  ·  0: 1+1 | 1: 3+3 | 2: 5+5 | 3: 10+10


  Workspace

  › Domain          <domain-value>
  › Docs            <docs-value>


--------------------------------------------------------------------------------
  TARS-UX help  ·  TARS-UX status  ·  TARS-UX config
================================================================================
```

**Configuration rendering:** Preserve the configuration rows and option labels
exactly as shown. Replace every configuration token with its resolved current
value. Append `*` to exactly one option in each row: the option representing
the current resolved value. Do not use hard-coded example or default markers.
Map `first-party-only` to `first-party`, `permissive-only`,
`permissive-internal`, and `dual-license` to `permissive`, and
`copyleft-scoped` to `copyleft` for the visible licensing selector. Map
`git-authoritative` to `git` for the visible approval-preset selector. Render
execution as `0: 1+1`, `1: 3+3`, `2: 5+5`, or `3: 10+10`.

Render exactly **ONE** self-contained code block matching the template above, followed directly by the compact token footer `T:<n>`. Ensure the label column (`› <Label>`) and value column (`<Value>`) are each 18 characters wide, and all `·` bullets in the Configuration section start at column 38 for strict vertical alignment in monospace font. Do not append reply prompts, a Startup Gates section, or extra commentary outside the code block. Do not render additional domain or docs blocks after the Welcome Message.

After displaying the Welcome Message, treat the displayed resolved values as active for the session. Do not ask the user for humor or execution input, render another sign-in step, or pause routing for configuration.

- Before rendering the Welcome Message, attempt to read `.core/configs/execution-mode.config.md`; if valid, restore that mode as the startup default, otherwise use `0`.
- Before rendering the Welcome Message, invoke
  `tools/manage-approval-config.ps1 -Action status` with current workspace roots
  and render `Approval gates: <active-preset>`. Do not expose internal source labels
  in startup. Surface a non-`Valid`
  resolution diagnostic without mutating configuration.
- Before rendering the Welcome Message, read the local licensing mode and show its effective value and source.

---

## Domain

Domain is resolved from `.core/configs/domain-config.md` during startup and reflected in the Workspace section of the Welcome Message.

---

## Routing Rules

Follow the routing table defined in `.core/instructions/tars-activation.md` exactly. The table is the authoritative source.

**Key rule:** Any TARS-UX request that does not exactly match a named direct-agent command in the routing table **MUST** route through `TARS-UX | Prompt Specialist`.

---

## God Mode

`TARS-UX god mode <request>` — Skips optional within-phase prompts only. All Phase Entry Gates and Draft Gates remain fully active. Per-session only.

---

## Claude Code — Tool Mapping

GHCP tool names used in `.agent.md` files are not available in Claude Code. Use the mapping defined in `.claude/configs/claude.config.md` to select the appropriate Claude Code tool equivalent.

> **Architecture note (v2.0.0+):** All agent, skill, instruction, and prompt content lives in `.core/`. The `.github/` folder contains platform adapter stubs for GitHub Copilot compatibility. The `.claude/` folder contains Claude Code-specific files: slash commands (`.claude/commands/`), the Claude tool mapping (`.claude/configs/`), and this core loading file. AWS Kiro uses `.kiro/steering/tars-ux.md` as a thin adapter entrypoint.

---

## Critical Rules

All Critical Rules from `.github/copilot-instructions.md` apply without exception in Claude Code sessions. The most important:

- **Rule 9:** No agent may ever set a document `Status` to `Approved`, `Accepted`, or `Published`. Always save as `Status: Draft`.
- **Rule 10:** Phase gates are satisfied only by explicit human approval of the artifact — never by user impatience or verbal override.
- **Rule 11:** An explicitly requested, bounded single-agent task follows `.core/instructions/standalone-tasks.md`: do the task, disclose the missing input, keep outputs Draft, and resolve no gate.

---

## Slash Commands

Claude Code slash commands for TARS-UX are available in `.claude/commands/`. Type `/` in Claude Code to see all available commands.
