# TARS Reference

Full reference tables for agents, skills, and prompts. See [copilot-instructions.md](../copilot-instructions.md) for the complete TARS system overview.

---

## Agent Roles

| Agent | File | Responsibility |
|---|---|---|
| Product Owner | `.core/agents/product-owner.agent.md` | Business case, user value, and Feature Brief creation |
| UX Desk Researcher | `.core/agents/ux-desk-researcher.agent.md` | Secondary research and evidence synthesis |
| UX Requirements Engineer | `.core/agents/ux-requirements-engineer.agent.md` | Testable UX requirements and acceptance criteria |
| UX Architect | `.core/agents/ux-architect.agent.md` | Information architecture, navigation, and user journeys |
| Interaction Designer | `.core/agents/interaction-designer.agent.md` | States, transitions, feedback, and recovery behavior |
| GUI Designer | `.core/agents/gui-designer.agent.md` | Visual design, components, tokens, design-system conformance |
| UX Writer | `.core/agents/ux-writer.agent.md` | Microcopy, terminology, tone of voice, content consistency |
| Usability QA | `.core/agents/usability-qa.agent.md` | Usability, accessibility, and design-system conformance validation |
| Documentation Writer | `.core/agents/documentation-writer.agent.md` | UX design documentation and engineering handoff package |
| Maintainer | `.core/agents/maintainer.agent.md` | Extract lessons from sessions and update knowledge files |
| Prompt Writer | `.core/agents/prompt-writer.agent.md` | Transform raw requests into structured, agent-driven execution prompts |
| Learning Agent | `.core/agents/learning.agent.md` | Standalone AI and Agentic AI coaching, exercises, and TARS usage enablement |
| Agent System Optimizer | `.core/agents/agent-system-optimizer.agent.md` | Review and improve the repository's AI orchestration system |
| Orchestration | `.core/agents/orchestration.agent.md` | Runtime coordination of multi-agent workflows — decision framework, execution planning, monitoring, and adaptation |

---

## Skills

### UX Skills — invoked at specific UX workflow phases

| Skill | File | Phase |
|---|---|---|
| Plan UX Desk Research | `.core/skills/ux/plan-ux-desk-research.md` | Phase 1 — research questions, strategy, source-quality criteria |
| Synthesize UX Research | `.core/skills/ux/synthesize-ux-research.md` | Phase 1 — themes, implications, opportunity areas |
| Create UX Brief | `.core/skills/ux/create-ux-brief.md` | Phase 1 — UX Brief supplement to the Feature Brief |
| Elicit UX Requirements | `.core/skills/ux/elicit-ux-requirements.md` | Phase 2 — testable UX requirements |
| Define UX Acceptance Criteria | `.core/skills/ux/define-ux-acceptance-criteria.md` | Phase 2 — observable verification criteria |
| Assess UX Scope | `.core/skills/ux/assess-ux-scope.md` | Cross-phase — experience impact and specialist selection |
| Design Information Architecture | `.core/skills/ux/design-information-architecture.md` | Phase 3 — hierarchy, terminology, findability |
| Model User Journeys | `.core/skills/ux/model-user-journeys.md` | Phase 3 — end-to-end tasks, entry/exit, recovery paths |
| Model UI States and Transitions | `.core/skills/ux/model-ui-states-and-transitions.md` | Phase 4 — states, feedback, cancel/retry/undo |
| Resolve Design System Context | `.core/skills/ux/resolve-design-system-context.md` | Phase 5 — authoritative component/token/pattern source |
| Apply Design System Patterns | `.core/skills/ux/apply-design-system-patterns.md` | Phase 5 — apply confirmed components/tokens/patterns |
| Validate Design System Conformance | `.core/skills/ux/validate-design-system-conformance.md` | Phase 5–6 — conformance review against approved exceptions |
| Review Accessibility | `.core/skills/ux/review-accessibility.md` | Cross-phase — accessibility needs, evidence, and conformance |
| Manage UX Traceability | `.core/skills/ux/manage-ux-traceability.md` | Cross-phase — evidence-to-requirement-to-design-to-test traceability |

### Workflow Skills — software-delivery skills shared with upstream TARS core

Most of these remain in `.core/skills/workflow/` but are **not invoked by the default UX agent chain** (see `.core/registry/dependencies.yaml`). The rows marked **Active** are genuinely invoked by UX agents (Product Owner, UX Desk Researcher, Documentation Writer, Usability QA, UX Writer, Maintainer); the rest are retained on disk, on-demand only, for requests that genuinely require generic software-delivery handling outside the UX roster.

| Skill | File | Status |
|---|---|---|
| Create Feature Brief | `.core/skills/workflow/create-feature-brief.md` | Active — Phase 0, Product Owner |
| Domain Research | `.core/skills/workflow/domain-research.md` | Active — Phase 0–1, Product Owner / UX Desk Researcher |
| Market Research | `.core/skills/workflow/market-research.md` | Active — Phase 0, Product Owner |
| Technical Research | `.core/skills/workflow/technical-research.md` | Active — Phase 1, UX Desk Researcher |
| Document Project | `.core/skills/workflow/document-project.md` | Active — Phase 7, Documentation Writer |
| Write Documentation | `.core/skills/workflow/write-documentation.md` | Active — Phase 7, Documentation Writer |
| Generate Diagrams | `.core/skills/workflow/generate-diagrams.md` | Active — Phases 3–4, 7, UX Architect / Interaction Designer / Documentation Writer |
| Review Prose | `.core/skills/workflow/review-prose.md` | Active — Phase 5-parallel, UX Writer |
| Edge Case Review | `.core/skills/workflow/edge-case-review.md` | Active — Phase 6, Usability QA |
| Traceability Matrix | `.core/skills/workflow/traceability-matrix.md` | Active — Phase 6, Usability QA |
| Maintain Knowledge | `.core/skills/workflow/maintain-knowledge.md` | Active — Post-session, Maintainer |
| Check Implementation Readiness | `.core/skills/workflow/check-implementation-readiness.md` | On-demand — `TARS readiness check`, UX Architect |
| Write ADR | `.core/skills/workflow/write-adr.md` | On-demand, unused by default UX chain |
| Review Structure | `.core/skills/workflow/review-structure.md` | On-demand, unused by default UX chain |
| Correct Course | `.core/skills/workflow/correct-course.md` | On-demand — `TARS correct course`, Orchestration |
| Other code/test/architecture skills (create-prd, design-solution, plan-implementation, implement-feature, refactor-code, write-tests*, design-test-plan, design-test-data, assess-nfr, classify-test-failure, fix-flaky-tests, review-code, security-review, setup-ci-quality-gate, generate-project-context, etc.) | `.core/skills/workflow/` | Retained on disk, unused by the UX roster (`security-review` is reachable on-demand via `TARS security review`, routed to Usability QA) |

### Pre-Execution Skills — invoked by the Prompt Writer

| Skill | File | Phase |
|---|---|---|
| Prompt Analysis | `.core/skills/pre-execution/prompt-analysis.md` | Pre-execution |
| Prompt Structuring | `.core/skills/pre-execution/prompt-structuring.md` | Pre-execution |
| Agent Orchestration | `.core/skills/pre-execution/agent-orchestration.md` | Pre-execution |

### Operational Skills — legacy DevOps/debugging/benchmark patterns, optional/on-demand only

These remain in `.core/skills/operational/` but are **not invoked by the default UX agent chain** (the Benchmark and DevOps agents were removed from the UX roster). Retained for ad-hoc on-demand use only: `deploy-and-verify`, `debug-backend-filter`, `trace-api-endpoint-url`, `revert-and-recover`, `sdc-filter-pattern`, `debug-ocx-ui-chain`, `analyze-codebase`, `validate-embedded-firmware`, `cross-platform-build-guard`, `gitlab-tools`, `version-control-scp`, `validate-demo-input`, `execute-with-auto-approval`, `orchestrate-phases`, `capture-execution-telemetry`, `aggregate-benchmark-metrics`, `collect-benchmark-artifacts`, `cleanup-benchmark-artifacts`, `generate-benchmark-report`.

### System Skills — AI system management (used by System Optimizer and Maintainer)

| Skill | File | Phase |
|---|---|---|
| Review AI System | `.core/skills/system/review-ai-system.md` | On-demand |
| Detect Duplication and Gaps | `.core/skills/system/detect-duplication-and-gaps.md` | On-demand |
| Benchmark Against Reference System | `.core/skills/system/benchmark-against-reference.md` | On-demand |
| System Versioning | `.core/skills/system/system-versioning.md` | On-demand |
| Import External Patterns | `.core/skills/system/import-external-patterns.md` | On-demand |

### Shared Skills — cross-cutting, used by all agents

| Skill | File | Phase |
|---|---|---|
| Audit Log | `.core/skills/shared/audit-log.md` | All phases — every agent, every significant decision |
| Domain Context | `.core/skills/shared/domain-context.md` | All phases — standard domain loading protocol |
| Resolve Documentation Path | `.core/skills/shared/resolve-docs-path.md` | All phases — mode-aware documentation path resolution |
| Estimate Session Tokens | `.core/skills/shared/estimate-session-tokens.md` | Any phase — session token usage estimation |
| Parallelize Agents | `.core/skills/shared/parallelize-agents.md` | All phases — whenever sub-agent delegation is needed |
| Advanced Elicitation | `.core/skills/shared/advanced-elicitation.md` | Any phase — deepen and critique recent output |
| Adversarial Review | `.core/skills/shared/review-adversarial.md` | Any phase — cynical completeness review |
| Standards-Backed Reasoning | `.core/skills/shared/standards-backed-reasoning.md` | Any phase — ground consequential decisions in authoritative sources with honest citation granularity |
| Brainstorming | `.core/skills/shared/brainstorming.md` | Phase 0–1 — facilitated ideation session |
| Distillate Document | `.core/skills/shared/distillate-document.md` | Any phase — LLM-optimized document compression |
| Shard Document | `.core/skills/shared/shard-document.md` | Any phase — split large markdown documents by section |
| Party Mode | `.core/skills/shared/party-mode.md` | Any phase — multi-agent group discussion |
| Design Thinking | `.core/skills/shared/design-thinking.md` | Phase 0–1 — human-centered design session |
| Problem Solving | `.core/skills/shared/problem-solving.md` | Any phase — structured root cause and solution analysis |
| Innovation Strategy | `.core/skills/shared/innovation-strategy.md` | Phase 0 — disruption opportunity and strategy analysis |
| Storytelling | `.core/skills/shared/storytelling.md` | Any phase — narrative development with story frameworks |
| Coach Socratic Lite | `.core/skills/shared/coach-socratic-lite.md` | On-demand learning — question-driven coaching loops |
| Exercise Generator Lite | `.core/skills/shared/exercise-generator-lite.md` | On-demand learning — compact practical exercise generation |
| Feedback Rubric Lite | `.core/skills/shared/feedback-rubric-lite.md` | On-demand learning — rubric-based feedback and improvements |
| Learning Path Lite | `.core/skills/shared/learning-path-lite.md` | On-demand learning — minimal personalized next-step planning |
| TARS Agent Selection Guide | `.core/skills/shared/tars-agent-selection-guide.md` | On-demand learning — select the right TARS agent and compose a request |
| Web Search | `.core/skills/shared/web-search.md` | Phase 1–3 — evidence gathering for domain/market/technical research |

### Language Skills — coding guidelines by language

| Skill | File | Phase |
|---|---|---|
| C# Coding Guidelines | `.core/skills/language/csharp-coding.md` | Phase 5–7 |
| TypeScript/JS Coding Guidelines | `.core/skills/language/typescript-coding.md` | Phase 5–7 |
| C/C++ Coding Guidelines | `.core/skills/language/c-cpp-coding.md` | Phase 5–7 |
| Embedded Firmware Coding | `.core/skills/language/embedded-firmware-coding.md` | Phase 5–7 |
| Python Coding Guidelines | `.core/skills/language/python-coding.md` | Phase 5–7 |

---

## Prompts

### Workflow Prompts — task-oriented entry points

| Prompt | File | Use When |
|---|---|---|
| Product Owner | `.core/prompts/workflow/init-product-owner.md` | Define business case and Feature Brief before UX requirements |
| Feature | `.core/prompts/workflow/init-feature.md` | Start a new UX feature workflow |
| Full Workflow | `.core/prompts/workflow/init-full-workflow.md` | Run the complete product-owner → ux-desk-researcher → ux-requirements-engineer → ux-architect → interaction-designer → gui-designer → ux-writer → usability-qa → documentation-writer chain |
| Analysis | `.core/prompts/workflow/init-analysis.md` | Requirements analysis only — no design |
| Documentation Writer | `.core/prompts/workflow/init-documentation-writer.md` | Write UX documentation and handoff package after a reviewed design |
| Validation | `.core/prompts/workflow/init-validation.md` | Run Usability QA validation on existing or designed UX |

### Meta Prompts — system and AI-level entry points

| Prompt | File | Use When |
|---|---|---|
| Auto | `.core/prompts/meta/init-auto.md` | Auto-classify and route any request to the right workflow |
| System Optimizer | `.core/prompts/meta/init-system-optimizer.md` | Review and improve the `.core/` AI orchestration setup |
| System Evolution | `.core/prompts/meta/init-system-evolution.md` | Evolve, reorganize, and improve the AI system structure |
| Learn and Update | `.core/prompts/meta/init-learn-and-update.md` | After a session — run the maintainer to extract and encode learnings into knowledge files |
| Orchestration | `.core/prompts/meta/init-orchestration.md` | Run a task through the orchestration agent — decision framework, execution planning, monitoring, and adaptation |
| Help | `.core/prompts/meta/init-help.md` | Display the full command reference and workflow entry points |

---

## Routing, Budget, and Navigation Files

| File | Purpose |
|---|---|
| `.core/registry/knowledge-map.md` | Generated first-stop navigation map for low-token repo orientation. Informational only; never satisfies gate or canonical instruction reads. |
| `.core/registry/routing-map.yaml` | Intent classification and default route chain selection. Supports route-level `budgetProfile` overrides. |
| `.core/configs/tars-config.yaml` | Prompt budget profiles and enforcement thresholds (`caveman`, `fast-path`, `standard`, `deep-review`). |
| `.core/instructions/version-control/README.md` | Canonical index for version-control guidance, including SCP contract and skill entry points. |
