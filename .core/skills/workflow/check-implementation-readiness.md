# Skill: Check Implementation Readiness

## Purpose

Validate that all planning artifacts (PRD, Architecture, plans) are complete, internally consistent, and sufficient for a developer agent to begin implementation without ambiguity. Produce a structured readiness report with a PASS / PASS WITH CONCERNS / FAIL gate decision.

This is a **phase gate skill**. Implementation (Phase 5) must not begin until this gate produces a PASS or PASS WITH CONCERNS with all concerns acknowledged and mitigated.

---

## When to Use

- After Architecture design is approved — before Phase 5 implementation starts.
- When the user says "check implementation readiness", "are we ready to build?", or "gate check".
- When an agent suspects planning artifacts are incomplete or misaligned.

---

## Inputs

| Input | Required | Description |
|---|---|---|
| PRD | Yes | Product Requirements Document |
| Architecture design | Yes | Technical architecture document |
| Implementation plan | Recommended | Plan from `docs/design/<feature-name>-implementation-plan.md` or equivalent in-session task breakdown |

---

## Steps

### Step 0: Environment Prerequisites

Check whether the Architecture design document contains a `## Prerequisites` section.

**If no `## Prerequisites` section exists:**
→ Step 0 is complete. No environment check needed. Proceed to Step 1.

**If a `## Prerequisites` section exists:**
→ Present the prerequisites list to the user and ask:

*"The architecture design requires the following tools on the developer's machine. Please confirm they are available before implementation begins:"*

[Display the list from the Prerequisites section]

| User response | Outcome |
|---|---|
| Confirms all prerequisites are met | **PASS** — Proceed to Step 1 |
| Reports one or more prerequisites as missing | **PASS WITH CONCERNS** — Record each missing item in the readiness report under "Environment Prerequisites Concerns". Proceed to Step 1. Do not block implementation — document the risk and continue. |

> **Rule:** Ask exactly once. Accept any affirmative response as full confirmation. Do not ask follow-up questions about individual prerequisites.

---

### Step 1: Document Discovery

Search `docs/` for all required artifacts:
- PRD: `docs/prd/`
- Architecture / design: `docs/design/`
- Implementation plan: `docs/design/<feature-name>-implementation-plan.md` (if present), otherwise approved in-session plan details

If any Required artifact is missing: **halt and report** — list what is absent and block the gate immediately.

If duplicates are found (e.g., multiple PRD versions): ask the user to confirm which version to use before proceeding.

### Step 2: Implementation Plan Check (if available)

If an implementation plan file exists, validate it has supporting header metadata:

| Check | Pass Condition |
|---|---|
| Status field | Present and set to `Informal` |
| Author field | Present and non-empty |
| Date field | Present and in `YYYY-MM-DD` format |
| PRD Reference | Present and points to `docs/prd/<feature-name>.md` |
| Architecture Reference | Present and points to `docs/design/<feature-name>.md` |
| Purpose | Present and indicates supporting/non-gating role |

If the plan file exists and any required header field is missing or malformed: flag and mark the gate as FAIL.

Additionally, if the plan file exists, confirm it leads with an Execution Checklist, includes an Architecture Overview for non-trivial/parallel work, gives each checklist item an owner/outcome/verification/dependency, and ends with a Readiness Checklist and Course Correction section. Flag any missing section.

If no plan file exists, require an explicit in-session plan summary (files/layers/order/dependencies/checkpoints) and record this as a concern unless it is fully detailed.

### Step 3: PRD Quality Check

Review the PRD against these criteria:

| Check | Pass Condition |
|---|---|
| Functional requirements (FRs) | All FRs are present, numbered, and unambiguous |
| Non-functional requirements (NFRs) | Performance, security, reliability criteria stated with measurable thresholds |
| Scope boundaries | What is explicitly out of scope is stated |
| Acceptance criteria | Testable acceptance criteria exist for each FR |
| Domain alignment | Terms align with the domain glossary (`.core/instructions/domain-glossary/`) |

Flag every criterion that is absent, vague, or untestable.

### Step 4: Architecture Quality Check

Review the architecture document against these criteria:

| Check | Pass Condition |
|---|---|
| Implementation path | Clear enough that a developer can begin without design decisions |
| All FRs addressed | Every functional requirement maps to at least one architectural decision |
| Safety-critical areas noted | Any surface identified as safety-critical in the active domain's `safety.md` is explicitly flagged; skip if `domain: none` |
| No unresolved open questions | All major unknowns have been decided or explicitly deferred with rationale |
| Interface contracts | All API or integration boundaries are defined |

Flag every gap, assumption, or missing decision.

### Step 5: PRD ↔ Architecture Alignment

Cross-check for consistency:
- Every FR in the PRD is addressed in the architecture.
- No architectural decision contradicts a PRD constraint.
- NFR thresholds in the PRD are feasible given the stated architecture.

List every misalignment found.

### Step 6: Safety-Critical Review

If an active domain is configured, load `.core/instructions/domain-glossary/<domain>/safety.md` and identify any areas in the implementation that touch surfaces listed there. Skip this step entirely if `domain: none`.

For each safety-critical surface touched: verify that explicit human review is required in the implementation plan before automated changes go live.

### Step 7: Final Gate Decision

Produce the readiness report:

```markdown
## Implementation Readiness Report

**Gate Decision:** [PASS | PASS WITH CONCERNS | FAIL]

### Environment Prerequisites Concerns
[List of missing prerequisites confirmed by user — or "All prerequisites confirmed" or "No prerequisites required"]

### PRD Findings
[List of issues — or "No issues found"]

### Implementation Plan Findings
[List of issues - or "No issues found" or "No plan file; in-session plan reviewed"]

### Architecture Findings
[List of issues — or "No issues found"]

### Alignment Findings
[List of misalignments — or "PRD and architecture are consistent"]

### Safety-Critical Flags
[List of safety-critical areas requiring human review — or "None identified"]

### Required Actions Before Implementation
[Numbered list of blockers — only present if Gate = FAIL or PASS WITH CONCERNS]
```

**Gate decisions:**
- **PASS** — All checks clean. Implementation may begin.
- **PASS WITH CONCERNS** — Minor issues present; implementation may begin if concerns are acknowledged by the user.
- **FAIL** — Critical gaps or misalignments found. Implementation must not begin until blockers are resolved and this gate is re-run.

---

## Output

A structured `Implementation Readiness Report` with gate decision, findings by category, and required actions. The gate decision must be explicitly presented to the user for acknowledgement.
