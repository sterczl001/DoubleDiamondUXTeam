# Multi-Repository Support Specification

**Status:** Draft

**Version:** 1.0

**Date:** 2026-07-03

**Purpose:** Define structural and semantic contracts for TARS-UX multi-repository deployment registries and project-local TARS-UX Project Intelligence (TPI).

---

## Core Contracts

- TARS-UX Core Intelligence (TCI) remains the selected `.core/` system and owns agents, skills, workflow, global gates, routing, schemas, and templates.
- TARS-UX Project Intelligence (TPI) lives under a project-local `.tars-ux/` folder and owns project identity, project instructions, and project knowledge.
- TPI may own `.tars-ux/config/approval.config.json`, which selects or defines
	complete approval presets under the Core approval-governance schema.
- Deployment registries live under `.core/deployment/<deployment-id>/` and are local-only by default.
- Deployment registries bind one selected TCI to registered projects; they do not copy policy, merge project instructions, or create portfolio intelligence.

---

## Path References

Registry-owned paths use structured references.

```json
{ "kind": "relative", "base": "registry", "path": "../project" }
```

```json
{ "kind": "relative", "base": "host", "path": ".tars-ux" }
```

```json
{ "kind": "file-uri", "uri": "file:///D:/Projects/Example" }
```

Rules:

1. `registry` base resolves relative to the directory containing `repository-registry.json`.
2. `host` base resolves relative to the registered host root.
3. Relative paths must be normalized before comparison.
4. Relative path normalization must not escape the declared base for write authorization decisions.
5. Cross-volume or otherwise non-relative Windows paths use `file-uri`.
6. Instruction entrypoints are always host-relative paths.

---

## Semantic Validation Checklist

JSON Schema validates structure only. Implementations must also validate:

1. Duplicate `project_id` values are rejected.
2. Duplicate aliases across active projects are rejected.
3. Duplicate group IDs are rejected.
4. Group members reference active registered projects unless a status command explicitly includes disabled projects.
5. Duplicate host roots bound to conflicting project IDs are rejected.
6. Writable projects validate `.tars-ux/project.json` before writes or rebinds.
7. Read-only projects never create target identity, TPI files, docs, git state, or generated artifacts.
8. Selected-Core identity matches every active writable project's expected Core.
9. Required instruction entrypoints are reported when missing.
10. Optional instruction entrypoints are diagnostics only when missing.
11. Disabled projects are excluded from automatic selection.
12. Nested roots select the closest registered root.
13. Unsupported future `schema_version` or `registry_version` values fail closed.
14. Extra discovered TARS-UX Cores are diagnostics only and are never merged into behavior.
15. Registry writes preserve a last-known-valid backup before mutation.
16. Project approval configuration contains complete matrices, uses only Core
	gate identifiers and modes, and never removes phases or required evidence.

---

## Local Registry Storage

`.core/deployment/**` is ignored by default. Only the scaffold `.core/deployment/.gitkeep` may be committed unless a future approved fixture location is defined outside machine-local deployment catalogs.