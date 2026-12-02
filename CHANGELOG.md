# Changelog

## Unreleased (design system and Open Design)

- Add the Design System Author agent (17 agents) and the `author-design-md` skill:
  creates or updates the product-root `DESIGN.md` in the open DESIGN.md format
  (YAML tokens plus Markdown rationale), with source locators, WCAG contrast
  checks and optional linting. Output stays Draft and resolves no gate.
- Make Open Design a full GUI path: add `ensure-open-design-access` (read-only
  verification, consent, `od mcp install` setup only after a yes), pass
  `DESIGN.md` into the Open Design project before runs, record project, run and
  artifact, and let Usability QA test Open Design prototypes in the browser as
  `prototype runtime`. Skills: 83.

## Unreleased

- Added the UX Persona Builder agent (`ux-persona-builder`): builds evidence-traceable virtual personas from authorized research files (Excel, Word, PDF, FigJam, Miro exports) and prepares briefs for Usability QA walkthroughs. Walkthrough execution stays with Usability QA.

## 6.4.0 - 2026-11-02

- Renamed the project to DDUXT (Double Diamond UX Team): command prefix, directories, agents, skills, hooks, and configuration.
- Made design-system handling generic: the first design-related request asks which design system, UI library, Markdown guide, or MCP server to use.
- Removed vendor-specific MCP profiles and internal-use references.
