# Skill: Resolve Design System Context

## Purpose

Identify the authoritative design system, component library, token source, pattern library, and accessibility rules before GUI decisions are made.

## Inputs

- Repository configuration, dependencies, source code, Storybook, Figma libraries, product documentation, and stakeholder direction

## Steps

1. **First-use intake.** Unless the answers are already recorded in project intelligence or stated by the user, ask:
   - Which design system or UI library governs the work (none, a named library, or an in-house system), and which version/theme.
   - Is there a design guide as a Markdown file (path or URL) defining components, tokens, and patterns?
   - Is there an MCP server or Figma library that exposes the design system?
   Record the answers and reuse them in later work. Ask again only if the user changes them.
2. **Act on the answers.**
   - Markdown guide: read it and treat it as the authority; cite the sections used.
   - MCP: verify it is available in the session before relying on it.
   - Library named without guide or MCP: use only its documented components and tokens; mark each use unverified until the user confirms it.
   - None: derive patterns from existing project designs and UX patterns; no external system is assumed.
3. Record each integration (Figma, design-system MCP, Markdown guide) as `available`, `unavailable`, or `not applicable`.
4. Test source read, library access/import, screenshot, and target write capabilities separately. Tool visibility is not authorization. If a required capability is blocked, report the limitation and ask whether to restore access or proceed with explicitly reduced scope; end and wait. Never silently substitute text for required Figma designs.
5. Inspect the available repository, design-file, component-library, token, pattern-library, and product-documentation evidence.
6. Record the authoritative source, version where known, and confidence as `confirmed`, `inferred`, or `unknown`.
7. Determine usage mode: `required`, `preferred`, or `not established`. When the confirmed system is required or preferred, reuse its documented components, tokens, and patterns before proposing custom UI.
8. If a brand theme or token package applies, inspect project evidence for an installed or configured version. If the need is not clear from product requirements or repository evidence, ask the user. Do not assume the answer. If required but absent, add its installation/configuration to implementation prerequisites.
9. Identify product-specific patterns that supplement or explicitly override the general system.
10. When context is inferred or unknown, state the uncertainty and request confirmation before introducing a new component or pattern.
11. Never state that an unavailable MCP source or Markdown guide was inspected, that a brand theme is installed, or that its tokens were verified without accessible evidence.
12. Verify file/node identity for any Figma pattern library and record exact pattern references. Do not mix component sets from different design systems automatically.
13. Confirm authority/version precedence and product-specific overrides. If Figma patterns and official documentation conflict, ask the design owner; do not resolve the conflict silently.
14. Request existing design links and review affected areas. Confirm the separate target file/page and editable scope; pattern libraries are not write targets. No unapproved test writes, deletions, or replacements.
15. Ask the product/legal owner about EAA applicability and the required accessibility target, including industrial context. Industrial use is not automatic exemption. Record decisions and uncertainties; preserve basic accessible design independently of applicability.

## Output

```yaml
designSystem:
  name: <named library|in-house|none>
  version: <known|unknown>
  source: <markdown-guide path/URL|mcp|figma-library|user-statement|repository-evidence>
  confidence: <confirmed|inferred|unknown>
  usageMode: <required|preferred|not-established>
mcpAvailability:
  figma: <available|unavailable|not-applicable>
  designSystemMcp: <available|unavailable|not-applicable>
  markdownGuide: <provided|not-provided>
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
  prerequisite: <none|installation step named by the design owner>
productSpecificRules: []
exceptions: []
limitations: []
```

## Handoff

Hand off to Figma-GUI Designer, Interaction Designer, the engineering team, and Usability QA. This context is a required input for UI work.
