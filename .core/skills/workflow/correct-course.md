# Skill: Correct Course

## Purpose

Manage significant changes during active implementation by analyzing the change's impact across all project artifacts (PRD, architecture design, implementation plan) and producing a structured Change Proposal with clear, actionable updates.

This skill is for **significant scope changes** — not minor bug fixes or small adjustments. If the change affects acceptance criteria, architecture, or the implementation plan, use this skill.

---

## When to Use

- A new requirement, constraint, or finding has emerged during implementation.
- An external dependency has changed in a way that affects the design.
- The user explicitly says "correct course", "change of plans", or "something has changed."
- Implementation reveals that a design assumption was wrong.

---

## Steps

### Step 1: Characterize the Change

Ask the user:
- What has changed or what new information has arrived?
- Is this triggered by: a new requirement, a discovered constraint, a failed assumption, or an external change?
- What is the deadline pressure? (Does this need a quick patch or a full replanning?)

Produce a **Change Trigger Statement**:
```
Change trigger: [what changed and why]
Discovered during: [Phase X — what was being worked on]
Urgency: [High / Medium / Low]
```

### Step 2: Impact Assessment

Read the following artifacts if they exist:
- Approved PRD (`docs/prd/`)
- Approved architecture design (`docs/design/`)
- Implementation plan

For each artifact, assess impact:

| Artifact | Affected? | Nature of Change Required |
|---|---|---|
| PRD — Acceptance Criteria | Yes / No | [description] |
| PRD — Non-functional requirements | Yes / No | [description] |
| Architecture design | Yes / No | [description] |
| Implementation plan | Yes / No | [description] |
| Tests (already written) | Yes / No | [description] |

If an active domain is configured, load `.core/instructions/domain-glossary/<domain>/safety.md` and flag any impact on surfaces listed there for explicit user review. Skip if `domain: none`.

### Step 3: Draft Change Proposals

For each affected artifact, produce a specific, minimal change proposal:

```
Artifact: [name]
Section: [specific section]
Current text: [what it says now]
Proposed text: [what it should say]
Rationale: [why this change is needed]
```

Present proposals one at a time (or all at once if the user prefers). Ask for confirmation before proceeding to the next.

### Step 4: Confirm and Record

Once all proposals are accepted:
- Update the affected artifact files.
- If the architecture or PRD changed materially, note that re-approval from the user is needed before continuing implementation (phase gate rule).
- Produce a **Sprint Change Summary**:

```markdown
# Course Correction — [date]

## Change Trigger
[statement]

## Artifacts Updated
- [artifact] — [summary of change]
- ...

## Phase Gate Note
[If PRD/architecture were updated: "Updated artifacts are Draft and require user re-approval before implementation continues."]

## Implementation Resumption Point
[Where to pick up implementation after changes are accepted]
```

### Step 5: Re-entry

After the user approves the change proposal:
- Confirm which implementation steps are still valid.
- Identify steps that must be redone or modified.
- Resume implementation from the correct point.
