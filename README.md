# TARS-UX — Task-oriented Agent-based oRchestration System for UX Design

TARS-UX is a UX-design-specialized fork of [TARS](https://code.siemens.com/db47/tars). It is NOT an approved or offered Siemens FT D EU Agentic AI solution. A different official solution may exist through Siemens FT D EU or OSES.

Current system version: **4.3.1** — see [CHANGELOG.md](CHANGELOG.md).

**UX-es vagy, nem fejlesztő?** Kezdd a [magyar, lépésről lépésre útmutatóval](docs/utmutato-ux-eseknek.md).
TARS-UX supports UX professionals; it does not replace research, professional
judgment, or user validation. Better outcomes require evidence and human review,
not merely more AI-generated artifacts.

## What TARS-UX Does

TARS-UX coordinates **15 specialized agents** and **76 governed skills** across an **8-phase UX design lifecycle**. It turns a UX request — a new feature, flow, or screen — into traceable design work with explicit approval gates, not a one-shot answer.

| Capability | What TARS-UX provides |
|---|---|
| Business case & research | Product Owner and UX Desk Researcher clarify value, scope, and secondary-research evidence before design starts. |
| Quantitative UX evidence | UX Data Analyst checks available analytics, data quality, and authorized access, then produces reproducible findings alongside desk research when useful data exists. |
| Requirements & architecture | UX Requirements Engineer and UX Architect produce testable requirements, acceptance criteria, information architecture, and approved user flows; no AI-authored journey maps. |
| Interaction & visual design | Interaction Designer and Figma-GUI Designer specify states, transitions, feedback, and apply design-system components, tokens, and patterns. |
| Content | UX Writer uses Siemens/iX writing guidance across GUI, CLI, spoken, and AI surfaces, with truthful messages, localization, stable content IDs, and evidence-linked handoffs. |
| Validation | Usability QA executes authorized browser/Playwright UX checks, reviews accessibility and design-system conformance, and records traceable findings with method-specific evidence and limitations. |
| Documentation & maintenance | Documentation Writer produces evidence-linked handoffs and requested editable FigJam companions. Any agent may make necessary authorized, versioned documentation/board updates with preserved history and renewed approval of changed content. |
| Coordination | Prompt Writer, Orchestration, System Optimizer, and Learning agents route work, govern the system, and support adoption. |
| Approval governance | Built-in presets configure written, verbal, or automatic approval at every canonical gate (18 approval gates). |

The skill library supplies reusable procedures for each workflow phase, shared cross-cutting mechanisms (approval, traceability, domain context), and UX-specific design methods (information architecture, user-flow modeling, design-system conformance, accessibility review).

## How TARS-UX Works

1. A request enters through `TARS` and is routed to the responsible UX agent or workflow phase.
2. The workflow creates reviewable artifacts for business intent, UX research, requirements, architecture, interaction design, GUI design, content, validation, and documentation — saved under `docs/ux/`.
3. **Draft Gates** and **Phase Entry Gates** resolve through the active approval preset while preserving phase evidence and rejection routing.
4. Completion includes accessibility/design-system validation, an engineering handoff package, and maintained release context.

Read [`.core/instructions/tars-activation.md`](.core/instructions/tars-activation.md) for the detailed routing table, and [`.core/instructions/reference.md`](.core/instructions/reference.md) for the full agent/skill/prompt catalog.

## Start Here

1. Open this repository in VS Code.
2. Open GitHub Copilot Chat, Copilot CLI, Claude Code, or AWS Kiro, then enter `TARS`.
3. Accept the startup defaults or select a humor/execution mode.
4. Submit a concrete request, for example `TARS feature` or `TARS figma-gui-designer`.

TARS-UX uses explicit Draft Gates and Phase Entry Gates. `TARS approval` shows the active policy; urgency text never changes it.

## Relationship to TARS

TARS-UX replaces the generic engineering agent roster (Analyst, Architect, Developer, QA, Security Engineer, DevOps, Benchmark) with a UX-design-specialized roster (UX Desk Researcher, UX Requirements Engineer, UX Architect, Interaction Designer, Figma-GUI Designer, UX Writer, Usability QA) and narrows the skill library to UX-relevant work only. Generic software-delivery skills (coding languages, PRD/implementation/testing, CI/CD, DevOps) are intentionally not part of this fork.

## UX Data Analyst

Use `TARS ux-data-analyst <question>` (CLI: `TARS:ux-data-analyst <question>`)
for scoped analysis, or let the feature workflow check analytics availability.
Provide authorized exports/report links, metric definitions, relevant periods,
and the decision to support; no particular vendor or connector is required.

In Phase 1, the analyst is a conditional peer of UX Desk Researcher. Orchestration
waits for active research reports to be approved before requirements. Confirmed
absent/irrelevant data is recorded without blocking; access or quality failures
require a decision about restoration or explicitly limited/excluded coverage.
Analytics does not establish user motivation, causation, or usability approval.

Reports default to `docs/ux/research/<feature>-analytics.md`, with permitted
aggregate charts and reproduction references. Each report uses the existing
research approval rule independently. No new numbered phase or approval gate is
introduced. Connections and read permissions must be verified at execution time.
The source agent and its three skills live in [`.core/agents/ux-data-analyst.agent.md`](.core/agents/ux-data-analyst.agent.md).
Run `node --test tools/test-ux-data-analyst.js` for integration-contract checks.

## Platform Entrypoints

### Maintainer: session knowledge capture

The [Maintainer](.core/agents/maintainer.agent.md) turns observed session experience
into scoped, reusable guidance. It records evidence, confidence, limitations and
counterexamples; proposes changes for approval; and adds, corrects, consolidates
or retires guidance without turning one-off fixes into global rules.
System-wide audit/redesign belongs to System Optimizer; external imports require
a separate explicit request and their approval/licensing checks.

Knowledge capture updates only affected existing surfaces and preserves recoverable
revisions. Missing PowerShell checks must be disclosed; Node/static checks are
partial evidence, not proof of live agent, browser or Figma behavior. Unresolved
required checks prevent a complete closure. No commit, push or board write is implied.
Run `node --test tools/test-maintainer.js` for the maintenance-contract regressions.

### Entrypoint files

- GitHub Copilot (VS Code): [`.github/copilot-instructions.md`](.github/copilot-instructions.md)
- GitHub Copilot CLI (`gh copilot`): [`.github/TARS-CLI.md`](.github/TARS-CLI.md)
- Claude Code: [`CLAUDE.md`](CLAUDE.md) + [`.claude/`](.claude/)
- AWS Kiro: [`.kiro/steering/tars.md`](.kiro/steering/tars.md)

All platforms resolve agents, skills, instructions, and prompts from [`.core/`](.core/).

### Copilot agent model selection

GitHub agent adapters omit `model` so agents inherit the currently selected
Copilot model. The internal `ai.model: auto` setting is not a provider model ID
and must not be emitted as `model: auto` in adapter frontmatter.

After updating adapters in an open session, reload VS Code with
**Developer: Reload Window** if agent launches still report an unavailable
`auto` model. Check adapter model inheritance with
`node --test tools/test-agent-model-inheritance.js`.

## Read Next

- [`.core/instructions/tars-activation.md`](.core/instructions/tars-activation.md) — activation protocol, Welcome Message, routing table
- [`.core/instructions/reference.md`](.core/instructions/reference.md) — full agent, skill, and prompt reference
- [`.core/instructions/workflow.md`](.core/instructions/workflow.md) — 8-phase UX workflow definition
- [`.core/instructions/approval-governance.md`](.core/instructions/approval-governance.md) — approval presets and gate configuration
- [`AGENTS.md`](AGENTS.md) — vendor-neutral bootstrap anchor and platform dispatch

Copyright (c) 2025-present Siemens AG. All rights reserved. Internal use only.
