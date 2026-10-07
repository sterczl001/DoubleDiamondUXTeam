# Skill: Validate Design System Conformance

## Purpose

Evaluate whether a proposed or implemented interface follows the resolved design-system, applicable product patterns, and approved exceptions.

## Inputs

- Design-system context and application record
- UI specification, implemented UI, screenshots, code, and approved exception decisions

## Steps

1. Verify use of the required component library and supported component variants.
2. Verify token use, layout, typography, color, responsive behavior, and state presentation.
3. Verify applicable pattern behavior, including forms, feedback, errors, navigation, and destructive actions.
4. Check design-system-related accessibility expectations with `review-accessibility`.
5. Classify each finding as `conforms`, `approved exception`, `nonconformance`, or `unverified`.
6. Record source evidence and remediation owner. Do not approve undocumented deviations.

## Output

```markdown
# Design-System Conformance Review: <feature>
| Area | Requirement/pattern | Evidence | Status | Finding | Owner |
| --- | --- | --- | --- | --- | --- |
## Approved exceptions
## Blocking nonconformances
## Unverified items
```

## Handoff

Hand off to GUI Designer, the engineering team, and Usability QA. Blocking nonconformances must be resolved or explicitly approved by the accountable human design authority.
