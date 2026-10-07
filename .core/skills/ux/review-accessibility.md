# Skill: Review Accessibility

## Purpose

Select and verify accessibility requirements and evidence proportionate to the feature, affected users, and governing policy or standards.

## Inputs

- UX requirements, acceptance criteria, journeys, state model, and implemented UI when available
- Applicable accessibility policy, standard, design system, and known assistive-technology constraints

## Steps

1. Determine applicable conformance target and feature-specific risks. Cite the governing source rather than assuming a level.
2. Review keyboard operation, focus order and visibility, semantics, naming, status announcements, error identification, contrast, zoom/reflow, touch targets, and non-color cues where relevant.
3. Check dynamic states, modals, validation, loading, and recovery—not only the default view.
4. Record method and evidence: code review, automated check, manual keyboard test, screen-reader check, or visual inspection.
5. Separate confirmed defects from risks and unverified items.
6. Do not claim conformance without sufficient evidence.

## Output

```markdown
# Accessibility Review: <feature>
| Criterion | Evidence | Status | Severity | Owner | Follow-up |
| --- | --- | --- | --- | --- | --- |
## Scope, standard, limitations, and open issues
```

## Handoff

Hand off to Interaction Designer, GUI Designer, the engineering team, and Usability QA. Blocking issues remain open until verified as resolved.
