# Skill: Review Accessibility

## Purpose

Select and verify accessibility requirements and evidence proportionate to the feature, affected users, and governing policy or standards.

## Inputs

- UX requirements, acceptance criteria, approved user flows, state model, and implemented UI when available
- Applicable accessibility policy, standard, design system, and known assistive-technology constraints

## Steps

1. Determine applicable conformance target and feature-specific risks. Cite the governing source rather than assuming a level.
2. Review keyboard operation, focus order and visibility, semantics, naming, status announcements, error identification, contrast, zoom/reflow, touch targets, and non-color cues where relevant.
3. Check dynamic states, modals, validation, loading, and recovery—not only the default view.
4. Record method and evidence: code review, automated check, manual keyboard test, screen-reader check, or visual inspection.
5. Separate confirmed defects from risks and unverified items.
6. Do not claim conformance without sufficient evidence.
7. Separate specification/Figma review from executed runtime keyboard, browser, or
   assistive-technology checks. Browser snapshots/automated checks alone do not prove
   screen-reader usability or full conformance. Record target/revision, method,
   expected/observed result and unavailable checks; do not invent participant evidence.
8. Cover relevant text/CLI, spoken, physical and AI surfaces with appropriate methods.
   Neither aesthetics nor industrial classification establishes usability, compliance,
   or exemption. Unverified mandatory criteria may block; agents cannot waive obligations.

## Output

```markdown
# Accessibility Review: <feature>
| Criterion | Evidence | Status | Severity | Owner | Follow-up |
| --- | --- | --- | --- | --- | --- |
## Scope, standard, limitations, and open issues
```

## Handoff

Hand off to Interaction Designer, Figma-GUI Designer, the engineering team, and Usability QA. Blocking issues remain open until verified as resolved.
