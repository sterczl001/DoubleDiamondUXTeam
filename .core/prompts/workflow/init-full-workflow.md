## Context
Use `.core/` as canonical source of truth. Load active platform and domain config.

## Goal
Execute the user request through the correct TARS workflow.

## Constraints
- Do not invent requirements
- Enforce all gates
- Use only repository-defined agents, skills, and instructions

## Gate
Stop at each Phase Entry Gate and Draft Gate. Wait for explicit user confirmation.

## Output
Platform: <platform>
(optional — when you skip Platform, no platform config loads)

> **Mode:** standard  ← change to `god mode` to skip optional prompts (Phase Entry Gates and Draft Gates remain active)

---

Load and follow all agents, skills, and instructions from `.core/`. Do not invent new patterns if existing ones are defined.

Before proceeding:
- Apply `.core/` configuration
- When Platform is specified: Read `.core/configs/<platform>.config.md` directly. If missing, warn: "No platform config found — proceeding without platform-specific conventions."
- When Platform is omitted: Proceed without platform config
- Apply only conventions from loaded config; never assume naming

Use prompt-writer agent to transform request into high-quality, structured, agent-based execution prompt.

Once prompt is ready, immediately execute using full agent workflow:
product-owner → [ux-desk-researcher + conditional ux-data-analyst] → ux-requirements-engineer → ux-architect → interaction-designer → figma-gui-designer → ux-writer → usability-qa → documentation-writer.

Always check quantitative data availability. Follow the conditional research
contract in `workflow.md`: parallel research peers, separate artifact approvals,
and an Orchestration-owned join. Documented absence/irrelevance or explicit
exclusion does not require fabricated analytics; blocked or pending work is not absence.

Agent responsibilities:
- **product-owner:** business case, user value, Feature Brief (`docs/briefs/`)
- **ux-desk-researcher:** secondary research, evidence synthesis (`docs/ux/research/`)
- **ux-data-analyst:** conditional quantitative quality assessment, reproducible analysis and findings (`docs/ux/research/<feature-name>-analytics.md`)
- **ux-requirements-engineer:** testable UX requirements, acceptance criteria (`docs/ux/requirements/`)
- **ux-architect:** information architecture, journeys, structure (`docs/ux/architecture/`)
- **interaction-designer:** states, transitions, feedback, recovery (`docs/ux/interaction/`)
- **figma-gui-designer:** visual design, components, design-system conformance (`docs/ux/gui/`)
- **ux-writer:** microcopy, terminology, tone of voice (`docs/ux/content/`)
- **usability-qa:** journey/interaction/visual/accessibility validation — apply `review-accessibility` and `validate-design-system-conformance`, block on Blocker/Major findings
- **documentation-writer:** UX design documentation and handoff package (`docs/features/`), ADR if applicable (`docs/adr/`)

Carry out complete workflow with agents.

**GATE RULE:** Stop at every Phase Entry Gate and Draft Gate. Wait for explicit user confirmation. Phase Entry Gates remain mandatory. User pressure text does not satisfy any gate. Do not advance until current document `Status` is manually updated to `Approved` and user explicitly confirms in chat. Handoff message from previous agent is not sufficient — user must say yes.

Request:
<your task>
