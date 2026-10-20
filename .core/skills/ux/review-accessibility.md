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

## Steps

1. Determine the WCAG 2.2 conformance level as described above and identify feature-specific risks.
2. Review keyboard operation, focus order and visibility, semantics, naming, status announcements, error identification, contrast, zoom/reflow, touch targets, and non-color cues where relevant.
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

## Output

```markdown
# Accessibility Review: <feature>
Standard: WCAG 2.2 · Level: <A | AA | AAA> (source: <policy, TPI, requirement or user decision>)

## Evaluation environment
| ID | Operating system (version/build) | Browser (version) | Assistive technology / tools (versions) | Latest-version check (source, date) | Viewport / zoom | Executed by |
| --- | --- | --- | --- | --- | --- | --- |

| WCAG 2.2 criterion (number, name, level) | Environment | Method | Evidence | Status | Severity | Owner | Follow-up |
| --- | --- | --- | --- | --- | --- | --- | --- |
## Scope, limitations (tool/version gaps, substitutes), and open issues
```

## Handoff

Hand off to Interaction Designer, Figma-GUI Designer, the engineering team, and Usability QA. Blocking issues remain open until verified as resolved.
