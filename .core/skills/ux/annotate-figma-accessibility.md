# Skill: Annotate Figma Accessibility

## Purpose

Design for WCAG 2.2 from the first frame, and record the accessibility semantics
engineering needs (accessible names, ARIA, roles, states, headings, landmarks,
focus order, keyboard, and announcements) as native Figma annotations on the
exact nodes they apply to. The annotations are a specification; they do not
verify the implementation.

## Inputs

- WCAG 2.2 conformance level and its source, resolved as in `review-accessibility`
- Approved interaction specification (states, focus behavior, keyboard model)
- UX Writer content inventory (labels, accessible names, messages, content IDs)
- Design-system context and component accessibility documentation (the design system
  you confirmed)
- Authorized Figma target file, page, and editable nodes

## Design-Time WCAG 2.2 Checks

Apply these while designing, not after. Measure on the actual nodes with resolved
token values (Colour Contrast Analyser or computed values) and record the result.
The design can pass these; the implementation still needs Usability QA.

| Check | WCAG 2.2 |
| --- | --- |
| Text contrast at least 4.5:1, or 3:1 for large text, in every state and theme | 1.4.3 (AA) |
| Contrast of UI component boundaries, icons, and focus indicators at least 3:1 | 1.4.11 (AA) |
| Information, state, and errors are not conveyed by color alone | 1.4.1 (A) |
| A visible focus indicator is designed for every interactive component | 2.4.7 (AA), 2.4.13 (AAA) |
| Sticky headers, footers, and overlays cannot entirely hide a focused element | 2.4.11 (AA) |
| Pointer targets are at least 24 × 24 CSS px, or meet the spacing exception | 2.5.8 (AA) |
| Dragging actions have a single-pointer alternative | 2.5.7 (AA) |
| Layout reflows at 320 CSS px width without two-dimensional scrolling (except allowed content) | 1.4.10 (AA) |
| Text resizes to 200% and tolerates increased text spacing without loss | 1.4.4 (AA), 1.4.12 (AA) |
| Form fields have visible labels and instructions; errors are described in text | 3.3.2 (A), 3.3.1 (A) |
| Navigation, repeated components, and help are placed consistently | 3.2.3 (AA), 3.2.4 (AA), 3.2.6 (A) |
| Visual heading hierarchy and reading order match the intended structure | 1.3.1 (A), 1.3.2 (A) |
| Orientation is not locked unless essential | 1.3.4 (AA) |

Check only criteria the confirmed level covers; list AAA items as advisory otherwise.
If a design fails a check, change the design or record the exception for the
design authority. Never mark a failing check as an accepted risk yourself.

## Steps

1. Resolve the conformance level as in `review-accessibility`. If no source
   states it, ask the user, end the response and wait.
2. Apply the design-time checks above to every approved state, theme, and
   breakpoint while designing. Record each result with the node and value.
3. Prefer native semantics. Annotate the native element (`button`, `a`, `input`,
   `nav`, `h2`) first; specify ARIA only when no native element fits. Never use
   ARIA that overrides correct native semantics.
4. For design-system components, look up the component's documented
   accessibility API (through the design-system MCP you confirmed, or the official docs). Annotate
   only what the instance needs: label text, ARIA properties the component exposes,
   and states. Do not re-specify internal ARIA the component already provides.
   If the documentation is unavailable, say so and mark the item `open question`.
5. Take behavior from the approved interaction specification and names from the
   UX Writer content inventory. Do not invent focus behavior or wording. If the
   source is missing or conflicts, record an `open question` for its owner.
6. For every relevant node, write the annotation content listed in
   **What to Annotate** below. Use the checklist IDs from `review-accessibility`
   (A1–A8, B1–B10, C1–C15) so Usability QA can mark each item `Specified`.
7. Write the annotations through the Figma tools as described in
   **Writing Annotations** below.
8. Read the annotations back from the nodes and record node IDs, category, and
   revision. A successful write response alone is not proof.
9. Mirror every annotation in the specification's **Accessibility annotations**
   table. The Markdown specification and Figma annotations must match.

## What to Annotate

| Content | Where | Checklist IDs |
| --- | --- | --- |
| Accessible name and its source: visible label, `aria-labelledby` target, or `aria-label` text with content ID; the visible label must be in the name | Each interactive element, icon-only control, form field | A1, A2, A3, A4 |
| Description and error link: `aria-describedby` target, `aria-invalid`, `aria-required` | Form fields, inputs with help or error text | A4, A5 |
| Image alternative text, or `decorative` (`alt=""` / `aria-hidden="true"`) | Images, icons, illustrations | A6 |
| Page title and language, and marked language changes | Top-level frame | A8 |
| Role: native element, or ARIA `role` plus the WAI-ARIA Authoring Practices pattern for custom widgets | Each component instance or custom widget | B1, B2, B3, B10 |
| States and properties and when they change: `aria-expanded`, `aria-selected`, `aria-checked`, `aria-pressed`, `aria-current`, `aria-disabled` vs `disabled` | Interactive elements with state variants | B4 |
| Hidden content rules: what is `aria-hidden` or removed, and that it contains nothing focusable | Overlays, collapsed regions, decorative layers | B5 |
| Announcements: `role="status"`, `role="alert"`, or `aria-live` politeness, and the message content ID | Toasts, inline status, validation summaries, loading states | B6 |
| Heading level (`h1`–`h6`) | Each heading text node | B7 |
| Landmarks with labels when repeated: `banner`, `navigation`, `main`, `complementary`, `contentinfo`, `search`, labeled `region` | Layout containers | B8 |
| Table, list, and group semantics: header cells, captions, `fieldset`/`legend` | Tables, lists, grouped controls | B9 |
| Focus order: a sequence number per focusable element | Each focusable element | C4 |
| Keyboard interaction: keys and result, from the interaction specification | Custom widgets, composite controls, shortcuts | C1, C2, C3 |
| Dialog focus: initial focus target, focus containment, Escape, focus return target | Dialogs, drawers, popovers | C9 |
| Skip link target and bypass mechanism | Top-level frame | C8 |
| Target size, focus indicator, and reflow notes that need engineering attention | Affected nodes | C5, C6, C7, C14 |

Annotation text format, one item per line:

```
[A1/A2] Name: "Save changes" — visible label (content ID: btn.save)
[B1] Role: button (native)
[B4] aria-disabled="true" while the form is invalid; not removed from tab order
[C4] Focus order: 7
Ref: WCAG 2.2 4.1.2, 2.5.3 · Interaction spec: STATE-12
```

## Writing Annotations

- Run `ensure-figma-mcp-access` first. Load the platform's Figma authoring guidance
  (`figma-use`) before any `use_figma` call, and confirm the annotation API in its
  Plugin API reference rather than relying on memory.
- Use native Figma annotations: read `node.annotations`, then assign a new array
  with the existing annotations plus yours, using `labelMarkdown` and a
  `categoryId`. Never overwrite or delete annotations you did not create.
- Reuse existing accessibility categories in the file. Otherwise create, through
  `figma.annotations.addAnnotationCategoryAsync`, only the categories you need:
  - `Accessibility · Name & role`
  - `Accessibility · States & announcements`
  - `Accessibility · Structure` (headings, landmarks, tables)
  - `Accessibility · Focus & keyboard`
  Do not rename or recolor categories created by others.
- Attach each annotation to the exact node, usually the component instance or text
  node. Attach page-level items (title, language, landmarks overview, skip link,
  heading outline) to the top-level frame.
- Write only inside the confirmed target and editable nodes. Preserve unrelated work.
- If the exposed tools cannot write native annotations, or a node type does not
  accept them, tell the user and ask whether to use a fallback: a separate,
  clearly labeled `Accessibility annotations` layer beside the frame with numbered
  markers and a legend. End the response and wait. Never skip annotations silently.

## Output

Add to `gui-design-spec.md`:

```markdown
## Accessibility
Standard: WCAG 2.2 · Level: <A | AA | AAA> (source: <policy, TPI, requirement or user decision>)

### Design-time WCAG checks
| Check | WCAG 2.2 | Node (link) | Measured value / evidence | Result (Pass / Fail / Not applicable — reason) |
| --- | --- | --- | --- | --- |

### Accessibility annotations
| Node (link) | Category | Checklist IDs | Annotation content | WCAG 2.2 | Source (interaction state, content ID, component docs) | Status (Specified / open question) |
| --- | --- | --- | --- | --- | --- | --- |

### Open accessibility questions
| Question | Owner | Affected nodes | Blocking? |
| --- | --- | --- | --- |
```

## Handoff

Usability QA reads the annotations and marks the matching checklist items
`Specified` or `Not specified` for the design; runtime behavior stays `Unverified`
until it is tested. Engineering implements from the annotations and the
specification. Send behavior gaps to the Interaction Designer and naming gaps to
the UX Writer. Annotations never claim conformance or legal compliance.
