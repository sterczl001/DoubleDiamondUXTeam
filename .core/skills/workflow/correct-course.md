# Skill: Correct Course

## Purpose

Manage significant changes during active design or build work by analyzing the change's impact across all project artifacts (UX Requirements Package, UX Architecture, Interaction Design, GUI Design) and producing a structured Change Proposal with clear, actionable updates.

This skill is for **significant scope changes** — not minor bug fixes or small adjustments. If the change affects acceptance criteria, UX architecture, interaction design, or GUI design, use this skill.

---

## When to Use

- A new requirement, constraint, or finding has emerged during design or build work.
- An external dependency (e.g. design-system version, platform constraint) has changed in a way that affects the design.
- The user explicitly says "correct course", "change of plans", or "something has changed."
- Design or build work reveals that a design assumption was wrong.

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
- Approved UX Requirements Package (`docs/tars-ux/ux/requirements/`)
- Approved UX Architecture (`docs/tars-ux/ux/architecture/`)
- Interaction Design and GUI Design artifacts (`docs/tars-ux/ux/interaction/`, `docs/tars-ux/ux/gui/`)

For each artifact, assess impact:

| Artifact | Affected? | Nature of Change Required |
|---|---|---|
| UX Requirements Package — Acceptance Criteria | Yes / No | [description] |
| UX Requirements Package — Non-functional requirements | Yes / No | [description] |
| UX Architecture | Yes / No | [description] |
| Interaction Design | Yes / No | [description] |
| GUI Design | Yes / No | [description] |
| Usability QA validation (already recorded) | Yes / No | [description] |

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
- If the UX Architecture or UX Requirements Package changed materially, note that re-approval from the user is needed before continuing design or build work (phase gate rule).
- Produce a **Course Correction Summary**:

```markdown
# Course Correction — [date]

## Change Trigger
[statement]

## Artifacts Updated
- [artifact] — [summary of change]
- ...

## Phase Gate Note
[If the UX Requirements Package/UX Architecture were updated: "Updated artifacts are Draft and require user re-approval before design or build work continues."]

## Resumption Point
[Where to pick up design or build work after changes are accepted]
```

### Step 5: Re-entry

After the user approves the change proposal:
- Confirm which earlier design/build steps are still valid.
- Identify steps that must be redone or modified.
- Resume design or build work from the correct point.
