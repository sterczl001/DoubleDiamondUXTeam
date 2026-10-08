# Skill: Assess UX Data Quality

## Purpose

Decide whether available quantitative evidence can answer the scoped UX question
before analysis. Absence, denial of access, and unsuitable data are different outcomes.

## Inputs

- Scoped question, MLP goals/product criteria, data owner, known source inventory
- Authorized reports/exports, event dictionary, metric definitions and measurement history

## Steps

0. Resolve Phase Entry via `resolve-approval` before beginning Phase 1. Reuse a
   recorded resolution for the same event; do not invent approval or duplicate it.
1. Ask for available product analytics and quantitative research; do not request
   every possible dataset regardless of decision relevance. Include surveys and
   experiment reports when relevant, preserving their study design and limitations.
2. Inspect actual read/computation capabilities and test authorized access. A
   missing connector, expired authentication, or denied resource is `blocked-access`,
   not proof that data does not exist. Request authorized exports when appropriate.
3. Confirm purpose, storage, audience, data sensitivity, retention, and disclosure
   rules. Do not copy raw identifiers into reports or send private data externally.
4. Record source ID and exact report/query/export locator, owner, version or
   snapshot reference, retrieval date, period/timezone, population, and filters.
5. Check schema, event meaning, units, metric numerator/denominator, user versus
   session counting, duplicate/missing events, identity changes, bots/internal
   traffic, sampling, consent gaps, time coverage, instrumentation changes, and
   survey/experiment design as applicable. Record unknowns, not guessed repairs.
6. Assess sample size, representativeness, comparable cohorts and time windows,
   missingness and bias against each question. Never silently drop inconvenient
   observations, redefine success, or invent a universal sufficiency threshold.
7. Record one disposition: `ready`, `unavailable`, `not-relevant`,
   `blocked-access`, or `blocked-quality`. Explain which analyses remain defensible.
   Use `unavailable` only after confirmed absence; use `not-relevant` with rationale.
8. For a blocked disposition, ask whether to restore evidence or proceed with
   explicit exclusions/limitations. End the response and wait. Record the answer
   and residual coverage. Unknown availability remains pending, not unavailable.

## Output

| Source ID | Locator/version | Period/population/filters | Metric definitions | Checks and limitations | Access/permission | Disposition and reason |
|---|---|---|---|---|---|---|

Include a supported-question list and the user's disposition decision when needed.
If no usable data exists, hand off a coverage note without fabricated findings.

## Handoff

UX Data Analyst uses `analyze-ux-data` only for defensible analyses. Orchestration
receives disposition and limitations for the conditional research join.
