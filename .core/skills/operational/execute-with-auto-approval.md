# Execute With Auto-Approval

## Purpose

Wraps a real TARS workflow phase with the canonical `benchmark-approval` rule
and telemetry. It delegates approval semantics to `resolve-approval` and only
operates on isolated benchmark artifacts.

## Responsibilities

1. **Phase delegation:**
   - Hand the phase to the real workflow agent (Analyst, Architect, Developer, QA, Documentation Writer) exactly as the normal workflow would
   - The phase agent produces its own artifacts in its own phase folder
   - This skill never authors or edits phase artifacts
   
2. **Draft Gate handling:**
   - After agent completes, check artifact `Status` field
  - Invoke `.core/skills/shared/resolve-approval.md` for `benchmark-approval`
  - If the phase completes without blockers, set isolated artifacts to `Status: Approved (automatic)`
  - Log approval with timestamp and reason: "Benchmark automatic approval"
   - Record event to telemetry
   
3. **Phase Entry Gate handling:**
   - After Draft Gate approval, check if workflow should proceed to next phase
  - If this is not the final phase, resolve automatic Phase Entry
   - Log approval with timestamp
   - Record event to telemetry
   
4. **Artifact handling:**
   - Observe the artifacts produced by the real phase agent
   - Record artifact inventory (name, type, size, path, phase, producing agent)
  - Never create or modify canonical project artifacts
   
5. **Error recovery:**
  - If agent, approval write, or artifact collection fails, log the error and stop
  - Route blocker findings to bounded rework; never continue with failed evidence

## Inputs

| Input | Type | Required | Description |
|-------|------|----------|-------------|
| `phase_name` | string | Yes | Phase name (e.g., `Requirements`, `Design`, `Implementation`, `Testing`, `Documentation`) |
| `phase_sequence` | int | Yes | Phase order (1–5) |
| `agent_name` | string | Yes | Agent to invoke (e.g., `Analyst`, `Architect`, `Developer`, `QA`, `Documentation Writer`) |
| `prompt_content` | string | Yes | Workflow prompt/brief for this phase |
| `virtual_root` | string | Yes | Absolute path to virtual root folder |
| `artifact_path` | string | Yes | Output path for artifacts (e.g., `<virtual_root>/artifacts/prd/`) |

## Outputs

| Output | Type | Description |
|--------|------|-------------|
| `phase_artifacts` | dict | List of artifacts produced: `{name, type, size_bytes, path}` |
| `phase_metrics` | dict | Timing and token data: `{elapsed_sec, tokens_used, status}` |
| `status` | string | `completed`, `failed`, or `skipped` |
| `gate_approvals_log` | list | Records of both auto-approved gates |

## Gate Auto-Approval Logic

### Draft Gate

**Condition:** After agent execution completes, artifact `Status: Draft`

**Auto-Approval:**
```
{
  type: "draft",
  phase: "<phase_name>",
  timestamp: "<iso_8601>",
  action: "set Status=Approved (automatic)",
  reason: "Benchmark automatic approval",
  auto_approved: true
}
```

**Log entry:**
```
[<timestamp>] [GATE] Draft Gate: Phase <N> (<phase_name>)
  Artifact: <filename>
  Action: Approved automatically (Status: Draft → Approved (automatic))
  Reason: Benchmark mode
```

**Telemetry event:**
```
{
  type: "gate_event",
  gate_type: "draft",
  phase: "<phase_name>",
  timestamp: "<iso_8601>",
  auto_approved: true,
  skip_reason: "Demo mode auto-approval"
}
```

### Phase Entry Gate

**Condition:** After Draft Gate approved (or if phase is final, skip)

**Auto-Approval:**
```
{
  type: "phase_entry",
  phase: "<current_phase_name>",
  next_phase: "<next_phase_name>",
  timestamp: "<iso_8601>",
  action: "proceed_to_next_phase",
  reason: "Demo mode auto-approval",
  auto_approved: true
}
```

**Log entry:**
```
[<timestamp>] [GATE] Phase Entry Gate: Phase <N+1>
  Current Phase: <current_phase_name>
  Next Phase: <next_phase_name>
  Action: Auto-approved (proceeding to Phase <N+1>)
  Reason: Demo mode
```

**Telemetry event:**
```
{
  type: "gate_event",
  gate_type: "phase_entry",
  phase: "<current_phase_name>",
  next_phase: "<next_phase_name>",
  timestamp: "<iso_8601>",
  auto_approved: true,
  skip_reason: "Demo mode auto-approval"
}
```

## Success Criteria

- ✓ Agent executed successfully
- ✓ Draft Gate auto-approved (Status updated)
- ✓ Phase Entry Gate auto-approved (if not final phase)
- ✓ All approvals logged with timestamps
- ✓ Artifacts collected and saved to virtual root
- ✓ Phase metrics captured

## Failure Modes

| Condition | Behavior |
|-----------|----------|
| Agent execution fails | Log error, mark failed, stop |
| Artifact Status field missing | Mark invalid and stop |
| Cannot write artifact to disk | Log error and stop |
| Telemetry capture fails | Mark partial and stop before the next phase |
| File system errors | Log error and stop |

## Pseudocode

```
function execute_phase_with_auto_approval(phase_name, phase_sequence, agent_name, prompt, virtual_root, artifact_path):
    
    gate_approvals_log = []
    phase_start_time = iso_8601_now()
    
    # Log phase start
    log_to_telemetry(type="phase_start", phase=phase_name, sequence=phase_sequence)
    
    try:
        # Invoke agent
        agent_output = invoke_agent(agent_name, prompt)
        
        # Collect artifacts
        phase_artifacts = collect_artifacts(agent_output, artifact_path, phase_name)
        
        # DRAFT GATE: Auto-approve
        if should_check_draft_gate(phase_name):
            for artifact in phase_artifacts:
                if artifact.status == "Draft" and phase_has_no_blockers:
                  artifact.status = "Approved (automatic)"
                    
                    approval_record = {
                        type: "draft",
                        phase: phase_name,
                        timestamp: iso_8601_now(),
                        artifact: artifact.name,
                        auto_approved: true,
                        reason: "Benchmark automatic approval"
                    }
                    
                    gate_approvals_log.append(approval_record)
                    log_to_file(f"[GATE] Draft Gate approved: {phase_name}")
                    log_to_telemetry(event="gate_event", type="draft", auto_approved=true, phase=phase_name)
        
        # PHASE ENTRY GATE: Auto-approve (if not final phase)
        if phase_sequence < 5:  # 5 is final phase
            approval_record = {
                type: "phase_entry",
                phase: phase_name,
                next_phase: get_next_phase(phase_sequence),
                timestamp: iso_8601_now(),
                auto_approved: true,
                reason: "Demo mode auto-approval"
            }
            
            gate_approvals_log.append(approval_record)
            log_to_file(f"[GATE] Phase Entry Gate approved: Proceeding to Phase {phase_sequence+1}")
            log_to_telemetry(event="gate_event", type="phase_entry", auto_approved=true, phase=phase_name)
        
        phase_status = "completed"
        
    except Exception as e:
        log_error(f"Phase {phase_name} failed: {e}")
        phase_status = "failed"
        gate_approvals_log = []
      stop_workflow()
    
    # Calculate metrics
    phase_end_time = iso_8601_now()
    phase_elapsed_sec = (phase_end_time - phase_start_time).total_seconds()
    phase_tokens = estimate_tokens_used(agent_output)
    
    # Log phase end
    log_to_telemetry(type="phase_end", phase=phase_name, elapsed=phase_elapsed_sec, tokens=phase_tokens, status=phase_status)
    
    return {
        phase_artifacts: phase_artifacts,
        phase_metrics: {
            elapsed_sec: phase_elapsed_sec,
            tokens_used: phase_tokens,
            status: phase_status
        },
        status: phase_status,
        gate_approvals_log: gate_approvals_log
    }
```

## Logging

All auto-approvals are logged in three places:

1. **Execution Log** (`execution-log.txt`): Human-readable chronological log
2. **Telemetry Buffer**: Machine-readable events for aggregation
3. **Benchmark Report**: Summary of all gates in gate events table

## Notes

- This wrapper is **Benchmark mode only**. Normal workflows use their active preset.
- All approvals are auditable: every gate approval is logged with timestamp.
- If a gate approval fails, progression stops.
- Artifacts are saved to disk immediately upon production (not deferred).
