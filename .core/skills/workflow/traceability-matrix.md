# Skill: Traceability Matrix

## Purpose

Generate a requirements-to-validation traceability matrix that maps every acceptance criterion from the UX Requirements Package to its corresponding usability/accessibility validation activity, identifies coverage gaps, and produces a quality gate decision.

The output answers the question: **"Has every requirement been validated, and is the evidence sufficient for final feature documentation handoff?"**

---

## Inputs

Before starting, read:
- Approved UX Requirements Package (`docs/tars-ux/ux/requirements/<feature-name>.md`) — acceptance criteria, NFRs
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
- Was actually executed on the recorded target/revision with a suitable method and recorded evidence; a plan or prototype review cannot prove runtime behavior
- Checks both the primary flow AND at least one error/edge/boundary state for P1 requirements

### Step 3: Identify Gaps

For each requirement, determine coverage status:

| Status | Meaning |
|---|---|
| ✅ Covered | Required behavior/states actually exercised with suitable evidence; record passed/failed result separately |
| ⚠️ Partial | Validation exists but coverage is incomplete (e.g., only the primary flow) |
| ❌ Not covered | No validation activity maps to this requirement |
| 🔶 Manual only | Non-automatable — procedure exists but execution/evidence is still pending; not a passing check |
| ❓ Unknown | Validation activity exists but its mapping to this requirement is unclear |

Flag all P1 gaps and any other mandatory or blocking unverified criterion as blocking.
Keep coverage, result (`passed`, `failed`, `unverified`), and finding disposition
separate. Eligible human-accepted residual Major risk remains a failed check.

### Step 4: Quality Gate Decision

Based on the matrix, produce one of three gate decisions:

| Decision | Criteria |
|---|---|
| **PASS** | All P1 requirements fully covered; all P2 requirements at minimum covered; no failing validation checks |
| **PASS WITH CONCERNS** | No open Blocker, unresolved Major, or blocking unverified criterion; only nonblocking gaps or eligible explicitly human-accepted residual Major risks remain, with scope, rationale, evidence, owner and follow-up |
| **FAIL** | Any open Blocker, unresolved Major, P1 gap/failure, or blocking unverified criterion remains |

No blanket waiver is allowed. Mandatory requirements, legal/accessibility obligations,
safety boundaries and workflow gates cannot be waived. Only the accountable human
may accept an eligible residual Major risk; acceptance is not repair, coverage,
or successful validation. Changes to mandatory scope return to the owning workflow.

### Step 5: Produce Traceability Matrix

```markdown
# Traceability Matrix: [Feature Name]

## Quality Gate Decision: [PASS / PASS WITH CONCERNS / FAIL]

**Decision rationale:** [1-2 sentences]

---

## Requirements Coverage

| Requirement | Description | Activity / method / target / revision / evidence | Coverage | Result | Risk / blocking? | Disposition / owner / decision evidence |
|---|---|---|---|---|---|---|
| AC-1 | [text] | [executed activity and evidence] | Covered | Passed | P2 / No | ... |
| AC-2 | [text] | [partial activity] | Partial | Unverified | P1 / Yes | Open / ... |
| NFR-1 | [text] | [manual procedure only] | Manual pending | Unverified | P1 / Yes | Open / ... |

## Coverage Summary
- Total requirements: [N]
- Fully covered: [N] ([%])
- Partially covered: [N]
- Not covered: [N]
- Manual only: [N]

## Blocking Gaps
[P1 gaps/failures, open Blockers, unresolved Majors and blocking unverified criteria]

## Non-Blocking Gaps and Accepted Residual Risks
[List with blocking assessment, eligible human decision evidence, owner and follow-up; never imply passed checks]

## Open Items
[Any item requiring human decision or follow-up]
```

If the gate decision is FAIL: explicitly state that final feature documentation
handoff cannot proceed until blocking gaps are resolved. Authorized earlier-phase
Draft maintenance remains possible; it cannot claim QA completion or gate approval.
