# Validate Demo Input

## Purpose

Pre-execution skill that validates benchmark input and sets up the virtual root directory structure for a benchmark run.

## Responsibilities

1. **Input validation:**
   - Verify path starts with `demo/` (in `/demo` folder)
   - Verify file exists and is readable
   - Verify file is markdown format
   
2. **Benchmark name extraction:**
   - Extract name from filename: `demo/prompt_snake.md` → `snake`

3. **Output location detection:**
   - Parse the prompt file for an explicit `Output location:` directive or inline path reference (e.g. `under \`snake/\``, `under \`./Dashboard/\``)
   - Record as `prompt_output_dir` — passed to `collect-benchmark-artifacts` after execution
   - If no location found, record `prompt_output_dir` as `null`; collection will use convention fallback

4. **Timestamp generation:**
    - Generate local machine timestamp in format `YYYY-MM-DD_HHh_MMm_SSs` (example: `2026-06-23_14h_30m_25s`)

5. **Virtual root creation:**
   - Create folder: `/demo/benchmarks/runs/<benchmark-name>-<timestamp>/`
   - Create subfolders: `artifacts/{prd,design,code,tests,docs}/`, `output/`
   - Create execution log file (empty): `execution-log.txt`
   - Create artifact manifest file: `artifacts/manifest.md` describing expected phase outputs and requiring phase-specific artifacts
   - Do not create phase artifacts here; those must come from the respective workflow agents
   
5. **Return metadata:**
   - All paths needed for downstream phases

## Inputs

| Input | Type | Required | Description |
|-------|------|----------|-------------|
| `input_path` | string | Yes | Relative path to demo prompt file (e.g., `demo/prompt_snake.md`) |

## Outputs

| Output | Type | Description |
|--------|------|-------------|
| `benchmark_name` | string | Extracted name from file (e.g., `snake`) |
| `timestamp` | string | Local timestamp format `YYYY-MM-DD_HHh_MMm_SSs` (e.g., `2026-06-23_14h_30m_25s`) |
| `virtual_root` | string | Absolute path to virtual root folder |
| `artifact_prd_path` | string | Path to `artifacts/prd/` |
| `artifact_design_path` | string | Path to `artifacts/design/` |
| `artifact_code_path` | string | Path to `artifacts/code/` |
| `artifact_tests_path` | string | Path to `artifacts/tests/` |
| `artifact_docs_path` | string | Path to `artifacts/docs/` |
| `output_root` | string | Path to `output/` subfolder in virtual root |
| `prompt_output_dir` | string | Detected output location from prompt (e.g. `snake/`, `Dashboard/`); `null` if not found |
| `status` | string | `valid` or `invalid` |
| `error_message` | string | Error details (if invalid) |

## Success Criteria

- ✓ Input path is within `/demo` folder
- ✓ File exists and is readable
- ✓ Virtual root folder created successfully
- ✓ All artifact subfolders created successfully
- ✓ `execution-log.txt` initialized
- ✓ `artifacts/manifest.md` initialized
- ✓ Phase artifact files can be created for all expected folders (README-only markers are insufficient)
- ✓ Artifact provenance can be recorded per file (phase, producing agent, evidence note)
- ✓ Phase artifacts must be attributable to the actual workflow agent for that phase, not the benchmark agent
- ✓ Status returned as `valid`

## Failure Modes

| Condition | Behavior |
|-----------|----------|
| Path outside `/demo/` | Status: `invalid`, error: "Path must be in /demo folder" |
| File not found | Status: `invalid`, error: "File does not exist: <path>" |
| File not readable | Status: `invalid`, error: "File is not readable or not UTF-8" |
| Invalid markdown | Status: `invalid`, error: "File does not appear to be markdown format" |
| Virtual root creation fails | Status: `invalid`, error: "Could not create virtual root directory: <reason>" |
| Subfolder creation fails | Status: `invalid`, error: "Could not create artifact subfolders: <reason>" |

## Pseudocode

```
function validate_and_create_virtual_root(input_path):
    # Check path
    if not input_path.startswith("demo/"):
        return {status: "invalid", error: "Path must be in /demo folder"}
    
    if not file_exists(input_path):
        return {status: "invalid", error: "File does not exist"}
    
    if not file_readable(input_path):
        return {status: "invalid", error: "File is not readable"}
    
    # Extract name
    benchmark_name = extract_filename_stem(input_path)  # "prompt_snake.md" → "snake"
    
    # Generate timestamp (local machine time — see .core/specs/benchmark-report-spec.md Timestamp Policy)
    timestamp = local_now()  # "2026-06-24_09h_37m_34s" (format: YYYY-MM-DD_HHh_MMm_SSs)
    
    # Create virtual root
    virtual_root = f"/demo/benchmarks/runs/{benchmark_name}-{timestamp}"
    
    try:
        mkdir_recursive(virtual_root)
        mkdir_recursive(f"{virtual_root}/artifacts/prd")
        mkdir_recursive(f"{virtual_root}/artifacts/design")
        mkdir_recursive(f"{virtual_root}/artifacts/code")
        mkdir_recursive(f"{virtual_root}/artifacts/tests")
        mkdir_recursive(f"{virtual_root}/artifacts/docs")
        
        # Initialize execution log
        create_file(f"{virtual_root}/execution-log.txt", content="")
        create_file(
            f"{virtual_root}/artifacts/manifest.md",
            content="""# Artifact Manifest\n\nThis benchmark run must populate each phase folder with at least one tangible, phase-specific artifact file. README-only markers do not count as evidence. Each artifact must be traceable to a producing phase and agent.\n\n- prd/ — requirements and problem framing artifacts\n- design/ — architecture and implementation design artifacts\n- code/ — source code or implementation artifacts\n- tests/ — test cases, smoke checks, or validation artifacts\n- docs/ — user-facing or technical documentation artifacts\n"""
        )
        
    except Exception as e:
        return {status: "invalid", error: f"Directory creation failed: {e}"}
    
    # Return metadata
    return {
        status: "valid",
        benchmark_name: benchmark_name,
        timestamp: timestamp,
        virtual_root: virtual_root,
        artifact_prd_path: f"{virtual_root}/artifacts/prd",
        artifact_design_path: f"{virtual_root}/artifacts/design",
        artifact_code_path: f"{virtual_root}/artifacts/code",
        artifact_tests_path: f"{virtual_root}/artifacts/tests",
        artifact_docs_path: f"{virtual_root}/artifacts/docs",
    }
```

## Notes

- All paths are absolute (workspace-relative).
- The virtual root is immutable once created (no overwrites).
- If validation fails at any point, return immediately with error details.
- Do not proceed to telemetry capture until status is `valid`.
