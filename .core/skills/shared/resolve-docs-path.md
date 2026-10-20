# Shared Skill: Resolve Documentation Path

> **CLI Summary** — Use this block in context-limited sessions:
> 1. Read `.core/configs/docs-location.config.md` → `mode` (`centralized`|`distributed`), optional `repository-resolution`, optional `fallback`. Missing/invalid mode → `centralized`.
> 2. Check init prompt for `> **Docs mode:** <value>` → session override.
> 3. Resolve write context before every branch, including custom and centralized paths.
> 4. If a deployment registry exists, invoke `resolve-repository-context` with `operation-type: docs-write`; unresolved/read-only/disabled/ambiguous targets block without fallback.
> 5. Use only validated writable roots. In single-repo mode use the authorized workspace/TARS-UX root; never select sibling repos by modification counts.
> 6. Select centralized folders from Step 3, or distributed placement from Step 4; normalize and validate custom paths.
> 7. God Mode active → compute path autonomously, announce result. Inactive → prompt: `(1) TARS-UX / (2) Active [path] / (3) Custom`.
> 8. UX-owned placement stays under `docs/tars-ux/` for every scope; do not overwrite a shared root document.
> 9. Validate final containment/permissions in Step 5 before creating a folder; return absolute path.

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

Before reading any file, scan the visible conversation history for a `<!-- TARS-UX-SESSION-CONTEXT` block. If found and it contains `docs-mode:`, use that value as `effective-mode` and skip only Step 1 — proceed to Step 1A, then Step 1B. This avoids re-reading `docs-location.config.md` when the mode was already resolved by a prior agent this session.

Cache is a placement hint, never write authorization. Always execute Step 1A
for the current target even when configuration is cached.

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

## Step 1A: Resolve Write Authorization

Before any path branch or folder creation, check for an active deployment registry.
If present, invoke `resolve-repository-context` with `operation-type: docs-write`
regardless of placement mode or cached configuration. Read-only, disabled, missing,
ambiguous or non-write-authorized context blocks; `fallback` cannot override it.
In single-repo mode use only the explicitly authorized workspace/TARS-UX root.

Record the approved root for this document. Centralized/state placement uses the
authorized TARS-UX root but does not bypass a blocking project-context check. Another
root requires explicit user selection and independent write authorization. Never
inspect sibling repositories or infer permission from file modifications.

---

## Step 1B: Custom Path Override

If `custom-paths.<document-type>` exists in config **and** `effective-mode = distributed`:
- Absolute path → validate against the authorized root; relative → resolve from that root, not an arbitrary workspace root
- Construct: `<custom-path>/<feature-name>.md` (ADRs: `<adr-number>-<title>.md`)
- Require an explicitly UX-owned directory; reject another Core's artifact tree
  or a shared root document. Existing shared documents need a separate coordinated
  update task, not an automatic placement override.
- Route the candidate to Step 5 for containment/permission checks; do not create folders or return early

Custom paths are ignored in `centralized` mode.

---

## Step 2: Check God Mode

- `TARS-UX god mode` active → `god-mode-active = true` → autonomous placement
- Otherwise → `god-mode-active = false` → interactive prompt

---

## Step 3: Centralized Mode

Construct `<tars-repo>/<folder>/<feature-name>.md` (folder values already include `docs/`):

| type | folder |
|---|---|
| `brief` | `docs/tars-ux/briefs/` |
| `research` | `docs/tars-ux/ux/research/` |
| `requirements` | `docs/tars-ux/ux/requirements/` |
| `architecture` | `docs/tars-ux/ux/architecture/` |
| `interaction` | `docs/tars-ux/ux/interaction/` |
| `gui` | `docs/tars-ux/ux/gui/` |
| `content` | `docs/tars-ux/ux/content/` |
| `validation` | `docs/tars-ux/ux/validation/` |
| `feature` | `docs/tars-ux/features/` |
| `adr` | `docs/tars-ux/adr/` |
| `state` | `docs/tars-ux/state/` |

`state` always uses authorized TARS-UX `docs/tars-ux/state/` regardless of mode. Route the
candidate to Step 5; no branch may create folders or return before validation.

---

## Step 4: Distributed Mode

### 4A: Registry-Aware Repository Resolution

If a deployment registry exists, reuse the current Step 1A validated context:

1. Invoke `.core/skills/shared/resolve-repository-context.md` with `operation-type: docs-write`.
2. If context returns `mode: single-repo`, continue to 4B.
3. If context returns one active writable project, set `active-repo = <host-root>` and continue to 4C.
4. If context is read-only, disabled, missing, ambiguous or non-write-authorized:
   stop before writing and report the diagnostic. Do not choose another root by fallback.

Phase 1-2 documents (`brief`, `research`, `requirements`) default to TARS-UX docs unless a writable project was explicitly selected through supported registry context. Do not invent an implementation target before architecture work exists.

### 4B: Detect Active Repository

- Use the explicitly selected, validated writable root; if none was selected in
  single-repo mode, use the authorized TARS-UX/workspace root.
- Do not scan sibling repositories, count modifications or use alphabetical/backend
  tie-breaks to select a write target. Ambiguous placement requires user selection.

Cache `active-repo` and `feature-scope` for workflow.

### 4C: Interactive vs Autonomous Placement

**God Mode active:** go to 4D, announce path in response.

**God Mode inactive:** compute suggested path (4D), then prompt:
```
Save <type> to:  (1) TARS-UX docs/<type>/  (2) Active repo [<path>]  (3) Custom path
```
Wait for reply, then route the selected candidate to Step 5. Custom paths receive
the same validation as computed paths; user input alone is not write permission.

### 4D: Smart Placement Rules

| type | scope | path |
|---|---|---|
| `brief` | any | `<active-repo>/docs/tars-ux/briefs/<feature>.md` (TARS-UX; optional user-provided input) |
| `research` | any | `<active-repo>/docs/tars-ux/ux/research/<feature>.md` (TARS-UX if Phase 1) |
| `requirements` | any | `<active-repo>/docs/tars-ux/ux/requirements/<feature>.md` (TARS-UX if Phase 1-2) |
| `architecture` | multi-layer / unknown | `<active-repo>/docs/tars-ux/ux/architecture/<feature>.md` |
| `architecture` | single-layer | `<active-repo>/docs/tars-ux/ux/architecture/<feature>.md` |
| `interaction` | any | `<active-repo>/docs/tars-ux/ux/interaction/<feature>.md` |
| `gui` | any | `<active-repo>/docs/tars-ux/ux/gui/<feature>.md` |
| `content` | any | `<active-repo>/docs/tars-ux/ux/content/<feature>.md` |
| `validation` | any | `<active-repo>/docs/tars-ux/ux/validation/<feature>.md` |
| `feature` | — | `<active-repo>/docs/tars-ux/features/<feature>.md`; reference implementation location without overwriting its README |
| `adr` | multi-layer / unknown | `<active-repo>/docs/tars-ux/adr/<feature>.md` |
| `adr` | single-layer | `<active-repo>/docs/tars-ux/adr/<feature>.md` |
| `state` | any | `<tars-repo>/docs/tars-ux/state/<feature>.md` (always TARS-UX) |

---

## Steps 5–6

**Step 5:** Validate before any filesystem mutation:
- Require a supported `document-type` and safe kebab-case feature name; reject
  separators, control characters and traversal in the name.
- Normalize the candidate; resolve existing symlink ancestors and verify the
  resulting path remains inside the current authorized writable root. Reject
  traversal/base escapes, `.core/` and `.github/` artifact targets, invalid paths,
  or unresolved permissions. A new outside root requires a fresh explicit
  authorization/context resolution, not silent acceptance.
- Re-check context if selection/configuration changed. Report a specific diagnostic
  and stop on invalid/blocked targets; never silently replace a rejected custom path.
- Only after validation, create the target folder if needed; report creation errors.

**Step 6:** Return the validated absolute path and selected root to the caller.

---

## Error Handling

| Condition | Behavior |
|---|---|
| Config malformed | Warn + `mode = centralized` |
| `mode` field missing | Warn + `mode = centralized` |
| `mode` value unrecognized | Warn + `mode = centralized` |
| `repository-resolution` value unrecognized | Warn + `repository-resolution = none` |
| `fallback` value unrecognized | Warn + `fallback = tars` |
| Custom path invalid or outside authorized root | Report diagnostic and stop before mutation |
| Registry docs target read-only/disabled/ambiguous | Stop; fallback cannot grant authorization |
| Active repo indeterminate | Ask for explicit writable-root selection; stop |
| `implementation-location` missing (feature docs) | Detect from Phase 6 or fallback to `docs/tars-ux/features/` |

---

## Guardrails

- This skill computes paths only — never modifies document content.
- Always check God Mode before prompting.
- Malformed placement configuration may use centralized fallback only after
  Step 1A authorizes its root. Invalid custom paths and blocked contexts never fall back.
- Validate all custom and computed paths, including symlink containment, before mutation.
- Do not write docs into read-only, disabled, or ambiguous registered projects.
- Create folders only after Step 5 clears. Cached config and God Mode never skip authorization.
