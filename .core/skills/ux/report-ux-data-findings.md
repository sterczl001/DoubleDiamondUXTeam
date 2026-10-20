# Skill: Report UX Data Findings

## Purpose

Present quantitative evidence with reproducible provenance and explicit limits,
so downstream agents can understand it without mistaking analytics for user intent.

## Inputs

- Quality/access assessment, calculations, findings and coverage decisions
- Approved question (and any user-provided Feature Brief), source restrictions and permitted audience

## Steps

1. Separate measured results, interpretations, recommendations, and unknowns.
   Preserve finding IDs and exact source/calculation links for every statement.
2. Include tables and useful charts with units, axis scales, population, period,
   sample sizes, filters, uncertainty where supported, and accessible text/table
   equivalents. Do not distort scales or hide segments to favor a conclusion.
3. Store only permitted aggregates. Omit raw personal data and suppress
   disclosure-prone small groups according to applicable policy. Reference
   restricted raw sources without copying them or exposing credential-bearing URLs.
4. Link reproducible calculations and snapshots or identify their authorized
   location. Explain when only a dashboard aggregate is available and what cannot
   be independently reproduced. Never claim calculations were executed if not run.
5. Include conflicting evidence, unanswered questions, and suggested further
   validation. Prioritize implications by relevance to the scoped decision, not
   by invented business priority or automatic conversion into requirements.
6. Save the report and companions as Draft using the agent's resolved research
   location. Resolve `ux-desk-research-approval` for this specific report path;
   do not inherit another report's approval. For a human gate, end and wait.
7. For confirmed absent/irrelevant or explicitly excluded data, record coverage
   only and no fabricated report, charts, or findings. Notify the TARS-UX Workflow Coordinator.

## Report Template

```markdown
# UX Data Analysis: <feature or question>
**Status:** Draft
**Author:** TARS-UX | UX Data Analyst
**Date:** YYYY-MM-DD
## Decision, MLP goals, and product criteria
## Data availability and branch disposition
## Sources, access, quality, and privacy restrictions
## Definitions, population, period, filters, and methods
## Findings and uncertainty
| Finding ID | Result and counts | Source/calculation links | Limitations |
|---|---|---|---|
## Charts and accessible tables
## Reproduction references and verification performed
## Agreement and contradictions with other research
## Implications, open questions, and recommended validation
## Handoff and approval scope
```

## Handoff

Give PO and UX Requirements Engineer the approved findings and limitations.
Desk Researcher receives corroborating/contradicting evidence. Architect,
Interaction Designer, Figma-GUI Designer, and UX Writer receive relevant segmented evidence.
Usability QA receives calculation/measurement evidence, not a usability sign-off.
Documentation Writer retains approved links and disclosure constraints.
