# Skill: Analyze UX Data

## Purpose

Produce reproducible quantitative UX findings from authorized, quality-assessed
evidence. Never use calculation to manufacture support for a preferred design.

## Inputs

- Quality assessment, source inventory, supported questions and permitted scope
- PO measures/product criteria, available contextual research and data definitions

## Steps

1. Require a usable subset from `assess-ux-data-quality` and record exclusions.
   If no subset supports the question, return a limitation, not an inferred answer.
2. Choose analyses suited to data: descriptive usage, task completion, funnel
   drop-off, cohort retention, search/error rates, quantitative survey summaries,
   or properly designed experiment comparisons. Do not run every method by default.
3. Define the unit, population, period/timezone, segmentation, filters,
   numerator/denominator, identity/session rules, and observation window before
   computing. Funnel order and eligibility, retention cohort and return-event
   definitions, and survey missing-response handling must be explicit.
4. Use available approved computation tools on read-only data. Retain reproducible
   SQL/code or exact spreadsheet formulas/report configuration, input snapshot
   references, tool versions where relevant, and transformation/exclusion counts.
   Surface execution errors; do not substitute plausible-looking numbers.
5. Check totals, denominators, duplicates, missing values, units, and edge cases
   such as zero denominators, empty cohorts, and incomplete observation windows.
   Undefined rates remain undefined with a reason, never zero or success.
6. Report raw counts alongside rates, absolute changes alongside relative changes,
   and comparable windows. Preserve unfavorable outcomes and relevant segments.
7. Quantify uncertainty when the method and data support it. Explain assumptions,
   sample limitations, multiple comparisons, confounding, and selection bias.
   Do not infer causality from observational correlation or claim statistical
   significance without a justified calculation and valid study design.
8. Link each result to its source IDs and exact calculation. Compare with Desk
   Researcher/primary research without confusing event counts with motivation.
   Record agreement, contradictions, and unresolved explanations separately.
9. Do not generate user journeys, invented emotions, or unsourced requirements.
   Offer evidence-grounded questions and measurement recommendations, not product
   priorities or analytics instrumentation changes.

## Output

| Finding ID | Question/criterion | Source IDs and calculation | Counts/denominators/result | Segments/window | Uncertainty/limitations | Reproduction reference |
|---|---|---|---|---|---|---|

## Handoff

Use `report-ux-data-findings` for review and downstream consumption. Insufficient
results remain explicit coverage gaps, not validated absence of a user problem.
