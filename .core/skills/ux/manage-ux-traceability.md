# Skill: Manage UX Traceability

## Purpose

Maintain a usable chain from evidence through UX requirement and design decision to acceptance criterion and verification evidence.

## Inputs

- UX research, brief, requirements, design artifacts, tests, and review evidence

## Steps

1. Assign stable IDs: `UXI-` for insights, `UXR-` for requirements, `UXD-` for decisions, and `UXAC-` for acceptance criteria.
2. Map each requirement to its evidence or explicit assumption.
3. Map applicable requirements to architecture, interaction, GUI, and design-system decisions.
4. Map each acceptance criterion to one or more verification activities and their result.
5. Flag orphaned requirements, untested criteria, unvalidated assumptions, and decisions without rationale.
6. Preserve links when artifacts change; do not mark a gap resolved without evidence.

## Output

```markdown
# UX Traceability Matrix: <feature>
| Insight/assumption | Requirement | Design decision | Acceptance criterion | Verification | Status |
| --- | --- | --- | --- | --- | --- |
## Gaps, risks, and open questions
```

## Handoff

UX Requirements Engineer maintains the matrix; Usability QA uses it for validation evidence and the engineering team incorporates traceable requirements into downstream implementation documents.
