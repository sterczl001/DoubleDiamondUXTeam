# Skill: Design Test Data

## Purpose

Most bugs hide at edges — zero values, maximum lengths, nulls, concurrent writes, off-by-one boundaries. This skill replaces arbitrary hardcoded test values with a systematic data design that covers every class of input the system must handle.

Use this skill **before** writing test code. The output feeds directly into the Arrange sections of your tests.

---

## When to Use

- Acceptance criteria involve limits, ranges, lengths, or validation rules.
- A requirement has more than two distinct input conditions (e.g., "amount must be positive and under 1,000,000").
- Tests were written and only cover the happy path — identified via `traceability-matrix.md` or code review.
- P1 or P2 risk level (per `design-test-plan.md`) — always run full data design for these.

Do not use for trivial test scenarios where the only input is a well-understood constant with no boundary implications.

---

## Step 1: Extract Data Dimensions

For each acceptance criterion, list every field, parameter, or state the system reads:

| Dimension | Examples |
|---|---|
| Input fields | amount, email, retry_count, status enum |
| Range / length constraints | min amount, max string length, allowed enum values |
| State preconditions | entity status = "Failed", user role = "Admin" |
| Time-sensitive values | timestamps, TTLs, expiry dates |
| External inputs | mocked API response bodies, queue message payloads |

---

## Step 2: Equivalence Partitioning

Group inputs into classes the system treats identically. Test **one representative per class** — not one per value.

**Example — payment amount (rule: must be > 0 and ≤ 999,999.99):**

| Class | Range | Representative | Valid? |
|---|---|---|---|
| Normal | 0.01 – 999,999.99 | 100.00 | Yes |
| Zero | = 0 | 0.00 | No |
| Negative | < 0 | −1.00 | No |
| Overflow | > 999,999.99 | 1,000,000.00 | No |
| Non-numeric | not a number | "abc" | No |
| Null / absent | field missing | null | No |

> One test per class. Testing five negative numbers is four redundant tests.

---

## Step 3: Boundary Value Analysis

At every stated limit, test: **min**, **min+1**, **max−1**, **max**, and **one just outside each bound**.

**Example — retry count (max 3 allowed):**

| Value | Position | Expected behaviour |
|---|---|---|
| 0 | min | No retries yet — retry offered |
| 1 | min+1 | First retry — retry still offered |
| 2 | max−1 | Second retry — retry still offered |
| 3 | max | Third retry — last attempt permitted |
| 4 | just above max | Retries exhausted — error returned |

**Example — string field with max length 255:**

| Value | Position | Expected |
|---|---|---|
| "" | empty | Validation error (if required) |
| 1-char string | min valid | Accepted |
| 254-char string | max−1 | Accepted |
| 255-char string | max | Accepted |
| 256-char string | just above max | Validation error |

---

## Step 4: Negative Data Sets

For every validation rule in the acceptance criteria, design at least one data set that violates it:

| Rule violated | Negative input | Expected error / behaviour |
|---|---|---|
| Email must contain @ | "userexample.com" | Validation error: invalid format |
| Amount must be positive | 0.00 | Validation error: amount must be > 0 |
| Required field present | null payment_id | Validation error: field required |
| Enum value in allowed set | status = "UNKNOWN" | Validation error: invalid status |

---

## Step 5: Choose Fixture Strategy

| Strategy | When to use | How |
|---|---|---|
| **Static constants** | Simple, non-unique values (enums, booleans, fixed strings) | Inline constant or shared test-data class |
| **Builder / factory** | Complex objects with many optional fields | Builder pattern: construct the object step by step, setting only the fields relevant to the test |
| **Dynamic generation** | Unique-per-run values (IDs, timestamps, correlation IDs) | Generate at test runtime using the language's UUID/random facility |
| **Seed / fixture file** | Integration tests needing pre-seeded DB state | JSON/SQL seed files loaded in test setup |

> Always scan the codebase for existing builders and helpers before creating new ones. Duplicate fixture logic is a maintenance burden.

**Uniqueness rule:** every entity created in a test must use a generated unique identifier — never a hardcoded constant ID. Hardcoded IDs cause order-dependence and resource-collision flakiness.

---

## Step 6: Null and Empty Are Different

`null` means the field is absent. `""` means the field is present but empty. Systems frequently handle them differently. Test both explicitly whenever a field is optional or nullable.

---

## Output Format

Produce a data design table per acceptance criterion before writing test code:

```markdown
## Test Data Design: [Acceptance Criterion ID — description]

### Equivalence Classes
| Field | Class | Value | Valid? |
|-------|-------|-------|--------|
| amount | normal | 100.00 | Yes |
| amount | zero | 0.00 | No |
| amount | overflow | 1,000,000.00 | No |
| amount | null | null | No |

### Boundary Values
| Field | Position | Value | Expected |
|-------|----------|-------|----------|
| retry_count | max | 3 | Last retry allowed |
| retry_count | just above max | 4 | Retries exhausted |

### Negative Data Sets
| Rule violated | Input | Expected error |
|---|---|---|
| Amount > 0 | 0.00 | "Amount must be positive" |

### Fixture Strategy
- **Strategy**: [static / builder / dynamic / seed]
- **Existing helper to reuse**: [class or file name, or "none — create new"]
```

---

## Guardrails

- Do not test every value in a class — test one representative per class.
- Do not skip `null` and `""` — they trigger separate code paths.
- Do not hardcode entity IDs — generate a unique identifier per test run.
- Do not hardcode timestamps — generate relative values at test runtime.
- Do not create new fixture utilities if an existing builder already supports the scenario.
- Every P1 acceptance criterion must have a complete equivalence class table and boundary analysis before test code is written.

---

## CLI Summary
> **For CLI mode — compressed version.**
>
> 1. For each acceptance criterion: list all input fields and their constraints.
> 2. Equivalence partitioning: one representative value per input class (valid, null, zero, overflow, invalid type). Do not test every value in a class.
> 3. Boundary value analysis: test min, min+1, max−1, max, and just-outside-max for every numeric or length constraint.
> 4. Negative data: one test per validation rule that violates it.
> 5. Fixture strategy: static constant, builder, dynamic (generate at test runtime), or seed. Reuse existing helpers — scan codebase first.
> 6. Unique IDs always — never hardcode entity identifiers.
> 7. Output: data design table per AC before writing test code.
