# Shared Skill: Resolve Repository Context

## Purpose

Resolve the selected repository context for read-only, mutating, documentation, git, status, and project-initialization operations in multi-repository TARS-UX deployments.

This skill is the shared boundary that prevents agents from guessing where writes should land. It returns a structured context packet or stops before writes begin.

---

## Parameters

| Parameter | Required | Values | Notes |
|---|---|---|---|
| `operation-type` | Yes | `read-only` `mutating` `git-write` `docs-write` `project-init` `status` | Determines write guard behavior. |
| `workspace-prefix` | No | `[workspace:<id-or-alias>]` | Chat target for mutating operations. |
| `project-id` | No | safe slug or alias | Explicit command/CLI target. |
| `host-path` | No | path | Explicit host path target. |
| `current-path` | No | path | Current file/workspace path if known. |
| `group-id` | No | safe slug | Read-only group scope. |
| `session-selection` | No | project ID | Session-scoped selected project. |
| `registry-path` | No | path | Defaults to active `.core/deployment/<deployment-id>/repository-registry.json` when configured. |

---

## Output Packet

Return this packet to downstream agents when resolution succeeds:

```yaml
repository-context:
  mode: single-repo | registry
  operation-type: <operation-type>
  project-id: <id-or-null>
  selection-source: no-registry | workspace-prefix | project-id | host-path | current-path | session-selection | group
  host-root: <path-or-null>
  tpi-root: <path-or-null>
  read-only: true | false
  active: true | false
  write-allowed: true | false
  group-id: <group-id-or-null>
  diagnostics:
    - <diagnostic>
```

If resolution fails, stop and return a blocking diagnostic instead of a writable context.

---

## Step 1: Detect Registry Mode

Resolve the registry inside this selected UX Core only. Writable project identity
comes from `.tars-ux/project.json` with `selected_core.core_id: tars-ux-core`;
never use `.tars/project.json` as fallback or merge registries across Cores.

1. If no deployment registry is configured or present, return `mode: single-repo` and `selection-source: no-registry`.
2. In single-repo mode, preserve existing TARS-UX behavior. Do not require a workspace prefix.
3. If a registry exists, parse it using `.core/specs/repository-registry.schema.json`.
4. Unsupported future `schema_version` or `registry_version` values fail closed.
5. If parsing fails for any operation except status, stop with a registry diagnostic.
6. For status, report parse failure and do not mutate files.

---

## Step 2: Normalize Inputs

1. Extract `workspace-prefix` only when it appears at the start of the chat request.
2. Normalize project IDs and aliases as safe slugs.
3. Normalize paths before comparison.
4. Resolve structured path references according to `.core/specs/multi-repository-support-spec.md`.
5. Do not authorize writes from unresolved, unnormalized, or base-escaping paths.

---

## Step 3: Read-Only Resolution

For `read-only` and `status` operations:

1. Explicit `project-id` or alias wins.
2. Explicit `host-path` wins after validation.
3. `current-path` selects the closest active registered root.
4. `session-selection` applies only when `current-path` does not identify another project.
5. `group-id` selects an explicit read-only group scope.
6. If several active projects remain possible, stop with an ambiguity diagnostic.

Read-only group results must preserve `project-id` and source path provenance for every item.

---

## Step 4: Mutating Resolution

For `mutating`, `git-write`, `docs-write`, and `project-init` operations:

1. If no registry exists, preserve current single-repo behavior.
2. If more than one active writable project is registered, require `workspace-prefix`, explicit `project-id`, or equivalent CLI flag.
3. If exactly one active writable project exists and `current-path` is inside it, selection may proceed, but the selected project must be reported.
4. If the selected project is read-only, stop before writes.
5. If the selected project is disabled, stop before writes.
6. If the selected project host root is missing or cannot be validated, stop before writes.
7. `project-init` must stop for read-only projects even if registry mutation would otherwise be allowed.
8. Return `write-allowed: true` only for active writable projects with validated host roots.

---

## Step 5: Diagnostics

Diagnostics should be compact by default and include:

- selected Core ID and registry path when registry mode is active;
- selected project ID and selection source;
- read-only, disabled, missing host, missing TPI, and compatibility states;
- missing required instruction entrypoints;
- invalid group members;
- ambiguity candidates when selection is not deterministic.

Do not print secrets or arbitrary project file contents in diagnostics.

---

## Blocking Conditions

| Condition | Behavior |
|---|---|
| Registry schema unsupported | Stop, fail closed. |
| Mutating request with multiple writable projects and no target | Stop before writes; request `[workspace:<id>]`. |
| Selected project is read-only | Stop before writes. |
| Selected project is disabled | Stop before writes. |
| Selected host root missing | Stop before writes. |
| Path normalization escapes declared base | Stop before writes. |
| Ambiguous project selection | Stop and list candidates. |
| Group used for mutating operation | Stop; require explicit per-project authorization. |

---

## Guardrails

- This skill resolves context only; it does not write files.
- Do not create `.tars-ux/` from this skill.
- Do not mutate `.core/deployment/` from this skill.
- Do not inspect unregistered sibling repositories.
- Do not merge project policies or capability registries.
- Do not allow TPI instructions to bypass TARS-UX Core gates, SCP rules, or safety.