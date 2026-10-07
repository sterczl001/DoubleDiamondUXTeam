# Capture Execution Telemetry

## Purpose

Real-time skill that continuously captures execution telemetry during benchmark workflow. Accumulates metrics for later aggregation and reporting.

## Responsibilities

1. **Event capture:**
   - Receive event notifications (start, phase_start, phase_end, gate_event, skill_invoked, tool_invoked, error, end)
   - Timestamp each event (local machine time)
   - Store in telemetry buffer
    - Capture lane-level events for parallelism evidence (`lane_start`, `lane_end`)
   
2. **Aggregate tracking:**
   - Update running counters: gate count, skill count, tool count, error count
   - Track phase-level metrics: elapsed time per phase, estimated tokens per phase, artifacts per phase
   - Track gate events: timestamp, type (draft/phase_entry), auto-approval flag
   
3. **Telemetry buffer management:**
   - Accumulate all events in memory during execution
   - Provide snapshot capability for partial reports
   - Dump to JSON at end of execution

## Event Types & Metadata

| Event Type | Metadata | Description |
|---|---|---|
| `start` | `benchmark_name`, `virtual_root` | Execution begins |
| `phase_start` | `phase_name`, `phase_sequence` | Phase execution begins |
| `phase_end` | `phase_name`, `elapsed_sec`, `estimated_tokens`, `artifacts_count`, `status` | Phase execution ends |
| `gate_event` | `gate_type` (draft/phase_entry), `phase_name`, `auto_approved` (true/false) | Gate encountered and processed |
| `skill_invoked` | `skill_name`, `agent_name`, `elapsed_sec` | Skill execution recorded |
| `tool_invoked` | `tool_name`, `elapsed_sec`, `result_size_bytes` | Tool invocation recorded |
| `lane_start` | `lane_id`, `lane_role` (developer/qa), `phase_name`, `attempt` | Lane execution begins |
| `lane_end` | `lane_id`, `lane_role` (developer/qa), `phase_name`, `attempt`, `elapsed_sec`, `status` | Lane execution ends |
| `error` | `phase_name`, `error_message`, `error_type`, `recovery` (retried/skipped/failed) | Error encountered |
| `end` | `total_elapsed_sec`, `estimated_total_tokens`, `status` (completed/failed/timeout) | Execution ends |

## Outputs

| Output | Type | Description |
|--------|------|-------------|
| `telemetry_entry` | dict | Single event record with timestamp, type, metadata |
| `running_aggregates` | dict | Updated counters and summaries (see schema below) |

## Aggregates Schema

```json
{
  "benchmark_metadata": {
    "benchmark_name": "<string>",
    "start_timestamp": "<local machine time>"
  },
  "execution_window": {
    "start_index": <int>,
    "end_index": <int>,
    "start_phase": "<canonical_name>",
    "end_phase": "<canonical_name>",
    "source": "cli-args" | "benchmark.yaml" | "default-full"
  },
  "seeded_phases": [
    {
      "phase": "<canonical_name>",
      "artifact_path": "<path>",
    "resolved_status": "Approved" | "Approved (verbal)" | "Approved (automatic)",
      "source": "prerequisite" | "auto-detected"
    }
  ],
  "events_count": <int>,
  "total_elapsed_sec": <float>,
  "estimated_total_tokens": <int>,
  "phases_count": <int>,
  "phase_breakdown": {
    "<phase_name>": {
      "elapsed_sec": <float>,
      "estimated_tokens": <int>,
      "artifacts_produced": <int>,
      "status": "completed" | "failed"
    }
  },
    "parallelism": {
        "configured_execution_mode": "<string>",
        "developer_lanes_requested": <int|null>,
        "qa_lanes_requested": <int|null>,
        "developer_lanes_realized_peak": <int|null>,
        "qa_lanes_realized_peak": <int|null>,
        "overall_peak_concurrent_lanes": <int|null>,
        "implementation_window_overlap_pct": <float|null>,
        "testing_window_overlap_pct": <float|null>,
        "evidence_status": "present" | "absent" | "partial",
        "lane_timeline": [
            {
                "lane_id": "<string>",
                "lane_role": "developer" | "qa",
                "phase_name": "<string>",
                "attempt": <int>,
                "start_time": "<iso_8601>",
                "end_time": "<iso_8601|null>",
                "elapsed_sec": <float|null>,
                "status": "completed" | "failed" | "skipped" | "running"
            }
        ]
    },
  "gates_encountered": <int>,
  "gates_auto_approved": <int>,
  "skills_invoked": [<skill_name>, ...],
  "skills_count": <int>,
  "tools_invoked": [<tool_name>, ...],
  "tools_count": <int>,
  "errors_count": <int>,
  "errors_log": [
    {
      "phase": <phase_name>,
      "error_message": <string>,
      "recovery": "retried" | "skipped" | "failed"
    }
  ]
}
```

## Success Criteria

- ✓ All events logged with correct timestamp
- ✓ Aggregates updated after each event
- ✓ No duplicate events
- ✓ Telemetry survives entire execution without loss
- ✓ Final buffer contains complete record of all events

## Failure Modes

| Condition | Behavior |
|-----------|----------|
| Event timestamp missing | Use system time, log warning |
| Invalid event type | Skip event, log warning, continue |
| Metadata parsing fails | Record metadata as-is, continue |
| Buffer approaching limit | Emit warning, continue (no loss) |

## Pseudocode

```
class TelemetryCapture:
    def __init__(self):
        self.events_buffer = []
        self.aggregates = {
            benchmark_metadata: {
                start_timestamp: current_local_timestamp()
            },
            events_count: 0,
            estimated_total_tokens: 0,
            phases_count: 0,
            phase_breakdown: {},
            gates_encountered: 0,
            gates_auto_approved: 0,
            skills_invoked: [],
            tools_invoked: [],
            errors_count: 0,
            errors_log: []
        }
    
    def capture_event(event_type, timestamp, metadata):
        entry = {
            type: event_type,
            timestamp: timestamp,
            metadata: metadata
        }
        
        self.events_buffer.append(entry)
        self.aggregates[events_count] += 1
        
        # Update aggregates based on event type
        if event_type == "phase_end":
            phase_name = metadata[phase_name]
            self.aggregates[estimated_total_tokens] += metadata[estimated_tokens]
            self.aggregates[phase_breakdown][phase_name] = metadata
            self.aggregates[phases_count] += 1
        
        elif event_type == "gate_event":
            self.aggregates[gates_encountered] += 1
            if metadata[auto_approved]:
                self.aggregates[gates_auto_approved] += 1
        
        elif event_type == "skill_invoked":
            skill_name = metadata[skill_name]
            if skill_name not in self.aggregates[skills_invoked]:
                self.aggregates[skills_invoked].append(skill_name)
            self.aggregates[skills_count] += 1
        
        elif event_type == "tool_invoked":
            tool_name = metadata[tool_name]
            if tool_name not in self.aggregates[tools_invoked]:
                self.aggregates[tools_invoked].append(tool_name)
            self.aggregates[tools_count] += 1

        elif event_type == "lane_start":
            # Ensure parallelism block exists and append lane start record.
            ensure_parallelism_block(self.aggregates)
            append_lane_start(self.aggregates.parallelism, metadata, timestamp)

        elif event_type == "lane_end":
            # Close lane record, compute elapsed, and refresh peak/overlap metrics.
            ensure_parallelism_block(self.aggregates)
            close_lane_record(self.aggregates.parallelism, metadata, timestamp)
            recompute_parallelism_metrics(self.aggregates.parallelism)
        
        elif event_type == "error":
            self.aggregates[errors_count] += 1
            self.aggregates[errors_log].append(metadata)
        
        return {
            telemetry_entry: entry,
            running_aggregates: self.aggregates
        }
    
    def get_buffer_snapshot():
        return self.events_buffer
    
    def dump_to_json(output_path):
        json.dump({
            events: self.events_buffer,
            aggregates: self.aggregates
        }, file=output_path)
```

## Notes

- Called continuously throughout execution by the Benchmark agent.
- No hostname or PII is captured (privacy-safe for public benchmark sharing).
- Telemetry is **push-based**: agent sends events as they occur.
- All timestamps are local machine time (see spec Timestamp Policy). Durations are clock-delta seconds and are timezone-agnostic.
- Token counts are ESTIMATED (from `estimate-session-tokens`), never metered.
- Aggregates are **additive** — never reset until end of execution.
- `benchmark_metadata` in aggregates is set once at start and never modified.
- Parallelism metrics are derived from lane-level start/end events; if lane events are missing, mark evidence `absent`.
- Final buffer is used by `aggregate-benchmark-metrics` skill for computing efficiency metrics.
