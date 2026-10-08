# Documentation Location Configuration — Template

> **This is a template.** To configure documentation placement, copy this file to `docs-location.config.md` in the same directory, then update the `mode` value below.
>
> `docs-location.config.md` may remain committed to git if using only `centralized`/`distributed` modes. Gitignore only if custom absolute paths are added in future versions.

---

## SETUP

1. Copy this file: `.core/configs/templates/docs-location.config.template.md` → `.core/configs/docs-location.config.md`
2. Set `mode` to `centralized` or `distributed` based on your workflow needs
3. Commit or gitignore based on whether you use custom paths (future feature)

---

# Documentation Location Configuration

This file controls where **TARS** agents save documentation artifacts across multi-repository workspaces.

> **When changing the mode:** Update the `mode` value below. Config changes take effect on next TARS activation (new session).

---

## Placement Mode

```yaml
mode: centralized
repository-resolution: none
fallback: tars
```

**Valid values:**
- `centralized` — All documentation saves to TARS repository `docs/` folder structure (default, backward compatible)
- `distributed` — Documentation is co-located with the code it documents (context-aware placement)

**Repository resolution values:**
- `none` — Ignore deployment registry and use existing docs placement behavior (default)
- `heuristic` — Use current-path / implementation-change heuristics
- `registry` — Resolve the active project through the deployment registry before smart placement

**Fallback values when `repository-resolution: registry` cannot select one writable project:**
- `tars` — Save to TARS docs (default)
- `current-path` — Fall back to current distributed heuristic
- `error` — Stop before writing and report the repository-context diagnostic

---

## Custom Path Templates (Optional)

Override smart placement rules with explicit paths for each document type:

```yaml
mode: distributed
repository-resolution: registry
fallback: current-path
custom-paths:
  briefs: /absolute/path/to/briefs/
  research: /absolute/path/to/research/
  requirements: /absolute/path/to/requirements/
  architecture: /absolute/path/to/architecture/
  interaction: /absolute/path/to/interaction/
  gui: /absolute/path/to/gui/
  content: /absolute/path/to/content/
  validation: /absolute/path/to/validation/
  features: /absolute/path/to/features/
  adr: /absolute/path/to/adr/
  state: /absolute/path/to/state/
```

**When to use:** You have a specific folder structure that differs from TARS smart placement rules.

**Rules:**
- Custom paths are **only used in `distributed` mode** — ignored in `centralized` mode
- Paths must be **absolute** (e.g., `c:/repos/myapp/docs/`, `/home/user/docs/`)
- Paths are **relative to workspace root** if they start with `.` or `..` (e.g., `../myapp/docs/`)
- Custom paths are **optional** — omit any entry to use smart placement for that document type
- If a custom path entry exists but is invalid, TARS falls back to smart placement with a warning

**Supported document types:**
- `briefs` — Feature Briefs
- `research` — Desk Research reports
- `requirements` — UX Requirements packages
- `architecture` — UX Architecture (information architecture) documents
- `interaction` — Interaction Design specs
- `gui` — GUI Design specs
- `content` — UX Writing / content design documents
- `validation` — Usability QA reports
- `features` — Feature Documentation
- `adr` — Architecture Decision Records
- `state` — Workflow State files (optional override — defaults to TARS repo for session continuity)

---

## Mode Behavior

### Centralized Mode (Default)

All documentation artifacts save to the TARS repository:
- Feature Briefs → `<tars-repo>/docs/briefs/`
- Desk Research → `<tars-repo>/docs/ux/research/`
- UX Requirements → `<tars-repo>/docs/ux/requirements/`
- UX Architecture → `<tars-repo>/docs/ux/architecture/`
- Interaction Design → `<tars-repo>/docs/ux/interaction/`
- GUI Design → `<tars-repo>/docs/ux/gui/`
- UX Content/Copy → `<tars-repo>/docs/ux/content/`
- Usability QA Reports → `<tars-repo>/docs/ux/validation/`
- Feature Documentation → `<tars-repo>/docs/features/`
- ADRs → `<tars-repo>/docs/adr/`
- Workflow State → `<tars-repo>/docs/state/`

**When to use:** Single repository projects, cross-cutting documentation needs, centralized documentation maintenance.

**Behavior:** No prompts—agents save automatically to TARS repo.

---

### Distributed Mode

Documentation is placed in context-appropriate locations based on where the feature is implemented:

**Smart Placement Rules:**
- **Feature Briefs, Desk Research & UX Requirements:** Active repo `docs/briefs/`, `docs/ux/research/`, `docs/ux/requirements/` (fallback to TARS if no implementation yet)
- **UX Architecture (multi-layer):** Active repo `docs/ux/architecture/`
- **UX Architecture (single-layer):** Active repo root
- **Interaction Design, GUI Design, UX Content, Usability QA:** Active repo `docs/ux/interaction/`, `docs/ux/gui/`, `docs/ux/content/`, `docs/ux/validation/`
- **Feature Documentation:** Next to feature code (e.g., `src/services/MyFeature/README.md`)
- **ADRs (multi-layer):** Active repo `docs/adr/`
- **ADRs (single-layer):** Active repo root
- **Workflow State:** Always TARS `docs/state/` (centralized for workflow continuity)

**Active repository detection:** The repository where implementation code was added during Phase 5.

**Registry-aware repository resolution:** When `repository-resolution: registry`, TARS invokes `resolve-repository-context` before smart placement. If a unique writable project is selected, docs save relative to that project. If the project is read-only, disabled, missing, or ambiguous, TARS applies `fallback`.

**Phase 0-2 default:** Feature Briefs, Desk Research, and UX Requirements save to TARS docs unless a writable project was explicitly selected through supported registry context. TARS must not invent an implementation target before architecture work exists.

**Single-layer vs multi-layer:** Automatically detected by counting repositories with code changes. Single-layer = one repo; multi-layer = two or more repos.

**When to use:** Multi-repository projects, documentation ownership follows code ownership, team-specific repository structures.

**Behavior:**
- **With God Mode active** (`TARS god mode <request>`): Agents place documents autonomously using smart placement rules—no prompts.
- **Without God Mode:** Agents prompt before each save: "Save to: (1) TARS docs/, (2) Active repo [computed path], (3) Custom path?"

---

## Session Overrides

You can override the configured mode for a single session using init prompt frontmatter:

```markdown
> **Docs mode:** distributed
```

or

```markdown
> **Docs mode:** centralized
```

The override applies to the entire session (all features in that session). Next session reverts to the config file value.

---

## Backward Compatibility

If this config file does not exist, TARS defaults to `centralized` mode—preserving the behavior of all previous TARS versions.

Existing TARS installations continue to work without modification.

---

## Examples

### Example 1: Centralized (Single Repo or Cross-Cutting Docs)

```
mode: centralized
```

All docs save to TARS repo `docs/` — current behavior preserved.

---

### Example 2: Distributed (Multi-Repo with God Mode)

```
mode: distributed
repository-resolution: registry
fallback: current-path
```

Run with: `TARS god mode implement <feature>`

Agents autonomously place docs:
- Briefs/Research/Requirements → TARS (no implementation yet)
- UX Architecture/Interaction/GUI docs → Active repo (where implementation work is tracked)
- Feature docs → Next to code
- No prompts—fully automated in God Mode

---

### Example 3: Distributed (Multi-Repo, Interactive)

```yaml
mode: distributed
repository-resolution: registry
fallback: error
```

Run with: `TARS implement <feature>`

Agents prompt for each document:
```
Save Feature Brief to:
(1) TARS docs/briefs/
(2) Active repo docs/briefs/  [c:\repos\myapp\docs\briefs\my-feature.md]
(3) Custom path
```

User selects 1, 2, or 3 for each document type.

---

### Example 4: Custom Path Templates

custom-paths:
  briefs: c:/docs/centralized/briefs/
  requirements: c:/docs/centralized/requirements/
  architecture: ../myapp-backend/architecture/
  features: ../myapp-backend/src/
  adr: ../myapp-backend/decisions/
```

Run with: `TARS god mode implement <feature>`

Agents use explicit paths:
- Briefs → `c:/docs/centralized/briefs/my-feature.md`
- UX Requirements → `c:/docs/centralized/requirements/my-feature.md`
- UX Architecture → `c:/repos/myapp-backend/architecture/my-feature.md`
- Features → `c:/repos/myapp-backend/src/my-feature.md`
- ADRs → `c:/repos/myapp-backend/decisions/001-title.md`
- State → TARS `docs/state/` (custom path omitted, defaults to TARS)

---

## Notes

- **Phase 0–2 documents (Briefs, Research, Requirements):** In distributed mode, these save to TARS by default since no "active repo" is known yet (implementation hasn't started). User may manually move them later if desired.
- **Workflow state files:** Always centralized (TARS `docs/state/`) regardless of mode—workflow tracking must remain centralized for session continuity.
- **Existing documents:** Config change does not move existing docs—only affects new documents. User may manually relocate existing docs if switching modes mid-project.

---

## What This Controls

When any TARS agent saves a status-bearing document (Feature Brief, Desk Research, UX Requirements, UX Architecture, Interaction Design, GUI Design, UX Content, Usability QA Report, Feature Documentation, ADR, Workflow State):

1. Agent invokes `.core/skills/shared/resolve-docs-path.md`
2. Skill reads this config file (or session override if present)
3. Skill computes the target path based on mode and document type
4. Agent saves to the computed path

All documentation-producing agents (Product Owner, UX Desk Researcher, UX Requirements Engineer, UX Architect, Interaction Designer, Figma-GUI Designer, UX Writer, Usability QA, Documentation Writer) honor this configuration uniformly.
