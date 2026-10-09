# Shared Skill: Resolve Approval

## Purpose

Resolve the active approval preset, evaluate artifact status, and render the
canonical approval outputs without duplicating gate semantics in agents.

## Inputs

| Input | Required | Notes |
|---|---|---|
| `operation` | Yes | `show`, `presets`, `preview`, `set`, `configure`, `gate`, or `phase-review` |
| `preset-name` | Operation-specific | Required for preview and set |
| `gate-id` | Gate operation | Canonical ID from `approval-presets.json` |
| `artifact-path` | Artifact gate | Resolve through repository context first |
| `phase-artifacts` | `phase-review` | Complete set of status-bearing deliverables for the current phase; each entry has path and gate ID |
| `status` | Status check | Complete status field value |
| `repository-context` | Mutation-specific | Selected or discovered writable project context |

## Procedure

1. Read `.core/instructions/approval-governance.md`.
2. Read and validate `.core/configs/approval-presets.json`.
3. Resolve configuration scope in this order:
   - explicitly selected valid writable TARS-UX Project Intelligence;
   - sole valid writable TARS-UX Project Intelligence in the workspace;
   - ignored Core-local configuration when no project candidate exists;
   - built-in `default` when no valid stored configuration exists.
4. Stop mutations when project selection is ambiguous or stored configuration
   is malformed.
5. Resolve the complete gate row from the active preset.
6. For artifact status checks, use:
   `tools/manage-approval-config.ps1 -Action validate-status`.
7. For `written`, wait for a valid status written by the human.
8. For `verbal`, show the canonical review card, wait for one explicit decision,
   then write the canonical verbal status.
9. For `automatic`, run normal completion checks and self-review, resolve
   correctable issues in the same phase, then write the canonical automatic
   status without asking. Surface unresolved blockers or human-owned decisions.
9a. For `git-authoritative`, delegate entirely to
   `.core/skills/shared/verify-authoritative-approval.md` using IC-01@1
   (`artifactPath`, `artifactType`, `localObservation`, `gateOwner`,
   `correlationId`). Consume the returned `GateVerificationResultV1` via
   IC-04@1, unmodified:
   - `pass` / `warn-pass` (any `condition` other than `policy-disabled`) →
     continue from the authoritative content handle and record `Approved`.
   - `condition: policy-disabled` → **block**. Do not treat as pass. Emit
     diagnostic `GIT_POLICY_DISABLED_FOR_PRESET`: "Preset requires
     git-authoritative approval, but the git-gate policy resolves disabled.
     Enable it via `tars-ux.gate-policy.yaml`, the TARS-UX-wide default, or the
     workspace ratchet — or select a different preset."
   - `block` (any other condition) → stop, emit the verifier's compact
     message.
   - `route` → accept only `missing-everywhere`, hand off to the owning
     agent.
10. Preserve separate artifact and phase-entry events. A configured automatic phase-entry event removes its separate human pause; it never approves an artifact.
11. Render messages only from `.core/templates/approval-*.md`.

## Phase Review Bundle

Use `phase-review` once when a phase has completed all expected status-bearing
deliverables. Include every deliverable in that phase, each with its canonical
path, applicable gate ID, and exact current revision. A standalone workflow
reviews its single artifact as a one-item bundle. Do not include coverage notes
or artifacts from another phase.

1. Read every listed artifact and resolve its own gate mode. Do not treat one
   artifact's status as approval evidence for another. Resolve automatic gates
   before presenting the card; request a human decision only for pending
   human-review gates.
2. In VS Code, open every listed artifact requiring human review before asking:
   use the host's file-open action, or `code --reuse-window --goto <absolute-path>:1`
   when the VS Code CLI is available. If opening fails or is unavailable, retain
   a direct `Open` link for each artifact and report that automatic opening
   failed; never claim a file was opened unless confirmed.
3. Render one review card with the artifact title, path, current status,
   revision, gate mode, and focused review notes for each item requiring human
   review. Ask once for the bundle decision. Under `verbal`, `Approved` resolves
   each listed verbal artifact; `Rejected: <exact path> — <reason>` rejects
   only that artifact, while other listed artifacts resolve under their own
   gate modes. Written and `git-authoritative` artifacts still require their
   configured evidence. The non-empty rejection reason remains mandatory.
4. On approval, re-read each file and confirm its reviewed revision is unchanged.
   For `verbal` gates, record the configured verbal status separately in every
   listed artifact. For `written` or `git-authoritative`, preserve that mode's
   evidence requirements; the bundle cannot turn a chat response into written
   or remote-verified approval.
5. On targeted rejection, re-read and update only the named artifact under its
   configured rejection mode, route it for rework, and preserve the other
   artifacts' accepted statuses. Do not re-request approval for unchanged,
   already approved artifacts after rework.
6. If a write fails or any artifact changed after review, stop and report the
   exact affected paths and statuses. Never claim the bundle resolved
   successfully until every included gate has valid evidence.

After all phase artifacts resolve, resolve phase entry through its own
configured mode. The default preset uses automatic phase entry, so the workflow
continues without a second confirmation prompt. User-owned content, product,
design, risk, scope, or access decisions still require explicit human action.

## Commands

Use `tools/manage-approval-config.ps1`:

```powershell
& tools/manage-approval-config.ps1 -Action show
& tools/manage-approval-config.ps1 -Action presets
& tools/manage-approval-config.ps1 -Action preview -PresetName <name>
& tools/manage-approval-config.ps1 -Action set -PresetName <name>
```

Forward repository context on every command:

- selected project: `-ProjectRoot <repository-context.host-root>`;
- selected project ID without a resolved root: `-ProjectId <project-id>`;
- no explicit selection: pass every current workspace root through
   `-WorkspaceRoot <root-1>,<root-2>,...` so sole-project discovery and
   ambiguity blocking can operate;
- no project candidates: omit project parameters and use Core-local fallback.

Do not invoke a mutating approval action until repository context is resolved
and these parameters are bound.

For guided configuration, collect one row for every gate in the current
`approval-presets.json` `gate_order` (currently 18), and pass the complete matrix to
`-Action upsert -PresetJson <json>`. Existing custom names require
`-ConfirmOverwrite`; built-in names are always rejected.

## Review Card

Before an artifact or phase-bundle approval request:

1. Resolve and verify every absolute path.
2. Open all human-review files in VS Code when available and build a direct
   editor-resolvable `Open` link for each.
3. Read every current artifact and identify its exact revision.
4. Produce one through five prioritized, content-derived review-focus items per
   artifact.
5. Render `.core/templates/approval-review-message.md` exactly.
6. End the response after the card.

## Failure Behavior

Fail closed on unknown mode, status, gate, preset, schema version, incomplete
matrix, ambiguous project, failed write, or unresolved automatic blocker. A
`git-authoritative` gate whose underlying git-gate policy resolves disabled
also fails closed with `GIT_POLICY_DISABLED_FOR_PRESET` (step 9a) — never
silently continue as `written`.
