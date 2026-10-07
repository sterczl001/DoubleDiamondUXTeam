# Collect Benchmark Artifacts

## Purpose

Post-execution skill that collects all artifacts produced by the real TARS workflow and moves them into the benchmark run's `output/` folder. Called by the Benchmark agent after all phases complete, before the report is generated.

Agents write artifacts to the locations specified by the demo prompt (e.g. `snake/`, `Dashboard/`). This skill discovers those locations and consolidates everything into the run folder so the benchmark report has a single known root to inspect.

---

## Responsibilities

1. **Discover implementation artifacts** from the prompt's output location (e.g., `snake/`, `Dashboard/`)
2. **Copy implementation to dual locations:**
   - Primary: `<virtual_root>/output/<prompt_output_dir>/` (preserves original structure and execution context)
   - Secondary: `<virtual_root>/artifacts/code/` (for artifact inventory in benchmark report)
3. **Collect workflow phase artifacts** from standard locations (prd, design, tests, docs)
4. **Record a collection manifest** — write `<virtual_root>/output/collection-manifest.json` with source paths, destination paths, file sizes, and timestamps
5. **Validate completeness** — check that each artifact folder has at least one real file; flag missing output as `partial`
6. **Return collected file list** — so `aggregate-benchmark-metrics` and `generate-benchmark-report` can build the artifact inventory

---

## Inputs

| Input | Type | Required | Description |
|-------|------|----------|-------------|
| `prompt_path` | string | Yes | Path to the demo prompt file that was executed |
| `virtual_root` | string | Yes | Absolute path to the benchmark run folder |
| `execution_start_time` | string | Yes | Local machine time; only files created after this timestamp are collected |
| `artifact_output_root` | string | No | Phase-range mode only. When set (e.g. `<virtual_root>/artifacts/`), executed phases wrote here instead of canonical `docs/`; collect from this root and do not treat canonical `docs/` as a run source. |
| `seeded_phases` | list | No | Phase-range mode only. Read-only seed artifacts (`{phase, artifact_path, source}`) recorded for provenance; copied into `artifacts/` for the report but never counted as produced artifacts. |

---

## Outputs

| Output | Type | Description |
|--------|------|-------------|
| `output_root` | string | Absolute path to `<virtual_root>/output/` |
| `collected_files` | list | List of `{source, destination, size_bytes, phase_hint}` records |
| `original_source_files` | list | Dedupe-by-source list of original artifacts created by workflow agents (this is the metric source for artifact counts) |
| `storage_copy_files` | list | All copied files in run storage locations (output/ and artifacts/) |
| `cleanup_candidates` | list | List of source files eligible for safe post-run cleanup (manifest-proven and created during run) |
| `manifest_path` | string | Absolute path to `collection-manifest.json` |
| `status` | string | `success` or `partial` |
| `warnings` | list | Any missing or empty source directories |

---

## Output Location Detection

Parse the demo prompt for output location using this priority order:

### 1. Explicit directive (highest priority)

Match patterns:
- `Output location: ... \`<path>\``
- `output location: <path>`
- `outputs must be created under \`<path>\``
- `must be created under the \`<path>\` directory`

Example: `All generated artifacts must be created under the \`./Dashboard/\` directory.` → `Dashboard/`

### 2. Inline path reference (fallback)

Match patterns:
- `under \`<path>/\``
- `in \`<path>/\``
- `into \`<path>/\``

Example: `Build a browser-based Snake game under \`snake/\`` → `snake/`

### 3. Convention fallback (last resort)

If no path is found, use these default scan locations:
- `src/`, `app/`, `dist/`, `output/`, `build/`, `out/`

---

## Collection Logic

```text
function collect_artifacts(prompt_path, virtual_root, execution_start_time):
    source_dirs = detect_output_locations(prompt_path)

    output_root = f"{virtual_root}/output"
    artifacts_code_root = f"{virtual_root}/artifacts/code"
    create_dir(output_root)
    create_dir(artifacts_code_root)

    collected = []
    original_source_files = []
    storage_copy_files = []
    cleanup_candidates = []
    warnings = []

    for source_dir in source_dirs:
        if not exists(source_dir):
            warnings.append(f"Source directory not found: {source_dir}")
            continue

        files = scan_recursively(source_dir, created_after=execution_start_time)

        if len(files) == 0:
            warnings.append(f"No new files found in: {source_dir}")
            continue

        for file in files:
            # DUAL COPY: Primary (output/) + Secondary (artifacts/code/)
            dest_primary = f"{output_root}/{relative_path(file, source_dir)}"
            dest_secondary = f"{artifacts_code_root}/{basename(file)}"
            
            copy_file(file, dest_primary)      # output/ preserves structure
            copy_file(file, dest_secondary)    # artifacts/code/ for report inventory
            
            collected.append({
                source: file,
                destination_primary: dest_primary,
                destination_secondary: dest_secondary,
                size_bytes: file_size(dest_primary),
                phase_hint: infer_phase(file)   # .md -> doc, .html/.js/.ts -> code, test*.* -> tests
            })

            # Original artifact identity (for report metrics): unique source path only.
            original_source_files.add_unique(file)
            storage_copy_files.append(dest_primary)
            storage_copy_files.append(dest_secondary)

            # Candidate for optional end-of-run cleanup.
            # Include all manifest-proven files generated in this run.
            # Final deletion safety checks (path scope + protected roots + provenance) run in cleanup skill.
            if created_after(file, execution_start_time):
                cleanup_candidates.append(file)

    manifest = {
        run_id: basename(virtual_root),
        collected_at: iso_now(),
        source_dirs: source_dirs,
        files: collected,
        items: collected,   # compatibility alias for legacy consumers
        warnings: warnings
    }

    write_json(f"{output_root}/collection-manifest.json", manifest)

    status = "success" if len(collected) > 0 else "partial"

    return {
        output_root,
        collected_files: collected,
        original_source_files,
        storage_copy_files,
        cleanup_candidates,
        manifest_path: f"{output_root}/collection-manifest.json",
        status,
        warnings
    }
```

---

## Phase Hinting

When building the collected file list, infer the producing phase using these heuristics:

| File pattern | Phase hint |
|---|---|
| `prd*.md`, `requirements*.md` | Phase 2 (Analyst) |
| `design*.md`, `architecture*.md` | Phase 3-4 (Architect) |
| `*.html`, `*.js`, `*.ts`, `*.css`, `*.py` | Phase 5 (Developer) |
| `test*.*`, `*spec*.*`, `*_test.*` | Phase 6 (QA) |
| `README.md`, `docs/*.md`, `documentation*` | Phase 8 (Documentation Writer) |
| Anything else | Unknown |

Phase hint is informational only — it is not a guarantee. The benchmark report uses it to populate the Artifact Inventory table under `Producing Agent`.

---

## Run Folder Structure After Collection

```
<virtual_root>/
|-- output/                          <- collected prompt output (this skill)
|   |-- snake/                       <- original structure preserved
|   |   `-- index.html
|   `-- collection-manifest.json     <- collection audit record
|-- artifacts/                       <- workflow docs (prd, design, tests, docs)
|   |-- prd/
|   |-- design/
|   |-- code/                        <- may overlap with output/ for code artifacts
|   |-- tests/
|   `-- docs/
|-- benchmark-report.md
|-- telemetry.json
`-- execution-log.txt
```

Note: `output/` preserves the original directory structure from the prompt. Original source directories are vacated (moved, not copied) — files exist only in `output/` after collection. `artifacts/` is the structured canonical location used by workflow doc outputs (prd, design, tests, docs). The benchmark report references both.

---

## Failure Modes

| Condition | Behavior |
|-----------|----------|
| No output location detected in prompt | Use convention fallback; log warning |
| Source directory missing | Skip; log warning; set status `partial` |
| No files found after execution | Set status `partial`; log warning in report |
| Move fails for individual file | Skip file; log error; continue collection |
| Source dir not empty after move | Log warning; partial collection only |
| Manifest write fails | Continue; return in-memory manifest |

---

## Phase-Range Runs

When `artifact_output_root` is provided (bounded-window benchmark), executed phases wrote their artifacts under `<virtual_root>/artifacts/` instead of canonical `docs/`. In that mode:
- Collect executed-phase artifacts from `artifact_output_root`; do **not** scan or move canonical `docs/` as a run source (it holds read-only seeds).
- Copy each `seeded_phases[]` artifact into the run's `artifacts/` for report provenance, tagged as seed (`source: prerequisite | auto-detected`). Seeds are **never** counted as produced artifacts and are excluded from `cleanup_candidates`.
- Canonical `docs/` artifacts must remain byte-unchanged after collection.

---

## Cleanup Note

This skill only **identifies** `cleanup_candidates` (manifest-proven files generated during the run). All deletion rules, safety guardrails, and cleanup accounting live in `.core/skills/operational/cleanup-benchmark-artifacts.md` — the single source of truth for cleanup.