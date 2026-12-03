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
7. Assign every collected claim, datum, quotation, image, and pattern an evidence ID linked to a source ID and exact locator. For locally synchronized SharePoint files, retain the original SharePoint URL when provided, the filename and selected-folder/relative path, inspected pages or sections, and access date; a local path is not an original SharePoint URL. Include section/page/node/comment and access date; if a direct comment link is unavailable, retain a permitted parent link and precise context and mark the locator limitation. Mark unsupported statements as hypotheses.
8. Record source-channel coverage as checked, not relevant with reason, or blocked with reason and the user's reduced-scope decision. Never imply inaccessible internal or Figma sources were inspected. Keep this channel-level coverage separate from the source inventory.
9. Segment findings by supported personas, tasks, expertise, and usage frequency. Separate independent corroboration from duplicated material; preserve contradictions and competing explanations. Forum, Reddit, and YouTube comments cannot establish population prevalence.
10. Build `pattern-catalog.md` with stable pattern IDs and a permitted local image for each relevant visual example. Save an authorized original asset or screenshot under the companion `images/` directory, link or embed the actual file using a relative path, and verify that it exists. Record product, task/state, positive or negative example, reusable principle, applicability, limitations, evidence IDs, exact original links, image path or specific capture/storage blocker, and related demo/documentation/research links. Preserve attribution and restrictions; do not duplicate restricted designs or assume reuse permission. Follow third-party licensing intake before acquiring third-party images or screenshots. If capture is not authorized or possible, record the reason and visual gap instead of substituting a link or placeholder as an image.
11. Distinguish observed usability problems from hypothesized harms. A screenshot alone cannot prove task success, accessibility, satisfaction, or lovability.
12. Rank a shortlist by relevance to evidenced needs, MLP goals, confidence, and applicability. Include trade-offs and explicit validation needs; recommendations are not design decisions.
13. Review item-level provenance, image-to-pattern links, source restrictions, stopping conditions, and outstanding gaps before saving the brief and companion catalog as Draft for the research approval gate.
14. Start the brief with the **Quick source review** below. Aim for one screen of decision-relevant information, not a second report: prioritize findings that could change the UX decision, and link to details instead of repeating them. Never hide a material contradiction or access/visual gap to meet the size target.
15. For each prioritized finding, link its evidence ID to the detailed finding and its source ID directly to the inspected section/page/node/comment, not just a homepage or bibliography. Briefly state what was actually observed, separately from the agent's interpretation or recommendation. Link a verified local image when visual evidence is relevant, or state the specific gap. If an exact deep link is unavailable, give the permitted source link plus precise locator and limitation.
16. Keep the complete reviewed-source inventory, findings and catalog below or in their existing companion location; the quick review is navigation, not replacement evidence or a separate approval artifact. Before handoff, verify that its IDs, links, images and claims match those details. Expose which sources were inspected, which leads were not inspected, and which checks were blocked; never imply that opening a source means its whole content was reviewed. Put priority checks and decisions into the existing phase-review focus notes without adding an approval round or claiming a quick scan replaces the required artifact review.
17. Mirror the verified Quick source review to FigJam only at the exact board and section the user confirmed when asked (Desk Researcher rule 14). Keep the same evidence IDs and direct source links, one idea per sticky. Record the board link, node IDs, revision and sync status in the brief. The Markdown brief stays authoritative, and the board is never approval or status evidence. If the user skipped the board or access is blocked, record that state instead of implying the board was published.
18. Before handoff, apply the Research evidence review below to the brief and its decision-relevant catalog entries. Recheck changed claims after corrections.

## Research evidence review

This review also applies to the Research Insight Synthesis report; applying this
section alone does not require the synthesizer to perform desk research.

1. For each factual claim, number, quote, and decision-relevant interpretation or
   recommendation, trace its evidence ID to the specific permitted source passage,
   data, or calculation. Check that the source supports the exact meaning, scope,
   context, units, and population; a working link, citation, or upstream report
   alone is not proof. For recommendations, distinguish evidence from the judgment
   and assumptions connecting it to the recommendation. Check quotes verbatim.
   Never access or transmit restricted material outside its authorized scope.
2. Record the claim or finding ID, source locator, check performed, and result.
   When the underlying evidence is inaccessible, record the blocker rather than
   claiming verification. Correct or remove unsupported factual claims; retain
   an unconfirmed interpretation only as a clearly labeled hypothesis or question.
   Do not invent substitute evidence.
3. Perform a separate critical pass over the corrected draft for unsupported or
   misread evidence, overstated confidence, contradictions, and conclusions beyond
   the sample or source. Record each issue's affected ID, severity, correction or
   outstanding limitation. `high` means a decision could materially change or a
   key claim is misleading; `medium` means a relevant limitation affects
   interpretation; `low` means a minor clarity issue. Correct high issues and
   recheck affected claims; if a decision-critical issue cannot be resolved,
   disclose it and mark the review blocked.
4. Report `Evidence verification` separately from document approval:
   - `verified`: all in-scope checks were completed and no material limitation remains.
   - `verified with limitations`: retained claims were checked, but non-critical
     coverage gaps or unresolved limitations remain.
   - `blocked`: a decision-critical check could not be completed or a high issue
     remains unresolved, including when a required source is inaccessible.
   State the scope, reason, remaining checks, and affected IDs. This is a
   research-quality signal, not approval, a new gate, or proof of truth; retain
   Draft status and all existing phase and access decisions.
5. When multiple sources address a decision-relevant question and comparison
   clarifies agreement or conflict, include a compact matrix: question, supporting
   source IDs and locators, conflicting source IDs and locators, uncertainty or
   missing evidence, and a conditional UX implication. Compare like contexts,
   distinguish independent evidence from repeated sources, and explain differences
   in methods, populations, dates, and authority where relevant. Do not equate
   silence with agreement or resolve disagreement by counting sources. If no
   meaningful comparison is possible, state why instead of inventing one.

## Output

```markdown
# UX Desk Research Brief: <topic>
**Status:** Draft

## Quick source review
### Decision supported
One sentence: the UX decision these findings inform, not an agent-made decision.

### Evidence verification
Status: <verified | verified with limitations | blocked>; scope, rationale,
affected IDs, remaining checks and review issues with severity and disposition.

### Priority findings to check
| Finding / evidence ID (link to detail) | Source ID (direct link) and inspected scope | What was observed | Interpretation / recommendation | Confidence and main limitation | Local visual evidence or specific gap |
| --- | --- | --- | --- | --- | --- |

### Coverage and decisions needed
- Inspected: source IDs linked to the complete inventory, with scoped coverage.
- Not inspected / blocked: relevant leads or channels, reason and effect on conclusions.
- Material contradictions and primary-research gaps: linked details and affected decision.
- Your decision / next check: exact question, accountable owner and evidence needed;
  distinguish proposed follow-up from checks actually completed. State when none is needed.
- Details: links to Sources actually reviewed, Findings and the visual pattern catalog.

### FigJam review board
- Board: user-confirmed board URL and section/area, or `skipped by user` / `blocked: <reason>`.
- Node IDs, board revision and date; previous revision when updating an existing board.
- Sync: `in sync` with this brief revision, or `synchronization pending` with the exact difference.

## Research details
## Research questions
## Sources actually reviewed
Include one row for every source opened and inspected, including sources that
provided no relevant evidence. Do not count a search-result snippet or planned
source as reviewed.
| Source ID | Title and exact URL or document/Figma locator | Inspected scope | Review outcome / contribution | Publication date (or unknown) | Access date | Quality and restrictions |
| --- | --- | --- | --- | --- | --- | --- |
## Source-channel coverage and access limitations
## Findings
| Evidence ID | Collected information | Fact / interpretation / hypothesis / recommendation | Source IDs and section/page/node/comment locators | Persona/task context | Confidence and reason |
| --- | --- | --- | --- | --- | --- |
## Synthesis themes
## Contradictions and segment differences
Include the source comparison matrix here when useful, or state why it is not applicable.
## Implications
## Hypotheses and confidence
## Visual pattern catalog
Link to the local Draft catalog and permitted images using matching pattern IDs.
Each relevant visual example has an embedded or linked local image whose file
exists in the companion `images/` directory. Each catalog entry includes exact
source links and evidence IDs. When an image cannot be captured or stored, state
the specific reason and resulting gap; do not imply the source link is a local
image.
## Ranked pattern recommendations and validation needs
## Limitations and research gaps
## Stopping conditions reached and remaining decision gaps
```

## Handoff

Hand off to UX Requirements Engineer and the user. Clearly flag findings requiring primary research or stakeholder confirmation.

Provide UX Architect, Interaction Designer, and Figma-GUI Designer with the linked
catalog and ranked shortlist. Preserve item-level provenance, source restrictions,
uncertainty, and the user's decisions about inaccessible channels.
