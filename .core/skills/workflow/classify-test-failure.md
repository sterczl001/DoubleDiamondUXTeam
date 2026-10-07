# Skill: Classify Test Failure

## Purpose

Every test failure belongs to exactly one root cause category. Misclassifying a real defect as a flaky test means a bug ships to production. Misclassifying a test bug as a real defect means developers investigate code that is correct.

This skill provides a consistent decision tree so every agent and every session reaches the same classification on the same evidence.

> **Companion skills:**
> - Classification resolves to **Flaky** → hand off to `fix-flaky-tests.md`.
> - Classification resolves to **Real Defect** → report to Developer; do not modify the test.

---

## When to Use

- A test is failing in CI or locally and the cause is not immediately obvious.
- A test failure was reported and needs a structured root cause before action is taken.
- Multiple agents or sessions are reaching different conclusions on the same failure.

Do not use when the cause is already certain (e.g., a developer explicitly changed an API contract and the test correctly catches it).

---

## Before You Start

Collect before classifying — do not guess without evidence:

1. **Failure message + stack trace** from the failed run.
2. **CI run history** — did this test pass in any of the last 10 runs on the same code? (Yes / No / Unknown)
3. **Recent code changes** — what changed in production code since the last green run?
4. **Environment context** — CI runner type, parallelism, resource constraints, env vars.
5. **Test source code** — the test itself, its setup, and its teardown.

If any item is unavailable, state the assumption made and its confidence level.

---

## Step 1: Is It Intermittent?

```
Did this test pass at least once on the same code without any changes?
├── YES → Classification: FLAKY TEST → hand off to fix-flaky-tests.md
└── NO  → Test fails consistently → continue to Step 2
```

If CI history is unavailable: run the test 5× on the current code. If it passes even once — treat as Flaky.

---

## Step 2: Was There a Production Code Change?

```
Is there a code change in production code (not test code) since the last green run?
├── YES → likely REAL DEFECT → confirm at Step 2a
└── NO  → not a code regression → continue to Step 3
```

### Step 2a — Confirm Real Defect

Evidence to confirm:
- The failure message points to wrong production behaviour (wrong return value, missing event, unexpected state transition).
- The failing assertion describes expected business behaviour — the test is correct.
- Reverting the production change would restore the test to green.

**Classification: REAL DEFECT**
Action: Report to Developer with failure message, stack trace, and the specific code change that caused it. Do not modify the test.

---

## Step 3: Infrastructure Error or Assertion Error?

```
Does the failure message reference connectivity, missing resources, ports, env vars, or external services?
├── YES → likely ENVIRONMENT ISSUE → confirm at Step 3a
└── NO  → likely TEST BUG → confirm at Step 3b
```

### Step 3a — Confirm Environment Issue

Evidence to confirm:
- Message contains: "connection refused", "timeout", "port in use", "env var not set", "service unavailable", "file not found".
- Test passes locally where the service/resource is running; fails in CI where it is not.
- Multiple tests touching the same resource all fail simultaneously.

**Classification: ENVIRONMENT ISSUE**
Action: Check CI runner config, service health, env var setup, port availability. Do not modify production code or test code.

---

### Step 3b — Confirm Test Bug

Evidence to confirm:
- The assertion checks the wrong field, wrong value, or wrong condition.
- Setup is incomplete: entity not seeded, service not started, mock not configured.
- The test has a logic error independent of the production code.
- The test would pass if the assertion or setup were corrected.

**Classification: TEST BUG**
Action: Fix the test. Document what was wrong. Re-run to confirm green. Do not modify production code.

---

## Classification Summary

| Classification | Consistent failure? | Production code changed? | Infra error in message? | Action |
|---|---|---|---|---|
| **Real Defect** | Yes | Yes | No | Report to Developer |
| **Test Bug** | Yes | No | No | Fix the test |
| **Environment Issue** | Yes | No | Yes | Fix CI / environment |
| **Flaky Test** | No — intermittent | — | — | Use `fix-flaky-tests.md` |

---

## Output Format

Always produce a classification record — do not report only the classification label:

```markdown
## Failure Classification: [Test Name]

### Evidence
- **Failure message**: [excerpt — first meaningful line]
- **CI history**: [passes N/10 runs on same commit — or "unknown"]
- **Recent production changes**: [yes — describe / no]
- **Environment signals**: [yes — describe / no]

### Classification
**Root Cause**: REAL DEFECT | TEST BUG | ENVIRONMENT ISSUE | FLAKY TEST

### Reasoning
[1–3 sentences: why this category and not the others]

### Action
- [ ] [Concrete next step]
- [ ] [Concrete next step]

### Assumptions (if evidence was missing)
- [What was assumed and at what confidence]
```

---

## Guardrails

- Do not skip the CI history check. A "consistent" failure that passed 2 runs ago is likely flaky.
- Do not modify production code when the cause is a test bug — and vice versa.
- Do not accept "works on my machine" as evidence against an environment issue.
- Do not resolve to multiple categories. One failure, one root cause. If two seem equally likely, pick the dominant one and note the secondary in assumptions.
- Do not assume flakiness without evidence of intermittency. A consistently failing test is not flaky — it is broken or catching a real defect.

---

## CLI Summary
> **For CLI mode — compressed version.**
>
> 1. Collect: failure message, CI history (last 10 runs), recent production code changes, environment context.
> 2. Intermittent? (passed at least once on same code) → **Flaky** → `fix-flaky-tests.md`.
> 3. Consistent + production code changed → confirm assertion points at wrong business behaviour → **Real Defect** → report to Developer.
> 4. Consistent + no code change + infra error in message → **Environment Issue** → fix CI config.
> 5. Consistent + no code change + assertion/setup wrong → **Test Bug** → fix the test.
> 6. Always produce a classification record. One failure = one root cause.
