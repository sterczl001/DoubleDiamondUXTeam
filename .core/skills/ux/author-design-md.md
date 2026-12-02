# Skill: Author DESIGN.md

## Purpose

Create or update a `DESIGN.md` file in the open DESIGN.md format
(https://github.com/google-labs-code/design.md): machine-readable design tokens
in YAML front matter plus human-readable rationale in Markdown. Agents and design
tools read the file as the design-system authority, so every value must come
from a source the user authorized.

## Inputs

| Input | Required | Notes |
|---|---|---|
| `target-path` | Yes | `DESIGN.md` in the product repository root, resolved by the owning agent |
| `sources` | Yes | Design system docs, Figma variables/styles, style guide, product URL, code tokens, or interview answers |
| `existing-file` | No | Current `DESIGN.md`, if one exists |

## Format

**Front matter keys.** `version` (optional, `"alpha"`), `name` (required),
`description`, `omitted`, and the token groups:

| Group | Holds | Value format |
|---|---|---|
| `colors` | token name → colour | Hex recommended (`#RRGGBB`); `rgb()`, `hsl()`, `oklch()` and others are accepted |
| `typography` | token name → `fontFamily`, `fontSize`, `fontWeight`, `lineHeight`, `letterSpacing`, `fontFeature`, `fontVariation` | Sizes as `px`, `em` or `rem`; weight as a number |
| `spacing` | scale level → dimension or number | For example `xs`, `sm`, `md`, `lg`, `xl` |
| `rounded` | scale level → dimension | For example `sm`, `md`, `full` |
| `motion` | token name → `duration`, `delay`, `timingFunction` | Durations in `ms` |
| `components` | component → `backgroundColor`, `textColor`, `typography`, `rounded`, `padding`, `size`, `height`, `width` | Values or token references |

- Define each top-level key once. Nested groups (for example `light`/`dark`) are
  allowed; do not mix a flat name and a nested path for the same token
  (`primary-light` and `primary.light`).
- Reference tokens as `{colors.primary}`. In `components`, composite references
  such as `{typography.label-md}` are allowed.
- Define at least `colors.primary`.

**Body sections**, as `##` headings in this order; omit only what does not apply
and list it under `omitted` with a reason:

1. Overview
2. Colors
3. Typography
4. Layout
5. Elevation & Depth
6. Shapes
7. Motion & Micro-interaction
8. Voice & Content Strategy
9. Components
10. Do's and Don'ts

Put `**Status:** Draft` directly under the `#` title, before the first section.

## Steps

1. **Inventory sources.** List each source with its locator (file, URL, Figma
   node or variable collection, interview turn). Read existing `DESIGN.md` first
   and keep unchanged content.
2. **Extract tokens.** Take exact values from variables, code or the design
   system documentation. Values sampled from screenshots are marked
   `approximate` in the prose and listed as open questions.
3. **Resolve conflicts.** When two sources disagree, show both values with their
   locators and ask which one governs. Never pick silently.
4. **Write the rationale.** For each section, explain when and why to use the
   tokens, in the user's or the source's words. Do not invent brand claims.
5. **Accessibility check.** For each component's `textColor` on its
   `backgroundColor`, and for body text on the main surface, compute the WCAG
   contrast ratio. Record pairs below 4.5:1 for body text or 3:1 for large text
   and UI components as open questions with the measured ratio.
6. **Lint.** If the user allows it, run `npx @google/design.md lint DESIGN.md`.
   Installing or downloading the package needs the user's consent. Fix errors
   (duplicate sections or keys, name collisions, broken references); report
   warnings. If linting is not possible, state that the file is unlinted.
7. **Optional export.** On request, export tokens with
   `npx @google/design.md export --format dtcg DESIGN.md` or `--format tailwind`,
   and save the result next to the file.
8. **Report.** Token counts per group, contrast table, lint result, omitted
   sections with reasons, open questions with owners, and the file path.

## Guardrails

- No invented values, fonts, brand names or claims. Missing means omitted or open.
- Respect licences: do not reproduce a third-party brand system without the
  user's confirmation of entitlement.
- Never write credentials or private URLs with tokens into the file.
- The file stays `Draft`; the owning agent never sets a human-only status.

## Output

`DESIGN.md` at the target path, and a review summary for the user.
