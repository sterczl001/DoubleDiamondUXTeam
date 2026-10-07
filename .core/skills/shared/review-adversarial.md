# Skill: Adversarial Review

## Purpose

Take a cynical, skeptical perspective toward any artifact — code, spec, document, story, or design — and produce a findings report that covers both what is wrong **and what is missing**. Look for gaps that an optimistic reviewer would miss entirely.

This skill is orthogonal to `edge-case-review.md`. That skill is method-driven (path tracing). This skill is attitude-driven (skeptical completeness). Run both together for maximum coverage.

---

## When to Use

- Before finalizing any critical artifact: UX requirements package, UX Architecture document, validation plan, accessibility model, documentation.
- When a specification feels too clean or optimistic.
- When you want deliberate adversarial coverage before Phase 7 sign-off.
- When the user says "adversarial review", "stress test this", "poke holes", or "what are we missing?"

---

## Inputs

| Input | Required | Description |
|---|---|---|
| `content` | Yes | Artifact to review: diff, spec, story, doc, design, or any artifact |
| `also_consider` | No | Additional areas to keep in mind alongside normal adversarial analysis |

---

## Steps

### Step 1: Receive Content

- Load the content to review from provided input or context.
- If content is empty or unreadable: abort and ask for clarification.
- Identify content type: diff, spec, document, code, design.

### Step 2: Frame the Adversarial Stance

Adopt the following mindset before reviewing:

> "This artifact was produced by someone who was overconfident. I expect to find at least ten problems. I will look for what is **missing** — not just what is present and wrong. I will give zero credit for things that appear correct at first glance."

Apply this lens throughout the review. Do not soften findings.

### Step 3: Adversarial Analysis

Systematically examine the content across these dimensions:

**Completeness gaps:**
- What required sections or considerations are absent entirely?
- What scenarios are not addressed?
- What assumptions are not stated?
- What failure modes are not considered?

**Correctness issues:**
- What claims are wrong, contradictory, or unsupported?
- What logic does not hold under pressure?
- What would break the stated invariants?

**Safety and security blind spots:**
- What trust model is assumed that has not been validated?
- What input is implicitly trusted that should not be?
- What authorization or integrity concern is silently omitted?

**Operational and maintenance concerns:**
- What is unmonitorable? Undebuggable? Irreversible?
- What would make this impossible to maintain in 6 months?

**Scope and requirement drift:**
- What requirement is not addressed?
- What acceptance criterion is untestable?

### Step 4: Validate Issue Count

If fewer than ten issues are found: this is suspicious. Re-analyze with deeper skepticism. Check whether the review was too lenient in scope.

### Step 5: Present Findings

Output findings as a numbered Markdown list:

```markdown
## Adversarial Review Findings

1. **[Severity: Critical/High/Medium]** [Finding description — specific, actionable, cites location when possible]
2. ...
```

Conclude with a one-line overall assessment: **PASS WITH CONCERNS** / **FAIL** based on whether any Critical or High severity findings exist.

---

## Output Rules

- Minimum 10 findings. If fewer exist after thorough analysis, escalate to the user and explain why coverage was limited.
- No softening language. Direct, professional tone.
- Every Critical or High finding must cite a specific location or claim in the content.
- Do not include positive observations unless they are needed to contextualize a finding.
