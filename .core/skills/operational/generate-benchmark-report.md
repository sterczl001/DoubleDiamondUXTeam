# Generate Benchmark Report

## Purpose

Post-execution skill that generates a deterministic, compact markdown benchmark report and telemetry JSON from finalized metrics.

Canonical format source:
- `.core/specs/benchmark-report-spec.md` (v1.1)

This skill must render the report exactly per spec v1.1 section order, table schema, and timing math rules.

---

## Responsibilities

1. Template rendering
- Take `final_metrics` from `aggregate-benchmark-metrics`.
- Render report using spec v1.1 only (no legacy/verbose sections).
- Keep deterministic section and column order.

2. Required report sections
- Use the exact section order defined in `.core/specs/benchmark-report-spec.md` (v1.1). Do not inline or redefine the list here — read the spec at render time.

3. Acceptance Criteria computation (Normative)
- Do not default to `N/A` when evidence exists.
- Determine AC totals from PRD artifact (`artifacts/prd/*.md`) by parsing the `## Acceptance Criteria` table rows (`AC-xxx`).
- Determine AC pass count using QA artifact (`artifacts/tests/*.md`) with this precedence:
    1. Explicit AC rows in QA report (`AC-xxx` with PASS/FAIL) -> authoritative.
    2. Explicit AC summary (`<met>/<total>` or `<percent>%`) -> authoritative if internally consistent.
    3. If QA has no AC-labeled rows but has an all-pass requirement/check table and no failures/blockers, map passed checks to AC only up to PRD AC total and mark source as `derived-from-qa-checks`.
- Only render `N/A` when AC total cannot be determined from PRD AND no trustworthy AC evidence exists in QA output.
- When derived (rule 3), emit a note in Quality Metrics: `AC derived from QA requirement checks (no explicit AC IDs emitted by QA)`.

4. Estimated token rendering (Normative)
- Render estimated token values only from `final_metrics.token_usage`.
- Never relabel estimated tokens as real usage.
- If `estimated_total_tokens` exists, include it in Execution Summary.
- If per-phase estimated tokens exist, include them in Execution Timeline.
- If per-phase estimated tokens exist, include per-row estimates in Compact Gate Log for `draft` gate rows; render `-` for `phase_entry` rows to avoid per-phase duplicate token attribution in gate-level views.
- If no estimate exists, render `N/A` for estimated token cells.

5. File generation
- Save markdown to `/demo/benchmarks/runs/<name>-<timestamp>/benchmark-report.md`.
- Save telemetry JSON to `/demo/benchmarks/runs/<name>-<timestamp>/telemetry.json`.
- Save execution log to `/demo/benchmarks/runs/<name>-<timestamp>/execution-log.txt`.
- Never overwrite previous report versions.

5a. Persisted output verification (mandatory)
- After writes, verify on-disk existence of:
    - `benchmark-report.md`
    - `telemetry.json`
    - `execution-log.txt`
- Verify `benchmark-report.md` and `telemetry.json` are non-empty (`size_bytes > 0`).
- Verify run-folder naming format is `<benchmark-name>-YYYY-MM-DD_HHh_MMm_SSs` (local time format; no UTC `Z` suffix).
- If any verification fails, set `status = invalid`, include explicit error list, and do not return success.

6. Status and evidence
- Mark report `partial` if any expected artifact folder is empty.
- Mark report `partial` if artifact collection failed (files not actually copied to output/ or artifacts/code/).
- Mark report `partial` if artifacts are placeholder-only or provenance is missing.
- In the report Summary section, explicitly state which artifacts are missing and why.
- Provenance is verification metadata only; the benchmark agent must not be listed as producing phase artifacts.
- Validate test metrics consistency before rendering Quality Metrics:
    - if `tests_total != tests_passing + tests_failing`, set status `partial` and render a warning note.
- Artifact counting for report-level metrics MUST use original source artifacts only (dedupe by source path).
- Storage copies (`output/`, `artifacts/`) are evidence storage and MUST NOT inflate produced-artifact counts.

7a. Graceful fallback and spec-drift detection (Normative)

**Goal: a 90% correct report is always better than a silent skip or a completely wrong report.**

When rendering, compare the section list read from the spec against the sections this skill knows how to populate:

- **Known section, data available** → render normally.
- **Known section, data missing** → render the section heading and a single `N/A` row or note; set status `partial`.
- **Unknown section found in spec** (spec added a section this skill has no renderer for) → render the section heading with the note: `[DRIFT] Section \'<name>\' is defined in the spec but not implemented in this skill version. Data unavailable.` Append to end of report before Footer Metadata. Set status `partial`.
- **Known section missing from spec** (spec removed a section this skill expects) → skip silently; log `[DRIFT] Section \'<name>\' expected by skill but not present in spec v<version>. Omitted.` in the execution log.
- **Spec version unreadable** → fall back to last known section order in this skill, render all sections with available data, and prepend a banner to the report:
  ```
  > ⚠️ SPEC DRIFT WARNING: .core/specs/benchmark-report-spec.md could not be read at render time.
  > Report was generated using the skill\'s built-in fallback section order. Review for accuracy.
  ```
  Set status `partial`.

**Drift detection is advisory, not blocking.** Never suppress or withhold a report because of drift. Emit the drift notice and continue.

7. Real-clock timing enforcement (Normative)
- This skill MUST be the LAST step, run only after `execution_end_time` has been recorded from real completion.
- The report `End Time` MUST equal the real `execution_end_time` in `final_metrics`. Never use the report-generation moment as a substitute when the real end time exists, and never emit a report before completion.
- All durations MUST come from measured per-phase timestamps in `final_metrics`. If a duration was not measured, render `N/A` — never estimate, simulate, or interpolate.
- If `real_phases_executed > 0` but one or more completed phases are missing start/end timestamps:
    - If telemetry retry metadata shows retry budget remaining, request one automatic retry before final classification.
    - If retry already attempted (or budget exhausted), set run `Status: INVALID` with reason `missing-phase-telemetry` and require rerun.
- If `final_metrics.real_phases_executed == 0` (no real `runSubagent` execution), set `Status: INVALID`, render ALL timing/duration/wall-clock cells as `N/A`, and state the cause in the Summary. Do NOT emit numeric durations or a fake wall-clock.
- Refuse to fabricate gate timestamps, token counts, or test results. Absent data → `N/A`.

---

## Inputs

| Input | Type | Required | Description |
|-------|------|----------|-------------|
| `final_metrics` | dict | Yes | Complete metrics dict from aggregate-benchmark-metrics (must include real captured timestamps) |
| `virtual_root` | string | Yes | Absolute path to benchmark run folder |
| `benchmark_name` | string | Yes | Benchmark name extracted from prompt filename |
| `execution_end_time` | ISO 8601 | Yes | Real wall-clock completion timestamp; report `End Time` must equal this |

---

## Outputs

| Output | Type | Description |
|--------|------|-------------|
| `report_path` | string | Absolute path to `benchmark-report.md` |
| `telemetry_json_path` | string | Absolute path to `telemetry.json` |
| `execution_log_path` | string | Absolute path to `execution-log.txt` |
| `report_content` | string | Full markdown content |
| `status` | string | `success`, `partial`, or `invalid` |

---

## Rendering Rules (Normative)

- Use spec v1.1 in `.core/specs/benchmark-report-spec.md` as single source of truth.
- Do not include removed sections (for example: environment details, skill execution profile, recommendations, narrative observations).
- Keep all timestamps in local machine time per the spec Timestamp Policy.
- Timing Analysis percentages must use `sum(phase_durations)` as denominator.
- Cumulative percentage must end near 100% (within `[99.9, 100.1]` due to rounding).
- Keep markdown table headers exactly as defined in spec.
- Emit ASCII-only report text where practical to avoid encoding issues (for example use `-` instead of Unicode em dash, and `[x]` instead of checkmark glyphs in Summary lines).
- For `Acceptance Criteria Met`, prefer numeric coverage (`x/y`) whenever PRD AC total + QA pass evidence are available; use `N/A` only when evidence is insufficient.
- For token fields, use labels containing `Estimated`, never `Used` or `Measured`.
- Derive cleanup summary from canonical `cleanup_actions` list (if present), not from ad-hoc counters.
- In Compact Gate Log, `Est. Tokens` must be present as a dedicated column and populated from phase-attempt estimates.
    - `draft` rows: show phase-attempt estimated tokens.
    - `phase_entry` rows: render `-` (same phase attempt; no additional token attribution).
- Parallelism Evidence must be rendered from `final_metrics.parallelism`.
    - If `parallelism.evidence_status == "absent"`, render `N/A` values and mark status `absent`.
    - If configured mode requests >1 lane and realized peak is 1, render this as serialized realization (do not claim parallel execution).
    - If lane timeline entries exist but missing start/end, render status `partial` and include warning `parallelism-evidence-incomplete`.

---

## Report Naming

- All benchmark reports are named: `benchmark-report.md`
- This is the single immutable report per run
- Reports are distinguished by the local-time run folder name (e.g., `snake-2026-06-24_09h_37m_34s`), not by report filename
- Never overwrite `benchmark-report.md`; instead create a new run folder with new timestamp

---

## Success Criteria

- All required v1.1 sections are present in exact order.
- Markdown report written to `benchmark-report.md` in the run folder.
- Telemetry JSON written successfully.
- Execution log written successfully.
- Persisted output verification passed (required files exist; required files are non-empty; run-folder naming matches spec).
- Timing math passes validation checks.
- Artifact evidence/provenance checks performed.
- Parallelism Evidence section and footer metadata field are present and consistent with telemetry.
- Status returned as `success`, `partial`, or `invalid`.

---

## Failure Modes

| Condition | Behavior |
|-----------|----------|
| Missing `final_metrics` | Render available fields as `N/A`, set status `partial` |
| Incomplete metrics | Render what exists, add `partial` status |
| AC rows missing in QA but check table shows all PASS and PRD AC exists | Derive AC coverage conservatively; add derivation note |
| Token estimate unavailable | Render token estimate cells as `N/A`; do not fabricate |
| Compact Gate Log token mapping unavailable | Render `Est. Tokens` as `N/A` for affected gate rows; keep status `partial` only if broader token estimate is required by caller |
| Test metrics inconsistent (`total != passing + failing`) | Set status `partial`; render warning and preserve raw numbers |
| Missing phase telemetry (first detection, retry budget available) | Trigger one automatic full workflow retry; do not finalize report yet |
| Completed phases missing per-phase timing | Set status `INVALID`; include `missing-phase-telemetry`; require rerun |
| Required output file missing/empty after write | Set status `invalid`; include explicit file list; do not report success |
| Run folder naming format invalid | Set status `invalid`; include `invalid-run-folder-name`; require compliant rerun |
| Report file write fails | Return in-memory content, set status `partial` |
| JSON write fails | Set status `partial`, include error note |
| Timing math inconsistency | Keep report but set status `partial` and include note |
| Spec section unknown to skill (new section in spec) | Render heading + `[DRIFT]` note; append before Footer Metadata; set status `partial` |
| Skill section missing from spec (section removed from spec) | Skip section; log `[DRIFT]` notice to execution log; do not fail |
| Spec file unreadable at render time | Use built-in fallback order; prepend `⚠️ SPEC DRIFT WARNING` banner to report; set status `partial` |

---

## Pseudocode

```text
function generate_report(final_metrics, virtual_root, benchmark_name, execution_end_time):
    spec = load('.core/specs/benchmark-report-spec.md')
    spec_sections = parse_section_order(spec)   # list of canonical section names
    skill_sections = get_skill_known_sections()  # list of sections this skill can render

    # Drift detection
    drift_notices = []
    unknown_sections = [s for s in spec_sections if s not in skill_sections]   # in spec, not in skill
    removed_sections  = [s for s in skill_sections if s not in spec_sections]  # in skill, not in spec
    for s in unknown_sections:
        drift_notices.append(f"[DRIFT] Section '{s}' is defined in the spec but not implemented in this skill version. Data unavailable.")
    for s in removed_sections:
        log_to_execution_log(f"[DRIFT] Section '{s}' expected by skill but not present in spec. Omitted.")

    if spec is None:
        drift_notices.insert(0, "⚠️ SPEC DRIFT WARNING: .core/specs/benchmark-report-spec.md could not be read at render time. Report generated using built-in fallback section order.")
        spec_sections = skill_sections   # fall back to known sections

    report_filename = "benchmark-report.md"   # single immutable report per run

    report = render_compact_v11(spec_sections, final_metrics, benchmark_name, virtual_root,
                                drift_notices=drift_notices, unknown_sections=unknown_sections)

    validation = validate_v11(report, final_metrics)
    status = "success" if validation.ok else "partial"

    report_path = f"{virtual_root}/{report_filename}"
    json_path = f"{virtual_root}/telemetry.json"
    log_path = f"{virtual_root}/execution-log.txt"

    write_file(report_path, report)
    write_file(json_path, json.dumps(final_metrics, indent=2))
    ensure_execution_log_exists(log_path)

    verification_errors = []
    if not file_exists(report_path): verification_errors.append("missing benchmark-report.md")
    if not file_exists(json_path): verification_errors.append("missing telemetry.json")
    if not file_exists(log_path): verification_errors.append("missing execution-log.txt")
    if file_exists(report_path) and file_size(report_path) <= 0: verification_errors.append("empty benchmark-report.md")
    if file_exists(json_path) and file_size(json_path) <= 0: verification_errors.append("empty telemetry.json")
    if not run_folder_matches_local_timestamp_format(virtual_root, benchmark_name):
        verification_errors.append("invalid-run-folder-name")

    if len(verification_errors) > 0:
        status = "invalid"

    return {
        report_path,
        telemetry_json_path: json_path,
        execution_log_path: log_path,
        report_content: report,
        status,
        verification_errors
    }
```

---

## Notes

- The markdown report is the primary human-facing artifact.
- The telemetry JSON is the primary machine-readable artifact.
- Report generation must be deterministic for cross-run comparability.
