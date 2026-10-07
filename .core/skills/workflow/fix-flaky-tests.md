# Skill: Fix Flaky Tests

## Purpose

A flaky test is one that produces different results (pass/fail) on the same code without changes. Each one erodes trust in CI, forces reruns, and eventually gets marked as skipped — permanently removing coverage.

This skill detects the root cause, applies the correct fix, and validates stability. It does **not** hide flakiness with retries or increased timeouts.

---

## When to Use

- A test fails intermittently in CI but passes locally.
- A test passes alone but fails when run with the full suite.
- CI shows the same test passing and failing on different runs of the same commit.
- A test was recently marked as skipped or ignored with "flaky" as the stated reason.

Do not use this skill when:
- The test fails **consistently** — that is a defect or a broken test, not flakiness.
- The test has never run in CI — run it first to establish a history.
- The test is about to be replaced entirely — don't invest in stabilizing a test being deleted.

---

## Step 1: Establish Flakiness Evidence

Before diagnosing, confirm intermittency. A test is flaky only if it passes at least once and fails at least once on the same code.

Collect:
- **CI run history** — last 10 runs of this test on the same commit or branch.
- **Failure message and stack trace** from the failing runs.
- **Test source code** — the test itself, its fixtures/setup, and teardown.
- **Infrastructure context** — CI runner type, parallelism, resource constraints.

If CI history is unavailable, run the test at least 10 times locally on the current code using the project's test runner. A test that fails even once in 10 runs on the same code is flaky.

---

## Step 2: Classify Root Cause

Every flaky test has exactly one root cause. Work through these categories in order:

### Category 1: Timing / Async Race Condition

**Signals**: Fixed sleep or delay calls between action and assertion. Assertions on events, logs, or DB state that are written asynchronously.

**Fix**: Replace fixed delays with a polling assertion — check repeatedly at short intervals until the expected state appears or a timeout expires. The timeout should be realistic for the CI environment (typically 5–10 seconds), not tuned to a local machine.

---

### Category 2: Test Order Dependence

**Signals**: Test passes in isolation but fails in the full suite. Or fails only when another specific test runs before it.

**Diagnosis**: Run the suspect test alone — does it pass? Run it as part of the full suite in randomized order — does it fail? Order dependence shows up as "passes alone, fails in suite" or "fails only after test X".

**Fix**: Make each test fully self-contained — own setup, own teardown, no shared mutable state between tests. A test that needs another test to run first is not a test; it is a script.

---

### Category 3: Resource Leak / Shared State

**Signals**: Test fails after N runs. "Port already in use" errors. Database unique constraint violations on IDs that should be fresh. Memory grows across runs.

**Fix**:
- Use teardown/dispose that always runs even on test failure — not just at the end of a passing test.
- Allocate ports dynamically (let the OS assign a free one) rather than hardcoding a fixed port.
- Use a generated unique identifier for every test-created entity. Never hardcode a constant ID — it will collide when two tests run in the same process or the same database.

---

### Category 4: External Dependency / Environment

**Signals**: Test calls a real external API, reads from a network path, or depends on a service that may be unavailable. Passes locally where the service runs; fails in CI where it does not.

**Fix**: Mock or stub all external dependencies. Automated tests must never call real external services — the test is verifying your code's behaviour, not the remote service's availability.

---

### Category 5: Platform / CI Environment

**Signals**: Passes on a developer machine but fails in CI. Differences in OS (Windows vs. Linux), locale (date/number formatting), file system case sensitivity, or path separator conventions.

**Fix**: Use the language's cross-platform path APIs instead of hardcoded separators. Normalise locale-sensitive comparisons. Avoid assumptions about the file system's case sensitivity.

---

## Step 3: Validate the Fix

After applying the fix, run the test at least 20 consecutive times on the current code. It must pass all 20 runs before the fix is considered resolved. Also run the full test suite at least once to confirm the fix did not introduce a new failure.

---

## Step 4: Prevention Guardrails

After resolving, add these guards to prevent recurrence:

1. **No fixed sleeps**: flag any fixed sleep or delay between action and assertion in code review — it is a flakiness risk regardless of duration.
2. **Unique IDs always**: every test-created entity must use a generated unique identifier, never a hardcoded constant.
3. **Fixture teardown always**: all resources opened in setup must be closed in teardown, registered before the test body runs.
4. **CI runs new tests 3× before merge**: new tests must pass 3 consecutive full-suite runs on CI before merging — catches intermittent failures early.
5. **No retry-masking**: framework-level retry decorators mask root causes. Use only as a last resort with a linked issue ticket to fix the underlying cause.

---

## Output

Produce a brief flakiness report alongside the fix:

```markdown
## Flakiness Report: [Test Name]

**Root cause**: [Category 1–5 — one sentence]
**Evidence**: [What showed it was flaky — CI history, reproduction steps]
**Fix applied**: [What was changed and why]
**Validation**: [N runs, all passed — command used]
**Prevention added**: [Any guardrail added to prevent recurrence]
```

---

## Guardrails

- Do not add retries as a fix. A retry decorator hiding a race condition means the race condition ships to production.
- Do not increase timeouts blindly. A 5-second sleep instead of a 100ms sleep is still a race condition — just slower.
- Do not mark a flaky test as skipped/ignored unless it is actively being fixed in the same sprint with a tracked issue.
- Do not fix flaky tests by weakening assertions. If the assertion is too strict for the system's behaviour, the system behaviour is the problem.
