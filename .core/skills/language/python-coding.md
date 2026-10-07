# Skill: Python Coding Guidelines

## Purpose

Define coding standards for Python scripts and modules in this repository. These guidelines ensure robustness, maintainability, and professional error handling for utility scripts, automation tools, and build/deployment scripts.

**Trigger:** Load this skill when generating, reviewing, or improving Python code.

---

## Important: Patterns, Not Templates

These are patterns to adapt, not copy-paste templates.

- Example constants and thresholds are illustrative, not universal defaults.
- Always adapt values (timeouts, file-size thresholds) to the script domain.
- Keep the underlying principles stable:
  1. Validate before expensive operations.
  2. Use clear, actionable errors (reason + suggestion).
  3. Use timeouts for external commands.
  4. Verify outputs after each critical step.

---

## Core Principles

- Keep scripts small, focused, and purpose-driven.
- Prefer explicit, readable code over clever shortcuts.
- Preserve existing behavior unless a change is explicitly requested.
- Fail with clear, actionable error messages.
- Keep command-line interfaces stable for existing workflows.

---

## Script Layout

- Start with a concise module docstring (purpose, usage, requirements).
- Organize imports in this order: standard library, third-party, local modules.
- Define configuration constants near the top of the file.
- Keep one clear `main()` entrypoint with explicit exit codes.

Suggested exit codes:
- `0` — success
- `1` — operation failed
- `2` — fatal/pre-flight failure
- `130` — interrupted by user

---

## Environment and Dependencies

- Use the project virtual environment (`.venv`) for Python tooling.
- Keep dependencies minimal and documented.
- Avoid introducing heavy new packages when built-in modules are sufficient.

---

## Validation Strategy (Three Layers)

### 1 — Pre-flight Checks
- Input path exists and is readable.
- Output location is writable.
- Required tools are available in `PATH`.
- Sufficient disk space exists for the operation.

### 2 — Mid-Process Checks
- Verify each major step before continuing.
- Capture and inspect command return codes.
- Record diagnostic output in verbose/debug mode.

### 3 — Post-Execution Checks
- Output files were created at expected locations.
- Output sizes are plausible for the artifact type.
- Optional integrity checks (hash/format-specific) are passed.

---

## I/O and Paths

- Use repository-relative paths where practical.
- Validate input paths and emit clear errors when files are missing.
- Avoid destructive filesystem operations unless explicitly required.
- Use `pathlib.Path` for all path handling.
- Prefer atomic/defensive file operations where practical.

---

## Logging and Output

- Keep output concise and operationally useful.
- Prefer deterministic, parse-friendly messages for automation steps.
- Do not print secrets, tokens, or sensitive values.
- Recommended flags: `--verbose` (debug-level), `--quiet` (warnings/errors only), optional `--log <file>`.

Error messages must include:
- what failed,
- why it failed (reason),
- what to do next (suggestion).

---

## External Command Execution

- Always use `subprocess.run(...)` with an explicit `timeout`.
- Capture `stdout`/`stderr` for diagnostics (`capture_output=True`, `text=True`).
- Check `returncode` and classify common error categories when possible.
- Never use `os.system(...)` for production automation logic.

---

## Cleanup and Resource Safety

- Use `try/finally` or context managers for temporary files/directories.
- Always clean up temporary artifacts, including on failure paths.
- If cleanup fails, emit a warning with manual remediation guidance.

---

## Argument Parsing

- Use `argparse` with clear help text and realistic examples.
- Prefer explicit flags over implicit behavior.
- Keep command-line interfaces backward compatible unless the user requests a redesign.

---

## Anti-Patterns to Avoid

- Bare `except:` blocks.
- Missing subprocess timeouts.
- Silent failures without context.
- Generic error messages without next actions.
- Skipping output verification.
- `os.system(...)` for automation logic.

---

## Definition of Done

- Script runs successfully in the project virtual environment.
- Behavior is consistent with current workflows.
- Document any new dependency.
- User-facing messages are clear and human-readable.
- Pre-flight validation exists for key inputs and prerequisites.
- External commands have timeouts and captured diagnostics.
- Temporary resources are always cleaned up.
- Errors include reason and suggestion.

---

## Reference Snippets

### Safe Subprocess with Timeout

```python
import subprocess

result = subprocess.run(
    ["tool", "--version"],
    capture_output=True,
    text=True,
    timeout=30,
)

if result.returncode != 0:
    raise RuntimeError(f"tool failed: {result.stderr.strip()}")
```

### Reason + Suggestion Style Errors

```python
from pathlib import Path

input_path = Path("input.txt")
if not input_path.exists():
    print("[ERROR] Input file missing")
    print("  Reason: file does not exist at the specified path")
    print("  Suggestion: verify the path and try again")
    raise SystemExit(2)
```

### Three-Layer Validation Pattern

```python
def preflight(input_path: Path, output_dir: Path) -> None:
    if not input_path.exists():
        raise FileNotFoundError(f"Input not found: {input_path}")
    if not output_dir.exists():
        output_dir.mkdir(parents=True)

def postcheck(output_path: Path) -> None:
    if not output_path.exists() or output_path.stat().st_size == 0:
        raise RuntimeError(f"Output was not produced: {output_path}")
```

### Argparse with Verbosity

```python
import argparse

parser = argparse.ArgumentParser(description="Tool purpose")
parser.add_argument("input", help="Path to input file")
group = parser.add_mutually_exclusive_group()
group.add_argument("--verbose", action="store_true", help="Debug output")
group.add_argument("--quiet", action="store_true", help="Errors only")
args = parser.parse_args()
```
