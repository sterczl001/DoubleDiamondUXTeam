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
7. For Figma work, review supplied existing designs before changes and read back the actual changed nodes afterward. Verify correct file/area, editable library instances, bindings, layout/resizing, names, and no unintended changes outside scope. Inspect screenshots; a successful write response alone is not verification.
8. Check realistic content and responsive/state coverage: long labels/translations, sparse/dense data, missing values, errors, color-independent cues, contrast, legibility, focus visibility, reflow, and target sizes against the confirmed target.
9. Review relevant heuristic/UX-principle reasoning and mental-model evidence without forcing a per-screen law checklist. Preserve conflicts and unverified assumptions; aesthetics is not usability evidence.
10. Verify the Figma handoff annotations and specification agree on component/token sources, variants/states, responsive rules, interaction/copy references, accessibility scope, deviations, open issues, and exact inspected node/revision references.
11. Distinguish design checks from runtime accessibility and interaction checks that Figma cannot establish. Do not claim legal compliance or infer an industrial-product exemption. Unavailable source/inspection capabilities remain explicitly unverified.
12. Capture a screenshot for every nonconformance and visual unverified item, following `.core/instructions/visual-outputs.md` § Finding Screenshots, and link it in the finding row.

## Output

```markdown
# Design-System Conformance Review: <feature>
| Area | Requirement/pattern | Evidence | Screenshot (before / after, or not captured — reason) | Status | Finding | Owner |
| --- | --- | --- | --- | --- | --- | --- |
## Approved exceptions
## Blocking nonconformances
## Unverified items
```

## Handoff

Hand off to Figma-GUI Designer, the engineering team, and Usability QA. Blocking nonconformances must be resolved or explicitly approved by the accountable human design authority.
