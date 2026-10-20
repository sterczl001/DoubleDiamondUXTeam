# Skill: Assess UX Scope

## Purpose

Determine whether a request has meaningful experience impact and select the minimum UX specialists and artifacts needed. Avoid invoking UX work for purely internal, non-user-facing changes.

## Inputs

- User request or approved Feature Brief
- Known affected surfaces, personas, and system constraints

## Steps

1. Identify affected user interface, content, workflow, navigation, state, or accessibility behavior.
2. Classify impact as `none`, `light`, `standard`, or `complex`.
3. Select specialists only where needed:
   - research uncertainty: UX Desk Researcher;
   - quantitative evidence: always check availability during Phase 1; UX Data Analyst assesses data fitness and analyzes only relevant authorized data, following the conditional research join in `workflow.md`;
   - user-collected primary insights (interviews, workshops, usability notes, survey comments, tickets): UX Research Synthesizer, skippable by the user;
   - user needs or acceptance criteria: UX Requirements Engineer;
   - navigation or cross-screen structure: UX Architect;
   - behavior, feedback, or recovery: Interaction Designer;
   - visual composition, components, responsiveness, or design system: Figma-GUI Designer.
4. Record the evidence, assumptions, risks, and excluded specialists.
5. Do not treat an existing UI as proof that no UX review is required.

## Output

```markdown
## UX Scope Assessment
- Impact: <none|light|standard|complex>
- Affected users and surfaces:
- Required agents and artifacts:
- Design-system context required: <yes|no>
- Accessibility relevance:
- Risks and assumptions:
- Rationale:
```

## Handoff

Hand off to the TARS-UX Workflow Coordinator and the selected UX agents. `none` requires a recorded rationale; it is not an implicit phase skip.
