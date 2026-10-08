# Skill: Parallelize Agents

## Purpose

Provide a consistent framework for the Orchestration agent (and other agents) to split work across sub-agents. The goal is maximum parallelism with zero conflicts, clear delegation contracts, and a single coherent output for the user.

---

## When to Use

Use this skill when:
- A task has N independent work units that can proceed simultaneously (e.g., N modules to analyze, N diagrams to generate, N test files to write).
- An orchestrator needs to delegate sub-tasks to worker agents.
- The estimated sequential execution time exceeds what a single agent pass should handle.

Do not use this skill when:
- Work units have hard dependencies (B depends on A finishing first) — run sequentially.
- The task is small enough for one agent in a single pass.
- The active domain has safety-critical surfaces (defined in `.core/instructions/domain-glossary/<domain>/safety.md`) and the task touches those surfaces — in those cases, prefer sequential execution with explicit human checkpoints (see Guardrail E below). Skip if `domain: none`.

---

## Core Principles

1. **Maximize parallelism at work-unit boundaries.** A work unit is any independent, self-contained atomic task. Identify them during a triage/inventory pass before launching sub-agents.
2. **Fail-safe consolidation.** Always have a consolidation step. If conflicts are detected, the main agent resolves them — sub-agents are pure workers.
3. **Context minimization.** Each sub-agent receives only the context it needs. Do not send the entire repository context to every sub-agent.
4. **Single-pass reporting.** Sub-agents return structured data. The main agent consolidates into one coherent narrative. The user sees one integrated report, not N separate ones.

---

## Parallelization Patterns

### Pattern A — Horizontal (Most Common)

**Use for:** Structure analysis, module inventory, test generation per file, diagram generation, component design.

**Work units:** Each module, component, file, or requirement section.

```
Inventory pass (main agent)
  --> identify N independent work units
  --> launch sub-agent-i per work-unit-i (parallel)
  --> each sub-agent: process(work-unit-i)
  --> consolidate all results (main agent)
```

### Pattern B — Vertical (Layer-Based)

**Use for:** Multi-pass analyses where passes are independent across layers.

**Work units:** Each independent analysis pass/layer.

```
Triage pass (main agent)
  --> identify independent passes
  --> launch sub-agent per pass (parallel)
  --> final passes that depend on intermediate results (sequential after)
  --> consolidate
```

### Pattern C — Cross-Cutting (Validation)

**Use for:** Validation across multiple independent dimensions (e.g., impact/consistency/quality/traceability).

**Work units:** Each validation dimension.

```
Setup (main agent — gather all artefacts)
  --> launch sub-agent per validation dimension (parallel)
  --> consolidate issues, de-duplicate, rank by severity
```

---

## Sub-Agent Delegation Contract

### What a Sub-Agent Receives

Every sub-agent invocation must specify:

```yaml
work_unit_id: "module-A | component-1 | file-X"
task_type: "analyze | design | validate | generate | test"
context:
  scope: "This file/module/component only — do not read outside this scope"
  required_files:
    - path/to/file1
    - path/to/file2
  constraints: "List of known constraints for this unit"
  reference_context: "Minimal shared context (e.g., domain model summary)"
instructions: "Specific task with clear success criteria"
output_schema:
  structure: "Markdown table | JSON | Bullet list"
  required_fields:
    - field1
    - field2
  consolidation_method: "How the main agent will merge this with other units"
```

### What a Sub-Agent Returns

```yaml
work_unit_id: "module-A"
status: "success | error | timeout"
structured_result:
  summary: "Brief summary of findings"
  details: "Structured data (table, list, or markdown section)"
conflicts_detected:
  - "conflict-1"
issues:
  - "issue-1"
```

---

## Consolidation Strategies

### Strategy 1 — Union (No Conflicts Expected)

Use when sub-agents work on completely independent units with no overlap.

1. Collect all sub-agent results.
2. Merge into a single output table/list/section.
3. If any sub-agent raised a conflict flag → main agent resolves before publishing.

### Strategy 2 — Conflict Detection and Resolution

Use when sub-agents might detect overlapping issues.

1. Collect all sub-agent results.
2. Identify conflicting findings (main agent reviews manually).
3. De-duplicate or flag for user review.
4. Return consolidated set with conflict notes.

### Strategy 3 — Hierarchical Merge

Use when results have a natural priority ordering.

1. Collect all sub-agent results.
2. Rank by priority/severity: Critical → High → Medium → Low.
3. Merge into hierarchical output with traceability to source work unit.

---

## Guardrails

### Guardrail A — Scope Isolation

Sub-agents MUST NOT:
- Modify files outside their assigned scope.
- Make decisions that affect other work units.
- Call other sub-agents (only the main agent orchestrates).
- Assume information about unassigned components.

Enforcement: Include an explicit scope statement in every sub-agent prompt. Sub-agents return results; the main agent writes files.

### Guardrail B — Idempotency

Running a sub-agent twice on the same input must produce the same structured result (content may be reordered, but must be equivalent).

### Guardrail C — Timeouts

| Parallelization Type | Timeout Per Unit |
|---|---|
| Horizontal (modules/components) | 5 min per unit |
| Vertical (analysis passes) | 5 min per pass |
| Cross-cutting (validation) | 3 min per dimension |

If a sub-agent times out → main agent retries with simplified scope or aborts and reports to user.

### Guardrail D — Traceability

Every finding, change, or issue MUST be traceable back to:
- The sub-agent that reported it.
- The work unit it applies to.
- The specific file/line/requirement/component.

Sub-agent results MUST include `work_unit_id` and source references. The main agent preserves traceability in consolidated output.

### Guardrail E — Safety-Critical Sequential Fallback

When a task touches any surface identified as safety-critical in the active domain's `safety.md`, do **not** parallelize — execute sequentially with explicit human checkpoints between steps. Skip this guardrail if `domain: none`.

Log the reason for sequential execution in the audit log.

---

## Integration with TARS-UX agents

| TARS-UX Agent | When to invoke this skill |
|---|---|
| `TARS-UX \| Orchestration` | Whenever a task is decomposed into 3+ parallel sub-tasks |
| `TARS-UX \| UX Architect` | When design-information-architecture covers multiple independent components |
| `TARS-UX \| Usability QA` | When validating multiple flows or components simultaneously |
| `TARS-UX \| Figma-GUI Designer` | When designing multiple independent screens/components in one pass |

## Figma-GUI Designer / Usability QA Squad Model (Execution Mode)

For iteration-1 Figma-GUI Designer + Usability QA parallelism, squad size is capped by Execution Mode (`.core/configs/execution-mode.config.md`): 0 sequential, 1=3+3, 2=5+5, 3=10+10. Caps are not targets: actual size = min(cap, architecture-allowed disjoint units). The first Figma-GUI Designer is always the Integrator and the first Usability QA is always the Consolidator; both run on the main thread after worker fan-out. Force mode 0 for CLI and safety-critical surfaces.

The Orchestration agent is the primary consumer. Other agents may use this skill when they self-orchestrate sub-agent delegation.

---

### Guardrail F — Sub-Agent Context Isolation

When the platform spawns a sub-agent via the `task` tool, the platform automatically reinjects `copilot-instructions.md` into the sub-agent's context window. Sub-agent prompts must therefore **not** re-include or paraphrase content already in `copilot-instructions.md`.

Specifically, sub-agent prompts must **not** contain:
- The full routing table or God Mode spec (already injected by platform).
- The Welcome Message template (already injected by platform).
- CLI Mode behavioral rules (already injected by platform).
- Copies of agent `.agent.md` file contents — load them via the agent mode selector instead.

Sub-agent prompts **should** contain only:
- The specific work unit and its scope.
- References to relevant skill files to load (by path).
- Any data or file paths the sub-agent needs that aren't in the system prompt.

Violating this guardrail amplifies system-prompt overhead by the number of sub-agents spawned and can exhaust context limits on complex workflows.
