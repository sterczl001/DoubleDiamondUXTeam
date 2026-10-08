# Skill: Check Implementation Readiness

## Purpose

Validate that all planning artifacts (UX Requirements Package, UX Architecture, interaction/GUI design plans) are complete, internally consistent, and sufficient for the Interaction Designer and GUI Designer to begin detailed design and build without ambiguity. Produce a structured readiness report with a PASS / PASS WITH CONCERNS / FAIL gate decision.

This is a **phase gate skill**. Interaction Design (Phase 4) must not begin until this gate produces a PASS or PASS WITH CONCERNS with all concerns acknowledged and mitigated.

---

## When to Use

- After UX Architecture is approved — before Phase 4 Interaction Design starts.
- When the user says "check implementation readiness", "are we ready to build?", or "gate check".
- When an agent suspects planning artifacts are incomplete or misaligned.

---

## Inputs

| Input | Required | Description |
|---|---|---|
| UX Requirements Package | Yes | `docs/ux/requirements/<feature-name>.md` |
| UX Architecture | Yes | `docs/ux/architecture/<feature-name>.md` |
| Interaction/GUI design plan | Recommended | Plan from `docs/ux/architecture/<feature-name>-implementation-plan.md` or equivalent in-session task breakdown |

---

## Steps

### Step 0: Environment Prerequisites

Check whether the UX Architecture document contains a `## Prerequisites` section.

**If no `## Prerequisites` section exists:**
→ Step 0 is complete. No environment check needed. Proceed to Step 1.

**If a `## Prerequisites` section exists:**
→ Present the prerequisites list to the user and ask:

*"The UX Architecture requires the following tools or access on the designer's machine. Please confirm they are available before detailed design begins:"*

[Display the list from the Prerequisites section]

| User response | Outcome |
|---|---|
| Confirms all prerequisites are met | **PASS** — Proceed to Step 1 |
| Reports one or more prerequisites as missing | **PASS WITH CONCERNS** — Record each missing item in the readiness report under "Environment Prerequisites Concerns". Proceed to Step 1. Do not block design work — document the risk and continue. |

> **Rule:** Ask exactly once. Accept any affirmative response as full confirmation. Do not ask follow-up questions about individual prerequisites.

---

### Step 1: Document Discovery

Search `docs/` for all required artifacts:
- UX Requirements Package: `docs/ux/requirements/`
- UX Architecture: `docs/ux/architecture/`
- Interaction/GUI design plan: `docs/ux/architecture/<feature-name>-implementation-plan.md` (if present), otherwise approved in-session plan details

If any Required artifact is missing: **halt and report** — list what is absent and block the gate immediately.

If duplicates are found (e.g., multiple UX Requirements Package versions): ask the user to confirm which version to use before proceeding.

### Step 2: Design Plan Check (if available)

If an interaction/GUI design plan file exists, validate it has supporting header metadata:

| Check | Pass Condition |
|---|---|
| Status field | Present and set to `Informal` |
| Author field | Present and non-empty |
| Date field | Present and in `YYYY-MM-DD` format |
| UX Requirements Reference | Present and points to `docs/ux/requirements/<feature-name>.md` |
| UX Architecture Reference | Present and points to `docs/ux/architecture/<feature-name>.md` |
| Purpose | Present and indicates supporting/non-gating role |

If the plan file exists and any required header field is missing or malformed: flag and mark the gate as FAIL.

Additionally, if the plan file exists, confirm it leads with an Execution Checklist, includes a UX Architecture Overview for non-trivial/parallel work, gives each checklist item an owner/outcome/verification/dependency, and ends with a Readiness Checklist and Course Correction section. Flag any missing section.

If no plan file exists, require an explicit in-session plan summary (screens/states/order/dependencies/checkpoints) and record this as a concern unless it is fully detailed.

### Step 3: UX Requirements Quality Check

Review the UX Requirements Package against these criteria:

| Check | Pass Condition |
|---|---|
| Functional requirements (FRs) | All FRs are present, numbered, and unambiguous |
| Non-functional requirements (NFRs) | Performance, accessibility, reliability criteria stated with measurable thresholds |
| Scope boundaries | What is explicitly out of scope is stated |
| Acceptance criteria | Testable acceptance criteria exist for each FR |
| Domain alignment | Terms align with the domain glossary (`.core/instructions/domain-glossary/`) |

Flag every criterion that is absent, vague, or untestable.

### Step 4: UX Architecture Quality Check

Review the UX Architecture document against these criteria:

| Check | Pass Condition |
|---|---|
| Design path | Clear enough that an Interaction Designer and GUI Designer can begin without ambiguous decisions |
| All FRs addressed | Every functional requirement maps to at least one architectural decision |
| Safety-critical areas noted | Any surface identified as safety-critical in the active domain's `safety.md` is explicitly flagged; skip if `domain: none` |
| No unresolved open questions | All major unknowns have been decided or explicitly deferred with rationale |
| Interface contracts | All navigation, integration, or data boundaries are defined |

Flag every gap, assumption, or missing decision.

### Step 5: UX Requirements ↔ UX Architecture Alignment

Cross-check for consistency:
- Every FR in the UX Requirements Package is addressed in the UX Architecture.
- No architectural decision contradicts a UX Requirements constraint.
- NFR thresholds in the UX Requirements Package are feasible given the stated architecture.

List every misalignment found.

### Step 6: Safety-Critical Review

If an active domain is configured, load `.core/instructions/domain-glossary/<domain>/safety.md` and identify any areas in the design that touch surfaces listed there. Skip this step entirely if `domain: none`.

For each safety-critical surface touched: verify that explicit human review is required in the design plan before changes go live.

### Step 7: Final Gate Decision

Produce the readiness report:

```markdown
## Implementation Readiness Report

**Gate Decision:** [PASS | PASS WITH CONCERNS | FAIL]

### Environment Prerequisites Concerns
[List of missing prerequisites confirmed by user — or "All prerequisites confirmed" or "No prerequisites required"]

### UX Requirements Findings
[List of issues — or "No issues found"]

### Design Plan Findings
[List of issues - or "No issues found" or "No plan file; in-session plan reviewed"]

### UX Architecture Findings
[List of issues — or "No issues found"]

### Alignment Findings
[List of misalignments — or "UX Requirements and UX Architecture are consistent"]

### Safety-Critical Flags
[List of safety-critical areas requiring human review — or "None identified"]

### Required Actions Before Design Work
[Numbered list of blockers — only present if Gate = FAIL or PASS WITH CONCERNS]
```

**Gate decisions:**
- **PASS** — All checks clean. Interaction Design may begin.
- **PASS WITH CONCERNS** — Minor issues present; Interaction Design may begin if concerns are acknowledged by the user.
- **FAIL** — Critical gaps or misalignments found. Interaction Design must not begin until blockers are resolved and this gate is re-run.

---

## Output

A structured `Implementation Readiness Report` with gate decision, findings by category, and required actions. The gate decision must be explicitly presented to the user for acknowledgement.
