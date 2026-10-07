# Skill: Refactor Code

## Purpose

Restructure existing code without changing observable behavior. Every step prioritizes safety: establish a baseline first, change in small increments, verify behavior is preserved after each increment, and stop immediately if scope creep is detected.

---

## When to Use

Use this skill when:
- The user requests a refactor of existing code with no functional change.
- The task is to improve code structure, naming, layering, or readability without adding features.
- The `init-refactor.md` prompt has been used and the Developer is executing the refactoring workflow.

Do not use this skill when:
- The goal is to add new behavior — use `implement-feature.md` instead.
- The refactoring scope has not been agreed with the user — clarify before starting.

---

## Phase Entry Gate

**Step 0 — Before starting.** Ask the user explicitly:

> *"The refactoring scope is confirmed. Shall I proceed?"*

Resolve the entry through `.core/skills/shared/resolve-approval.md` for
`phase-entry` before changing code.

---

## Steps

### 1. Confirm scope

Before reading any code, confirm in writing what is in scope and what is explicitly out of scope. Example:

> **In scope:** Rename `ToolMgr` → `ToolManagementService`; extract private method `BuildQuery` into a dedicated `QueryBuilder` class.
> **Out of scope:** No behavior changes. No new endpoints. No new tests for new behavior.

Present the scope statement to the user and confirm. Do not proceed until the user agrees.

---

### 2. Establish a test baseline

Before touching any code:

1. Run the existing test suite in the affected scope. Record:
   - Number of tests passing.
   - Any pre-existing failures (document them — do not fix them as part of this refactor).
2. If no automated tests cover the code being refactored, state this explicitly:
   > *"No automated tests cover this scope. Behavioral equivalence cannot be automatically verified. Shall I proceed with manual verification checkpoints instead?"*
   Only proceed if the user explicitly agrees.

---

### 3. Read all files to be modified

Read every file in the refactor scope before changing anything. Do not modify files you have not read.

---

### 4. Refactor incrementally

Apply changes in small, independent increments. After each increment:

1. Verify compilation (no new errors).
2. Run the test suite. All tests that passed in Step 2 must still pass.
3. If any test fails, stop immediately. Diagnose whether the failure is a behavior regression before continuing.
4. Report progress to the user at each checkpoint.

**Default increment order** (adapt to the specific refactor):
1. Rename symbols (classes, methods, variables) — lowest risk.
2. Move code between files or layers — medium risk.
3. Extract classes or methods — medium risk.
4. Restructure control flow — highest risk; proceed one block at a time.

---

### 5. Scope guard — do not add behavior

At every step, verify the change is purely structural:

- **No new public API surface** (no new endpoints, no new public methods not present before).
- **No changed method signatures** unless the rename is the explicit goal.
- **No new dependencies** (no new NuGet packages, no new service registrations).
- **No logic changes** — if you find a bug, document it and stop. Do not fix bugs during a refactor.

If any planned step would add behavior or change observable output, stop and ask the user before continuing.

---

### 6. Final verification

After all increments are complete:

1. Run the full test suite. All tests that passed before the refactor must still pass.
2. Review the diff for any unintended changes. Remove any change outside the agreed scope.
3. Verify compilation and static analysis are clean.

---

### 7. Produce a change summary

List all files modified, with a one-line description of each change:

```markdown
## Refactor Summary
- `ToolMgr.cs` → renamed to `ToolManagementService.cs`; no logic changes.
- `ToolController.cs` → updated injection type to `IToolManagementService`.
- `QueryBuilder.cs` → new file; extracted `BuildQuery` method from `ToolManagementService`.
```

---

## Expected Output

- All originally-passing tests still pass.
- No new public API surface or behavior added.
- A clean, readable change summary of all modified files.
- Static analysis passes with no new warnings.
