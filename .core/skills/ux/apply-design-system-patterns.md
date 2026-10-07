# Skill: Apply Design System Patterns

## Purpose

Use the resolved design-system and product-pattern context to select consistent components, tokens, layouts, and state patterns.

## Inputs

- Confirmed design-system context
- UX requirements, journeys, state model, and information architecture
- Brand Theme decision and installation status when Siemens iX applies

## Steps

1. Select an existing approved component before proposing custom UI.
2. Select the applicable established pattern for navigation, forms, tables, feedback, empty/loading/error states, dialogs, and destructive actions.
3. When Siemens iX requires a Brand Theme, use only the installed and verified Brand Theme tokens. If it is not installed, retain the installation as a prerequisite; do not invent branded values.
4. Apply approved tokens for color, typography, spacing, elevation, and responsive behavior; do not introduce ad hoc values.
5. Respect product-specific patterns when they supplement or supersede the general system.
6. For an unavoidable exception, document the unmet need, considered patterns, proposed deviation, accessibility and maintenance risk, and required human approval.
7. Never present an exception as a new design-system standard.

## Output

```markdown
## Design-System Application
| UX need | Component/pattern | Token/layout rules | States | Source | Exception |
| --- | --- | --- | --- | --- | --- |
## Approved deviations and open questions
```

## Handoff

Hand off to GUI Designer for specification, the engineering team for implementation, and Usability QA for conformance review.
