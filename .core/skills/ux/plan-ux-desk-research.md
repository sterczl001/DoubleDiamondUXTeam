# Skill: Plan UX Desk Research

## Purpose

Create an evidence-focused secondary-research plan for a UX question. It does not substitute primary research where direct validation is necessary.

## Inputs

- UX Brief, scope assessment, or research request
- Known users, domain constraints, and decision deadline
- Approved Feature Brief, MLP boundary, and product-level acceptance criteria when available

## Steps

1. Frame decision-oriented research questions; exclude questions that cannot influence a decision.
2. Define search terms, source types, date range, inclusion and exclusion criteria.
3. Prioritize authoritative sources: standards, official guidance, verified product documentation, credible studies, and relevant comparative products.
4. Define source-quality criteria: authority, recency, relevance, methodology, bias, and limitations.
5. State what must be validated through primary research or stakeholders.
6. Never present a planned source as evidence.
7. Select direct competitors, alternatives, and analogous products by persona, problem, task, and product context. Explain inclusion and exclusion; do not reduce comparison to feature counts.
8. Plan checks of relevant Siemens internal sources, siemens.com, authorized Figma files/libraries, professional forums, Reddit, and YouTube comments. Identify tasks/states to inspect and MLP value, trust, and repeat-use questions. Mark a channel not relevant only with a reason.
9. Inspect actual tools and test authorized read access for each relevant channel, including image capture and Figma discovery/read. Separate tool availability, authentication, and resource permissions. Selected-file access is not global search. Request authorized locators or a supported connection when needed; never grant permissions or bypass restrictions.
10. If a relevant channel is blocked, state the missing evidence and ask whether to restore access or proceed with reduced coverage. End the response and wait. Log the user's decision and retain the limitation in all outputs.
11. Plan a local, linked visual pattern catalog, including positive and negative examples. Before acquiring third-party images/screenshots or quotations, invoke `.core/skills/operational/third-party-license-intake.md`; retain permitted links and report gaps when acquisition is not authorized. Confirm storage and sharing permissions for internal material.
12. Define source IDs and item-level citation fields: exact link/locator, relevant section/page/node/comment, access date, publication date when known, and quality notes. Link all findings and derived conclusions; never rely only on a final bibliography.
13. Define supported persona/task/expertise/usage segments and seek independent corroboration and contradictory evidence. Treat community comments as anecdotal, not representative samples; minimize personal data.
14. Set stopping conditions tied to decision coverage, unresolved contradictions, repeated findings without new decision value, and the available time budget. Record remaining gaps rather than claiming exhaustiveness.

## Output

```markdown
# UX Desk Research Plan: <topic>
## Decision and questions
## Search strategy
## Competitor selection and comparison dimensions
## Source-channel coverage and tool/access checks
## Stopping conditions
## Source-quality criteria
## Comparative products or patterns
## Provenance and permitted visual collection plan
## Evidence limits
## Primary-research gaps
```

## Handoff

Hand off to UX Desk Researcher for execution and synthesis.
