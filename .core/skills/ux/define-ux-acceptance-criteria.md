# Skill: Define UX Acceptance Criteria

## Purpose

Define verifiable UX acceptance criteria that express required user outcomes, behavior, accessibility, and recovery without prescribing implementation.

## Inputs

- UX requirements with IDs
- Relevant journeys, interaction models, and design-system constraints

## Steps

1. Create at least one criterion for every applicable UX requirement.
2. Use observable language; prefer Given-When-Then when behavior depends on state or an action.
3. Define happy path, error or boundary behavior, feedback, recovery, and accessibility behavior where relevant.
4. Specify measurable thresholds only when evidence or policy supports them.
5. State the verification method: automated, manual, assistive-technology, visual, or user validation.
6. Do not accept vague criteria such as "easy to use" or "looks good".

## Output

```markdown
## UX Acceptance Criteria
| ID | Linked requirement | Criterion | Verification method | Priority |
| --- | --- | --- | --- | --- |
```

## Handoff

Hand off to Interaction Designer and GUI Designer for specification, and Usability QA for verification planning.
