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
8. Plan checks of public web search and fetch (competitor sites, standards, documentation), public Reddit threads, YouTube videos and comments (via search and fetch), professional forums and communities, authorized Figma files/libraries, authorized locally synchronized SharePoint folders when provided, and any internal source the user names. Identify tasks/states to inspect and MLP value, trust, and repeat-use questions. Mark a channel not relevant only with a reason.
9. Inspect actual tools and test authorized read access for each relevant channel, including the exact user-selected SharePoint sync folder, image capture, and Figma discovery/read. For SharePoint, verify file contents are available, not only folder names or OneDrive placeholders; preserve original SharePoint links when supplied and inspect only the authorized scope. Separate tool availability, authentication, and resource permissions. Selected-folder or selected-file access is not tenant-wide search. Request authorized locators or a supported connection when needed; never grant permissions or bypass restrictions.
10. If a relevant channel is blocked, state the missing evidence and ask whether to restore access or proceed with reduced coverage. End the response and wait. Log the user's decision and retain the limitation in all outputs.
11. Plan a local visual pattern catalog, including positive and negative examples, and a permitted local image for each relevant example. Specify the intended capture/acquisition method, destination, and source-to-pattern link. Before acquiring third-party images/screenshots or quotations, invoke `.core/skills/operational/third-party-license-intake.md`; confirm storage and sharing permissions for internal material. If acquisition/storage is unauthorized or unavailable, retain permitted source links and record the specific visual gap.
12. Define source IDs and a separate `Sources actually reviewed` inventory with one entry for each source opened and inspected. Record title, exact link/locator, inspected scope, access date, publication date when known, review outcome (including no relevant evidence), quality, and restrictions. Keep planned sources, search-result leads, and channel-level access checks out of this inventory; link all findings and derived conclusions to reviewed source IDs.
13. Define supported persona/task/expertise/usage segments and seek independent corroboration and contradictory evidence. Treat community comments as anecdotal, not representative samples; minimize personal data.
14. Set stopping conditions tied to decision coverage, unresolved contradictions, repeated findings without new decision value, and the available time budget. Record remaining gaps rather than claiming exhaustiveness.
15. Plan the brief's **Quick source review** using `synthesize-ux-research`: prioritize the UX decisions and findings the practitioner needs to check first. Collect exact locators, inspected scope and visual evidence during research so the review can link directly to evidence instead of requiring the full report to find it. Keep the full source inventory and existing approval gate; do not create a separate summary artifact or review gate.
16. Match depth to decision risk, uncertainty, source coverage, and time: handle a
    narrow question directly; consider optional parallel research only for
    substantial, independent work units when the host and authorization allow it.
    Respect execution-mode caps, safety and phase gates. Give workers separate
    scopes, avoid shared writes, and consolidate their sources and gaps before the
    evidence review. If parallel work is unavailable or fails, continue
    sequentially where possible and report missing coverage; never assume results.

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
## Sources actually reviewed and per-source recording fields
## Evidence limits
## Primary-research gaps
```

## Handoff

Hand off to UX Desk Researcher for execution and synthesis.
