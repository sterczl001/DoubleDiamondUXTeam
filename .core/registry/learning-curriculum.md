# Learning Paths — TARS-UX Learning Coach

This file defines structured learning curricula available through `TARS-UX learning` commands.

---

## Path 1: TARS-UX Agent Selection (Beginner) — 15 min

**Target:** Understand the 15 agents and pick the right one for your task.

### Lesson 1.1: The 15 Agents Overview (5 min)
- **Content:** Quick intro to agent categories (workflow, operational, standalone)
- **Exercise:** Categorize 3 sample agents from description
- **Success:** User identifies agent purpose from description with 70%+ accuracy

### Lesson 1.2: Agent Selection Decision Tree (7 min)
- **Content:** Socratic guide: "Is this ideation or implementation? Is it delivery or enablement?"
- **Exercise:** Route 3 sample tasks to correct agent (e.g., "I need an information architecture" → UX Architect)
- **Success:** User routes 2/3 tasks correctly

### Assessment: Consolidation (3 min)
- **Question:** "What agent would you ask to design a new feature?"
- **Rubric:** Correct agent + reasoning

---

## Path 2: Prompt Engineering for Agents (Intermediate) — 30 min

**Target:** Write clear, agent-compatible requests that actually work.

### Lesson 2.1: Prompt Structure Fundamentals (10 min)
- **Content:** The 3 essentials: Context + Task + Format
- **Exercise:** Fix a broken prompt ("fix this code" vs "Function Y crashes on input Z. Fix with minimal changes.")
- **Success:** User writes prompts with all 3 elements

### Lesson 2.2: Context for Your Agent (12 min)
- **Content:** What each agent needs (Figma-GUI Designer: approved interaction spec + design-system context; UX Architect: goals + constraints)
- **Exercise:** Rewrite 2 prompts with agent-specific context
- **Success:** User includes required context details

### Lesson 2.3: Iterative Improvement (8 min)
- **Content:** When an agent output misses the mark, clarify or reroute
- **Exercise:** Given weak output, write a follow-up that fixes it
- **Success:** User's follow-up adds 2+ clarifying constraints

---

## Path 3: Agentic Reasoning Patterns (Advanced) — 60 min

**Target:** Chain agents effectively; think in workflows; deliver gate-compliant solutions.

### Lesson 3.1: Workflow Phases & Gates (15 min)
- **Content:** The 8 TARS-UX phases, Draft Gates, Phase Entry Gates — where they block, why they matter
- **Exercise:** Map a feature through phases; identify which gates apply
- **Success:** User names 2+ gate types + explains when they apply

### Lesson 3.2: Multi-Agent Orchestration (15 min)
- **Content:** When to use the TARS-UX Workflow Coordinator vs. route manually; dependencies matter
- **Exercise:** "Complex feature: orchestrate or route?" Justify your choice with 2+ factors
- **Success:** User can distinguish by complexity/risk

### Lesson 3.3: Parallel vs. Sequential Workflow (15 min)
- **Content:** Which agents run in parallel (Interaction Designer + UX Writer); which must sequence (UX Requirements Engineer → UX Architect → Interaction Designer → Figma-GUI Designer)
- **Exercise:** Build execution order for 5-agent workflow
- **Success:** User correctly sequences 70%+ of dependencies

### Lesson 3.4: Handoff Artifacts & Session Context (10 min)
- **Content:** How agents pass work (distillates, state preservation)
- **Exercise:** Write a distillate that hands off from UX Architecture → Interaction Design
- **Success:** Distillate has all info next agent needs

### Lesson 3.5: Cost & Token Budgets (5 min)
- **Content:** Token constraints, compact vs. standard mode
- **Exercise:** Estimate token cost for a workflow
- **Success:** Within ±20% accuracy

---

## Quick-Win Sessions (10 min)

Use `TARS-UX learning quick` to get bite-sized coaching:

- **QW-1: Immediate Agent Selection** → "You're blocked. Which agent should you ask?"
- **QW-2: Prompt Clarity Check** → "Is your prompt clear? Let's iterate."
- **QW-3: Gate Confidence** → "Do you understand where you are in the workflow?"
- **QW-4: Output Quality** → "Did the agent's output meet your criteria?"

---

## Entry Points

| Command | Path | Time | Use When |
|---------|------|------|----------|
| `TARS-UX learning` | Self-select or all paths | Variable | First time, curious, "where do I start?" |
| `TARS-UX learning quick` | Quick-win session | 10 min | Stuck, need fast coaching, before deadline |
| `TARS-UX learning path` | Continue current path | Variable | Resumed from previous session |
| `TARS-UX learning reset` | Clear session, start fresh | 5 min | Confused, want to start over |

---

## Success Metrics

Each path tracks:
- **Completion %:** Lessons finished / total lessons
- **Exercise scores:** Average rubric score across all exercises
- **Confidence trend:** Self-assessed confidence (0-10) at start and end
- **Time invested:** Actual vs. estimated

Example: "You've completed Path 1 with 85% average exercise score. Confidence improved 4→8/10. Ready for Path 2?"

---

## Continuation Strategy

After completing a path, the TARS-UX Learning Coach recommends:
- **Path 1 completers:** "Try Path 2 (Prompt Engineering)" or "Apply your knowledge with: `TARS-UX <feature-idea>`"
- **Path 2 completers:** "Advance to Path 3 (Agentic Reasoning)" or "Use your new skills with: `TARS-UX developer`"
- **Path 3 completers:** "You're ready for complex workflows. Try: `TARS-UX orchestration <your-scenario>`"

---

## Maintenance Protocol

This section documents lifecycle management for the curriculum.

### Validation & Health Checks

- **File existence check:** Validated in `tools/validate-system-health.ps1` (required for system health pass)
- **Cross-references:** Knowledge map includes curriculum reference; help prompt links learning commands to this file
- **Time-estimate accuracy:** Monitor user completion times quarterly; flag paths where avg > estimate by >20%

### Review Cadence

| Trigger | Frequency | Action |
|---------|-----------|--------|
| New agent added to TARS-UX | Per agent | Review if new agent affects agent-selection lesson (Path 1) |
| TARS-UX workflow phase changes | Per major version | Update workflow lessons (Path 3.1) with new phase details |
| Skills added/removed | Per quarter | Audit skill references; update if applicable |
| User feedback collected | Per 100 learners | Adjust success metrics, add/remove exercises if <50% pass rubric |
| Scheduled review | Annual (Q2/Q3) | Full curriculum audit; update time estimates; validate continuation paths |

### Last Validated

- **Date:** 2026-06-27
- **Version:** v2.9.0
- **Validator:** System Coherence Review
- **Next review due:** Q2 2027 (or after new agent is added)

### Versioning

- Breaking changes to curriculum (e.g., moving a path, removing a lesson) must increment the TARS-UX Learning Coach version
- Minor updates (exercise refinement, time-estimate adjustment) do not require version bump
- All breaking changes are tracked in `CHANGELOG.md` under the TARS-UX Learning Coach entry
