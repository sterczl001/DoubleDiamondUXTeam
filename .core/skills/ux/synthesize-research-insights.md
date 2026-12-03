# Skill: Synthesize Research Insights

## Purpose

Integrate coded primary insights with Phase 1 desk research and analytics findings
into themes and insight statements that keep provenance, breadth, contradictions,
and confidence visible.

## Inputs

- `ready` coding units and input inventory from `prepare-qualitative-insights`
- Completed Phase 1 Draft reports (desk research, analytics) with their revisions
- Research coverage record and the scoped decision

## Steps

1. Cluster coding units by affinity bottom-up. Do not force units into themes
   chosen in advance; record units that fit no cluster as outliers.
2. Name each theme as a finding, not a topic label. Write each insight as
   `<who> <needs/does/struggles with> <what> because <evidence-based reason>`,
   and mark the reason as a hypothesis when no participant stated or showed it.
3. For each theme, count supporting participants and sources against the sample
   (for example `5 of 8 interview participants`). Do not convert qualitative counts
   into percentages for the population or call them prevalence.
4. Link each insight to unit IDs and evidence IDs. Every quote must be verbatim
   from its locator; never compose, merge, or polish a quote.
5. Triangulate with the desk research and analytics reports: mark each insight as
   `corroborated`, `contradicted`, or `primary only`, with the linked evidence IDs.
   Keep each report's provenance; do not restate their findings as your own.
6. Keep contradictions and segment differences visible. Do not resolve a conflict
   by choosing the majority view; state what evidence would resolve it.
7. Separate user evidence from stakeholder input. A stakeholder belief can raise a
   question for research; it cannot confirm a user need.
8. Assign confidence `high`, `medium`, or `low` with a reason: number and diversity
   of participants, method, triangulation, recency, and known bias.
9. Derive implications and open questions for requirements, architecture, and
   design. Do not turn insights into requirements, priorities, or journeys.
10. Record the revision of each Phase 1 report used. If one changes later, mark
    the synthesis `stale` and list what must be rechecked.
11. Start the report with the **Quick insight review**: one screen with the
    decision supported, the priority insights, and the decisions needed.
12. Mirror the verified affinity map to FigJam only at the exact board and section
    the user confirmed. Use one sticky per insight or unit, keep the same IDs, and
    use no personal data. Read the board back before recording it as `in sync`.
13. Before handoff, apply only the **Research evidence review** section of
    `synthesize-ux-research` to insights, quotes, counts, interpretations, and
    implications. Trace upstream report claims to permitted underlying evidence;
    if it cannot be inspected, record the blocker and do not claim verification.
    Preserve the provenance of each source and recheck corrections.

## Output

```markdown
# UX Research Insight Synthesis: <topic>
**Status:** Draft

## Quick insight review
### Decision supported
### Evidence verification
Status: <verified | verified with limitations | blocked>; scope, rationale,
affected IDs, remaining checks and review issues with severity and disposition.
### Priority insights
| Insight ID | Insight statement | Support (n of sample, sources) | Triangulation | Confidence and main limitation |
| --- | --- | --- | --- | --- |
### Coverage and decisions needed
- Inputs used and inputs blocked, not permitted, or skipped, with effect on conclusions
- Contradictions and research gaps that affect the decision
- Your decision / next check: exact question, owner, and evidence needed

### FigJam synthesis board
- Board link and section, node IDs, revision and date, or `skipped by user` / `blocked: <reason>`
- Sync: `in sync` with this report revision, or `synchronization pending` with the difference

## Details
## Input inventory
## Phase 1 reports used (path and revision)
## Themes and insights
| Insight ID | Theme | Insight statement | Unit IDs and evidence IDs | Quote (verbatim, participant ID) | Tag mix (observed / stated / stakeholder) | Confidence and reason |
| --- | --- | --- | --- | --- | --- | --- |
## Triangulation with desk research and analytics
Include the source comparison matrix when useful, or state why it is not applicable.
## Contradictions and segment differences
## Outliers
## Implications and open questions
## Limitations, bias, and research gaps
```

## Handoff

Hand off to the UX Requirements Engineer and the user. Unvalidated hypotheses and
stakeholder input stay visibly marked. Send contradictions with Phase 1 reports to
their owners (UX Desk Researcher or UX Data Analyst) with exact locators.
