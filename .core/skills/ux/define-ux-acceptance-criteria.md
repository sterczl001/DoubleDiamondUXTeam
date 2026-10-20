# Skill: Define UX Acceptance Criteria

## Purpose

Define verifiable UX acceptance criteria that express required user outcomes, behavior, accessibility, and recovery without prescribing implementation.

## Inputs

- UX requirements with IDs
- User-provided product-level acceptance criteria (e.g. from a Feature Brief) with IDs and MLP boundary, when available
- Relevant journeys, interaction models, and design-system constraints

## Steps

1. Create at least one criterion for every applicable UX requirement.
2. Use observable language; prefer Given-When-Then when behavior depends on state or an action.
3. Define happy path, error or boundary behavior, feedback, recovery, and accessibility behavior where relevant.
4. Specify measurable thresholds only when evidence or policy supports them.
5. State the verification method: automated, manual, assistive-technology, visual, or user validation.
6. Do not accept vague criteria such as "easy to use" or "looks good".
7. Link detailed UX criteria to applicable product-level criteria and preserve the MLP boundary. Raise gaps or conflicts with the user rather than silently changing product criteria. Mark additional UX criteria as not linked when no product criterion applies.
8. Link every criterion to supporting source locators, confirmed answers, or applicable policy, directly or through its linked requirement with an explicit derivation. Do not invent behavior, thresholds, or hypotheses; turn unsupported details into clarification questions and keep them outside normative criteria.

## Output

```markdown
## UX Acceptance Criteria
| ID | Linked requirement | Linked product criterion (or not applicable) | Criterion | Verification method | Priority |
| --- | --- | --- | --- | --- | --- |
```

## Handoff

Hand off to Interaction Designer and Figma-GUI Designer for specification, and Usability QA for verification planning.
