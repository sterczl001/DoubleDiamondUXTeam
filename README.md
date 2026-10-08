# TARS-UX — Task-oriented Agent-based oRchestration System for UX Design

TARS-UX is a UX-design-specialized fork of [TARS](https://code.siemens.com/db47/tars). It is NOT an approved or offered Siemens FT D EU Agentic AI solution. A different official solution may exist through Siemens FT D EU or OSES.

## What TARS-UX Does

TARS-UX coordinates **14 specialized agents** and **72 governed skills** across an **8-phase UX design lifecycle**. It turns a UX request — a new feature, flow, or screen — into traceable design work with explicit approval gates, not a one-shot answer.

| Capability | What TARS-UX provides |
|---|---|
| Business case & research | Product Owner and UX Desk Researcher clarify value, scope, and secondary-research evidence before design starts. |
| Requirements & architecture | UX Requirements Engineer and UX Architect produce testable UX requirements, acceptance criteria, information architecture, and user journeys. |
| Interaction & visual design | Interaction Designer and GUI Designer specify states, transitions, feedback, and apply design-system components, tokens, and patterns. |
| Content | UX Writer owns microcopy, terminology, and tone-of-voice consistency. |
| Validation | Usability QA covers accessibility, design-system conformance, edge cases, and traceability sign-off. |
| Documentation & maintenance | Documentation Writer and Maintainer keep the engineering handoff package, architecture references, and reusable lessons current. |
| Coordination | Prompt Writer, Orchestration, System Optimizer, and Learning agents route work, govern the system, and support adoption. |
| Approval governance | Built-in presets configure written, verbal, or automatic approval at every canonical gate (18 approval gates). |

The skill library supplies reusable procedures for each workflow phase, shared cross-cutting mechanisms (approval, traceability, domain context), and UX-specific design methods (information architecture, journey mapping, design-system conformance, accessibility review).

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
4. Submit a concrete request, for example `TARS feature` or `TARS gui-designer`.

TARS-UX uses explicit Draft Gates and Phase Entry Gates. `TARS approval` shows the active policy; urgency text never changes it.

## Relationship to TARS

TARS-UX replaces the generic engineering agent roster (Analyst, Architect, Developer, QA, Security Engineer, DevOps, Benchmark) with a UX-design-specialized roster (UX Desk Researcher, UX Requirements Engineer, UX Architect, Interaction Designer, GUI Designer, UX Writer, Usability QA) and narrows the skill library to UX-relevant work only. Generic software-delivery skills (coding languages, PRD/implementation/testing, CI/CD, DevOps) are intentionally not part of this fork.

## Platform Entrypoints

- GitHub Copilot (VS Code): [`.github/copilot-instructions.md`](.github/copilot-instructions.md)
- GitHub Copilot CLI (`gh copilot`): [`.github/TARS-CLI.md`](.github/TARS-CLI.md)
- Claude Code: [`CLAUDE.md`](CLAUDE.md) + [`.claude/`](.claude/)
- AWS Kiro: [`.kiro/steering/tars.md`](.kiro/steering/tars.md)

All platforms resolve agents, skills, instructions, and prompts from [`.core/`](.core/).

## Read Next

- [`.core/instructions/tars-activation.md`](.core/instructions/tars-activation.md) — activation protocol, Welcome Message, routing table
- [`.core/instructions/reference.md`](.core/instructions/reference.md) — full agent, skill, and prompt reference
- [`.core/instructions/workflow.md`](.core/instructions/workflow.md) — 8-phase UX workflow definition
- [`.core/instructions/approval-governance.md`](.core/instructions/approval-governance.md) — approval presets and gate configuration
- [`AGENTS.md`](AGENTS.md) — vendor-neutral bootstrap anchor and platform dispatch

Copyright (c) 2025-present Siemens AG. All rights reserved. Internal use only.
