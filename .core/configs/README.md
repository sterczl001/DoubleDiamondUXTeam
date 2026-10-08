# TARS-UX Configs

The single machine-readable config file is `.core/configs/tars-config.yaml`.

Approval governance also uses structured JSON:

- `.core/configs/approval-presets.json` contains the tracked built-in catalog.
- `.core/configs/approval.config.json` is the ignored Core-local selection and custom-preset fallback.
- A selected project may own `.tars-ux/config/approval.config.json` instead.

## What is versioned
- `.core/configs/tars-config.yaml`
- `.core/configs/approval-presets.json`
- `.core/configs/templates/*.template.md`
- `.core/configs/templates/approval.config.template.json`

## What stays project-local
- Domain and platform markdown config instances in `.core/configs/*.md` (non-template)
- `.core/configs/git-gate.config.md`, which binds Git-authoritative phase gates to one workspace repository

## Notes
- Legacy split config files were consolidated into `tars-config.yaml`.
- Consumers should reference sections inside `tars-config.yaml`:
  - `ai`
  - `contextRuntime`
  - `featureFlags`
  - `tokenOptimization`
  - `promptBudget`
  - `mcpProfiles`
  - `coreIdentity`

  Approval presets are intentionally separate from `tars-config.yaml` because a
  project-owned `.tars-ux` configuration may override the active selection and
  custom catalog without changing Core runtime configuration.

## Git-authoritative phase gates

The built-in policy default is `false`. The versioned TARS-UX-wide setting is `phaseGates.gitAuthoritative.defaultEnabled` in `tars-config.yaml`, read from the committed `HEAD` revision (not a plain filesystem read), so an uncommitted local edit cannot change the decision. A project-owned, git-tracked `tars-ux.gate-policy.yaml` at the repository root (template: `templates/project-policy-override.template.md`) may set `policy.enabled` to `true`, `false`, or `inherit` and outranks the TARS-UX-wide default — this is the correct place for one project to diverge from another without forking TARS-UX's own config. A local `git-gate.config.md` may also set `policy.enabled`, but only as a ratchet: its `true` adds strictness, its `false` never suppresses a `true` already resolved above it.

Resolution precedence is: project override (`tars-ux.gate-policy.yaml`, git-tracked) > TARS-UX-wide boolean > built-in `false`; the workspace override then applies OR-true on top. `inherit` and omission delegate downward. Audit output reports `project-override`, `workspace-override`, `tars-wide-default`, or `built-in-default`, so each source is observable. Remove/reset the workspace override to reveal the next source down; changing the global value does not require editing the workspace repository binding.

When TARS-UX is used as a Git submodule, the verifier compares the submodule's checked-out commit against the gitlink SHA recorded by the superproject before trusting any policy value; a mismatch blocks with `SUBMODULE_POINTER_MISMATCH`.

When effective policy is enabled, workspace binding requires `repository.root`, a named `repository.remote`, and an explicit positive integer `repository.timeout-seconds`. `repository.expected-url` is optional and must not contain credentials or tokens. Invalid enabled configuration blocks authoritative verification. Disabled setup and audit resolve before repository validation and never invoke Git.

Create or inspect the local file with `tools/setup-configs.ps1 -Interactive -ConfigName git-gate` and `tools/setup-configs.ps1 -Audit -ConfigName git-gate`.
