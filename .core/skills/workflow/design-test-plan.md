# Skill: Design Test Plan

## Purpose

Create a risk-based, epic-level test plan that defines what to test, at what depth, using which methods, and in what order. Prioritizes test effort proportional to risk — high-risk areas get deep coverage, low-risk areas get lighter coverage.

---

## Inputs

Read before starting:
- Approved PRD (acceptance criteria, NFRs)
- Approved architecture design (components, APIs, data flows)
- Implementation plan (scope and boundaries)

---

## Steps

### Step 1: Scope Identification

Identify all testable units from the implementation:
- Domain model behaviors
- Service / business logic methods
- API endpoints (inputs, outputs, error responses)
- Frontend components (interactions, state, error states)
- Cross-cutting concerns (authentication, authorization, validation, error handling)
- Safety-critical paths (if an active domain is configured, load `.core/instructions/domain-glossary/<domain>/safety.md` to identify applicable surfaces — flag explicitly; skip if `domain: none`)

### Step 2: Risk Classification

Classify each unit by risk:

| Risk Level | Criteria | Test Depth |
|---|---|---|
| **P1 — Critical** | Safety-relevant, data loss, security boundary, core workflow | Exhaustive — all paths, all edge cases |
| **P2 — High** | Core feature behavior, acceptance criteria coverage | Full happy path + error paths |
| **P3 — Medium** | Supporting features, secondary flows | Happy path + critical error cases |
| **P4 — Low** | UI cosmetics, non-critical utilities | Smoke test only |

Flag all P1 units explicitly — these require explicit human review of the test coverage.

### Step 3: Test Type Assignment

For each unit, assign test types:

| Test Type | What it covers |
|---|---|
| **Unit test** | Isolated logic, all dependencies mocked |
| **Integration test** | End-to-end through API with test database |
| **Component test** | Rendered UI state and interactions |
| **Contract test** | API input/output shape verification |
| **Manual test** | Non-automatable paths (hardware, physical state) |

### Step 4: Coverage Targets

State coverage targets per risk level:
- P1: 100% branch coverage + 100% decision coverage
- P2: 100% branch coverage
- P3: Happy path + primary error paths
- P4: Smoke test — at least one end-to-end pass

Document non-coverable boundaries explicitly:
```
[NON-COVERABLE] <unit> — Reason: <hardware/external/safety> — Manual verification: <procedure>
```

### Step 5: Test Execution Order

Prioritize test execution order:
1. P1 units first — fail fast on critical paths
2. P2 acceptance criteria tests
3. P3 supporting behavior
4. P4 smoke tests

### Step 6: Produce Test Plan Document

```markdown
# Test Plan: [Feature Name]

## Scope
[List of components in scope]

## Risk Matrix
| Unit | Risk Level | Test Types | Coverage Target |
|---|---|---|---|
| ... | P1 | Unit + Integration | 100% branch |

## Non-Coverable Boundaries
[List with manual verification procedures]

## Test Execution Order
1. [Unit] — [test type] — P1
2. ...

## Entry Criteria
- Implementation complete and deployment verified (Phase 5-exit)

## Exit Criteria
- All P1 and P2 tests passing
- All non-coverable boundaries documented with manual verification procedures
- Coverage targets met (see Risk Matrix)
```

Save to `docs/design/test-plan-[feature-name].md` unless specified otherwise.
