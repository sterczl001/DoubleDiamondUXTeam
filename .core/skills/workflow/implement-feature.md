# Skill: Implement Feature

## Purpose

Implement an approved feature design faithfully, safely, and in alignment with current repository conventions and coding guidelines.

---

## When to Use

Use this skill when:
- The architecture design has been approved.
- Implementation scope is confirmed (from a saved plan file or in-session plan).
- The user explicitly requests implementation of a defined feature.

Do not use this skill when:
- The design has not been approved.
- The implementation scope is unclear.
- The scope is unclear — ask the user to clarify before writing any code.

---

## Steps

0. **Draft Gate - file-system verification.** Before anything else, read required prerequisite status-bearing files from disk (never rely on conversation context):
   - Architecture design: `docs/design/<feature-name>.md`
   - PRD: `docs/prd/<feature-name>.md`

   Read each `Status` and invoke `resolve-approval` for `prd-approval` and
   `architecture-approval`. Stop on a missing file, rejected status, or
   unresolved gate.

   If an implementation plan file exists at `docs/design/<feature-name>-implementation-plan.md`, read it as supporting context. Its `Status` should be `Informal`. If the file is absent, continue using the approved in-session plan context (backward-compatible path).

0a. **Phase Entry Gate.** After artifact gates clear, invoke
`resolve-approval` for the separate `phase-entry` event.

1. **Confirm implementation scope.** Confirm either: (a) an implementation plan file exists and includes explicit file targets, step order, dependencies, and checkpoints, or (b) an equivalent plan was presented and approved in-session. If scope is incomplete, stop and produce or update the plan first.

2. **Ask about sibling folder inspection.** Before reading any existing code, ask the user:

   > "Do you want me to search for similar examples in sibling folders first?  
   > Backend and frontend projects follow the platform-specific naming conventions defined in `.core/configs/<platform>.config.md`."

   - If yes: read `.core/configs/<platform>.config.md` directly using its full path (do not search for it) to identify backend and frontend sibling folders, then inspect them for implementation patterns.
     - Reuse naming conventions, validation patterns, and structural patterns where they fit.
     - Adapt patterns to this feature — do not copy code blocks directly.
   - If no: proceed using repository-internal patterns only.

3. **Inspect all files to be modified.** Read every file you plan to change before writing any code. Understand the full existing implementation before touching it.

4. **Follow the implementation order.** Use the following default order unless the approved plan specifies otherwise:
   - Domain model (entities, value objects, enums)
   - Persistence layer (schema migrations, repositories)
   - Application / service layer (services, commands, queries, handlers)
   - API layer (controllers, DTOs, validators)
   - Frontend (components, services, state)
   - Infrastructure (DI registration, configuration, startup)

5. **Implement each step.** For each step in the plan:
   - Read the relevant existing files.
   - Write the minimum code necessary to fulfill the requirement.
   - Follow the coding guidelines in `instructions/coding-guidelines.md`.
   - Do not introduce changes outside the defined scope of this step.

   **Database schema migrations — apply these rules:**
   - Always write migrations as **backward-compatible additive changes** first (add columns as nullable, add tables without breaking existing references).
   - Never rename or drop columns in the same migration as a code deployment — use a multi-step approach: add new column → deploy code → remove old column.
   - Include a **rollback script** or clearly document how to reverse the migration.
   - Never apply migrations to a production database without explicit user approval.
   - Verify that the migration runs cleanly on a fresh schema and on top of the latest existing schema.

6. **Checkpoint after each layer.** After completing each layer (domain, service, API, frontend), provide a brief summary of what was implemented and ask whether the user wants to review before continuing.

7. **Verify compilation.** After all steps are complete, confirm that the code compiles and that no static analysis errors have been introduced.

7a. **Verify runtime state.** For features involving integration points (messaging consumers, service connections, subscriptions), verify actual runtime state after deployment — not log output alone. Logs may report success even when a feature silently fell back to a no-op. Confirm that the system shows the expected active state (e.g., consumers registered, ports bound).

8. **Produce a change summary.** List all files created or modified, with a brief description of each change.

---

## Expected Output

- Source files implementing the approved feature.
- No changes outside the approved scope.
- All code compiling cleanly with no static analysis errors.
- A change summary listing all modified or created files and the purpose of each change.

---

## Guardrails

- Do not start without an approved architecture design and a confirmed implementation scope.
- If a saved implementation plan file exists, treat it as supporting guidance; it is not a gating approval artifact.
- Do not add features, configuration options, or abstractions not in the approved design.
- Do not refactor or clean up unrelated code during implementation.
- Do not add NuGet packages or npm packages without user approval.
- Do not introduce new design patterns not already present in the codebase unless explicitly approved in the architecture design.
- If a conflict is discovered between the approved design and existing code, stop and report before continuing.
- If the scope appears larger than anticipated, checkpoint with the user before writing more code.

---
