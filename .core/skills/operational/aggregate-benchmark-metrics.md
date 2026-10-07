# Aggregate Benchmark Metrics

## Purpose

Post-execution skill that finalizes telemetry capture, computes efficiency metrics, and exports structured JSON for report generation.

## Responsibilities

1. **Buffer processing:**
   - Validate telemetry buffer from capture-execution-telemetry
   - Extract all events and aggregates
   
2. **Efficiency computation:**
  - Token efficiency: `estimated_total_tokens / wall_clock_sec` when estimate exists
  - Artifact efficiency: `artifacts_produced / estimated_total_tokens * 1000` when estimate exists
  - Phase efficiency: per-phase estimated token velocity
   - Pause detection: estimate net vs. wall-clock time
  - Artifact completeness check: verify each expected phase artifact folder contains at least one file
  - Test metric consistency check: `tests_total == tests_passing + tests_failing`
  - Artifact counting rule: count only original source artifacts (unique source paths), not storage duplicates
  - Token consistency rule: `estimated_total_tokens == sum(estimated_tokens_by_phase for executed phases only)`
   
3. **Final metrics structure:**
   - Combine all raw aggregates + computed metrics
   - Timestamp all computations
   - Validate completeness
   
4. **Export:**
   - Save structured metrics to `/demo/benchmarks/runs/<name>-<timestamp>/telemetry.json`
   - Return metrics dict to caller

## Inputs

| Input | Type | Required | Description |
|-------|------|----------|-------------|
| `telemetry_buffer` | list[dict] | Yes | Raw event buffer from capture-execution-telemetry |
| `aggregates` | dict | Yes | Running aggregates from capture-execution-telemetry |
| `virtual_root` | string | Yes | Absolute path to virtual root folder |

## Outputs

| Output | Type | Description |
|--------|------|-------------|
| `final_metrics` | dict | Complete structured metrics (see schema below) |
| `telemetry_json_path` | string | Path where metrics were saved |
| `status` | string | `success` or `partial` |
| `error_list` | list | Any warnings or gaps |

## Final Metrics Schema

```json
{
  "metadata": {
    "benchmark_name": "<string>",
    "virtual_root": "<path>",
    "execution_date": "<iso_8601>",
    "aggregation_date": "<iso_8601>"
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
  "execution_summary": {
    "start_time": "<iso_8601>",
    "end_time": "<iso_8601>",
    "wall_clock_time_sec": <float>,
    "net_elapsed_time_sec": <float>,
    "pause_duration_sec": <float>
  },
  "token_usage": {
    "estimated_total_tokens": <int>,
    "estimated_tokens_by_phase": {
      "<phase_name>": {
        "tokens": <int>,
        "attempts": <int>,
        "basis": "estimate-session-tokens phase cost"
      }
    },
    "avg_estimated_tokens_per_phase": <float>,
    "token_estimation_method": "static instruction weight + phase mapping",
    "token_estimation_confidence": "approximate"
  },
  "phase_breakdown": {
    "<phase_name>": {
      "elapsed_time_sec": <float>,
      "estimated_tokens": <int>,
      "attempts": <int>,
      "status": "completed" | "failed" | "skipped",
      "artifacts_produced": <int>,
      "gates_encountered": <int>,
      "skills_invoked": [<name>, ...],
      "errors": <int>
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
  "gate_events": [
    {
      "type": "draft" | "phase_entry",
      "phase": "<phase_name>",
      "timestamp": "<iso_8601>",
      "auto_approved": <bool>,
      "skip_reason": "<string>",
      "estimated_tokens": <int|null>
    }
  ],
  "skill_execution": {
    "<skill_name>": {
      "invocation_count": <int>,
      "total_time_sec": <float>,
      "avg_time_per_invocation_sec": <float>,
      "errors": <int>
    }
  },
  "tool_invocation": {
    "<tool_name>": {
      "invocation_count": <int>,
      "total_time_sec": <float>,
      "avg_time_per_invocation_sec": <float>
    }
  },
  "artifact_inventory": [
    {
      "name": "<filename>",
      "type": "code" | "document" | "config" | "other",
      "size_bytes": <int>,
      "path": "<relative_path_in_virtual_root>",
      "created_by_phase": "<phase_name>",
      "created_by_agent": "<agent_name>"
    }
  ],
  "artifact_inventory_original": [
    {
      "source_path": "<workspace_relative_path>",
      "size_bytes": <int>,
      "created_by_phase": "<phase_name>",
      "created_by_agent": "<agent_name>"
    }
  ],
  "artifact_storage_copies": [
    {
      "path": "<path_in_virtual_root>",
      "size_bytes": <int>
    }
  ],
  "artifact_folder_status": {
    "prd": "populated" | "empty",
    "design": "populated" | "empty",
    "code": "populated" | "empty",
    "tests": "populated" | "empty",
    "docs": "populated" | "empty"
  },
  "error_summary": {
    "errors_encountered": <int>,
    "retries_performed": <int>,
    "failures": <int>,
    "error_log": [
      {
        "phase": "<phase_name>",
        "timestamp": "<iso_8601>",
        "error_message": "<string>",
        "error_type": "<exception_type>",
        "recovery": "retried" | "skipped" | "failed"
      }
    ]
  },
  "efficiency_metrics": {
    "token_efficiency_score": <float>,
    "comment_token_efficiency": "estimated tokens per second",
    "artifact_efficiency_score": <float>,
    "comment_artifact_efficiency": "artifacts per 1000 estimated tokens",
    "phase_efficiency": {
      "<phase_name>": <float>
    },
    "comment_phase_efficiency": "estimated tokens per second per phase"
  },
  "cleanup": {
    "cleanup_enabled": <bool>,
    "cleanup_actions": [
      {
        "source_path": "<path>",
        "action": "deleted" | "skipped" | "error",
        "reason": "<string>",
        "timestamp": "<local machine time>"
      }
    ],
    "cleanup_deleted_count": <int>,
    "cleanup_skipped_count": <int>,
    "cleanup_errors": [<error_record>, ...]
  },
  "completion_status": "success" | "partial" | "failed",
  "gaps_or_warnings": [
    "<warning_message>"
  ]
}
```

## Success Criteria

- ✓ All metrics computed from buffer
- ✓ Efficiency scores calculated without error
- ✓ Telemetry JSON saved to virtual root
- ✓ Status returned as `success`
- ✓ No data loss from buffer to final metrics
- ✓ Every expected artifact folder contains at least one file, or run is marked partial with warnings

## Failure Modes

| Condition | Behavior |
|-----------|----------|
| Empty telemetry buffer | Status: `partial`, include warning, return zero values |
| Cannot compute efficiency (divide by zero) | Skip that metric, add to gaps_or_warnings |
| Artifact inventory incomplete | Status: `partial`, include what's available |
| File write fails | Status: `partial`, return metrics in memory, add warning |
| Time calculation errors | Use wall-clock time, mark net_elapsed as estimated |

## Pseudocode

```
function aggregate_metrics(telemetry_buffer, aggregates, virtual_root):
    # Validate inputs
    if not telemetry_buffer or len(telemetry_buffer) == 0:
        return {status: "partial", error_list: ["Empty telemetry buffer"]}
    
    # Extract timing
    start_event = find_event(telemetry_buffer, type="start")
    end_event = find_event(telemetry_buffer, type="end")
    
    wall_clock_sec = (end_event.timestamp - start_event.timestamp).total_seconds()
    net_elapsed_sec = estimate_net_elapsed(telemetry_buffer)  # exclude detected pauses
    pause_duration_sec = wall_clock_sec - net_elapsed_sec
    
    # Compute efficiency scores
    token_efficiency = aggregates.estimated_total_tokens / wall_clock_sec if wall_clock_sec > 0 and aggregates.estimated_total_tokens else null
    artifact_efficiency = (aggregates.artifacts_count / aggregates.estimated_total_tokens) * 1000 if aggregates.estimated_total_tokens else null
    
    # Build phase efficiency dict
    phase_efficiency = {}
    for phase_name, phase_metrics in aggregates.phase_breakdown.items():
      if phase_metrics.elapsed_time_sec > 0 and phase_metrics.estimated_tokens:
        phase_efficiency[phase_name] = phase_metrics.estimated_tokens / phase_metrics.elapsed_time_sec
    
    # Scan virtual root for artifacts
    artifact_inventory = scan_artifacts(virtual_root)
    artifact_inventory_original = unique_by_source(artifact_inventory)
    artifact_storage_copies = storage_copies_only(artifact_inventory)
    artifact_folder_status = scan_artifact_folders(virtual_root)
        # Validate test metric consistency
        if aggregates.tests_total is not null and aggregates.tests_passing is not null and aggregates.tests_failing is not null:
          if aggregates.tests_total != (aggregates.tests_passing + aggregates.tests_failing):
            final_metrics.gaps_or_warnings.append("test-metrics-inconsistent: total != passing + failing")
            final_metrics.completion_status = "partial"

    if any(folder_status == "empty" for folder_status in artifact_folder_status.values()):
      final_metrics.gaps_or_warnings.append("One or more artifact folders are empty")
      final_metrics.completion_status = "partial"
    
    # Assemble final metrics
    final_metrics = {
        metadata: {
            benchmark_name: extract_name(virtual_root),
            virtual_root: virtual_root,
            execution_date: start_event.timestamp,
            aggregation_date: iso_8601_now()
        },
        execution_summary: {
            start_time: start_event.timestamp,
            end_time: end_event.timestamp,
            wall_clock_time_sec: wall_clock_sec,
            net_elapsed_time_sec: net_elapsed_sec,
            pause_duration_sec: pause_duration_sec
        },
        token_usage: aggregates.token_usage,
        phase_breakdown: aggregates.phase_breakdown,
        gate_events: aggregates.gate_events,
        skill_execution: aggregates.skill_execution,
        artifact_inventory: artifact_inventory,
        artifact_inventory_original: artifact_inventory_original,
        artifact_storage_copies: artifact_storage_copies,
        artifact_folder_status: artifact_folder_status,
        error_summary: aggregates.error_summary,
        efficiency_metrics: {
            token_efficiency_score: token_efficiency,
            artifact_efficiency_score: artifact_efficiency,
            phase_efficiency: phase_efficiency
        },
        completion_status: "success"
    }
    
    # Export to JSON
    try:
        json.dump(final_metrics, f"{virtual_root}/telemetry.json")
    except Exception as e:
        final_metrics.completion_status = "partial"
        final_metrics.gaps_or_warnings.append(f"Could not write JSON: {e}")
    
    return final_metrics
```

## Notes

- Timing and artifact metrics are computed from the final buffer and disk state.
- Token usage in benchmark reports is estimated, not metered. Use `.core/skills/shared/estimate-session-tokens.md` as the source of the phase-cost table.
- `estimated_tokens_by_phase` must include only phases that were actually executed in this run (`phase_breakdown` keys). Exclude non-executed/default catalog phases.
- `estimated_total_tokens` must be recomputed from executed-phase entries and must not include non-executed phases.
- Gate events should carry `estimated_tokens` so Compact Gate Log can display original attempt vs rework/retest costs row-by-row.
- Parallelism evidence should be emitted under `parallelism`; if no lane events exist, set `evidence_status = "absent"` and metrics to `null`.
- Artifact inventory is **scanned from disk** to ensure accuracy.
- Reporting counts use original source artifacts only; run-folder duplicates are storage artifacts and excluded from `artifacts_produced`.
- Resource estimates (memory, cost) are placeholders and should be populated by infrastructure monitoring.
- If any metric cannot be computed, it is omitted and warning is added to gaps_or_warnings.
