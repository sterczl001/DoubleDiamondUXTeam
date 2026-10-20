# Skill: Prepare Qualitative Insights

## Purpose

Turn user-collected primary research material into an inventoried, permitted, and
anonymized set of coding units before synthesis. A missing, inaccessible, and
unpermitted input are different outcomes.

## Inputs

- Scoped question, approved Feature Brief or standalone task scope
- Inputs the user provides or authorizes: interview notes and transcripts,
  workshop or FigJam stickies, usability test notes, open-ended survey responses,
  support tickets and feedback, stakeholder interviews
- Completed Phase 1 Draft reports and the research coverage record, when present

## Steps

0. Resolve Phase Entry via `resolve-approval` before beginning delivery work. Reuse a
   recorded resolution for the same event; do not invent or duplicate approval.
1. Ask only for inputs relevant to the decision. Read only the files, folders, and
   FigJam boards the user named; check Figma access with `ensure-figma-mcp-access`.
2. Test actual read access. A missing tool, expired sign-in, or denied resource is
   `blocked-access`, not proof that the input does not exist.
3. Confirm consent or permitted use, audience, storage, and retention for each input.
   If permission is unclear, ask the data owner and wait; do not code the input yet.
4. Record one inventory row per input: source ID, type, exact locator, owner, date,
   method (moderated, unmoderated, survey, workshop, ticket export), participant
   count and segment, recruitment or selection notes, and restrictions.
5. Pseudonymize people with stable IDs (`P01`, `S01` for stakeholders, `T01` for
   tickets). Remove names, contact data, employers, and other identifying details
   from coding units. Keep the ID-to-person key out of the report.
6. Split each input into coding units: one observation, statement, or sticky per
   unit, with source ID, participant ID, and exact locator (timestamp, page,
   question, ticket ID, or sticky node ID). Keep verbatim quotes in quotation marks
   and mark paraphrases as paraphrases.
7. Tag each unit as `observed behavior`, `user statement`, `stakeholder input`,
   or `researcher note`. Workshop stickies written by the team are team input,
   not user evidence, unless they record a user observation with its source.
8. Record each input's disposition: `ready`, `blocked-access`, `not-permitted`,
   `not-relevant`, or `unusable` with the reason. For a blocked or unpermitted input,
   ask whether to restore it or continue without it. End the response and wait.

## Output

| Source ID | Type and locator | Owner/date/method | Participants and segment | Permission and restrictions | Units coded | Disposition and reason |
|---|---|---|---|---|---|---|

Coding units go in the permitted companion sheet:

| Unit ID | Source ID and locator | Participant ID | Verbatim quote or paraphrase | Tag | Notes |
|---|---|---|---|---|---|

## Handoff

The UX Research Synthesizer uses `synthesize-research-insights` only on `ready`
units. The TARS-UX Workflow Coordinator receives the input dispositions and
limitations for the Phase 1 research join.
