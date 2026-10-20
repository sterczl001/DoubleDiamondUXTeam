# Skill: Elicit UX Requirements

## Purpose

Derive clear UX requirements from user goals, evidence, constraints, and task context. The skill produces the UX requirements package; it does not create a competing requirements document elsewhere.

## Inputs

- UX Brief, optional user-provided Feature Brief, research findings, and stakeholder input
- Existing product conventions and accessibility obligations
- Available questionnaires, user/stakeholder interviews, usability tests, observations, domain expertise, verified technical capabilities/constraints, and recorded clarification answers

## Steps

1. Inventory PO, user, stakeholder/domain, technology, and Desk Researcher sources. Request missing product/domain context and available UX research; record provenance, research method/recency/context, limitations, and unavailable evidence. Agent summaries must retain underlying evidence links.
2. Summarize users, goals, tasks, context, current behavior, expected change, MLP scope, business rules, and known constraints. Confirm this understanding with the user before deriving requirements.
3. Turn gaps and contradictions into questions with a named respondent, source context, affected UX decision, blocking status, and resolution timing. Stop for gaps blocking functional understanding or meaningful downstream work; missing research alone is not a blocker. Keep non-blocking gaps open without guessing.
4. Assign stable IDs such as `UXR-001` and identify priority and rationale.
5. Write only supported, observable requirements, not visual solutions. Cover relevant usability, accessibility, content, error prevention, and recovery using sources, confirmed answers, or applicable policy. Record exact evidence locators and explain each derivation.
6. Do not prescribe implementation technology or approve requirements.
7. Do not generate hypotheses or assumptions. Attribute inherited unverified claims separately, never as requirements. Stakeholder preference is not user evidence; technical evidence constrains feasibility without prescribing implementation.
8. Resolve conflicts through targeted questions to the responsible source owner rather than choosing arbitrarily. Preserve approved product intent and link requirements to applicable PO acceptance criteria.

## Output

```markdown
## UX Requirements
| ID | Requirement | Rationale and derivation | Priority | Source IDs and exact locators or confirmed answers | Linked product criterion |
| --- | --- | --- | --- | --- | --- |
## Clarification Questions
| ID | Question | Source context | Intended respondent | Affected UX decision | Blocking? | Resolution timing | Answer/source and status |
| --- | --- | --- | --- | --- | --- | --- | --- |
## Readiness
State whether meaningful downstream UX work can begin and why. Separate unresolved blockers from non-blocking gaps; do not claim readiness while blockers remain.
```

## Handoff

Hand off to UX Requirements Engineer for traceability and to the engineering team for inclusion in downstream requirements documents.
