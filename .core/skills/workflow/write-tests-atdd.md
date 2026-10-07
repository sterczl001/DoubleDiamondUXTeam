# Skill: Write Tests — ATDD

## Purpose

Generate failing acceptance tests **before** implementation, following the Acceptance Test-Driven Development (ATDD) cycle:

1. **Red** — Write a failing acceptance test that specifies behavior
2. **Green** — Implement just enough code to make the test pass
3. **Refactor** — Clean up while keeping tests green

This skill is the test-first variant of `write-tests.md`. Use it when acceptance tests should drive implementation rather than validate it after the fact.

---

## When to Use

- The team wants tests to drive implementation (not validate it).
- Acceptance criteria are clear but implementation has not started.
- A safety-critical or compliance-relevant feature requires provable specification-to-test traceability.

Do not use this skill if implementation is already complete — use `write-tests.md` instead.

---

## Prerequisites

- Approved PRD with clear acceptance criteria.
- Test framework established (the framework must be known to generate executable tests).
- Read `.core/configs/<platform>.config.md` directly by full path to identify the reference test projects for the active platform.

---

## Steps

### Step 1: Extract Acceptance Criteria

Read the PRD. For each acceptance criterion, produce a formal test specification:

```
Given: [precondition / system state]
When: [action or event]
Then: [expected observable outcome]
```

Examples:
```
Given: A tool instance is in state "Assembled"
When: The operator triggers "Send to Measurement"
Then: The tool instance state transitions to "In Measurement" and an audit entry is created
```

Produce one Given-When-Then per acceptance criterion. Identify gaps if any criterion is ambiguous.

### Step 2: Prioritize Tests

Order tests by risk level (P1 first — see `design-test-plan.md` for risk classification).

For P1 / safety-relevant tests: flag explicitly for human review before implementation begins.

### Step 3: Write Failing Tests

For each Given-When-Then, write an executable test in the project's test framework:

- Test must **fail** at this point (no implementation yet).
- Test name follows the established naming convention: `[Subject]_[Condition]_[ExpectedBehavior]`
- All external dependencies must be mocked or stubbed.
- The test asserts the specific outcome from the "Then" clause — no more, no less.

```csharp
// Example (xUnit + C#)
[Fact]
public async Task SendToMeasurement_WhenToolIsAssembled_TransitionsToInMeasurementAndCreatesAuditEntry()
{
    // Arrange
    var tool = ToolInstanceBuilder.InState(ToolState.Assembled).Build();
    var service = new ToolLifecycleService(_mockRepository.Object, _mockAuditLog.Object);

    // Act
    await service.SendToMeasurementAsync(tool.Id);

    // Assert
    _mockRepository.Verify(r => r.UpdateStateAsync(tool.Id, ToolState.InMeasurement), Times.Once);
    _mockAuditLog.Verify(a => a.RecordAsync(tool.Id, AuditEvent.SentToMeasurement), Times.Once);
}
```

### Step 4: Verify Tests Fail

Confirm (or instruct the user to confirm) that all generated tests fail at this point. A test that passes before implementation is written indicates the test is not actually testing what it claims.

### Step 5: Implementation Guidance

For each failing test, provide a brief pointer for implementation:

```
Test: [test name]
Implements: [acceptance criterion ID or text]
Implementation hint: [what code needs to be written to make this test pass]
```

### Step 6: Produce ATDD Summary

```markdown
# ATDD Test Suite: [Feature Name]

## Acceptance Tests Generated
| Test Name | Criterion | Risk Level | Status |
|---|---|---|---|
| [name] | [AC-1] | P1 | ❌ Failing (expected) |

## Non-testable Acceptance Criteria
[Any AC that cannot be automated — with manual verification procedure]

## Next Step
Implement [first unit] to make [first test] pass. Green light each test before writing the next implementation unit.
```
