# Skill: Apply Design System Patterns

## Purpose

Use the resolved design-system and product-pattern context to select consistent components, tokens, layouts, and state patterns.

## Inputs

- Confirmed design-system context
- UX requirements, approved user flows, state model, and information architecture
- Brand Theme decision and installation status when the confirmed design system requires one

## Steps

1. Select an existing approved component before proposing custom UI.
2. Select the applicable established pattern for navigation, forms, tables, feedback, empty/loading/error states, dialogs, and destructive actions.
3. When the confirmed design system requires a Brand Theme, use only the installed and verified Brand Theme tokens. If it is not installed, retain the installation as a prerequisite; do not invent branded values.
4. Apply approved tokens for color, typography, spacing, elevation, and responsive behavior; do not introduce ad hoc values.
5. Respect product-specific patterns when they supplement or supersede the general system.
6. For an unavoidable exception, document the unmet need, considered patterns, proposed deviation, accessibility and maintenance risk, and required human approval.
7. Never present an exception as a new design-system standard.
8. Before Figma edits, present a component-use plan using the application table: include variants, source/version, selection rationale, reuse/new/modify decisions, and deviations. Resolve authority conflicts and confirm target/edit scope.
9. Use relevant Laws of UX, Nielsen heuristics, and evidence-backed mental models to explain choices. Do not apply every principle mechanically or claim aesthetics proves usability.
10. For actual Figma authoring, first load the platform's required Figma guidance and verify needed tools/permissions. Create editable designs with library instances, available variables/tokens, consistent names, and appropriate auto layout/resizing. Do not detach components without documented justification.
11. Coordinate realistic, privacy-safe content with UX Writer: translations, long labels, dense/sparse data, missing values, and errors. Cover approved states and responsive constraints without changing interaction behavior.
12. Add in-Figma handoff annotations: component/token references, states/variants, responsive rules, interaction/copy links, accessibility requirements, deviations, and open questions. Write accessibility semantics (names, ARIA, roles, states, structure, focus, keyboard) as native annotations via `annotate-figma-accessibility`. Link exact nodes in the specification.
13. Read back actual nodes and inspect screenshots with `validate-design-system-conformance`. Missing write/inspection access requires an explicit user decision and recorded incomplete scope, never a claim that a text plan is the requested Figma deliverable.

## Output

```markdown
## Design-System Application
| UX need | Component/pattern | Token/layout rules | States | Source | Exception |
| --- | --- | --- | --- | --- | --- |
## Approved deviations and open questions
## Component-use rationale and existing-design changes
## Editable Figma node links and handoff annotations
```

## Handoff

Hand off to Figma-GUI Designer for specification, the engineering team for implementation, and Usability QA for conformance review.
