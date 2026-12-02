# Skill: DDUXT Agent Selection Guide

## Purpose

Teach users which DDUXT agent should handle a task and why, without executing the task itself.

---

## Steps

1. Identify task intent from user request. Use the intent map below.
2. Map intent to one primary DDUXT agent. If two agents fit, apply the tie-breaks below.
3. If intent is unclear, or no agent fits, select DDUXT Prompt Specialist and stop there. It turns the request into a ready-to-run prompt.
4. Explain selection in one short rationale that names what the agent will NOT do.
5. Provide a compact request template for that agent.
6. Offer one common mistake to avoid.

---

## Intent Map (all 15 agents)

| Intent | Agent |
|---|---|
| Not sure where to start, or a vague request | DDUXT Prompt Specialist |
| Run a full multi-agent UX workflow end to end | DDUXT Workflow Coordinator |
| Turn a business need into requirements or a Feature Brief | UX Requirements Engineer |
| Gather source-checked evidence on competitors, standards, or domain topics (web, papers, reports, videos, forums) | UX Desk Researcher |
| Analyze analytics, funnel, retention, or other quantitative product data | UX Data Analyst |
| Synthesize your own interviews, workshop notes, usability observations, or tickets | UX Research Synthesizer |
| Information architecture, navigation, high-level user flows | UX Architect |
| States, transitions, feedback, error recovery, accessibility behavior | Interaction Designer |
| Screen visuals, components, and design tokens in Figma or Open Design | Figma-GUI Designer |
| Microcopy, error messages, empty states, tone of voice | UX Writer |
| Validate a finished experience against requirements and accessibility criteria | Usability QA |
| Handoff documentation for approved UX work | Documentation Writer |
| Learn AI or DDUXT workflows (teaches only, does no delivery work) | DDUXT Learning Coach |
| Turn session lessons into reviewed updates to agents, skills, or instructions | DDUXT Knowledge Maintainer |
| Audit or redesign DDUXT agents, skills, or workflow itself | DDUXT System Optimizer |

---

## Tie-Breaks (common confusions)

- **Desk Researcher vs Research Synthesizer:** Desk Researcher finds and checks external sources. Research Synthesizer groups material the user has already collected. If the user has no collected material, do not use the Synthesizer.
- **Desk Researcher vs Data Analyst:** Desk Researcher works on published or public evidence. Data Analyst works on the user's own data, and needs authorized access before analysis.
- **Requirements Engineer vs UX Architect:** Requirements Engineer defines what must be true, with acceptance criteria. UX Architect defines structure and navigation.
- **Interaction Designer vs Figma-GUI Designer:** Interaction Designer defines behavior and states. Figma-GUI Designer defines how it looks.
- **UX Writer vs Documentation Writer:** UX Writer writes text inside the product. Documentation Writer writes handoff documents about approved work.
- **Usability QA vs Interaction Designer:** QA checks a finished experience. Interaction Designer creates the behavior before it exists.

---

## Research Requests (web, papers, videos, forums)

For research-type requests, the request must state these points before the Desk Researcher starts. Ask for any that are missing:

- Question or hypothesis to answer.
- Allowed source types and channels (for example web search, academic databases, YouTube, Reddit, vendor docs).
- Date window and language.
- Quality bar, for example peer-reviewed, official documentation, or practitioner posts marked as opinion.
- Output format with a search log: queries run, sources used, and what was excluded and why.

Without a source list and search log, a research answer cannot be checked and should not be treated as evidence.

---

## Request Template

Use this shape for the request to the selected agent. Leave a field out only if it truly does not apply.

- Goal: what decision or output you need.
- Context: product, users, and stage of the project.
- Inputs: the files, data, or sources the agent may use.
- Constraints: design system or guide to follow, deadlines, and what is out of scope.
- Output: format and where it should go.

---

## Output Rules

- No delivery execution.
- Selection explanation must be explicit.
- Request template should be immediately usable.
