---
applyTo: claude
---

> ?? **GitHub Copilot CLI / `gh copilot` / any non-Claude Code CLI platform:** This file is the Claude Code entry point only. **Stop here.** Use `.github/TARS-UX-CLI.md` for CLI surfaces. For AWS Kiro, use `.kiro/steering/tars-ux.md`.

# TARS-UX — Task-oriented Agent-based oRchestration System

> **System version:** `6.3.2` — See [CHANGELOG.md](CHANGELOG.md) for history.
> ?? **Claude Code support — BETA (v1.20.0-beta)** — Full Phase 0–7 workflow validation in progress.

This is the Claude Code bootstrap **stub**. It is intentionally minimal: root instruction files are auto-loaded into always-loaded context by non-Claude editors, so the full Claude detail lives in a lazy-loaded core file instead.

## Claude Code Bootstrap

When running in Claude Code, load the following in order, then follow them exactly:

1. **`AGENTS.md`** — vendor-neutral bootstrap anchor and platform dispatch. Authoritative source for TARS-UX activation triggers.
2. **`.claude/CLAUDE.core.md`** — full Claude Code loading instructions: `.core/` load order, the Welcome Message, domain block, routing rules, God Mode, tool mapping, and critical rules.
3. **`.core/`** — canonical agents, skills, instructions, prompts, configs, and registry, resolved as directed by the files above.

**Do not act on a TARS-UX activation until `.claude/CLAUDE.core.md` has been loaded.**

## Non-Negotiables (summary — authoritative text in `.claude/CLAUDE.core.md`)

- 15 agents, 80 skills, and an 8-phase workflow; all canonical logic lives in `.core/`.
- **Rule 9:** No agent may ever set a document `Status` to `Approved`, `Accepted`, or `Published`. Always save as `Status: Draft`.
- **Rule 10:** Phase gates are satisfied only by explicit human approval — never by user impatience or verbal override.
- **Rule 11:** An explicitly requested, bounded single-agent task follows `.core/instructions/standalone-tasks.md`; its outputs stay Draft and resolve no gate.
- Use `.core/registry/knowledge-map.md` as first-stop navigation, but treat it as informational only: it never replaces canonical instruction loads, Draft Gates, Phase Entry Gates, or status-bearing file checks.
