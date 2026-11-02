# Skill: Review Accessibility

## Purpose

Select and verify accessibility requirements and evidence proportionate to the feature, affected users, and governing policy or standards.

## Inputs

- UX requirements, acceptance criteria, approved user flows, state model, and implemented UI when available
- Applicable accessibility policy, standard, design system, and known assistive-technology constraints

## Standard and Conformance Level

- Evaluate against [WCAG 2.2](https://www.w3.org/TR/WCAG22/). Map every finding to its success criterion number, name and level.
- Take the conformance level (A, AA or AAA) from project policy, TPI or approved requirements and record that source. If none states it, ask the user, end the response and wait; never assume a level.
- A governing policy may add requirements; it never removes WCAG 2.2 criteria from the evaluation.

## Evaluation Environment (every review)

Every review report starts with an `Evaluation environment` block, including specification and Figma reviews. Record:
- operating system with version/build, and browser with exact version (for Figma reviews, also the Figma app or web surface and version);
- every assistive technology and tool used, with exact version;
- viewport/zoom, date, target and revision, and who executed each check (user or agent).

Use `Not applicable — <reason>` only when a field cannot apply. If a value is unknown, write `Not recorded — <reason>` and mark the dependent checks `Unverified`. With several environments, give each an ID (`E1`, `E2`) and reference it in every finding.

## Evaluation Toolset

| Tool | Use | Platform | Official source |
| --- | --- | --- | --- |
| NVDA (latest stable; minimum 2025.1.1) | Screen reader | Windows | https://www.nvaccess.org/download/ |
| Narrator | Built-in screen reader | Windows (version = Windows build) | Windows Update |
| Accessibility Insights for Web | Automated and assisted checks (FastPass, Assessment) | Google Chrome extension | https://accessibilityinsights.io/downloads/ |
| HeadingsMap | Heading and landmark structure | Google Chrome extension | Official Chrome Web Store listing |
| Colour Contrast Analyser (CCA) | Contrast measurement | Windows, macOS | https://vispero.com/lp/color-contrast-checker/ |

Use the tools relevant to the target: screen readers and extensions for browser-rendered targets; CCA also for Figma and specification colors.

1. **Check current versions.** Before runtime checks, look up the latest stable version of each relevant tool from its official source. Record the source and check date; never rely on remembered version numbers. Do not use beta or preview builds unless the user asks.
2. **Check installed versions.** Ask the user for the installed versions (NVDA: Help > About; Narrator: `winver`; Chrome: `chrome://version`; extensions: `chrome://extensions`; CCA: About), or read them with non-mutating tools.
3. **Missing or outdated tool.** Ask the user to install or update it from the official source above, give the link, end the response and wait. Never install it yourself or use unofficial mirrors. NVDA below 2025.1.1 is not accepted. If the user cannot update, record the version gap as a limitation and mark the dependent checks `Unverified`.
4. **No Windows environment.** NVDA and Narrator need Windows. On macOS, use VoiceOver as a substitute: record the macOS and VoiceOver versions, label the results `VoiceOver substitute — NVDA/Narrator not tested`, never extrapolate them to NVDA or Narrator, and keep NVDA/Narrator coverage as an open item with an owner.
5. **Guided execution.** The agent cannot hear screen-reader output or operate browser extensions. Give the user a step-by-step script for each check (setup, keys or actions, expected result), record the user's reported observation verbatim, then map it to the success criterion and assign a status. Never claim the agent executed these checks. Keep any agent-performed specification or code review separately labeled.
6. Tool installers stay on the user's machine; never add them to the repository.

## Semantics, Names and Navigation Checklist

Check every item below and give each one a status: `Pass`, `Fail`, `Unverified`,
or `Not applicable — <reason>`. Never skip an item silently. Check only the
criteria that the confirmed conformance level covers; AAA items apply only to an
AAA target, and you may list them as advisory otherwise.

**Evidence by target.** In a specification or Figma file, an item can only be
`Specified` (the annotation states the intended name, role, heading level,
landmark, or focus order) or `Not specified`; runtime behavior stays `Unverified`.
Read the native Figma accessibility annotations written by the Figma-GUI Designer
(`annotate-figma-accessibility`); they reference these checklist IDs.
In a working interface, read the computed values from the browser accessibility
tree (Chrome DevTools Accessibility pane or Accessibility Insights), not only from
the source code. Use HeadingsMap for headings and landmarks, the keyboard for
navigation, and a guided NVDA/Narrator script for screen-reader output.

### A. Accessible names and labels

| ID | Check | WCAG 2.2 |
| --- | --- | --- |
| A1 | Every interactive element (button, link, input, custom widget, icon-only control) has a non-empty, meaningful accessible name | 4.1.2 (A) |
| A2 | The visible label text is contained in the accessible name, ideally at its start | 2.5.3 (A) |
| A3 | `aria-label` / `aria-labelledby` are used only when no native or visible label fits; they do not contradict or duplicate the visible text | 4.1.2 (A), 2.5.3 (A) |
| A4 | Form fields have a programmatic label; instructions and required state are exposed | 1.3.1 (A), 3.3.2 (A) |
| A5 | Errors are identified in text and linked to their field (for example `aria-describedby`, `aria-invalid`) | 3.3.1 (A), 3.3.3 (AA) |
| A6 | Informative images have a meaningful text alternative; decorative images are hidden (`alt=""` or `aria-hidden="true"`) | 1.1.1 (A) |
| A7 | Labels and headings describe their topic or purpose; link text states its destination in context | 2.4.6 (AA), 2.4.4 (A) |
| A8 | The page has a descriptive title and the correct `lang`; language changes are marked | 2.4.2 (A), 3.1.1 (A), 3.1.2 (AA) |

### B. Roles, states and properties

| ID | Check | WCAG 2.2 |
| --- | --- | --- |
| B1 | Native HTML elements are used where they exist; ARIA does not override correct native semantics | 4.1.2 (A), 1.3.1 (A) |
| B2 | Custom controls expose a valid `role`, are focusable, and work with the expected keys (a clickable `div` without these fails) | 4.1.2 (A), 2.1.1 (A) |
| B3 | Roles have their required parent/child structure and required attributes (for example `tablist` > `tab`, `listbox` > `option`) | 1.3.1 (A), 4.1.2 (A) |
| B4 | States update with the UI: `aria-expanded`, `aria-selected`, `aria-checked`, `aria-pressed`, `aria-current`, `aria-disabled`, `aria-invalid` | 4.1.2 (A) |
| B5 | `aria-hidden` and hidden content never contain focusable or visible content | 4.1.2 (A), 1.3.1 (A) |
| B6 | Status, progress, and error messages are announced through `role="status"`, `role="alert"`, or `aria-live` without moving focus | 4.1.3 (AA) |
| B7 | Headings form a logical hierarchy without skipped levels used for styling | 1.3.1 (A), 2.4.6 (AA) |
| B8 | Landmarks (`banner`, `navigation`, `main`, `contentinfo`, others when relevant) exist; repeated landmarks have unique labels | 1.3.1 (A), 2.4.1 (A) |
| B9 | Lists, tables (with header cells and associations), and groups (`fieldset`/`legend`, `role="group"`) are marked up as such | 1.3.1 (A) |
| B10 | Custom widgets follow the matching WAI-ARIA Authoring Practices keyboard and role pattern, or the deviation is documented | 4.1.2 (A), 2.1.1 (A) |

### C. Navigation, keyboard and focus

| ID | Check | WCAG 2.2 |
| --- | --- | --- |
| C1 | All functionality works with the keyboard alone | 2.1.1 (A) |
| C2 | No keyboard trap; focus can always leave a component | 2.1.2 (A) |
| C3 | Single-character shortcuts can be turned off, remapped, or work only on focus | 2.1.4 (A) |
| C4 | Focus order follows the meaning and reading order | 2.4.3 (A) |
| C5 | Keyboard focus is always visible | 2.4.7 (AA) |
| C6 | A focused element is not entirely hidden by sticky headers, banners, or overlays | 2.4.11 (AA); 2.4.12 (AAA) fully visible |
| C7 | The focus indicator meets the size and contrast requirement | 2.4.13 (AAA); 1.4.11 (AA) for indicator contrast |
| C8 | A skip link or landmarks let users bypass repeated blocks | 2.4.1 (A) |
| C9 | Dialogs move focus inside, keep it there while open, close with Escape, and return focus to the trigger | 2.4.3 (A), 2.1.2 (A) |
| C10 | Focus or input does not cause an unexpected change of context | 3.2.1 (A), 3.2.2 (A) |
| C11 | Navigation, identification of repeated components, and help location are consistent across pages | 3.2.3 (AA), 3.2.4 (AA), 3.2.6 (A) |
| C12 | More than one way exists to find a page within a set of pages | 2.4.5 (AA) |
| C13 | Screen-reader users can navigate by headings, landmarks, links, and form fields (NVDA Elements List, Narrator scan mode), guided | 1.3.1 (A), 2.4.1 (A), 2.4.6 (AA) |
| C14 | Dragging has a single-pointer alternative; pointer targets are at least 24 × 24 CSS px or meet the spacing exception | 2.5.7 (AA), 2.5.8 (AA) |
| C15 | Previously entered information is not requested again without reason; authentication does not require a cognitive function test | 3.3.7 (A), 3.3.8 (AA) |

## Steps

1. Determine the WCAG 2.2 conformance level as described above and identify feature-specific risks.
2. Work through every item of the **Semantics, Names and Navigation Checklist** (A1–A8, B1–B10, C1–C15). Then review contrast, zoom/reflow, text spacing, and non-color cues where relevant.
3. Check dynamic states, modals, validation, loading, and recovery—not only the default view.
4. Record method and evidence: code review, automated check, manual keyboard test, screen-reader check, or visual inspection.
5. Separate confirmed defects from risks and unverified items.
6. Do not claim conformance without sufficient evidence.
7. Separate specification/Figma review from executed runtime keyboard, browser, or
   assistive-technology checks. Browser snapshots/automated checks alone do not prove
   screen-reader usability or full conformance. Record target/revision, method,
   expected/observed result and unavailable checks; do not invent participant evidence.
8. Cover relevant text/CLI, spoken, physical and AI surfaces with appropriate methods.
   Neither aesthetics nor industrial classification establishes usability, compliance,
   or exemption. Unverified mandatory criteria may block; agents cannot waive obligations.
9. Capture a screenshot for every visual finding, following
   `.core/instructions/visual-outputs.md` § Finding Screenshots, and link it in the
   Findings row. Non-visual findings keep the transcript or reported observation.
10. When the target contains images of people, run the Representation Review below.

## Representation Review (advisory, not WCAG)

Use for photos, illustrations and AI-generated imagery that depict people. This
checks respectful, accurate depiction; it is separate from WCAG findings and
never changes a WCAG status. Record each item as `Pass`, `Concern`, `Unverified`
or `Not applicable — <reason>`:

| ID | Check |
| --- | --- |
| R1 | Identity is not invented: no ethnicity, religion, disability, age, gender or other sensitive attribute is added or inferred beyond the approved brief or source. |
| R2 | People are not interchangeable: no duplicated or near-identical faces in groups; ages, bodies and clothing vary where the brief calls for a group. |
| R3 | No stereotyped role, setting or token composition; people have agency in the task, and a cultural symbol does not replace the human subject. |
| R4 | No invented text, signage, script or cultural symbol; any text in the image is real, correct and also available as text (1.4.5, 1.1.1). |
| R5 | Assistive devices, clothing and physical interaction are realistic (wheel contact, grip, drape); no anatomical artifacts such as extra fingers. |
| R6 | The environment, architecture and objects fit the stated context and locale. |
| R7 | Alternative text describes what is relevant to the task and does not state inferred identity attributes. |

- R1–R6 are visual judgments by the reviewer; they are not proof that the depicted
  community finds the image accurate or respectful. Mark that `Unverified` until
  real feedback from people with relevant lived experience is recorded.
- Do not score or percentage representation. Report concerns with the screenshot,
  the image source/generation record and the owner (usually Figma-GUI Designer).

## Output

```markdown
# Accessibility Review: <feature>
Standard: WCAG 2.2 · Level: <A | AA | AAA> (source: <policy, TPI, requirement or user decision>)

## Evaluation environment
| ID | Operating system (version/build) | Browser (version) | Assistive technology / tools (versions) | Latest-version check (source, date) | Viewport / zoom | Executed by |
| --- | --- | --- | --- | --- | --- | --- |

## Semantics, names and navigation checklist
| Item ID | Check | WCAG 2.2 criterion | Environment | Method (spec/Figma, accessibility tree, keyboard, guided screen reader) | Status (Pass / Fail / Unverified / Not applicable — reason; Specified / Not specified for designs) | Evidence (element, computed name/role/state, observation) |
| --- | --- | --- | --- | --- | --- | --- |

## Findings
| WCAG 2.2 criterion (number, name, level) | Checklist item | Environment | Method | Evidence | Screenshot (before / after, or not captured — reason) | Status | Severity | Owner | Follow-up |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |

## Representation review (advisory, not WCAG; only when images of people are present)
| Image / node | Source or generation record | Check (R1–R7) | Status (Pass / Concern / Unverified / Not applicable — reason) | Screenshot | Owner |
| --- | --- | --- | --- | --- | --- |
## Scope, limitations (tool/version gaps, substitutes), and open issues
```

## Handoff

Hand off to Interaction Designer, Figma-GUI Designer, the engineering team, and Usability QA. Blocking issues remain open until verified as resolved.
