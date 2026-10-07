# Skill: Traceability Matrix

## Purpose

Generate a requirements-to-tests traceability matrix that maps every acceptance criterion from the PRD to its corresponding test(s), identifies coverage gaps, and produces a quality gate decision.

The output answers the question: **"Has every requirement been tested, and is the evidence sufficient to release?"**

---

## Inputs

Before starting, read:
- Approved PRD (acceptance criteria, NFRs)
- Test files / test summary / test results
- NFR Assessment report (if available)

---

## Steps

### Step 1: Extract Requirements

From the PRD, extract:
- All functional acceptance criteria (numbered: AC-1, AC-2, ...)
- All non-functional requirements (numbered: NFR-1, NFR-2, ...)
- Any explicit safety requirements

### Step 2: Map Tests to Requirements

For each test that exists, identify which requirement(s) it covers.

Build the mapping:
```
AC-1 → [test names that cover it]
AC-2 → [test names that cover it]
...
```

A requirement is **covered** if at least one test:
- Explicitly validates the acceptance criterion
- Tests both the happy path AND at least one error/boundary condition for P1 requirements

### Step 3: Identify Gaps

For each requirement, determine coverage status:

| Status | Meaning |
|---|---|
| ✅ Covered | Tests exist and pass |
| ⚠️ Partial | Tests exist but coverage is incomplete (e.g., only happy path) |
| ❌ Not covered | No test maps to this requirement |
| 🔶 Manual only | Non-automatable — manual verification procedure exists |
| ❓ Unknown | Tests exist but their mapping to this requirement is unclear |

Flag all P1 gaps as blocking.

### Step 4: Quality Gate Decision

Based on the matrix, produce one of four gate decisions:

| Decision | Criteria |
|---|---|
| **PASS** | All P1 requirements fully covered; all P2 requirements at minimum covered; no failing tests |
| **PASS WITH CONCERNS** | All P1 requirements covered; P2/P3 gaps exist but are documented and deferred with justification |
| **FAIL** | One or more P1 requirements not covered, or P1 tests failing |
| **WAIVED** | P1 gap exists but is explicitly accepted by human decision with documented justification |

A WAIVED decision requires explicit human sign-off — the agent cannot make this decision.

### Step 5: Produce Traceability Matrix

```markdown
# Traceability Matrix: [Feature Name]

## Quality Gate Decision: [PASS / PASS WITH CONCERNS / FAIL / WAIVED]

**Decision rationale:** [1-2 sentences]

---

## Requirements Coverage

| Requirement | Description | Test(s) | Coverage | Risk Level |
|---|---|---|---|---|
| AC-1 | [text] | [test names] | ✅ Covered | P2 |
| AC-2 | [text] | [test names] | ⚠️ Partial — error paths missing | P1 |
| NFR-1 | [text] | [test names or N/A] | 🔶 Manual | P1 |

## Coverage Summary
- Total requirements: [N]
- Fully covered: [N] ([%])
- Partially covered: [N]
- Not covered: [N]
- Manual only: [N]

## Blocking Gaps (P1)
[List any P1 requirements not fully covered — these block release]

## Non-Blocking Gaps (P2/P3)
[List with justification for deferral]

## Open Items
[Any item requiring human decision or follow-up]
```

If the gate decision is FAIL: explicitly state that the feature must not proceed to documentation or release until blocking gaps are resolved.
