---
name: cleanup-benchmark-artifacts
type: operational
phase: post-execution
status: stable
version: 1.0
author: TARS Benchmark Framework
date: 2026-06-24
---

# Cleanup Benchmark Artifacts

**Purpose:** Safely delete generated source files after benchmark run completion, using manifest provenance and timestamp validation.

**Invoked by:** `benchmark.agent.md` (post-execution, after artifact collection and report generation)

**Safety Model:** Delete ONLY files that:
1. Are listed in the `collection-manifest.json` (proven to be generated during run)
2. Have creation OR modification timestamp >= `execution_start_time`
3. Are inside cleanup scope: `<prompt_output_dir>/` or `docs/` (including nested folders and root-level `docs/*.md` outputs)
4. Are NOT inside `<virtual_root>/` (run outputs are always preserved)
5. Are NOT pre-existing before run start

---

## Input

| Parameter | Type | Required | Description |
|-----------|------|----------|-------------|
| `cleanup_candidates` | list | Yes | Candidate files from `collect-benchmark-artifacts` output (manifest-proven and generated during run) |
| `collection_manifest` | dict | Yes | Full manifest with provenance metadata. Accept both `files[]` (new) and `items[]` (legacy) arrays. |
| `execution_start_time` | string | Yes | Run start timestamp (local machine time) for validation |
| `cleanup_enabled` | bool | No | If false, skip cleanup entirely; default true |

---

## Output

```json
{
  "cleanup_enabled": true,
  "cleanup_actions": [
    {
      "source_path": "docs/prd/snake-game.md",
      "action": "deleted",
      "reason": "manifest-proven, created during run",
      "timestamp": "2026-06-24_09h_45m_41s"
    },
    {
      "source_path": "docs/design/snake-game-architecture.md",
      "action": "deleted",
      "reason": "manifest-proven, created during run",
      "timestamp": "2026-06-24_09h_45m_42s"
    },
    {
      "source_path": "snake/index.html",
      "action": "deleted",
      "reason": "manifest-proven, created during run",
      "timestamp": "2026-06-24_09h_45m_43s"
    },
    {
      "source_path": "README.md",
      "action": "skipped",
      "reason": "pre-existing (created before execution_start_time)",
      "timestamp": "2026-06-24_09h_45m_44s"
    }
  ],
  "cleanup_deleted_count": 3,
  "cleanup_skipped_count": 1,
  "cleanup_errors": []
}
```

---

## Execution Logic

### Pre-execution Validation

1. If `cleanup_enabled == false`, return immediately with `cleanup_actions = []` and `cleanup_deleted_count = 0`.

2. Verify `cleanup_candidates` is a non-empty list. If empty, return:
   ```json
   {
     "cleanup_enabled": true,
     "cleanup_actions": [],
     "cleanup_deleted_count": 0,
     "cleanup_skipped_count": 0,
     "cleanup_errors": []
   }
   ```

3. Verify `collection_manifest` contains provenance array using either `files[]` (new schema) or `items[]` (legacy schema). If neither exists, return error and do NOT delete anything.

4. Normalize provenance entries before loop:
   - `manifest_entries = collection_manifest.files if present else collection_manifest.items`
   - Normalize source path from `source_path` (new) or `source` (legacy)

### Main Loop: Process Each Candidate

For each file in `cleanup_candidates`:

1. **Existence check:**
   - `if file does not exist on disk: append action={path, action: skipped, reason: "file not found at cleanup time", timestamp}`
   - Continue to next candidate.

2. **Cleanup scope validation:**
   - Verify file path is inside one of: `<prompt_output_dir>/` or `docs/` (including nested folders and root-level docs files).
   - `if outside cleanup scope: append action={path, action: skipped, reason: "outside cleanup scope", timestamp}`
   - Continue to next candidate.

3. **Manifest provenance check:**
   - Look up file in normalized manifest entries by source path (`source_path` or `source`).
   - `if not found in manifest: append action={path, action: skipped, reason: "missing provenance in manifest", timestamp}`
   - Continue to next candidate.

4. **Timestamp validation:**
   - Extract `file_created_time` and `file_modified_time` from file system (or manifest, if available).
   - `if file_created_time < execution_start_time AND file_modified_time < execution_start_time: append action={path, action: skipped, reason: "pre-existing and unmodified during run", timestamp}`
   - Continue to next candidate.

5. **Pre-deletion virtual root safety:**
   - `if file path is inside <virtual_root>/: append action={path, action: skipped, reason: "inside virtual root (protected)", timestamp}`
   - Continue to next candidate.

6. **Deletion:**
   - Attempt to delete file from disk.
   - `if delete succeeds: append action={path, action: deleted, reason: "manifest-proven, created during run", timestamp: now}`
   - `if delete fails: append action={path, action: error, reason: "deletion failed: <error_message>", timestamp: now}`
   - Continue to next candidate (do NOT stop on error).

### Post-loop: Build Summary

```
cleanup_deleted_count   = count of actions where action == "deleted"
cleanup_skipped_count   = count of actions where action == "skipped"
cleanup_errors          = list of actions where action == "error"
```

### Audit Logging

Emit to execution log:
```
[CLEANUP] Cleanup enabled: true
[CLEANUP] Processing 5 candidates...
[CLEANUP] Deleted: docs/prd/snake-game.md
[CLEANUP] Deleted: docs/design/snake-game-architecture.md
[CLEANUP] Deleted: snake/index.html
[CLEANUP] Skipped: README.md (pre-existing)
[CLEANUP] Summary: deleted=3, skipped=1, errors=0
[CLEANUP] Cleanup complete.
```

---

## Return Value

Return JSON with all cleanup_actions and summary counts. Benchmark agent will persist this in telemetry.json and include summary in final report footer.

---

## Safety Guardrails

1. **Never delete inside virtual_root/** — all run artifacts are protected.
2. **Never delete pre-existing files** — timestamp check prevents accidental removal of repo files.
   - Exception: pre-existing files that were modified during this benchmark run and are manifest-proven generated outputs are eligible for deletion.
3. **Never delete unmeasured files** — manifest provenance required.
4. **Never stop on error** — all candidates are evaluated, errors are logged but don't halt cleanup.
5. **Always log reasoning** — every decision (deleted/skipped/error) includes explicit reason.

---

## Cleanup Scope Definition

Cleanup is scoped to these generated-source locations (all under repo root):

| Path | Reason |
|------|--------|
| `<prompt_output_dir>/` (e.g., `snake/`) | Implementation artifact location specified in prompt |
| `docs/` (all generated outputs, including `docs/prd/`, `docs/design/`, `docs/state/`, `docs/features/`, `docs/briefs/`, `docs/adr/`, and root-level `docs/*.md`) | Workflow artifacts that are copied into run storage and should be removed from source after successful collection |

Protected roots that are never deleted:
- `<virtual_root>/` (entire run folder)
- Any source file not present in normalized manifest entries (`files[]` or `items[]`)
- Any source file with created/modified timestamp earlier than `execution_start_time`

---

## Error Handling

- **Manifest missing:** Do NOT delete anything; return error in `cleanup_errors`.
- **File not found:** Log as skipped (benign; file may have been moved).
- **Permission denied on delete:** Log as error; continue to next file.
- **Disk full or I/O error:** Log as error; continue to next file.
- **Timestamp parse error:** Log as skipped with reason "timestamp parse error"; continue.

Never throw exception that stops cleanup flow. All errors are collected and returned in output.

---

## Implementation Notes

- Timestamps use local machine time (see spec Timestamp Policy); comparisons are clock-delta based so timezone is irrelevant.
- File system timestamps should be read as-is; if metadata is unavailable, use `file modification time` as proxy.
- Cleanup should run synchronously (blocking) to ensure consistency before report finalization.
- Cleanup runs after artifact collection and before report generation, so action records are captured in telemetry and the report footer.

---

## Testing Strategy

For each test case, verify:

1. **All candidates deleted:** Files in manifest with timestamps >= start_time are gone from disk.
2. **Pre-existing preserved:** Files created before start_time are untouched.
3. **Virtual root protected:** No files inside `<virtual_root>/` are deleted.
4. **Audit logged:** All actions (deleted/skipped/error) appear in execution log.
5. **Summary accurate:** Counts match action list exactly.

---

## See Also

- `collect-benchmark-artifacts.md` — produces `cleanup_candidates` list
- `benchmark.agent.md` — invokes cleanup after artifact collection
- `.core/specs/benchmark-report-spec.md` — defines cleanup summary in report footer
