# Shared Skill: Resolve Approval

## Purpose

Resolve the active approval preset, evaluate artifact status, and render the
canonical approval outputs without duplicating gate semantics in agents.

## Inputs

| Input | Required | Notes |
|---|---|---|
| `operation` | Yes | `show`, `presets`, `preview`, `set`, `configure`, or `gate` |
| `preset-name` | Operation-specific | Required for preview and set |
| `gate-id` | Gate operation | Canonical ID from `approval-presets.json` |
| `artifact-path` | Artifact gate | Resolve through repository context first |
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
10. Preserve separate artifact and phase-entry events.
11. Render messages only from `.core/templates/approval-*.md`.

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

Before an artifact approval request:

1. Resolve and verify the absolute path.
2. Build an editor-resolvable `Open` link.
3. Read the current artifact.
4. Produce one through five prioritized, content-derived review-focus items.
5. Render `.core/templates/approval-review-message.md` exactly.
6. End the response after the card.

## Failure Behavior

Fail closed on unknown mode, status, gate, preset, schema version, incomplete
matrix, ambiguous project, failed write, or unresolved automatic blocker. A
`git-authoritative` gate whose underlying git-gate policy resolves disabled
also fails closed with `GIT_POLICY_DISABLED_FOR_PRESET` (step 9a) — never
silently continue as `written`.
