---
description: "Use when resolving, displaying, changing, or enforcing TARS-UX artifact and phase approval modes and presets."
applyTo: "**"
---

# Approval Governance

## Purpose

Define one approval vocabulary and preset contract for every TARS-UX workflow gate.
Approval mode records how approval occurred; it does not prove review quality.

## Canonical Modes And Statuses

| Mode | Approval status | Rejection status | Actor |
|---|---|---|---|
| `written` | `Approved` | `Rejected` | Human edits the artifact |
| `verbal` | `Approved (verbal)` | `Rejected (verbal)` | Human decides in conversation; TARS-UX edits the artifact |
| `automatic` | `Approved (automatic)` | `Rejected (automatic)` | TARS-UX self-reviews and edits the artifact |
| `git-authoritative` | `Approved` | `Rejected`¹ | Human edits the artifact **and** the edit reaches the configured remote's default branch; `.core/skills/shared/verify-authoritative-approval.md` reads that commit, never the local working tree, to confirm it |

¹ No built-in preset currently assigns `git-authoritative` mode to a rejection gate. Row included for taxonomy completeness only.

Status parsing trims surrounding whitespace and compares the complete value
case-insensitively. `Accepted`, `Published`, partial matches, and suffix variants
are invalid approval statuses. ADR lifecycle `Accepted` remains separate.

Approval strength is `git-authoritative > written > verbal > automatic`. A gate
accepts its own mode or a stricter recorded approval and preserves an existing
stricter status. `git-authoritative` records the identical literal string as
`written` (`Approved`) but is backed by strictly stronger evidence
(remote-verified vs. local-trusted); the distinction is enforced procedurally
by always invoking the verifier when the configured mode is
`git-authoritative`, never by inferring strength from status text alone.

## Built-In Presets

The complete built-in catalog is stored in
`.core/configs/approval-presets.json`:

- `default`
- `verbal`
- `rapid`
- `vibe`
- `git-authoritative`

Every preset stores all canonical gates. Preset inheritance, `base`, `extends`,
partial matrices, and runtime fallback between presets are prohibited.

`ux-desk-research-approval` also governs the conditional UX Data Analyst report
and the skippable UX Research Synthesizer report.
Resolve it independently for each research artifact path; approval of one report
does not approve the other. Coverage-only analytics outcomes use the conditional
research contract in `workflow.md`, not a new gate or a fabricated report.

## Automatic Approval

Automatic mode uses the normal phase completion checks. TARS-UX self-reviews and
resolves correctable issues within the same phase, then writes
`Approved (automatic)` without asking. TARS-UX surfaces an unresolved blocker or a
human-owned decision instead of approving it.

Artifact approval and phase-entry approval are separate events. One verbal
response never satisfies both. An automatic phase-entry rule removes the second
confirmation pause.

The default preset uses verbal human review for product and UX artifacts and
automatic phase entry. Agents consolidate pending human review into one
phase-end bundle and open its files in VS Code when available; the human
decision is still recorded separately against each listed artifact revision.
No product, UX, content, validation, or documentation artifact is approved
without explicit human acceptance under this default.

Every rejection requires a non-empty reason. Automatic rejection records the
unresolved blocker as that reason.

## Git-Authoritative Approval

`git-authoritative` mode delegates entirely to
`.core/skills/shared/verify-authoritative-approval.md` via
`.core/skills/shared/resolve-approval.md` step 9a. That skill's Steps 1-8
decision logic, `GateVerificationResultV1` contract, and ADR-001/ADR-003
policy-resolution precedence (project override > TARS-UX-wide default > built-in
`false`, ratcheted upward-only by a gitignored workspace override) are not
altered by preset selection.

When the verifier returns `condition: policy-disabled` for a
`git-authoritative`-mode gate, this is a **preset misconfiguration, not a
pass**: `resolve-approval.md` blocks with diagnostic
`GIT_POLICY_DISABLED_FOR_PRESET` rather than silently continuing at
`written` strength. Enable the underlying git-gate policy or select a
different preset. See `docs/tars-ux/adr/004-compose-approval-presets-with-git-authoritative-verification.md`.

## Configuration Precedence

Resolve configuration in this order:

1. Explicitly selected valid writable TARS-UX Project Intelligence.
2. Sole valid writable TARS-UX Project Intelligence in the workspace.
3. Core-local `.core/configs/approval.config.json` when no project candidate exists.
4. Built-in `default`.

Multiple unselected writable projects block mutation and require explicit
selection. Invalid higher-precedence configuration blocks mutation. Built-in
names are reserved case-insensitively. Replacing a custom preset requires an
explicit confirmation after displaying the complete replacement matrix.

## Commands

- `TARS-UX approval`: show the active preset and complete effective rules.
- `TARS-UX approval presets`: show all presets and the compact `W`/`V`/`A`/`G` matrix.
- `TARS-UX approval <preset-name>`: preview without activation.
- `TARS-UX set approval <preset-name>`: activate and show effective rules.
- `TARS-UX configure approval`: guide custom preset creation or confirmed replacement.

Use the canonical templates under `.core/templates/` for deterministic output.

## Failure Behavior

Unknown modes, unknown or duplicate gates, incomplete matrices, unsupported
schema versions, invalid status text, ambiguous project selection, failed
writes, and unresolved automatic blockers fail closed. A `git-authoritative`
gate whose underlying policy resolves disabled also fails closed (see
Git-Authoritative Approval above) — it never silently falls back to a weaker
mode. Do not silently choose a weaker preset or change storage scope.
