# Skill: Write UX Content

## Purpose

Create source-grounded, truthful, accessible UX content across relevant modalities,
with a traceable inventory and verified handoff. Own wording, not interaction behavior.

## Inputs

- Approved requirements, architecture/terminology, and interaction states/contracts.
- Product, audiences, languages/locales, relevant surfaces and content constraints.
- Existing content and Figma/UI references; applicable design guides and product rules.
- Authorized research and analytics when available, with limitations preserved.

## Required Sources and Access

- [iX Writing Style Guide](https://ix.siemens.io/docs/guidelines/language/writing-style-guide-getting-started).
- [Siemens internal UX Writing guidance](https://developer.internal.siemens.com/guidelines/architecture/well-architected/waf/use/guidance/ux_writing.html).
- Applicable Siemens design guides and confirmed product-specific writing rules.

Use iX MCP to find relevant guidance; if it fails, try official direct URLs.
Read applicable subchapters (for example voice/tone, grammar, vocabulary, formatting,
labels, forms, and messages), not just the overview. Record versions or access dates
and inspected sections. Do not infer a guide's content from its title or sign-in page.
If the official page requires sign-in and an authorized interactive browser is
available, the user may authenticate directly in that browser; then inspect the
accessible page through that same session and record exactly what was read. Never
request or handle passwords, MFA codes, cookies, tokens, or exported sessions. If
browser access is unavailable or still cannot display the source, follow the
limited-scope decision below.
If a required source remains inaccessible, request authorized access or an authorized
excerpt, and offer explicitly limited scope as an alternative. End the response and wait
for that decision; proceed on limited scope only after explicit authorization, recording
excluded sources and claims. Never bypass authentication or claim conformance to an
uninspected source.

Confirm applicability and precedence with the design/product owner; surface conflicts
and resolve them before affected copy. Generic writing advice supplements these sources.
Routine strings share a source baseline; consequential decisions and exceptions need
specific rationale and references, not a mandatory quotation/rule list for every string.

## Resolve Open Content Issues

Do not let a limitation sentence stand in for an attempted resolution. For every
content-related gap, identify its type, affected content IDs/decision, owner,
required input or evidence, next action, and whether it blocks the affected
deliverable. Make all authorized checks and consultations available in this
session before asking the user; never bypass access controls or infer approval.

Use these issue-specific routes:

| Open issue | Required resolution attempt | If still unresolved |
|---|---|---|
| Inventory-only labels or sample filter values | Separate observed strings from proposed content. Check them against approved product terminology, the data/field owner, and real permitted value definitions; request explicit owner confirmation for any proposed values. | Mark the strings `Illustrative — not validated` and exclude them from approved/final copy. Ask the accountable product/data owner for the source of truth and confirmation. Do not present a handoff inventory as validated content. |
| Required internal writing guide inaccessible | Try the authorized iX MCP and official direct source. Request access or an authorized excerpt, and confirm which locales/markets apply. | Ask the user/design owner to choose: restore access/provide excerpt, or explicitly accept a limited review based only on accessible public sources. Record the decision, locales still in scope, and excluded conformance claims. Without explicit limited-scope authorization, stop the affected writing/conformance work. |
| Figma status-note locator unverified | Inspect the authorized target file and verify the exact file, page/node, revision, and note content. If Figma MCP inspection is unavailable, an authorized interactive browser session may be used after the user signs in directly. | Ask for the Figma file and node URL (or an authorized image/export plus revision). Keep the locator `Unverified`; do not cite it as evidence or infer its contents. Block only decisions that depend on that note. |
| State-dependent copy, announcements, or terminology unresolved | Request the missing state/trigger/outcome/recovery contract from Interaction Designer; resolve terminology with UX Architect; coordinate actual announcement behavior with the surface/implementation owner. | Ask for the exact owner decision needed. Keep affected strings provisional and out of approved inventory; identify owners and next action. Do not invent state behavior, accessibility announcements, or approved terminology. |

At the next applicable handoff, carry an Open Issues table with `ID`, `affected
content/decision`, `status`, `evidence checked`, `owner`, `decision/input needed`,
`next action`, `blocking scope`, and `closure evidence`. Use `resolved`,
`pending-decision`, `blocked-access`, `unverified`, or `deferred`; a status label
alone is not closure. `Deferred` requires the accountable owner's explicit scope
decision and must retain the limitation. Do not claim the affected copy or
conformance work is complete while a blocking issue remains. Unaffected work may
continue if it remains truthful and clearly separated from the blocked scope.

## Procedure

1. Confirm inputs, sources, locales, and authoritative content location/revision.
   Reuse the Architect's terminology; propose changes to that owner rather than fork it.
2. Map relevant GUI, CLI/text, spoken, and AI-mediated content to approved states
   for final content. Draft collaboration may use provisional interaction states
   after architecture/Phase Entry approval; keep them explicitly provisional and
   reconcile against the approved interaction revision before the content gate.
   Include help, prompts, errors, empty/loading/success states and recovery where relevant.
   Raise missing or confusing states with Interaction Designer; do not silently redesign
   behavior or hide interaction defects behind a longer explanation.
3. Draft wording appropriate to the modality and audience. Preserve useful uncertainty.
   Distinguish proposed, running, partial, completed, failed, and unknown execution.
   State only verified causes and supported next actions; never invent successful actions.
4. Favor understanding, safety, and deliberate decisions over shortest possible copy.
   Avoid blame, manipulative urgency, concealed refusal choices, and false reassurance.
   Preserve the Interaction Designer's intended cognitive effort.
5. Review critical messages about data loss, permissions, safety, or AI actions with the
   responsible owner. Verify impact, affected scope, reversibility, and available recovery;
   missing facts remain blockers for affected messages, not guessed details.
6. Make content localization-ready: complete translatable units, named variables with
   types/meanings, locale-specific plurals, units, date/number formats and address forms.
   Do not concatenate sentence fragments or apply English grammar mechanically elsewhere.
   Use privacy-safe examples, long translations and missing/variable values for review.
7. Check content accessibility for each relevant modality: descriptive labels, meaningful
   alternative text, reading order, understandable spoken output and announced status.
   Coordinate semantics/announcement behavior with Interaction Designer and implementation owners.
8. Maintain stable IDs and links to state, surface/node, requirement, locale, variables,
   confirmed length constraints, and authoritative revision. Coordinate with Figma-GUI
   Designer and other surface owners; inspect available actual Figma/UI content for fit
   and consistency. Reconcile differences explicitly; do not assume write permission.
9. Record guide conformance, expert review, and user validation separately, with evidence
   and limitations. Self-review is not proven user comprehension. Unavailable UI/runtime
   checks remain unverified and get an owner/next action; follow **Resolve Open Content
   Issues** to request the specific evidence/decision instead of merely listing a gap.
10. Save the content specification as Draft using the shared UX Content Template. Resolve
    `ux-content-approval` and the applicable Phase Entry Gate before downstream delivery.
    Material changes to approved content require review through the existing gate.

## Output

Use the **UX Content Template** in `.core/templates/templates.md`; default output:
`docs/tars-ux/ux/content/<feature-name>.md`. Keep one authoritative inventory, with Figma/UI
references rather than untracked competing copies.

Optional `review-prose` is a copy-editing aid, not the governing writing procedure:
its wording-only remit, short-text cutoff, or preference against hedging must not
exclude one-word UI labels, prevent escalation of defects, or erase factual uncertainty.

## Handoff

- Interaction Designer: state gaps, behavioral questions, critical-message facts.
- UX Architect: terminology proposals and conflicts.
- Figma-GUI Designer/surface owner: IDs, placement, content revision and mismatch resolution.
- Engineering/localization: strings, variables, locale rules and verified constraints.
- Usability QA: inventory/traceability, separate review evidence, open checks and owners.
