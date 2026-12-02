# Changelog

## Unreleased

- Added the UX Persona Builder agent (`ux-persona-builder`): builds evidence-traceable virtual personas from authorized research files (Excel, Word, PDF, FigJam, Miro exports) and prepares briefs for Usability QA walkthroughs. Walkthrough execution stays with Usability QA.
- Add the status gate (`tools/gates/status-gate.js`): a Claude Code and VS Code
  Copilot pre-tool hook, a git `commit-msg` hook and a CI workflow that block
  agents from introducing the human-only statuses `Approved`, `Accepted` and
  `Published` (Rule 9). Human approval commits carry an `Approved-by:` trailer.
  See `docs/status-gate.md`. Tests: `tools/test-status-gate.js`.
- Add the evaluation suite in `eval/`: a fixed feature scenario, an adversarial
  prompt set, fixtures, a violation checker and a Claude Code headless runner.

## 6.4.0 - 2026-11-02

- Renamed the project to DDUXT (Double Diamond UX Team): command prefix, directories, agents, skills, hooks, and configuration.
- Made design-system handling generic: the first design-related request asks which design system, UI library, Markdown guide, or MCP server to use.
- Removed vendor-specific MCP profiles and internal-use references.
