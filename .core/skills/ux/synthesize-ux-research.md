# Skill: Synthesize UX Research

## Purpose

Turn reviewed secondary sources into decision-ready findings while preserving evidence strength, uncertainty, and research limitations.

## Inputs

- UX desk-research plan
- Source list, notes, and citations

## Steps

1. Evaluate each source for authority, recency, relevance, method, bias, and limits.
2. Separate direct facts, reasoned interpretations, hypotheses, and recommendations.
3. Cluster findings into themes and identify agreements, contradictions, and gaps.
4. Derive implications for user needs, requirements, journeys, accessibility, and risks.
5. Assign confidence as `high`, `medium`, or `low`, with a reason.
6. Do not convert hypotheses into requirements without UX Requirements Engineer and stakeholder validation.
7. Assign every collected claim, datum, quotation, image, and pattern an evidence ID linked to a source ID and exact locator. Include section/page/node/comment and access date; if a direct comment link is unavailable, retain a permitted parent link and precise context and mark the locator limitation. Mark unsupported statements as hypotheses.
8. Record source-channel coverage as checked, not relevant with reason, or blocked with reason and the user's reduced-scope decision. Never imply inaccessible Siemens internal or Figma sources were inspected.
9. Segment findings by supported personas, tasks, expertise, and usage frequency. Separate independent corroboration from duplicated material; preserve contradictions and competing explanations. Forum, Reddit, and YouTube comments cannot establish population prevalence.
10. Build `pattern-catalog.md` with stable pattern IDs and linked local images when acquisition/storage is authorized. Record product, task/state, positive or negative example, reusable principle, applicability, limitations, evidence IDs, exact original links, and related demo/documentation/research links. Preserve attribution and restrictions; do not duplicate restricted designs or assume reuse permission.
11. Distinguish observed usability problems from hypothesized harms. A screenshot alone cannot prove task success, accessibility, satisfaction, or lovability.
12. Rank a shortlist by relevance to evidenced needs, MLP goals, confidence, and applicability. Include trade-offs and explicit validation needs; recommendations are not design decisions.
13. Review item-level provenance, image-to-pattern links, source restrictions, stopping conditions, and outstanding gaps before saving the brief and companion catalog as Draft for the research approval gate.

## Output

```markdown
# UX Desk Research Brief: <topic>
## Research questions
## Sources and quality notes
| Source ID | Exact URL or document/Figma locator | Publication date (or unknown) | Access date | Quality and restrictions |
| --- | --- | --- | --- | --- |
## Source-channel coverage and access limitations
## Findings
| Evidence ID | Collected information | Fact / interpretation / hypothesis / recommendation | Source IDs and section/page/node/comment locators | Persona/task context | Confidence and reason |
| --- | --- | --- | --- | --- | --- |
## Synthesis themes
## Contradictions and segment differences
## Implications
## Hypotheses and confidence
## Visual pattern catalog
Link to the local Draft catalog and permitted images using matching pattern IDs.
Each catalog entry includes exact source links and evidence IDs, even without an image.
## Ranked pattern recommendations and validation needs
## Limitations and research gaps
## Stopping conditions reached and remaining decision gaps
```

## Handoff

Hand off to UX Requirements Engineer and Product Owner. Clearly flag findings requiring primary research or stakeholder confirmation.

Provide UX Architect, Interaction Designer, and Figma-GUI Designer with the linked
catalog and ranked shortlist. Preserve item-level provenance, source restrictions,
uncertainty, and the user's decisions about inaccessible channels.
