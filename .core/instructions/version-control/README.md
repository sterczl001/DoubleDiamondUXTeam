# Version Control

Canonical index for TARS-UX reusable version-control guidance.

## Canonical Artifacts

- `scp-workflow.instructions.md`: SCP authorization, scope, staging, commit, push, nested repository order, and reporting.
- `.core/skills/operational/version-control-scp.md`: executable SCP procedure.

## Meaning

`SCP` means stage, commit, push. In TARS-UX, invoke it as `TARS-UX scp`.

SCP requires explicit current-turn authorization, applies only to stated scope, and pauses after staged review until the user approves the proposed commit message or provides a replacement.

Default push policy blocks force-push unless explicitly authorized for the exact ref in the current turn.
