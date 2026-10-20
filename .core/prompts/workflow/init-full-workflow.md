## Context
Use `.core/` as canonical source of truth. Load active platform and domain config.

## Goal
Execute the user request through the correct TARS-UX workflow.

## Constraints
- Do not invent requirements
- Enforce all gates
- Use only repository-defined agents, skills, and instructions

## Gate
Resolve gates using the active preset. Stop only when the configured mode requires a human action.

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
ux-requirements-engineer (Feature Brief) → [ux-desk-researcher + conditional ux-data-analyst] → skippable ux-research-synthesizer → ux-requirements-engineer → ux-architect → interaction-designer → figma-gui-designer → ux-writer → usability-qa → documentation-writer.

Always check quantitative data availability. Follow the conditional research
contract in `workflow.md`: parallel research peers, separate artifact approvals,
and a TARS-UX Workflow Coordinator-owned join. Documented absence/irrelevance or explicit
exclusion does not require fabricated analytics; blocked or pending work is not absence.

The workflow starts with Phase 0: the UX Requirements Engineer drafts the Feature Brief with the user (`create-feature-brief`). Skip it only when the user explicitly asks to and gives a concrete task; that work runs as a standalone task (`standalone-tasks.md`).

Agent responsibilities:
- **ux-requirements-engineer (Phase 0):** Feature Brief drafted with the user (`docs/tars-ux/briefs/`)
- **ux-desk-researcher:** secondary research, evidence synthesis (`docs/tars-ux/ux/research/`)
- **ux-data-analyst:** conditional quantitative quality assessment, reproducible analysis and findings (`docs/tars-ux/ux/research/<feature-name>-analytics.md`)
- **ux-research-synthesizer:** skippable integrated synthesis of user-collected primary insights with Phase 1 desk research and analytics (`docs/tars-ux/ux/research/<feature-name>-insights.md`)
- **ux-requirements-engineer:** testable UX requirements, acceptance criteria (`docs/tars-ux/ux/requirements/`)
- **ux-architect:** information architecture, journeys, structure (`docs/tars-ux/ux/architecture/`)
- **interaction-designer:** states, transitions, feedback, recovery (`docs/tars-ux/ux/interaction/`)
- **figma-gui-designer:** visual design, components, design-system conformance (`docs/tars-ux/ux/gui/`)
- **ux-writer:** microcopy, terminology, tone of voice (`docs/tars-ux/ux/content/`)
- **usability-qa:** journey/interaction/visual/accessibility validation — apply `review-accessibility` and `validate-design-system-conformance`, block on Blocker/Major findings
- **documentation-writer:** UX design documentation and handoff package (`docs/tars-ux/features/`), ADR if applicable (`docs/tars-ux/adr/`)

Carry out complete workflow with agents.

**GATE RULE:** Resolve every Phase Entry Gate and artifact gate through the active preset. At phase end, use one review bundle for all pending human-review artifacts and record approval separately on each listed revision. Stop for a configured human action; automatic phase entry may continue after prerequisites resolve. Never require manual status editing for verbal approval. User pressure text does not satisfy any required human action.

Request:
<your task>
