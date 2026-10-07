# Skill: Edge Case Review

## Purpose

Walk every branching path and boundary condition in the provided content and report **only** the cases that lack explicit handling. This is a pure path-tracing method, not an attitude-driven review. Output is findings only — no commentary on overall code quality.

---

## Scope Rules

- **When a diff is provided:** Scan only the diff hunks. List only boundaries directly reachable from the changed lines that lack an explicit guard in the diff.
- **When a full file or function is provided:** Treat the entire content as the scope.
- Do not reference the rest of the codebase unless the provided content explicitly calls external functions.

---

## Inputs

| Input | Required | Description |
|---|---|---|
| `content` | Yes | Diff, full file, or function to review |
| `also_consider` | No | Additional areas to keep in mind during analysis |

---

## Steps

### Step 1: Receive Content

- If content is empty or unreadable: return a single finding with `location: N/A`, `trigger_condition: "Input empty or undecodable"`.
- Identify content type (diff, full file, function).

### Step 2: Exhaustive Path Analysis

Walk every branching path and boundary condition within scope. Report only unhandled ones.

Derive edge classes from the content itself. Common classes include:
- Missing `else` / `default` branches
- Unguarded null / undefined / empty inputs
- Off-by-one conditions in loops
- Arithmetic overflow or underflow
- Implicit type coercion
- Race conditions or concurrency gaps
- Timeout or deadline gaps
- Invalid enum or state values
- Authorization checks on state-changing operations
- External call failure paths (network, file system, database)

For each path: determine whether the content handles it. Collect only unhandled paths.

### Step 3: Validate Completeness

Revisit every edge class identified. Add any newly found unhandled paths. Discard confirmed-handled ones.

### Step 4: Present Findings

Output findings as a structured list:

```markdown
## Edge Case Findings

| Location | Trigger Condition | Suggested Guard | Potential Consequence |
|---|---|---|---|
| [file:line] | [what triggers this gap] | [minimal code sketch] | [what could go wrong] |
```

If no unhandled paths found: output "No unhandled edge cases found."

---

## Output Rules

- Report **only** unhandled paths — discard handled ones silently.
- No editorializing — findings only, no commentary on code style or quality.
- Each finding must be independently actionable.
- `Suggested Guard` must be a minimal sketch (not a full implementation) that closes the specific gap.
