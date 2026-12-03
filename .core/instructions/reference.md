# DDUXT Reference

Full reference tables for agents, skills, and prompts. See [copilot-instructions.md](../../.github/copilot-instructions.md) for the DDUXT system overview and DDUXT activation prefix.

All agents follow [Visual Outputs](visual-outputs.md): six roles produce relevant
visuals by default, seven conditionally, and two only exceptionally. Existing
artifact ownership, approval gates and tool authorization remain unchanged.

---

## Agent Roles

| Agent | File | Responsibility |
|---|---|---|
| UX Desk Researcher | `.core/agents/ux-desk-researcher.agent.md` | Secondary research and evidence synthesis |
| UX Data Analyst | `.core/agents/ux-data-analyst.agent.md` | Conditional quantitative data-quality assessment, reproducible analysis, and findings alongside desk research |
| Design System Author | `.core/agents/design-system-author.agent.md` | Product `DESIGN.md`: design tokens and usage rationale from authorized sources, with contrast checks and linting |
| UX Persona Builder | `.core/agents/ux-persona-builder.agent.md` | Evidence-traceable virtual personas from authorized research files and walkthrough briefs for Usability QA |
| UX Research Synthesizer | `.core/agents/ux-research-synthesizer.agent.md` | Skippable integrated synthesis of user-collected primary insights with desk research and analytics |
| UX Requirements Engineer | `.core/agents/ux-requirements-engineer.agent.md` | Phase 0 Feature Brief with the user; testable UX requirements and acceptance criteria |
| UX Architect | `.core/agents/ux-architect.agent.md` | Information architecture, navigation, and high-level user flows; never journey maps |
| Interaction Designer | `.core/agents/interaction-designer.agent.md` | States, transitions, feedback, and recovery behavior |
| Figma-GUI Designer | `.core/agents/figma-gui-designer.agent.md` | Visual design, components, tokens, design-system conformance |
| UX Writer | `.core/agents/ux-writer.agent.md` | Microcopy, terminology, tone of voice, content consistency |
| Usability QA | `.core/agents/usability-qa.agent.md` | Usability, accessibility, and design-system conformance validation |
| Documentation Writer | `.core/agents/documentation-writer.agent.md` | UX design documentation and engineering handoff package |
| DDUXT Knowledge Maintainer | `.core/agents/maintainer.agent.md` | Extract lessons from DDUXT sessions and update knowledge files |
| DDUXT Prompt Specialist | `.core/agents/prompt-writer.agent.md` | Transform UX requests into structured DDUXT workflow prompts |
| DDUXT Learning Coach | `.core/agents/learning.agent.md` | Standalone AI and Agentic AI coaching, exercises, and DDUXT UX-workflow enablement |
| DDUXT System Optimizer | `.core/agents/agent-system-optimizer.agent.md` | Review and improve the DDUXT UX-orchestration system |
| DDUXT Workflow Coordinator | `.core/agents/orchestration.agent.md` | Coordinate DDUXT UX workflows — planning, agent selection, monitoring, and adaptation |

---

## Skills

### UX Skills — invoked at specific UX workflow phases

| Skill | File | Phase |
|---|---|---|
| Plan UX Desk Research | `.core/skills/ux/plan-ux-desk-research.md` | Phase 1 — research questions, strategy, source-quality criteria |
| Synthesize UX Research | `.core/skills/ux/synthesize-ux-research.md` | Phase 1 — themes, implications, opportunity areas |
| Assess UX Data Quality | `.core/skills/ux/assess-ux-data-quality.md` | Phase 1 parallel — availability, permissions, measurement fitness |
| Analyze UX Data | `.core/skills/ux/analyze-ux-data.md` | Phase 1 parallel — reproducible quantitative analysis |
| Report UX Data Findings | `.core/skills/ux/report-ux-data-findings.md` | Phase 1 parallel — charts, provenance, uncertainty and handoff |
| Prepare Qualitative Insights | `.core/skills/ux/prepare-qualitative-insights.md` | Phase 1 synthesis — input inventory, permission, anonymized coding units |
| Synthesize Research Insights | `.core/skills/ux/synthesize-research-insights.md` | Phase 1 synthesis — themes, triangulated insights, contradictions, confidence |
| Create UX Brief | `.core/skills/ux/create-ux-brief.md` | Phase 1 — UX Brief supplement to the Feature Brief |
| Elicit UX Requirements | `.core/skills/ux/elicit-ux-requirements.md` | Phase 2 — testable UX requirements |
| Define UX Acceptance Criteria | `.core/skills/ux/define-ux-acceptance-criteria.md` | Phase 2 — observable verification criteria |
| Assess UX Scope | `.core/skills/ux/assess-ux-scope.md` | Cross-phase — experience impact and specialist selection |
| Design Information Architecture | `.core/skills/ux/design-information-architecture.md` | Phase 3 — hierarchy, terminology, findability |
| Model User Flows (legacy skill ID: model-user-journeys) | `.core/skills/ux/model-user-journeys.md` | Phases 3–4 — high-level/detailed flows, entry/exit and recovery; never journey maps |
| Model UI States and Transitions | `.core/skills/ux/model-ui-states-and-transitions.md` | Phase 4 — states, feedback, cancel/retry/undo |
| Resolve Design System Context | `.core/skills/ux/resolve-design-system-context.md` | Phase 5 — authoritative component/token/pattern source |
| Apply Design System Patterns | `.core/skills/ux/apply-design-system-patterns.md` | Phase 5 — apply confirmed components/tokens/patterns |
| Annotate Figma Accessibility | `.core/skills/ux/annotate-figma-accessibility.md` | Phase 5 — design-time WCAG 2.2 checks; names, ARIA, roles, structure, focus as Figma annotations |
| Apply Platform Conventions | `.core/skills/ux/apply-platform-conventions.md` | Phase 4–6 — native desktop/mobile conventions, offline/sync, OS permissions, native assistive technology, platform matrix |
| Validate Design System Conformance | `.core/skills/ux/validate-design-system-conformance.md` | Phase 5–6 — conformance review against approved exceptions |
| Review Accessibility | `.core/skills/ux/review-accessibility.md` | Cross-phase — accessibility needs, evidence, and conformance |
| Manage UX Traceability | `.core/skills/ux/manage-ux-traceability.md` | Cross-phase — evidence-to-requirement-to-design-to-test traceability |

### Workflow Skills — UX-delivery skills, all actively wired into the UX agent chain

| Skill | File | Status |
|---|---|---|
| Create Feature Brief | `.core/skills/workflow/create-feature-brief.md` | Active — Phase 0, UX Requirements Engineer |
| Domain Research | `.core/skills/workflow/domain-research.md` | Active — Phase 1, UX Desk Researcher |
| Market Research | `.core/skills/workflow/market-research.md` | Active — Phase 1, UX Desk Researcher |
| Technical Research | `.core/skills/workflow/technical-research.md` | Active — Phase 1, UX Desk Researcher |
| Document Project | `.core/skills/workflow/document-project.md` | Active — Phase 7, Documentation Writer |
| Write Documentation | `.core/skills/workflow/write-documentation.md` | Active — Phase 7, Documentation Writer |
| Generate Diagrams | `.core/skills/workflow/generate-diagrams.md` | Active — Phases 3–5, 7, UX Architect / Interaction Designer / Figma-GUI Designer / Documentation Writer; Mermaid or authorized editable canvas, with rendered inspection |
| Write UX Content | `.core/skills/ux/write-ux-content.md` | Active — primary UX Writer procedure across modalities |
| Review Prose | `.core/skills/workflow/review-prose.md` | Active — optional copy-editing, not the UX writing procedure |
| Edge Case Review | `.core/skills/workflow/edge-case-review.md` | Active — Phase 6, Usability QA |
| Traceability Matrix | `.core/skills/workflow/traceability-matrix.md` | Active — Phase 6, Usability QA |
| Maintain Knowledge | `.core/skills/workflow/maintain-knowledge.md` | Active — Post-session, DDUXT Knowledge Maintainer |
| Check Implementation Readiness | `.core/skills/workflow/check-implementation-readiness.md` | On-demand — `DDUXT readiness check`, UX Architect (Phase 3→4 gate) |
| Generate Project Context | `.core/skills/workflow/generate-project-context.md` | On-demand — `DDUXT project context`, UX Architect (after architecture approval) |
| Design Test Plan | `.core/skills/workflow/design-test-plan.md` | On-demand — `DDUXT test plan`, Usability QA (Phase 6) |
| Write ADR | `.core/skills/workflow/write-adr.md` | On-demand, Documentation Writer (architecture decisions worth recording) |
| Review Structure | `.core/skills/workflow/review-structure.md` | On-demand, Documentation Writer (optional structural editing pass) |
| Correct Course | `.core/skills/workflow/correct-course.md` | On-demand — `DDUXT correct course`, Workflow Coordinator (significant mid-flight change) |
| Security Review | `.core/skills/workflow/security-review.md` | On-demand — `DDUXT security review`, Usability QA (input-handling / safety-critical surfaces) |

Generic software-delivery skills with no UX relevance (coding languages, PRD/solution-design/implementation/testing/code-review skills, CI quality gates, and DevOps/debugging/benchmark operational skills) are outside DDUXT's UX-specialized scope — see `.core/registry/dependencies.yaml` for the authoritative current skill set.

### Pre-Execution Skills — invoked by the DDUXT Prompt Specialist

| Skill | File | Phase |
|---|---|---|
| Prompt Analysis | `.core/skills/pre-execution/prompt-analysis.md` | Pre-execution |
| Prompt Structuring | `.core/skills/pre-execution/prompt-structuring.md` | Pre-execution |
| Agent Orchestration | `.core/skills/pre-execution/agent-orchestration.md` | Pre-execution — DDUXT Prompt Specialist |

### Operational Skills — repository and version-control lifecycle management

| Skill | File | Status |
|---|---|---|
| Manage Repository Registry | `.core/skills/operational/manage-repository-registry.md` | Active — `DDUXT repository ...` commands, Workflow Coordinator / Prompt Specialist |
| Version Control SCP | `.core/skills/operational/version-control-scp.md` | Active — `DDUXT scp` commands, Workflow Coordinator (git write-safety contract) |
| Reconstruct System | `.core/skills/operational/reconstruct-system.md` | Active — UX Architect / Usability QA / Knowledge Maintainer |
| Third-Party License Intake | `.core/skills/operational/third-party-license-intake.md` | Active — Workflow Coordinator / Knowledge Maintainer |

### System Skills — DDUXT system management (used by the DDUXT System Optimizer and Knowledge Maintainer)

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
| Brainstorming | `.core/skills/shared/brainstorming.md` | Phase 1–3 — facilitated ideation session |
| Distillate Document | `.core/skills/shared/distillate-document.md` | Any phase — LLM-optimized document compression |
| Shard Document | `.core/skills/shared/shard-document.md` | Any phase — split large markdown documents by section |
| Party Mode | `.core/skills/shared/party-mode.md` | Any phase — multi-agent group discussion |
| Design Thinking | `.core/skills/shared/design-thinking.md` | Phase 1–3 — human-centered design session |
| Problem Solving | `.core/skills/shared/problem-solving.md` | Any phase — structured root cause and solution analysis |
| Innovation Strategy | `.core/skills/shared/innovation-strategy.md` | Phase 1–3 — disruption opportunity and strategy analysis |
| Storytelling | `.core/skills/shared/storytelling.md` | Any phase — narrative development with story frameworks |
| Coach Socratic Lite | `.core/skills/shared/coach-socratic-lite.md` | On-demand learning — question-driven coaching loops |
| Exercise Generator Lite | `.core/skills/shared/exercise-generator-lite.md` | On-demand learning — compact practical exercise generation |
| Feedback Rubric Lite | `.core/skills/shared/feedback-rubric-lite.md` | On-demand learning — rubric-based feedback and improvements |
| Learning Path Lite | `.core/skills/shared/learning-path-lite.md` | On-demand learning — minimal personalized next-step planning |
| DDUXT Agent Selection Guide | `.core/skills/shared/dduxt-agent-selection-guide.md` | On-demand learning — select the right DDUXT agent and compose a request |
| Web Search | `.core/skills/shared/web-search.md` | Phase 1–3 — evidence gathering for domain/market/technical research |

---

## Prompts

### Workflow Prompts — task-oriented entry points

| Prompt | File | Use When |
|---|---|---|
| Feature | `.core/prompts/workflow/init-feature.md` | Start a new UX feature workflow |
| Full Workflow | `.core/prompts/workflow/init-full-workflow.md` | Run ux-requirements-engineer (Feature Brief) → [ux-desk-researcher + conditional ux-data-analyst] → skippable ux-research-synthesizer → ux-requirements-engineer → ux-architect → interaction-designer → figma-gui-designer → ux-writer → usability-qa → documentation-writer, with the Phase 1 research join |
| Analysis | `.core/prompts/workflow/init-analysis.md` | Requirements analysis only — no design |
| Documentation Writer | `.core/prompts/workflow/init-documentation-writer.md` | Write UX documentation and handoff package after a reviewed design |
| Validation | `.core/prompts/workflow/init-validation.md` | Run Usability QA validation on existing or designed UX |

### Meta Prompts — system and AI-level entry points

| Prompt | File | Use When |
|---|---|---|
| Auto | `.core/prompts/meta/init-auto.md` | Auto-classify and route any request to the right workflow |
| DDUXT System Optimizer | `.core/prompts/meta/init-system-optimizer.md` | Review and improve the DDUXT `.core/` UX-orchestration setup |
| System Evolution | `.core/prompts/meta/init-system-evolution.md` | Evolve, reorganize, and improve the AI system structure |
| Learn and Update | `.core/prompts/meta/init-learn-and-update.md` | After a session — run the maintainer to extract and encode learnings into knowledge files |
| DDUXT Workflow Coordinator | `.core/prompts/meta/init-orchestration.md` | Run a UX task through the workflow coordinator — decision framework, execution planning, monitoring, and adaptation |
| Help | `.core/prompts/meta/init-help.md` | Display the full command reference and workflow entry points |

---

## Routing, Budget, and Navigation Files

| File | Purpose |
|---|---|
| `.core/registry/knowledge-map.md` | Generated first-stop navigation map for low-token repo orientation. Informational only; never satisfies gate or canonical instruction reads. |
| `.core/registry/routing-map.yaml` | Intent classification and default route chain selection. Supports route-level `budgetProfile` overrides. |
| `.core/configs/dduxt-config.yaml` | Prompt budget profiles and enforcement thresholds (`caveman`, `fast-path`, `standard`, `deep-review`). |
| `.core/instructions/version-control/README.md` | Canonical index for version-control guidance, including SCP contract and skill entry points. |
