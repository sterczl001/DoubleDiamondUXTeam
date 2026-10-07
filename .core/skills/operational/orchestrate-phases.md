# Orchestrate Phases

## Purpose

Shared orchestration logic for executing TARS workflow phases in sequence. Used by both the Orchestration agent (standard workflow) and the Benchmark agent (with telemetry wrappers).

This is the **single source of truth** for phase order, agent invocation, gate behavior, and context passing. Both orchestration and benchmarking reference this skill to ensure consistency.

---

## Responsibilities

1. **Define phase sequence** — Order: Analyst → Architect → Developer → QA → Documentation Writer
2. **Map phases to agents** — Each phase name to its executing agent
3. **Define context flow** — What artifacts/context pass between phases
4. **Define gate behavior** — Draft Gate + Phase Entry Gate for each phase
5. **Return phase execution spec** — For callers (Orchestration agent, Benchmark agent) to invoke

---

## Inputs

| Input | Type | Required | Description |
|-------|------|----------|-------------|
| `demo_prompt` | string | Yes | The prompt content to execute |
| `prompt_output_dir` | string | Yes | Declared output location from prompt (e.g., `snake/`) |
| `demo_mode` | bool | No | If true, auto-approve gates (default: false) |

---

## Outputs

| Output | Type | Description |
|--------|------|-------------|
| `phases` | list | List of phase definitions with agent name, inputs, outputs, gate rules |
| `phase_count` | int | Total number of phases (5 for standard workflow) |
| `execution_order` | list | Ordered list of phase names for execution |

---

## Phase Definitions

Each phase specifies:
- **agent_name** — Which agent executes this phase
- **phase_name** — Human-readable phase name
- **input_context** — What artifacts/context the agent needs (from prior phase)
- **output_location** — Where this phase writes artifacts
- **gates** — Draft Gate + Phase Entry Gate configuration

### Phase 1: Requirements (Analyst)

```yaml
phase_name: "Requirements"
agent_name: "analyst"
sequence: 1
input_context:
  - demo_prompt: "The raw feature request from the demo prompt"
output_locations:
  - docs/prd/
gates:
  draft_gate: required
  phase_entry_gate: required
  demo_auto_approve: "(DEMO MODE - AUTO-APPROVE GATES ON PASS ONLY. On FAIL with blocker: route back to prior agent for rework.)"
```

### Phase 2: Design (Architect)

```yaml
phase_name: "Design"
agent_name: "architect"
sequence: 2
input_context:
  - prd_distillate: "From docs/prd/ (previous phase output)"
output_locations:
  - docs/design/
gates:
  draft_gate: required
  phase_entry_gate: required
  demo_auto_approve: "(DEMO MODE - AUTO-APPROVE GATES ON PASS ONLY. On FAIL with blocker: route back to prior agent for rework.)"
```

### Phase 3: Implementation (Developer)

```yaml
phase_name: "Implementation"
agent_name: "developer"
sequence: 3
input_context:
  - design_distillate: "From docs/design/ (previous phase output)"
output_locations:
  - <prompt_output_dir>  # e.g., snake/, Dashboard/
  - docs/code/ (optional)
telemetry:
  lane_events:
    enabled: true
    lane_role: developer
    requirement: "Emit lane_start/lane_end for each implementation lane when fan-out is used"
gates:
  draft_gate: required
  phase_entry_gate: required
  demo_auto_approve: "(DEMO MODE - AUTO-APPROVE GATES ON PASS ONLY. On FAIL with blocker: route back to prior agent for rework.)"
```

### Phase 4: Testing (QA)

```yaml
phase_name: "Testing"
agent_name: "qa"
sequence: 4
input_context:
  - implementation: "From prompt_output_dir (previous phase output)"
  - design: "From docs/design/"
output_locations:
  - docs/
telemetry:
  lane_events:
    enabled: true
    lane_role: qa
    requirement: "Emit lane_start/lane_end for each QA lane when fan-out is used"
gates:
  draft_gate: required
  phase_entry_gate: required
  demo_auto_approve: "(DEMO MODE - AUTO-APPROVE GATES ON PASS ONLY. On FAIL with blocker: route back to prior agent for rework.)"
```

### Phase 5: Documentation (Documentation Writer)

```yaml
phase_name: "Documentation"
agent_name: "documentation-writer"
sequence: 5
input_context:
  - all_prior_artifacts: "PRD, design, implementation, tests"
output_locations:
  - docs/features/
gates:
  draft_gate: required
  phase_entry_gate: false  # Final phase - no entry gate needed
  demo_auto_approve: "(DEMO MODE - AUTO-APPROVE GATES ON PASS ONLY. On FAIL with blocker: route back to prior agent for rework.)"
```

---

## Canonical Phase Index and Range Resolution (Benchmark-Only)

This section is the single source of truth for translating a phase name into a comparable position and for resolving a benchmark execution window. **Only the Benchmark agent uses range resolution.** The standard Orchestration agent always executes the full sequence and ignores this section.

### Canonical Phase Index

| index | canonical_name | agent | aliases (case-insensitive) |
|---|---|---|---|
| 1 | Requirements | analyst | requirements, req, prd |
| 2 | Design | architect | design, architecture, arch |
| 3 | Implementation | developer | implementation, impl, dev, code |
| 4 | Testing | qa | testing, test, qa |
| 5 | Documentation | documentation-writer | documentation, docs, doc |

Invariants:
- `index` is contiguous `1..N` and matches the phase sequence above (N = 5).
- Aliases are unique across all phases; a name that matches no canonical name or alias is invalid.

### `resolve_phase(name) → index`

```
function resolve_phase(name):
    key = trim(lowercase(name))
    for row in CANONICAL_PHASE_INDEX:
        if key == lowercase(row.canonical_name) or key in row.aliases:
            return row.index
    raise Invalid("unknown phase name: '<name>'")   # fail-fast, no report
```

### `resolve_execution_window(range_input) → {start_index, end_index, source}`

`range_input` is built with precedence **CLI args > benchmark.yaml (start_phase/end_phase) > default full**.

```
function resolve_execution_window(range_input):
    # Mutual exclusivity: --phase cannot combine with --from/--to
    if range_input.phase is set and (range_input.from is set or range_input.to is set):
        raise Invalid("--phase is mutually exclusive with --from/--to")

    # Single-phase shorthand
    if range_input.phase is set:
        idx = resolve_phase(range_input.phase)
        return { start_index: idx, end_index: idx, source: range_input.source }

    # start
    if range_input.from is set:
        start_index = resolve_phase(range_input.from)
    else:
        start_index = 1

    # end ("end" keyword → last phase N)
    if range_input.to is set:
        end_index = N if lowercase(range_input.to) == "end" else resolve_phase(range_input.to)
    else:
        end_index = N   # implicit --to end when only --from given

    if not (1 <= start_index <= end_index <= N):
        raise Invalid("inverted or out-of-bounds range: start=<start_index> end=<end_index>")

    return { start_index, end_index, source: range_input.source }
```

### `phases_before(start_index) → [phase]`

Returns every canonical phase with `index < start_index`. Used by the Benchmark agent's seed resolution to require an accepted upstream artifact for each phase that is skipped-as-seeded.

```
function phases_before(start_index):
    return [ row for row in CANONICAL_PHASE_INDEX if row.index < start_index ]
```

**Default (full run):** When `range_input` is empty, `resolve_execution_window` returns `{1, N, "default-full"}` and `phases_before(1)` is empty — identical to today's behavior (backward compatible).

---

## Usage Pattern

### For Orchestration Agent (standard workflow)

```
phases = orchestrate_phases(demo_prompt, prompt_output_dir, demo_mode=false)

For each phase in phases:
  1. Ask Draft Gate (wait for user approval)
  2. Invoke phase agent
  3. Ask Phase Entry Gate (wait for user confirmation to proceed)
  4. Continue to next phase
```

### For Benchmark Agent (with telemetry)

```
phases = orchestrate_phases(demo_prompt, prompt_output_dir, demo_mode=true)

# Benchmark-only: resolve the execution window and slice the phase list.
window = resolve_execution_window(range_input)          # {start_index, end_index, source}
seed_required = phases_before(window.start_index)        # must be satisfied by accepted seeds
executed_phases = phases[window.start_index .. window.end_index]   # inclusive both ends

For each phase in executed_phases:
  1. Record phase_start_time
  2. Invoke runSubagent(agentName=phase.agent_name, prompt=<augmented_prompt>)
  3. Record phase_end_time, tokens_used
  4. Capture phase outputs/artifacts
  5. Log observed gate auto-approvals
  6. For fan-out phases (Implementation/Testing), emit lane_start/lane_end events per lane and compute realized peak concurrency
  6. Continue to next phase
```

**Key difference:** Benchmark uses `demo_mode=true` so phase definitions include demo mode gate directives.

---

## Context Passing Rules

Each phase receives:
1. **Distillate of prior phase output** — Summarized previous artifact (to manage token budgets)
2. **Original feature/design brief** — The top-level request (for context)
3. **Output location directive** — Where this phase should write (e.g., `Output location: docs/prd/`)

The distillate is extracted from the prior phase's artifact:
- Phase 1 → Phase 2: Extract PRD distillate from `docs/prd/requirements.md`
- Phase 2 → Phase 3: Extract design distillate from `docs/design/architecture.md`
- Phase 3 → Phase 4: Pass implementation code location + brief summary
- Phase 4 → Phase 5: Aggregate test results + implementation summary

---

## Gate Behavior

### Draft Gate

Triggered after a phase completes. The agent has produced a `Status: Draft` artifact.

**Standard mode:** Resolve the gate through the active approval preset.

**Demo mode — conditional auto-approval:**
- If phase status is `completed` (no blockers, all checks pass) → invoke
  `resolve-approval` for `benchmark-approval`, write
  `Approved (automatic)` to the isolated artifact, and log the event.
- If phase status is `failed` or verdict contains any `FAIL (Blocker)` → **DO NOT auto-approve**. Route back to the prior phase's agent for rework. Log: `[GATE] Draft Gate blocked. Phase failed with blocker. Routing back to <prior_agent>.` Mark run `partial`.
- In demo mode a failing gate is still a gate. Auto-approval is a convenience shortcut for passing phases only.

### Phase Entry Gate

Triggered after Draft Gate approval. Before proceeding to next phase.

**Standard mode:** Resolve `phase-entry` through the active approval preset.

**Demo mode:** Before auto-approving phase entry, verify every approval-dependent phase artifact through `.core/skills/shared/verify-authoritative-approval.md` using IC-01@1 and consume the result through IC-04@1. The gate owner supplies the canonical repository-relative path, declared artifact type, current local observation, its own identity, and a unique correlation ID. It never runs or reproduces Git operations.

- `policy-disabled`: preserve the existing Demo behavior exactly. A successful local Draft auto-approval may satisfy the local gate.
- `pass`: continue using the authoritative content handle when policy is enabled.
- `warn-pass`: emit the verifier warning, use the authoritative content handle, and continue; the local copy remains non-authoritative.
- `block`: stop before Phase Entry auto-approval and follow the verifier's next action. Do not continue or fall back to local status.
- `route`: accept only `missing-everywhere` with a known owner; route through the normal artifact recovery flow and retain all Draft and Phase Entry Gates.
- Any unknown decision, condition, artifact type, missing content handle for an enabled progression result, or verifier/audit failure is blocking.

Auto-approve Phase Entry only after all required artifact verifications permit progression. If the Draft Gate or any authoritative verification blocks, skip Phase Entry auto-approval and route to the required recovery path. A local Demo status mutation, telemetry record, benchmark output, verbal instruction, or prior run result is never authoritative evidence.

### Rework Routing (Demo Mode)

When a phase fails in demo mode:
1. Log the failure with phase name, agent, blocker description, and timestamp.
2. Route back to the prior agent with the blocker as context (e.g., QA fails → route to Developer with bug description).
3. Re-execute the prior phase with fix context.
4. Re-run the failing phase.
5. If the rework resolves the blocker, resume normal flow.
6. If rework fails again, mark run `failed` and stop. Do not continue to subsequent phases.
7. All rework iterations are logged in the execution log and reflected in the report's Phase Breakdown.

---

## Sync Guarantee

**This skill is the authoritative source for phase orchestration.**

When this skill is updated (e.g., phase order, gate rules, context passing), both agents using it automatically inherit the change:
- Orchestration agent executes standard workflow with updated phases
- Benchmark agent executes workflow with updated phases + telemetry

**No duplication = No sync issues.**

---

## Notes

- This skill does NOT execute the phases — it only defines the orchestration spec
- Callers (Orchestration, Benchmark) are responsible for actual agent invocation and telemetry
- If phase order, gates, or context flow changes, update this skill and all consumers are automatically in sync
- Demo mode directives are included in phase definitions so agents know to auto-approve gates

---

## Success Criteria

- Phase sequence is deterministic and reproducible
- Context flows correctly between phases
- Gate behavior is consistent across all consumers
- Demo mode directives are present and honored
- Both Orchestration and Benchmark agents produce compatible output

---
