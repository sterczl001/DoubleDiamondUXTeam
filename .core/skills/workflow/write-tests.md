# Skill: Write Tests

## Purpose

Produce a complete test suite for an implemented feature that validates all acceptance criteria, covers edge cases, and ensures the feature behaves correctly under error conditions.

**Coverage target:** 100% branch coverage and 100% decision coverage for all submitted logic units. If full coverage cannot be achieved, every gap must be documented with an explicit, auditable justification.

---

## When to Use

Use this skill when:
- Implementation of a feature is complete.
- Tests need to be written before the code review and documentation phases.
- The user requests test generation for an existing feature or component.

Do not use this skill when:
- Implementation is not complete — tests must be written against the real implementation.
- The PRD acceptance criteria are unclear — clarify them before writing tests.

---

## Mode Selection: Mode A vs. Mode B

| Signal | Mode |
|---|---|
| Test framework unknown | **Mode A** — markdown test-case specification only |
| Test framework known (xUnit, NUnit, Jest, Vitest, pytest, etc.) | **Mode B** — executable test code + Mode A spec |

> Mode B always produces Mode A as well. Mode A output location: `docs/design/` or inline in test summary. Mode B: executable tests in project-standard location plus Mode A spec.

---
3. Follow the reference project pattern lookup in Step 5 below.

---

## Non-Coverable Boundaries

Some code cannot be covered by automated tests. These must be **documented explicitly**, not silently skipped:

- Hardware I/O boundaries (direct register access, GPIO, serial ports).
- External system calls that cannot be reliably mocked (e.g., physical machine state checks).
- Safety interlock paths that require real hardware to trigger.

For each non-coverable boundary, add an entry to the test summary:
```
[NON-COVERABLE] <description> — Reason: <hardware/external/safety> — Manual verification: <procedure or reference>
```

---

## Steps

0. **Phase Entry Gate.** Before writing tests, invoke
`.core/skills/shared/resolve-approval.md` for `phase-entry`.

1. **Read the PRD.** Identify all acceptance criteria and non-functional requirements that tests must validate.

2. **Read the implemented code.** Understand what was implemented: domain model behavior, service method contracts, API endpoint inputs/outputs, and frontend component behavior.

3. **Identify test scenarios.** For each implemented unit of behavior, identify:
   - **Smoke test** — If the artifact is executable (desktop app, web API, background service), the first scenario must verify that the application starts, runs without crashing, and responds or exits cleanly. This is **mandatory** for all executable artifacts — mark it `TC-SMOKE` in the test specification. Not applicable to library-only projects with no entry point.
   - **Happy path** — Normal, expected input produces correct output.
   - **Boundary conditions** — Minimum and maximum values, empty collections, null inputs.
   - **Error conditions** — Invalid input, missing entities, constraint violations, service failures.
   - **State transitions** — If the feature involves state changes, test each valid and invalid transition.
   - **Authorization** — If the feature is access-controlled, test unauthorized access attempts.

4. **Determine test type for each scenario.**
   - **Unit test:** Isolated behavior with all dependencies mocked (domain logic, service methods, utility functions).
   - **Integration test:** End-to-end behavior through the API with a test database or in-memory store.
   - **Component test (frontend):** Rendered UI state, user interactions, error states.

   **Observable surface selection for integration tests.** When writing integration tests, choose the verification surface that is most stable and least coupled to implementation internals:

   | Observable Surface | When to use | Example |
   |---|---|---|
   | **Structured logs / events** | Service emits domain events; behaviour has no direct return value | assert log contains `PAYMENT_RETRY_INITIATED` event |
   | **Database state** | Behaviour persists state; return value is not the authoritative source | query the row and assert expected column values |
   | **API response** | Behaviour is expressed as an HTTP response body or status code | assert `200 OK` and response body fields |
   | **UI / DOM state** | Behaviour is visible to the user in a rendered component | assert element is visible or contains expected text |

   Prefer log/event assertions for async flows — they avoid race conditions by design when combined with polling. For async side effects (logs, DB writes, queue messages), use a polling helper that checks repeatedly at short intervals until the expected state appears or a timeout expires — never a fixed sleep.

   **Parallelization trigger:** If 3 or more independent modules, components, or API controllers require test coverage, use the `parallelize-agents` skill (Pattern A — Horizontal) before proceeding. Assign one sub-agent per module; each sub-agent handles Steps 5–9 for its assigned scope. Consolidate all test summaries in Step 11. **Exception:** if the active domain defines safety-critical surfaces (see `domain-config.md` → `domain-glossary/<domain>/safety.md`), test those surfaces sequentially with explicit user checkpoints — do not delegate to sub-agents.

5. **Find and adapt a reference test pattern.** Read `.core/configs/<platform>.config.md` to identify reference test projects. Find a similar test file in those projects (backend C# / domain / frontend TS — per platform config). Adapt its structure (naming, fixture setup, mocking, folder layout) — do not design from scratch when a reference exists. Explicitly state which reference file and pattern was used.

6–8. **Write test code (C# and TypeScript).** Follow `qa.agent.md` § Testing Standards for C# unit test structure (AAA pattern, `MethodName_Scenario_ExpectedResult` naming, mock all external dependencies), C# integration test structure (API endpoint coverage with test database, valid/invalid inputs, status codes and response shapes), and TypeScript/JavaScript test patterns (service unit tests mocking HTTP, component tests for rendering/interactions/state). Use the test framework and mocking library already established in the project.

9. **Write NFR tests** (if PRD defines NFRs): place in `NFRTests/` folder. Performance tests verify p95 latency under defined load. Reliability tests verify retry/timeout behavior. Scalability tests check no degradation at target scale. Use tools already in the repository; do not introduce new frameworks without user approval. Every PRD NFR-XXX must trace to a test or be documented as manually verified.

10. **Verify all tests pass.**

11. **Produce a test summary** listing test files, test counts, and scenario coverage.

---

## Optional Deeper Testing Skills

Invoke on demand for complex or safety-critical features: `design-test-plan` (risk-based planning), `design-test-data` (equivalence partitioning/BVA), `classify-test-failure` (defect vs. test bug triage), `fix-flaky-tests`, `write-tests-atdd` (test-first), `assess-nfr`, `traceability-matrix`, `edge-case-review`, `review-adversarial`.

---

## Expected Output

### Mode A — Markdown Test-Case Specification

```markdown
## Test Cases: [Feature Name]

### Unit: [Class/Method/Function Name]

| ID | Scenario | Input | Expected Result | Type |
|---|---|---|---|---|
| TC-01 | Happy path — valid input | ... | ... | Unit |
| TC-02 | Boundary — empty collection | [] | Returns empty result | Unit |
| TC-03 | Error — invalid state transition | ... | Throws InvalidStateException | Unit |
| TC-04 | [NON-COVERABLE] Hardware GPIO read | — | — | Manual |

### Coverage Assessment
- Branch coverage target: 100%
- Achieved: X% (N/M branches)
- Gaps: [list any uncovered branches with justification]
```

### Mode B — Executable Test Code + Mode A Spec

- Executable test files at their project-standard location.
- Mode A markdown specification alongside the above.
- All tests passing before handoff.

### Test Summary (both modes)

- Test files created.
- Reference project and file the test pattern was adapted from (Mode B only).
- Scenarios covered by test type (unit / integration / component / NFR).
- Total test count by type.
- Branch coverage achieved vs. 100% target.
- Any acceptance criterion or NFR not covered by automated test, with justification.
- Any non-coverable boundaries with manual verification references.

---

## Guardrails

- Do not write tests that trivially pass without exercising meaningful behavior.
- Do not call real external services, databases, or APIs from tests — mock them.
- Do not skip error condition tests. Every feature must have coverage for invalid input and failure conditions.
- Every acceptance criterion from the PRD must be traceable to at least one test. If a criterion cannot be covered by an automated test, document it explicitly with justification.
- Do not modify the implementation during test writing unless a genuine bug is found — report bugs separately and wait for confirmation before fixing.
- Coverage gaps are not acceptable without written justification. "Not enough time" is not a valid justification.

---
