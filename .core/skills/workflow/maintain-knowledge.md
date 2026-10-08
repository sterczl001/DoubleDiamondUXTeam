# Skill: Maintain Knowledge

## Purpose

Turn session evidence into approved, scoped knowledge improvements without
overgeneralizing observations or accumulating contradictory rules.

## Inputs and Boundaries

Use a supplied transcript/summary and authorized supporting evidence, the current
owning guidance, and an explicit task scope. Ask for missing source material;
never retrieve unrelated sessions or sibling repositories by assumption.
Do not record credentials, personal data, one-off fixes or ad-hoc preferences.
External imports and broad system redesign are separate tasks.

## Steps

### 0. Establish scope and baseline

Resolve repository write authorization where applicable. Read the current owning
files and run relevant existing baseline checks before edits. Use the system health
and registry PowerShell checks when available. If required tooling is unavailable,
report exactly which checks cannot run, what partial checks are possible, and obtain
an available runner or explicit bounded deferral before mutation. Never describe
Node validation as equivalent to unexecuted PowerShell checks.

### 1. Extract evidence-linked candidates

For each candidate record:
- Source/reference and actual observed outcome, separate from interpretation.
- Recurrence or reason a single incident warrants a scoped correction.
- Confidence, applicable context, limitations and counterevidence, including known counterexamples.
- Proposed behavior and the evidence or test needed to verify it.

Do not infer successful browser behavior, usability, Figma writes or agent launches
from static checks, parent-chat capabilities or missing transcript details.
Uncertain candidates stay proposals or deferred research, not mandatory policy.

### 2. Reconcile existing knowledge

Search for prior art and select the narrowest owner:

| Knowledge | Canonical owner |
|---|---|
| Cross-cutting repository safety/working rule | `.core/instructions/repository-rules.md` |
| Reusable coding convention | `.core/instructions/coding-guidelines.md` |
| Procedure or debugging method | Existing `.core/skills/` procedure |
| Agent responsibility correction | Owning `.core/agents/` definition |
| Core routing, activation or workflow behavior | Owning `.core/` source; adapters reference it |
| Project-specific durable context | Authorized project intelligence, not a global Core rule |

Choose add, correct, consolidate, supersede, reject or defer. Do not append a new
rule beside an equivalent or contradictory one. Preserve source/revision history
when replacing guidance. New skills require demonstrated value and approved scope;
structural redesign belongs to the TARS-UX System Optimizer.

### 3. Obtain scoped authorization

Present the candidate decisions, evidence, risks, exact targets and intended changes.
An explicit approval of this proposal is authorization for that scope; no duplicate
prompt is needed when it has already been approved. Otherwise stop and ask.
Resolve applicable artifact/phase gates via `resolve-approval`; never invent a new
gate or treat authorization as approval of changed downstream design decisions.

### 4. Apply recoverable changes

Re-read before mutation and reconcile concurrent edits; stop on conflicts.
Preserve a recoverable previous revision under repository rules. Make concise,
complete changes in the owning source, including removal of superseded guidance.
Keep changed approval-bearing content Draft pending its owning gate.
Record revision, editor, date, reason, affected scope and source evidence.
Use `audit-log` for significant decisions without duplicating raw session content.
Requested FigJam companions follow the versioning/write procedures in
`write-documentation`; knowledge capture alone does not authorize board writes.

### 5. Synchronize affected surfaces

Align changed agent/skill YAML, discovery descriptions, reciprocal registry edges
and adapters. Use `system-versioning` for integrated changes and update README,
changelog and actual version references.
Update existing architecture/manual/CI/catalog/extension artifacts only when
directly affected; never create absent infrastructure just to satisfy an inherited
checklist. If a genuinely required artifact is missing, report the blocker.
For token-related changes, update an existing ledger with measured impact or
explicitly pending measurement.

### 6. Verify the intended outcome

Re-read changed guidance for semantic consistency with canonical gates, role
ownership, evidence requirements and active repository structure. Run relevant
regressions and post-checks; include negative cases for observed failure modes.
Static tests establish structural contracts, not product usability or host behavior.
Fix introduced/tightly coupled failures; report unrelated baseline failures and
request scope decisions instead of silently expanding the work.

### 7. Report actual disposition

State incorporated, rejected, deferred and superseded lessons; changed files and
revisions; executed checks/results; unavailable tooling and unresolved obligations.
No new learning is a valid no-change result. Unresolved required validation or
synchronization means partial completion, not an all-green closure.
