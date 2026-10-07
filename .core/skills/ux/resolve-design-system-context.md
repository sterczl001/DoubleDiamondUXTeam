# Skill: Resolve Design System Context

## Purpose

Identify the authoritative design system, component library, token source, pattern library, and accessibility rules before GUI decisions are made.

## Inputs

- Repository configuration, dependencies, source code, Storybook, Figma libraries, product documentation, and stakeholder direction

## Steps

1. Check whether Figma MCP is available in the current session. Check whether Siemens iX MCP is available when iX is confirmed, inferred, or requested.
2. Record each integration as `available`, `unavailable`, or `not applicable`.
3. If an integration is unavailable but relevant, explicitly recommend that the user connects it. State the information it would provide and the limitation of proceeding without it.
4. Inspect the available repository, design-file, component-library, token, pattern-library, and product-documentation evidence.
5. Record the authoritative source, version where known, and confidence as `confirmed`, `inferred`, or `unknown`.
6. Determine usage mode: `required`, `preferred`, or `not established`.
7. If Siemens iX is confirmed, identify the applicable iX component and pattern sources; use existing iX patterns before proposing custom UI.
8. When iX applies, inspect project evidence for an installed or configured Brand Theme.
9. If the need for a Brand Theme is not clear from product requirements or repository evidence, ask the user whether branded visual requirements require it. Do not assume the answer.
10. If a Brand Theme is required but absent, recommend installing [Siemens iX Brand Theme](https://code.siemens.com/siemens-ix/ix-brand-theme) and add its installation/configuration to implementation prerequisites.
11. Identify product-specific patterns that supplement or explicitly override the general system.
12. When context is inferred or unknown, state the uncertainty and request confirmation before introducing a new component or pattern.
13. Never state that an unavailable MCP source was inspected, that a Brand Theme is installed, or that its tokens were verified without accessible evidence.

## Output

```yaml
designSystem:
  name: <e.g. Siemens iX>
  version: <known|unknown>
  source: <evidence>
  confidence: <confirmed|inferred|unknown>
  usageMode: <required|preferred|not-established>
mcpAvailability:
  figma: <available|unavailable|not-applicable>
  siemensIx: <available|unavailable|not-applicable>
  recommendation: <none|connect-figma-mcp|connect-siemens-ix-mcp|connect-both>
componentLibrary:
  package: <known|unknown>
patternLibrary: <source|unknown>
tokenSource: <source|unknown>
brandTheme:
  applicable: <yes|no|unknown>
  userConfirmed: <yes|no|not-needed>
  status: <installed|not-installed|unknown|not-applicable>
  source: <repository-evidence|user-confirmation|unknown>
  prerequisite: <none|install-siemens-ix-brand-theme>
productSpecificRules: []
exceptions: []
limitations: []
```

## Handoff

Hand off to GUI Designer, Interaction Designer, the engineering team, and Usability QA. This context is a required input for UI work.
