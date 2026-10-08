# Skill: Manage Repository Registry

## Purpose

Manage the local TARS-UX multi-repository deployment registry under `.core/deployment/<deployment-id>/` without copying project policy, merging capability registries, or deleting project content.

This skill owns repository lifecycle procedures: `status`, `register`, `register --read-only`, `unregister`, `enable`, `disable`, `select`, `group`, `rebind`, and `init-tpi`.

---

## Required Inputs

| Input | Required | Notes |
|---|---|---|
| `command` | Yes | Lifecycle operation to execute. |
| `deployment-id` | No | Defaults to the active deployment when known. |
| `project-id` | Command-specific | Required for unregister, enable, disable, select, group member checks, and rebind. |
| `host-path` | Command-specific | Required for register and rebind. |
| `read-only` | No | Boolean flag for read-only registration. |
| `selected-core-id` | No | Defaults to `.core/configs/tars-config.yaml` (coreIdentity section). |

---

## Registry Location

Default registry path:

```text
.core/deployment/<deployment-id>/repository-registry.json
```

Backup path:

```text
.core/deployment/<deployment-id>/repository-registry.backup.json
```

`.core/deployment/**` is local-only by default. Do not commit deployment catalogs unless a future approved fixture location is defined outside machine-local deployment folders.

---

## Shared Validation

Before any registry mutation:

1. Read `.core/configs/tars-config.yaml` and extract `coreIdentity.coreId`.
2. Parse the registry if it exists.
3. Validate structure with `.core/specs/repository-registry.schema.json`.
4. Apply semantic validation from `.core/specs/multi-repository-support-spec.md`:
   - duplicate project IDs rejected;
   - duplicate aliases across active projects rejected;
   - duplicate host roots rejected when bound to conflicting projects;
   - duplicate group IDs rejected;
   - group members must reference active registered projects unless status explicitly includes disabled entries;
   - selected-Core identity must match active writable projects;
   - required instruction entrypoints must be reported when missing;
   - unsupported future schema versions fail closed.
5. Normalize all path references before comparison.
6. Preserve a last-known-valid backup before writing a changed registry.

---

## Atomic Write Procedure

For registry mutations:

1. Validate current registry.
2. Write current registry content to `repository-registry.backup.json` if the registry exists and is valid.
3. Build the new registry content.
4. Validate the new registry structurally and semantically.
5. Write to a temporary file in the same deployment folder.
6. Replace `repository-registry.json` with the temporary file.
7. Report exactly what changed and what did not change.

If any validation fails, do not write the new registry.

---

## Commands

### `status`

Read-only operation.

Report:

- selected Core ID, version, and root;
- deployment ID and registry path;
- registry schema and parse result;
- ignored extra Core candidates, when known;
- each project ID and aliases;
- active/disabled state;
- writable/read-only state;
- host kind;
- host root exists/missing;
- TPI root exists/missing/not applicable;
- project identity valid/invalid/missing;
- selected-Core compatibility result;
- required and optional instruction-entrypoint diagnostics;
- stale, moved, ambiguous, or nested-root warnings;
- group IDs and invalid group members;
- aggregate result: `pass`, `pass-with-warnings`, or `fail`.

Do not mutate the registry or target repositories.

### `register <path>`

Writable registration procedure.

1. Normalize `host-path`.
2. Detect host kind: `git-repository`, `git-submodule`, or `folder-workspace`.
3. Check for `.tars-ux/project.json`.
4. If `.tars-ux/project.json` exists, validate it with `.core/specs/tars-project.schema.json` and selected-Core compatibility.
5. If `.tars-ux/project.json` is missing, stop and ask whether to run `init-tpi`; do not create TPI silently.
6. Check duplicate project IDs, aliases, and host roots.
7. Add an active writable registry entry only after validation passes.

### `register <path> --read-only`

Read-only target registration procedure.

1. Normalize `host-path`.
2. Detect host kind when possible.
3. Use registry-owned identity when target TPI is absent.
4. Add an active read-only registry entry.
5. Never create `.tars-ux/`, docs, git state, adapters, routers, or generated files in the target.

### `unregister <project-id>`

Catalog-only mutation.

- Remove the registry entry.
- Do not delete target repositories, `.tars-ux/`, docs, git metadata, adapters, generated files, or backups.
- Report that target content was intentionally left untouched.

### `enable <project-id>` / `disable <project-id>`

Registry-only mutation.

- `enable` includes the project in automatic selection and group operations.
- `disable` preserves the entry but excludes it from automatic selection and group operations.
- Do not mutate target repositories.

### `select <project-id>`

Session-scoped selection.

- Validate the project exists and is active.
- Store selection in session context only.
- Do not persist across sessions in v1.

### `group <group-id>`

Read-only group resolution.

- Resolve project IDs.
- Report invalid or disabled members.
- Preserve project provenance for every result.
- Do not create inheritance, copied policy, or merged capability registries.

### `rebind <project-id> <new-path>`

Registry-only mutation after identity validation.

- Writable projects: validate `.tars-ux/project.json` at the new path before updating.
- Read-only projects: update registry-owned binding without creating target identity.
- Do not regenerate routers, adapters, docs, git metadata, or project knowledge.

### `init-tpi <path-or-id>`

Project write operation that requires explicit current-turn user authorization.

1. Resolve repository context with `operation-type: project-init`.
2. Stop if the project is read-only.
3. Create only the approved `.tars-ux/` template structure from `.core/templates/tpi/`.
4. Populate placeholders from validated project identity inputs.
5. Do not create agents, skills, workflow files, or Core overrides in TPI.

---

## Stop Conditions

Stop before mutation when:

- registry schema version is unsupported;
- registry parsing fails;
- duplicate project IDs, aliases, group IDs, or conflicting host roots are detected;
- selected-Core identity is incompatible for writable registration or rebind;
- read-only registration would require target writes;
- `init-tpi` is requested for a read-only project;
- host path cannot be normalized;
- registry write cannot preserve a backup;
- command intent is ambiguous.

---

## Acceptance

- Status is read-only.
- Register read-only performs no target writes.
- Writable register validates TPI identity when present and does not create TPI silently.
- Unregister removes only the catalog entry.
- Disable preserves the binding and excludes it from automatic selection.
- Rebind validates identity for writable projects.
- Registry writes preserve a last-known-valid backup.
- Every result reports what changed and what was intentionally not changed.