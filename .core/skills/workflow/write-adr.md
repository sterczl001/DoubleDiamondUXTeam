# Skill: Write ADR

## Purpose

Record significant design decisions in a structured, traceable format so that future maintainers understand not only what was decided but why, and what alternatives were rejected. ADRs are permanent artifacts — they are never deleted, only superseded.

---

## When to Use

Write an ADR when:
- A design choice has long-term architectural consequences (e.g., introducing a new pattern, changing a cross-cutting concern, selecting between two valid technical approaches).
- A decision was made that future contributors might reverse without understanding its original context.
- The architect's Rule 9 triggers: the change is classified as **Architectural** scope.
- The documentation-writer encounters a significant design choice not yet recorded.

Do **not** write an ADR for:
- Routine implementation choices within an approved design.
- Bug fixes or minor configuration changes.
- Decisions that are trivially reversible with no downstream impact.

---

## Steps

### 1. Determine the trigger

Confirm the ADR is warranted. Ask:
- Will the next developer who encounters this code wonder "why was it done this way?"
- Could a reasonable developer choose differently without knowing the context?
- Does the decision affect maintainability, safety, or performance in a durable way?

If yes to any — write the ADR.

### 2. Assign an ADR number and title

- Check `docs/tars-ux/adr/` for existing ADRs. Use the next sequential number (e.g., `003`).
- Choose a short, action-phrase title that names the decision (e.g., `Use FluentValidation for input validation`).
- File path: `docs/tars-ux/adr/NNN-kebab-case-title.md`

### 3. Record the context

Describe the situation that made a decision necessary:
- What was the problem or requirement?
- What constraints existed (tooling, domain requirements, existing codebase patterns, safety requirements)?
- What prompted the decision now?

Keep this section factual and neutral — do not argue for the decision here.

### 4. Record the decision

State clearly what was decided. Use active voice: "We will use X" or "The system uses X."

One or two sentences. The decision should be unambiguous.

### 5. Record alternatives considered

List every realistic alternative that was evaluated. For each:
- Name the alternative.
- State why it was ruled out (one sentence per alternative).

This section is what makes an ADR valuable. It prevents the same alternatives from being re-evaluated in the future.

### 6. Record the consequences

Describe the outcome of the decision:
- What becomes easier?
- What becomes harder or is constrained?
- What technical debt, if any, is accepted?
- Are there any safety implications?

### 7. Set status

Status must be one of: **Proposed**, **Accepted**, **Deprecated**, **Superseded by ADR-NNN**.

New ADRs start as **Proposed**. Change to **Accepted** once the user approves the architecture design.

### 8. Save and register

- Invoke `.core/skills/shared/resolve-docs-path.md` with parameters: `document-type: adr`, `feature-name: <feature-name>`, `feature-scope: <detected-value>`. Save to the returned path.
- Reference the ADR number in the architecture design document under "Implementation Notes."
- If this ADR supersedes an existing one, update the old ADR's status to `Superseded by ADR-NNN`.

---

## Expected Output

```markdown
# ADR-NNN: [Title]

**Status:** Proposed
**Date:** YYYY-MM-DD
**Author:** [Agent or person]

---

## Context

[Describe the situation and constraints that made this decision necessary.]

---

## Decision

[State the decision clearly in one or two sentences.]

---

## Alternatives Considered

| Alternative | Reason Rejected |
|---|---|
| [Option A] | [Why ruled out] |
| [Option B] | [Why ruled out] |

---

## Consequences

**Positive:**
- [Benefit 1]
- [Benefit 2]

**Negative / Trade-offs:**
- [Trade-off 1]
- [Trade-off 2]

**Safety impact:** [None / Describe if relevant]
```
