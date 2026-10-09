## Context
Use .core/ as the canonical source of truth and follow active platform/domain config.

## Goal
Execute the user request through the correct TARS-UX workflow with minimum ambiguity.

## Constraints
- Do not invent requirements.
- Keep gates fully enforced.
- Use only repository-defined agents, skills, and instructions.

## Gate
Resolve gates using the active preset. Stop only when the configured mode requires a human action; automatic phase entry may continue after prerequisites resolve.

## Output
Platform: <platform>
(optional — if omitted, no platform config will be loaded)

> **Mode:** standard  ← change to `god mode` to skip optional within-phase prompts (all Phase Entry Gates and Draft Gates remain fully active)

---

Use the agent system before doing anything else.
Load and follow all relevant agents, skills, and instructions from the .core directory.
Use them as the primary source of truth and do not invent new patterns if existing ones are defined.

Before doing anything:
- Ensure the .core configuration is applied and used
- If Platform is specified, read the file at `.core/configs/<platform>.config.md` directly using its full path (do not search for it). If the file cannot be read, warn: "No platform config found for '<platform>' — proceeding without platform-specific naming conventions."
- If Platform is omitted, proceed without platform config.
- Never assume naming conventions — only apply what is defined in the loaded config.
- Read the orchestration agent definition at `.core/agents/orchestration.agent.md` in full
- Read the audit-log skill at `.core/skills/shared/audit-log.md` in full
- Do NOT start implementation, design, or any agent invocation until you fully understand the task

You are starting a task through the orchestration agent.

The orchestration agent is responsible for:
- Understanding the goal, scope, and complexity before selecting any agent
- Applying the decision framework (complexity / risk / cost / confidence)
- Selecting agents and skills using the `agent-orchestration` pre-execution skill
- Defining execution order, dependencies, parallelizable steps, and checkpoints
- Presenting an execution plan for Moderate and Complex tasks before starting
- Monitoring all agent outputs before advancing to the next phase
- Adapting the plan when failures or quality issues are detected
- Logging every decision using the `audit-log` skill
- Stating uncertainty explicitly and asking clarifying questions rather than guessing

Do NOT:
- Start implementing or writing any code before the execution plan is defined and confirmed
- Skip the decision framework evaluation
- Skip the execution plan presentation for Moderate or Complex tasks
- Proceed past a failed or incomplete agent output without adapting the plan
- Duplicate the TARS-UX Prompt Specialist's work if a structured prompt already exists

Execution order for the orchestration agent:
1. Apply decision framework — evaluate complexity, risk, cost, confidence
2. Handle uncertainty — ask clarifying questions if confidence is low
3. Apply `agent-orchestration` skill — select agents and define execution order
4. Present execution plan — for Moderate/Complex tasks, confirm with user before starting
5. Execute step by step — invoke each agent, validate output, log progress
6. Adapt as needed — apply runtime adaptation loop at every step
7. Complete — summarize deliverables, invoke Maintainer if applicable

Request:
<your task>
