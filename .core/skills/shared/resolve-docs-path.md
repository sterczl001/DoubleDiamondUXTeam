# Shared Skill: Resolve Documentation Path

> **CLI Summary** — Use this block in context-limited sessions:
> 1. Read `.core/configs/docs-location.config.md` → `mode` (`centralized`|`distributed`), optional `repository-resolution`, optional `fallback`. Missing/invalid mode → `centralized`.
> 2. Check init prompt for `> **Docs mode:** <value>` → session override.
> 3. If `centralized` → `<tars-repo>/docs/<type>/<feature>.md` — done.
> 4. If `distributed` and `repository-resolution: registry` → invoke `resolve-repository-context` with `operation-type: docs-write`.
> 5. If registry context resolves to a writable unique project → use that project for smart placement. If read-only/disabled/ambiguous → apply `fallback` (`tars`|`current-path`|`error`).
> 6. If no registry resolution applies → detect active repo from Phase 5/6 file changes (repo with most mods; Phase 0-2 → TARS fallback).
> 7. God Mode active → compute path autonomously, announce result. Inactive → prompt: `(1) TARS / (2) Active [path] / (3) Custom`.
> 8. Smart placement: multi-layer → `docs/ux/architecture/` or `docs/adr/`; single-layer → repo root; feature → next to code.
> 9. Create target folder if missing. Return absolute path.

---

## Parameters

| Parameter | Required | Values | Default |
|---|---|---|---|
| `document-type` | Yes | `brief` `research` `requirements` `architecture` `interaction` `gui` `content` `validation` `feature` `adr` `state` | — |
| `feature-name` | Yes | kebab-case | — |
| `feature-scope` | No | `single-layer` `multi-layer` `unknown` | `unknown` |
| `implementation-location` | No (feature docs only) | relative path | — |

---

## Step 0: Check Session Context Cache

Before reading any file, scan the visible conversation history for a `<!-- TARS-SESSION-CONTEXT` block. If found and it contains `docs-mode:`, use that value as `effective-mode` and skip Step 1 — proceed directly to Step 1B or Step 2. This avoids re-reading `docs-location.config.md` when the mode was already resolved by a prior agent this session.

---

## Step 1: Read & Cache Config

Read `.core/configs/docs-location.config.md` once per session:
- Missing → `mode = centralized`, `repository-resolution = none`, `fallback = tars`
- Present → parse `mode`, optional `repository-resolution`, optional `fallback`, and optional `custom-paths`; invalid `mode` → warn + fallback `centralized`
- Invalid `repository-resolution` → warn + use `none`
- Invalid `fallback` → warn + use `tars`

Check for session override: `> **Docs mode:** <value>` in init prompt overrides config.

Cache `effective-mode`, `repository-resolution`, `fallback`, and `custom-paths` for session — do not re-read on subsequent calls.

---

## Step 1B: Custom Path Override

If `custom-paths.<document-type>` exists in config **and** `effective-mode = distributed`:
- Absolute path → use as-is; relative → resolve from workspace root; invalid → warn + fall through to Step 3/4
- Construct: `<custom-path>/<feature-name>.md` (ADRs: `<adr-number>-<title>.md`)
- Create folder, return path — **done** (skip Steps 2–6)

Custom paths are ignored in `centralized` mode.

---

## Step 2: Check God Mode

- `TARS god mode` active → `god-mode-active = true` → autonomous placement
- Otherwise → `god-mode-active = false` → interactive prompt

---

## Step 3: Centralized Mode

Return `<tars-repo>/docs/<folder>/<feature-name>.md`:

| type | folder |
|---|---|
| `brief` | `docs/briefs/` |
| `research` | `docs/ux/research/` |
| `requirements` | `docs/ux/requirements/` |
| `architecture` | `docs/ux/architecture/` |
| `interaction` | `docs/ux/interaction/` |
| `gui` | `docs/ux/gui/` |
| `content` | `docs/ux/content/` |
| `validation` | `docs/ux/validation/` |
| `feature` | `docs/features/` |
| `adr` | `docs/adr/` |
| `state` | `docs/state/` |

`state` always uses TARS `docs/state/` regardless of mode. Create folder if missing. Return path — **done**.

---

## Step 4: Distributed Mode

### 4A: Registry-Aware Repository Resolution

If `repository-resolution = registry`:

1. Invoke `.core/skills/shared/resolve-repository-context.md` with `operation-type: docs-write`.
2. If context returns `mode: single-repo`, continue to 4B.
3. If context returns one active writable project, set `active-repo = <host-root>` and continue to 4C.
4. If context is read-only, disabled, missing, or ambiguous:
  - `fallback: tars` → set `active-repo = TARS` and continue to 4C.
  - `fallback: current-path` → continue to 4B.
  - `fallback: error` → stop before writing and report the repository-context diagnostic.

Phase 0-2 documents (`brief`, `research`, `requirements`) default to TARS docs unless a writable project was explicitly selected through supported registry context. Do not invent an implementation target before architecture work exists.

### 4B: Detect Active Repository

- Phase 0-2 (brief/research/requirements) → `active-repo = TARS` (no implementation yet)
- Phase 5+ (GUI design onward) → analyze file modifications, group by repo root, exclude TARS:
  - 1 non-TARS repo changed → `active-repo = that repo`, `feature-scope = single-layer`
  - 2+ repos changed → `active-repo = repo with most changes`, `feature-scope = multi-layer`
  - Tie → backend > frontend > persistence heuristic; still tied → first alphabetically, `multi-layer`
  - No changes detected → warn, fallback to TARS

Cache `active-repo` and `feature-scope` for workflow.

### 4C: Interactive vs Autonomous Placement

**God Mode active:** go to 4D, announce path in response.

**God Mode inactive:** compute suggested path (4D), then prompt:
```
Save <type> to:  (1) TARS docs/<type>/  (2) Active repo [<path>]  (3) Custom path
```
Wait for reply → return selection (option 3 accepts any input, no validation).

### 4D: Smart Placement Rules

| type | scope | path |
|---|---|---|
| `brief` | any | `<active-repo>/docs/briefs/<feature>.md` (TARS if Phase 0) |
| `research` | any | `<active-repo>/docs/ux/research/<feature>.md` (TARS if Phase 0-1) |
| `requirements` | any | `<active-repo>/docs/ux/requirements/<feature>.md` (TARS if Phase 0-2) |
| `architecture` | multi-layer / unknown | `<active-repo>/docs/ux/architecture/<feature>.md` |
| `architecture` | single-layer | `<active-repo>/<feature>.md` (repo root) |
| `interaction` | any | `<active-repo>/docs/ux/interaction/<feature>.md` |
| `gui` | any | `<active-repo>/docs/ux/gui/<feature>.md` |
| `content` | any | `<active-repo>/docs/ux/content/<feature>.md` |
| `validation` | any | `<active-repo>/docs/ux/validation/<feature>.md` |
| `feature` | — | `<impl-location>/README.md` if provided; else detect from Phase 6 changes; fallback `docs/features/<feature>.md` |
| `adr` | multi-layer / unknown | `<active-repo>/docs/adr/<feature>.md` |
| `adr` | single-layer | `<active-repo>/<feature>.md` (repo root) |
| `state` | any | `<tars-repo>/docs/state/<feature>.md` (always TARS) |

---

## Steps 5–6

**Step 5:** Create target folder (idempotent).
**Step 6:** Return absolute path to calling agent for use in `create_file` / `editFiles`.

---

## Error Handling

| Condition | Behavior |
|---|---|
| Config malformed | Warn + `mode = centralized` |
| `mode` field missing | Warn + `mode = centralized` |
| `mode` value unrecognized | Warn + `mode = centralized` |
| `repository-resolution` value unrecognized | Warn + `repository-resolution = none` |
| `fallback` value unrecognized | Warn + `fallback = tars` |
| Custom path invalid | Warn + fall through to smart placement |
| Registry docs target read-only/disabled/ambiguous | Apply `fallback`; if `error`, stop before write |
| Active repo indeterminate | Warn + fallback TARS repo |
| `implementation-location` missing (feature docs) | Detect from Phase 6 or fallback to `docs/features/` |

---

## Guardrails

- This skill computes paths only — never modifies document content.
- Always check God Mode before prompting.
- Always fallback to centralized on any config error.
- Do not validate custom paths (user responsibility).
- Do not write docs into read-only, disabled, or ambiguous registered projects.
- Always create folder before returning path.
