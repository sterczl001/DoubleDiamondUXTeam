# Skill: Traceability Matrix

## Purpose

Generate a requirements-to-validation traceability matrix that maps every acceptance criterion from the UX Requirements Package to its corresponding usability/accessibility validation activity, identifies coverage gaps, and produces a quality gate decision.

The output answers the question: **"Has every requirement been validated, and is the evidence sufficient to proceed to documentation?"**

---

## Inputs

Before starting, read:
- Approved UX Requirements Package (`docs/ux/requirements/<feature-name>.md`) — acceptance criteria, NFRs
- Usability QA validation evidence (accessibility review, design-system conformance checks, edge-case review results)
- Interaction design and GUI design artifacts (if validation references specific states or components)

---

## Steps

### Step 1: Extract Requirements

From the UX Requirements Package, extract:
- All functional acceptance criteria (numbered: AC-1, AC-2, ...)
- All non-functional requirements (numbered: NFR-1, NFR-2, ...)
- Any explicit accessibility or safety requirements

### Step 2: Map Validation Activities to Requirements

For each validation activity that exists (accessibility review, design-system conformance check, edge-case review, usability session finding), identify which requirement(s) it covers.

Build the mapping:
```
AC-1 → [validation activities that cover it]
AC-2 → [validation activities that cover it]
...
```

A requirement is **covered** if at least one validation activity:
- Explicitly validates the acceptance criterion
- Checks both the primary flow AND at least one error/edge/boundary state for P1 requirements

### Step 3: Identify Gaps

For each requirement, determine coverage status:

| Status | Meaning |
|---|---|
| ✅ Covered | Validation activity exists and passes |
| ⚠️ Partial | Validation exists but coverage is incomplete (e.g., only the primary flow) |
| ❌ Not covered | No validation activity maps to this requirement |
| 🔶 Manual only | Non-automatable — manual usability/accessibility verification procedure exists |
| ❓ Unknown | Validation activity exists but its mapping to this requirement is unclear |

Flag all P1 gaps as blocking.

### Step 4: Quality Gate Decision

Based on the matrix, produce one of four gate decisions:

| Decision | Criteria |
|---|---|
| **PASS** | All P1 requirements fully covered; all P2 requirements at minimum covered; no failing validation checks |
| **PASS WITH CONCERNS** | All P1 requirements covered; P2/P3 gaps exist but are documented and deferred with justification |
| **FAIL** | One or more P1 requirements not covered, or P1 validation checks failing |
| **WAIVED** | P1 gap exists but is explicitly accepted by human decision with documented justification |

A WAIVED decision requires explicit human sign-off — the agent cannot make this decision.

### Step 5: Produce Traceability Matrix

```markdown
# Traceability Matrix: [Feature Name]

## Quality Gate Decision: [PASS / PASS WITH CONCERNS / FAIL / WAIVED]

**Decision rationale:** [1-2 sentences]

---

## Requirements Coverage

| Requirement | Description | Validation Activity | Coverage | Risk Level |
|---|---|---|---|---|
| AC-1 | [text] | [activity names] | ✅ Covered | P2 |
| AC-2 | [text] | [activity names] | ⚠️ Partial — error/edge states missing | P1 |
| NFR-1 | [text] | [activity names or N/A] | 🔶 Manual | P1 |

## Coverage Summary
- Total requirements: [N]
- Fully covered: [N] ([%])
- Partially covered: [N]
- Not covered: [N]
- Manual only: [N]

## Blocking Gaps (P1)
[List any P1 requirements not fully covered — these block progression to documentation]

## Non-Blocking Gaps (P2/P3)
[List with justification for deferral]

## Open Items
[Any item requiring human decision or follow-up]
```

If the gate decision is FAIL: explicitly state that the feature must not proceed to documentation until blocking gaps are resolved.
