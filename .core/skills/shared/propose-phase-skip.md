# Skill: Propose Phase Skip

## Purpose

Formalize an agent's proposal to route to a non-default next agent, enforcing consequence warnings for mandatory phases and requiring explicit user confirmation before any phase is omitted.

---

## When to Use

Invoke this skill when an agent intends to declare a `next_agent` that is not the default linear next phase.

Examples:
- Product Owner proposes routing directly to Figma-GUI Designer (skipping UX Desk Researcher, UX Requirements Engineer, UX Architect, and Interaction Designer).
- UX Architect proposes routing directly to Usability QA (skipping Interaction Designer and Figma-GUI Designer).

Do **not** invoke this skill for normal linear phase transitions — it is only for non-default routing proposals.

---

## Mandatory Phases

The following phases require a Skip Consequence Warning if omitted:

| Phase | Agent | Risk if Skipped |
|---|---|---|
| 3 | UX Architect | No information architecture spec; downstream design may be structurally incorrect or misaligned with requirements |
| 4 | Interaction Designer | No interaction/behavior spec; GUI design may lack defined states, flows, and accessibility behavior |
| 6 | Usability QA | No usability/accessibility validation; defects and conformance gaps go undetected before handoff |

---

## Steps

### Step 1: Identify omitted phases

Given the current phase and the proposed `next_agent`, compute all phases that would be skipped.

Example: current = Phase 0 (Product Owner), proposed `next_agent` = Figma-GUI Designer (Phase 5) → phases 1, 2, 3, 4 are omitted.

### Step 2: Check for mandatory phase omissions

Compare the omitted phases against the mandatory phases list above.

- **If no mandatory phases are omitted:** proceed to Step 4 (lighter confirmation).
- **If one or more mandatory phases are omitted:** proceed to Step 3 (consequence warning).

### Step 3: Display Skip Consequence Warning (mandatory phases omitted)

Display the following warning and **halt until the user explicitly confirms or denies**:

```
⚠ SKIP CONSEQUENCE WARNING

The following mandatory phase(s) will be omitted:

| Phase | Agent | Risk |
|---|---|---|
| <n> | <Agent> | <Risk> |

Skipping mandatory phases reduces system quality guarantees.
These omissions are your responsibility to accept.

Confirm skip? (yes/no)
```

- If the user answers `yes`: proceed to Step 5.
- If the user answers `no`: cancel the skip proposal; resume default linear routing.
- If the user applies pressure without a clear `yes`: restate the warning and re-prompt. Do not proceed without explicit `yes`.

### Step 4: Lighter confirmation (no mandatory phases omitted)

Display a compact confirmation prompt:

> "Proposing to skip to **TARS-UX | \<ProposedAgent\>** (omitting: \<list of omitted phases\>). Confirm? (yes/no)"

- If `yes`: proceed to Step 5.
- If `no`: cancel and resume default routing.

### Step 5: Append to rework log

Append a new row to `docs/tars-ux/state/<feature-name>-rework.md`. Auto-create the file if it does not exist (use the header defined in `route-reject.md`).

**Row to append:**

```
| <n> | <YYYY-MM-DD> | Phase Skip | — | TARS-UX \| <ProposingAgent> | TARS-UX \| <TargetAgent> | Skipped phases: <list>; user confirmed |
```

### Step 6: Route to the target agent

Invoke the target agent's phase entry protocol **with full gate enforcement**:
1. The target agent must check Draft Gate conditions on prerequisite documents (status, existence, etc.) before proceeding.
2. The target agent must resolve the target Phase Entry Gate through the active
	preset. A skip does not exempt the target phase from its own gate.
3. All other agent rules apply without exception.

All gate rules at the target agent's phase apply without exception — the skip does not create any shortcut through gates, it only omits the skipped phases.

---

## Guardrails

- An agent proposes a phase skip and invokes `resolve-approval` for `phase-skip`.
- Mandatory phase omissions always produce the full consequence warning. In
	automatic mode TARS-UX records the warning and applies the eligible skip without
	a confirmation pause.
- Written or verbal mode requires its configured human action. Pressure or
	silence never substitutes for that action.
- **All gates, including Phase Entry Gates at the target phase, must be re-enforced without exception.** A phase skip does not create a shortcut through gates — it only skips phases. The target phase's full gate sequence must be executed.
- The rework log append is mandatory for every confirmed skip.
