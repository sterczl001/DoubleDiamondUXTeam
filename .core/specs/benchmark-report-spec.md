# Benchmark Report Specification v1.1

**Status:** Draft  
**Version:** 1.1  
**Date:** 2026-06-23  
**Purpose:** Define a deterministic, compact, and comparable benchmark report format for TARS workflow measurements.

---

## Overview

Key goals:
- Deterministic section order and table schema
- Comparable metrics across runs
- No subjective narrative
- Clear timing math with explicit denominator

---

## Timestamp Policy (Normative)

**Run folder names and artifact storage timestamps use LOCAL machine time (not UTC), formatted as YYYY-MM-DD_HHh_MMm_SSs since benchmark run folders are gitignored.**

### Rule: Local Time, Not UTC

- Run folder timestamp: `<benchmark_name>-YYYY-MM-DD_HHh_MMm_SSs` (e.g., `snake-2026-06-24_09h_37m_34s`)
- Telemetry and report timestamps (start/end, phase, gate): local machine time. Durations are clock-delta seconds and are timezone-agnostic.
- Phase timestamps in reports: local time to match run folder context
- All gate timestamps: local time to match run folder context

### Generation Rule

When generating a run folder timestamp:
1. Capture the current system time in LOCAL time (not UTC)
2. Format as `YYYY-MM-DD_HHh_MMm_SSs` (e.g., `2026-06-24_09h_37m_34s`)
3. Do NOT convert to UTC; use machine local time as-is

**Format examples:**
```
2026-06-24_09h_37m_34s     ✅ CORRECT: local time, easy to read
09:37:34 on 2026-06-24    ✅ CORRECT: readable format
2026-06-24T093734Z        ❌ OLD: UTC format, not needed for gitignored runs
```

### Rationale

- Benchmark run folders are gitignored; no need for UTC globally comparable timestamps.
- Local time is more intuitive for developers reviewing run folders on their machine.
- Format is human-readable and unambiguous: `h` = hours, `m` = minutes, `s` = seconds.

### Validation

Before run folder creation, verify:
- Timestamp matches local system time
- Format is exactly `YYYY-MM-DD_HHh_MMm_SSs`
- No UTC conversion or Z suffix is present

---

## Required Section Order

All compact benchmark reports MUST use this exact section order:

1. Benchmark Report Header
2. Execution Summary
3. Execution Timeline
4. Gate Events Summary
5. Compact Gate Log
6. Phase Breakdown
7. Artifact Inventory
8. Quality Metrics
9. Timing Analysis
10. Parallelism Evidence
11. Summary
12. Footer Metadata

---

## Section Templates

### 1) Benchmark Report Header (Required)

```markdown
# Benchmark Report: <benchmark_name> v<report_format_version> (Compact)

**Execution Date:** <start_time_iso_8601>  
**Virtual Root:** <virtual_root_path>  
**Status:** <Completed/Failed/Partial>  
**Demo Mode:** Yes (auto-approval enabled, all gates logged)  
**Input:** <input_prompt_path>  
**Report Format:** Compact v<report_format_version>
```

### 2) Execution Summary (Required)

This section replaces the old split between executive and execution summary.

```markdown
## Execution Summary

| Metric | Value |
|--------|-------|
| **Start Time (Local)** | <local_time> |
| **End Time (Local)** | <local_time> |
| **Wall-Clock Time** | <Xm Ys> (<seconds> seconds) |
| **Net Execution Time** | <Xm Ys> (<seconds> seconds) |
| **Overhead / Pause Time** | <seconds>s |
| **Estimated Total Tokens** | <tokens> |
| **Phases Executed** | <executed>/<expected> |
| **Artifacts Produced** | <count> files |
| **Tests Passing** | <pass>/<total> (<rate>%) |
| **Acceptance Criteria Met** | <met>/<total> (<rate>%) |
| **Feature Status** | Complete/Partial/Failed |
```

**Timing field definitions (normative):**
- **Wall-Clock Time** = `execution_end_time − execution_start_time` (total elapsed, includes everything)
- **Net Execution Time** = sum of all per-phase durations (time inside `runSubagent` calls only). MUST equal the Execution Timeline TOTAL row. MUST NOT equal Wall-Clock Time unless Overhead is truly zero.
- **Overhead / Pause Time** = Wall-Clock − Net. Represents inter-phase gaps: gate processing, tool startup, user observation time, latency. Expected to be non-zero in all real runs.

**Validation rule:** `Wall-Clock ≈ Net + Overhead` (within rounding). If `net_elapsed_time_sec == wall_clock_time_sec` and more than one phase ran, this is a measurement error — the agent set net = wall instead of computing phase sum.

**Token field definition (normative):**
- **Estimated Total Tokens** = sum of per-phase estimated token costs derived from `.core/skills/shared/estimate-session-tokens.md`, multiplied by actual attempt counts. This is approximate and MUST NOT be labeled as metered usage.
- The sum uses executed phases only (phases present in this run's `phase_breakdown`). Non-executed catalog phases MUST be excluded.

**Artifact count definition (normative):**
- **Artifacts Produced** counts ORIGINAL source artifacts only (unique source paths created by workflow agents).
- Copies stored in benchmark run folders (`output/`, `artifacts/`) are storage evidence and MUST NOT increase the produced count.

**Phase-range runs (normative, optional):**
- When a run executes a bounded window (`--from`/`--to`/`--phase` or `benchmark.yaml` `start_phase`/`end_phase`), the report MAY render an `execution_window` line (`<start_phase> → <end_phase>`, source) in the header/Execution Summary.
- **Phases Executed** counts only phases within the window. Phases before the window that were satisfied by approved seeds MUST be listed as **Seeded (not executed)** with their seed source, and MUST NOT be counted as executed phases or added to timing.
- `Net Execution Time` = sum of executed-phase durations only (seeded phases excluded).
- Full runs omit these fields for backward compatibility.

### 3) Execution Timeline (Required)

```markdown
## Execution Timeline

| Phase | Agent | Duration | Est. Tokens | Status |
|-------|-------|----------|-------------|--------|
| <phase> | <agent> | <duration> | <tokens or N/A> | <status> |
| ... | ... | ... | ... | ... |
| | **TOTAL** | **<total_duration>** | **<sum_tokens or N/A>** | **<status>** |
```

### 4) Gate Events Summary (Required)

```markdown
## Gate Events Summary

| Metric | Count |
|--------|-------|
| **Total Gates Processed** | <count> |
| **Auto-Approved** | <count> |
| **Manual Approvals** | <count> |
| **Rejections** | <count> |
| **Success Rate** | <percent>% |
```

### 5) Compact Gate Log (Required)

```markdown
### Compact Gate Log

| Phase | Gate Type | Time | Est. Tokens | Status |
|-------|-----------|------|-------------|--------|
| <phase> | <type> | <hh:mm:ss or hh:mm> | <tokens or N/A> | <status> |
| ... | ... | ... | ... | ... |
```

**Gate log token rule (normative):**
- `Est. Tokens` in Compact Gate Log is a phase-attempt estimate shown once per attempt.
- For draft gate rows, render the phase-attempt estimated token value.
- For phase-entry rows, render `-` (no additional token attribution for the same phase attempt).
- Rework/retest attempts must still show their own estimate on the corresponding draft row.
- If estimate is unavailable, render `N/A`.

### 6) Phase Breakdown (Required)

```markdown
## Phase Breakdown

| Phase | Name | Agent | Time (s) | Status | Artifacts |
|-------|------|-------|----------|--------|-----------|
| <phase> | <name> | <agent> | <seconds> | <status> | <count> |
| ... | ... | ... | ... | ... | ... |
| | | **TOTAL** | **<sum_seconds>s** | **<status>** | **<sum_artifacts>** |
```

### 7) Artifact Inventory (Required)

```markdown
## Artifact Inventory

| Name | Type | Phase | Producing Agent | Size (bytes) |
|------|------|-------|-----------------|-------------|
| <name> | <type> | <phase> | <agent> | <bytes> |
| ... | ... | ... | ... | ... |
| | **TOTAL** | | | **<sum_bytes>** |

**Artifact Coverage:** <covered>/<expected> folders populated (<percent>%)
```

### 8) Quality Metrics (Required)

```markdown
## Quality Metrics

### Test Results Summary
| Metric | Result |
|--------|--------|
| **Total Tests** | <total> |
| **Passing** | <pass> |
| **Failing** | <fail> |
| **Pass Rate** | <percent>% |

**Test consistency rule (normative):**
- `Total Tests` MUST equal `Passing + Failing`.
- If inconsistent, report status MUST be `Partial` and include warning `test-metrics-inconsistent`.

### Acceptance Criteria Verification
| AC# | Criterion | Status |
|-----|-----------|--------|
| <ac_id> | <criterion> | PASS/FAIL |
| ... | ... | ... |
| | **AC Compliance** | **<met>/<total> (<percent>%)** |

**Acceptance Criteria rendering rules (normative):**
- AC total SHOULD come from PRD `Acceptance Criteria` table (`AC-xxx` rows).
- If QA output includes explicit AC results, use those as authoritative.
- If QA output lacks AC IDs but contains requirement/check rows with all PASS and no blockers, renderer MAY derive AC compliance conservatively from QA checks and PRD AC total.
- In derived mode, include note: `AC derived from QA requirement checks (no explicit AC IDs emitted by QA)`.
- `N/A` is allowed only when PRD AC total is unavailable and QA evidence cannot be mapped safely.

**Estimated token rendering rules (normative):**
- Estimated token values MAY appear in Execution Summary and Execution Timeline.
- They MUST be labeled `Estimated`, not `Used`, `Actual`, or `Measured`.
- They MUST come from the phase-cost mapping in `.core/skills/shared/estimate-session-tokens.md`.
- Rework/retry attempts MUST increase the estimate for the affected phase.
- If the estimate cannot be computed, render `N/A`.
### Code Review Verdict
| Criterion | Result |
|-----------|--------|
| <criterion> | <PASS/FAIL> |
| ... | ... |
| **Overall** | **APPROVED/REJECTED** |
```

### 9) Timing Analysis (Required)

```markdown
## Timing Analysis

### Phase Duration Breakdown
| Phase | Duration | % of Phase Sum | Cumulative |
|-------|----------|----------------|------------|
| <phase> | <seconds>s | <percent>% | <percent>% |
| ... | ... | ... | ... |

### Efficiency Metrics
| Metric | Value |
|--------|-------|
| **Fastest Phase** | <phase>: <seconds>s |
| **Slowest Phase** | <phase>: <seconds>s |
| **Average Phase Time** | <seconds>s |
| **Artifacts per Second** | <value> artifacts/sec |
| **Artifacts per Minute** | <value> artifacts/min |
```

Important:
- `% of Phase Sum` uses only `sum(phase_durations)` as denominator.
- Do not label this as `% of wall-clock`.
- If wall-clock and phase sum differ, that is expected and should be explained once in a note if needed.

### 10) Summary (Required)

### 10) Parallelism Evidence (Required)

This section is required to make realized concurrency explicit.

```markdown
## Parallelism Evidence

### Concurrency Summary
| Metric | Value |
|--------|-------|
| **Execution Mode (Configured)** | <mode_label> |
| **Developer Lanes Requested** | <int> |
| **QA Lanes Requested** | <int> |
| **Developer Lanes Realized (Peak)** | <int or N/A> |
| **QA Lanes Realized (Peak)** | <int or N/A> |
| **Overall Peak Concurrent Lanes** | <int or N/A> |
| **Implementation Window Overlap** | <percent>% |
| **Testing Window Overlap** | <percent>% |
| **Parallelism Evidence Status** | <present/absent/partial> |

### Lane Timeline
| Lane | Role | Start (Local) | End (Local) | Duration (s) | Status |
|------|------|---------------|-------------|--------------|--------|
| <lane_id> | Developer/QA | <time> | <time> | <seconds> | <completed/failed/skipped> |
| ... | ... | ... | ... | ... | ... |
```

Rules:
- If no lane-level telemetry exists, render `N/A` for realized/overlap metrics and set `Parallelism Evidence Status` to `absent`.
- If configured parallel mode requests more than one lane but realized peak is `1`, report status `present` (serialized realization) and do not claim parallel execution.
- If lane telemetry is incomplete (missing start/end), render `partial` and include warning `parallelism-evidence-incomplete`.

### 11) Summary (Required)

Short checklist-style outcome block only.

```markdown
## Summary

[x] **Benchmark Execution Status:** <COMPLETE/PARTIAL/FAILED>  
[x] **All Phases Executed:** <x>/<y>  
[x] **All Artifacts Produced:** <count> files (<size>)  
[x] **Quality Gates:** <auto>/<total> auto-approved (<rate>%)  
[x] **Tests Passing:** <pass>/<total> (<rate>%)  
[x] **Acceptance Criteria:** <met>/<total> met (<rate>%)  
[x] **Feature Ready for Release:** <YES/NO>  
```

### 12) Footer Metadata (Required)
```markdown
---

**Report Generated:** <timestamp_iso>  
**Cleanup Enabled:** <true/false>  
**Cleanup Deleted Files:** <count>  
**Cleanup Skipped Files:** <count>  
**Cleanup Errors:** <count>  
**Report Version:** <n>.0 (Compact)  
**TARS Version:** <version>  
**Parallelism Evidence:** <present/absent/partial>  
**Files:** `benchmark-report.md`, `telemetry.json`, `execution-log.txt`
```

---

## Timing Math Rules (Normative)

Use these formulas exactly:

- `phase_sum_seconds = sum(phase_duration_seconds for all listed phases)`
- `phase_pct_i = round((phase_duration_i / phase_sum_seconds) * 100, 1)`
- `cumulative_i = round(sum(phase_pct_1..phase_pct_i), 1)`
- `avg_phase_time = round(phase_sum_seconds / phase_count, 1)`
- `artifacts_per_second = round(artifact_count / phase_sum_seconds, 3)`
- `artifacts_per_minute = round((artifact_count / phase_sum_seconds) * 60, 2)`

Validation:
- `phase_sum_seconds > 0`
- Last cumulative should be in `[99.9, 100.1]` due to rounding.
- Never show cumulative values above 100.1%.

---

## Real-Clock Timing & Anti-Fabrication Rules (Normative)

**All timing values MUST be measured from a real monotonic/wall clock. Estimated, simulated, or assumed durations are STRICTLY FORBIDDEN.**

### Clock capture

- `execution_start_time` — captured at the exact moment the FIRST real phase agent is invoked (`runSubagent` for Analyst). Record once; never backfill.
- For each phase `i`: `phase_i_start_time` captured immediately before `runSubagent`; `phase_i_end_time` captured immediately after that call returns.
- `phase_duration_i = phase_i_end_time - phase_i_start_time` (real delta only).
- `execution_end_time` — captured at the exact moment the LAST phase agent returns AND artifact collection completes. Record once.
- `wall_clock_time_sec = execution_end_time - execution_start_time` (real delta only).

### Strict ordering — report is always last

The report MUST be generated strictly AFTER `execution_end_time` is recorded. The report's `End Time` field MUST equal the real `execution_end_time`. A report whose generation timestamp precedes real completion is invalid.

Required order (no exceptions):
1. Invoke all phase agents (capture per-phase real timestamps)
2. Collect artifacts
3. Record `execution_end_time`
4. Compute durations from captured timestamps
5. Run end-of-run cleanup (when enabled) and capture `cleanup_actions`
6. Generate report (footer reflects cleanup results)

### Anti-fabrication — forbidden behaviors

- Do NOT write phase durations that were not measured from real `runSubagent` start/end timestamps.
- Do NOT label simulated phases as durations (no "Simulated 26s"). If a phase did not really execute, its duration is `N/A`.
- Do NOT invent gate timestamps. Gate times come from real logged events only.
- Do NOT estimate or interpolate any timing value.

### PARTIAL / INVALID runs

If real agents did not execute (e.g., `runSubagent` unavailable, nesting block, or zero artifacts):

- Set `Status: INVALID` (preferred) — a benchmark with no real execution is not a valid measurement.
- All timing fields → `N/A`. Wall-clock → `N/A`. Phase durations → `N/A`.
- Phases Executed (Real) → `0/<expected>`.
- Do NOT emit Execution Timeline, Phase Breakdown, or Timing Analysis tables with numeric durations. Replace their value cells with `N/A`.
- State the failure cause explicitly in the Summary section.

A run may only be `PARTIAL` (not `INVALID`) when SOME phases produced real measured artifacts and others did not; in that case only the real phases carry durations and the rest are `N/A`.

**Missing phase telemetry classification (normative):**
- If one or more phases are marked completed but per-phase start/end timestamps are missing, trigger one automatic full workflow retry first (`max_telemetry_retries = 1`).
- If telemetry is complete after retry, use the retried run results and record retry metadata.
- If telemetry is still missing after retry, classify as `INVALID` with reason `missing-phase-telemetry`.
- This is a telemetry integrity failure, not a quality failure.
- The report Summary MUST explicitly say: `Rerun required: missing per-phase timing evidence.`

---

## Determinism Rules

The report renderer MUST:
- Keep exact section order.
- Keep exact table column order.
- Avoid subjective labels (for example star ratings).
- Avoid narrative subsections such as Observations, Recommendations, or Milestones.
- Use local machine time in summary/footer fields (see Timestamp Policy).
- Use one decimal place for percentages in timing breakdown unless value is integer.

---

## Removed from Compact Format

The compact spec intentionally excludes:
- Detailed environment description
- Narrative observations and recommendations
- Phase-by-phase prose summary
- Skill execution profile
- Decorative efficiency ratings

Reason: these reduce comparability and increase variance without improving benchmark signal.

---

## Validation Checklist

A compact report is valid only if all checks pass:

- [ ] Required sections appear in exact order.
- [ ] Execution Summary exists and includes all 11 metric rows.
- [ ] Execution Timeline includes a TOTAL row.
- [ ] Gate Events Summary counts balance logically.
- [ ] Compact Gate Log exists with one row per gate event.
- [ ] Phase Breakdown includes TOTAL row.
- [ ] Artifact Inventory sizes match real files.
- [ ] Quality Metrics has Test, AC, and Code Review subsections.
- [ ] Timing Analysis percentages are based on phase sum and cumulative ends ~100%.
- [ ] Summary section is checklist style only.
- [ ] Footer metadata references the correct report filename version.
- [ ] Footer metadata includes cleanup fields (`Cleanup Enabled`, `Cleanup Deleted Files`, `Cleanup Skipped Files`).
- [ ] Test metrics satisfy `Total = Passing + Failing`.
- [ ] Artifact produced count excludes run-folder storage duplicates.

---

## Version History

| Version | Date | Changes |
|---------|------|---------|
| 1.0 | 2026-06-23 | Initial deterministic spec |
| 1.1 | 2026-06-23 | Aligned to compact report v3: Execution Summary merge, Execution Timeline kept, Gate Events Log kept (summary + compact log), corrected timing denominator rules |
