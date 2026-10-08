# Skill: Resolve Design System Context

## Purpose

Identify the authoritative design system, component library, token source, pattern library, and accessibility rules before GUI decisions are made.

## Inputs

- Repository configuration, dependencies, source code, Storybook, Figma libraries, product documentation, and stakeholder direction

## Steps

1. Ask which design guide/system, version, and theme governs the work unless already confirmed. Check actual Figma capabilities and the Siemens iX and Siemens Element/design MCP sources when relevant.
2. Record each integration as `available`, `unavailable`, or `not applicable`.
3. Test source read, library access/import, screenshot, and target write capabilities separately. Tool visibility is not authorization. If a required capability is blocked, report the limitation and ask whether to restore access or proceed with explicitly reduced scope; end and wait. Never silently substitute text for required Figma designs.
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
14. For iX, inspect the read-only [UX Design Patterns library](https://www.figma.com/design/OHbtNe9ZP7s3KT1r5hUypI/UX-Design-Patterns?node-id=18746-444) alongside official MCP guidance. Verify file/node identity and record exact pattern references; do not mix Element and iX automatically.
15. Confirm authority/version precedence and product-specific overrides. If Figma patterns and official documentation conflict, ask the design owner; do not resolve the conflict silently.
16. Request existing design links and review affected areas. Confirm the separate target file/page and editable scope; pattern libraries are not write targets. No unapproved test writes, deletions, or replacements.
17. Ask the product/legal owner about EAA applicability and the required accessibility target, including industrial context. Industrial use is not automatic exemption. Record decisions and uncertainties; preserve basic accessible design independently of applicability.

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
  siemensDesign: <available|unavailable|not-applicable>
  recommendation: <required connection or permission action|none>
figmaCapabilities:
  sourceRead: <verified|blocked|unknown>
  libraryAccess: <verified|blocked|unknown>
  screenshot: <verified|blocked|unknown>
  targetWrite: <verified|blocked|unknown>
  targetAndEditScope: <confirmed file/page/nodes|unconfirmed>
sourcePrecedence: <owner-confirmed order and versions|unresolved>
accessibility:
  eaaApplicability: <owner-confirmed applicable|owner-confirmed not-applicable|unresolved>
  targetAndOwner: <standard/level, accountable owner and evidence|unresolved>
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

Hand off to Figma-GUI Designer, Interaction Designer, the engineering team, and Usability QA. This context is a required input for UI work.
