# Skill: C/C++ Coding Guidelines

## Purpose

Define coding standards for C and C++ source files. These guidelines ensure safety, robustness, maintainability, and professional engineering quality. They apply to both C and C++ unless a rule explicitly states otherwise.

**Trigger:** Load this skill when generating, reviewing, or improving C or C++ code.

---

## Important: Patterns, Not Templates

These are patterns to adapt, not copy-paste templates.

- Example constants and thresholds are illustrative, not universal defaults.
- Always adapt values and structures to the project domain.
- Keep the underlying principles stable:
  1. Write defensively — validate inputs and handle edge cases.
  2. Keep code modular — clear responsibility per module.
  3. Prefer explicit behavior — no implicit conversions or hidden side effects.
  4. Test and verify — verify every change.

---

## Architecture and Code Quality

- Always write comments to explain logic, intent, and important decisions — not to restate obvious syntax.
- Use defensive coding practices to prevent bugs and handle edge cases.
- Keep code modular; avoid monolithic source files.
- Preserve behavior while refactoring.
- Centralize constants and configuration; avoid magic numbers and hardcoded metadata.
- Keep code readable and maintainable with clear boundaries per module.
- Remove legacy or unused modules after replacement to avoid dead code.

## Composition and Extension Boundaries

- Keep the composition root (`main.cpp` or `main.c`) focused on boot sequence and high-level wiring only.
- Do not move domain logic, parsing, state mutation, or rendering back into the composition root.
- Place new behavior in the narrowest existing module first; create a new module only when responsibility is clearly distinct.

## Source Tree Layout

- Use a single composition root entry point.
- Place each module under its own folder (e.g., `src/<module>/`).
- Place implementation files directly in the module folder. Do not add nested `src/` folders under modules.
- Header names must remain globally unique — prefer module-prefixed names (e.g., `tool_driver.h`, `nc_reader.h`).

## Include Style Rules

- For headers in the same module: include by filename (`#include "my_module.h"`).
- For cross-module headers: include by filename; keep module-prefix in header filename to preserve uniqueness.
- Avoid relative-path includes (`../`) in production code.
- Enforce include group ordering:
  1. Own header
  2. Standard library / language headers
  3. Project headers
  4. SDK / third-party headers

---

## C++ Standards Baseline

- Use the C++ Core Guidelines as the default quality and safety baseline.
- Apply a strict conversion policy: avoid implicit casts (especially narrowing and signed/unsigned), use explicit range-validated conversions instead.
- Prefer clear ownership and lifetime rules; avoid raw ownership ambiguity.
- Minimize dynamic allocation and hidden heap usage in runtime paths.
- Favor explicit error handling and fail-safe defaults over implicit behavior.
- Keep interfaces small and predictable; prefer simple, testable units.

---

## Embedded Firmware Priorities

> For microcontroller firmware, load the dedicated [Embedded Firmware Coding](embedded-firmware-coding.md) skill — it extends these rules with register-access discipline, static memory discipline, safety-criticality linker layout, and debug-surface containment. The points below are the firmware-aware subset that applies to all C/C++ targets.

- Validate all external inputs (network, serial, storage, peripherals) before use.
- Protect hardware operations with bounds checks and safe state transitions.
- Treat implicit casting as forbidden in embedded firmware paths; use explicit, range-validated conversions only.
- Keep timing-sensitive paths deterministic and lightweight.
- Avoid blocking operations in critical runtime loops.
- Preserve backward-compatible behavior unless the user explicitly requests a redesign.

---

## Diagnostics, Logging, and Realtime Safety

- Log state transitions, boundary failures, configuration summaries, retry decisions, and validation outcomes. Include enough context to reproduce a failure. Do not expose secrets or large payloads.
- Keep log levels meaningful and configurable. A five-level default vocabulary works well: `error` (unrecoverable, always emitted), `warning` (recoverable/degraded), `info` (lifecycle and configuration), `debug` (internal values, developer builds), `trace` (entry/exit, explicit opt-in only).
- Redact tokens, credentials, personal data, private keys, and sensitive paths by default; centralize redaction rather than relying on every call site.
- Logging is not error handling — preserve the original failure through return values, exceptions, or error state.
- **Realtime / hot-path rule:** do not allocate, format strings, acquire blocking locks, run I/O, or emit per-sample logs from realtime callbacks. Collect bounded metrics and publish them to a non-realtime consumer instead.
- Avoid logs inside lock-held regions and tight loops; log before or after the protected operation when safe.
- Ensure disabled logging does not evaluate expensive arguments where performance matters.

## Testability and Debug Interface Planning

- When creating a new test case, first verify whether it can be executed with existing debug/control interfaces.
- If existing interfaces are insufficient, define and implement the minimum new debug/test interface required in the same change scope.
- When creating new software components, include debug-interface and test-case considerations during design.
- New interfaces added for testability must remain allow-listed, bounded, and aligned with existing safety/security policy.

---

## Definition of Done

- Preserve behavior unless the user explicitly requests a redesign.
- New or changed logic includes intent comments.
- External inputs are validated.
- Implicit narrowing and signed/unsigned conversions are avoided; conversions are explicit and range-validated.
- Callback/function pointers are checked before invocation.
- Bounds checks exist for array/indexed access and hardware addressing.
- Error paths are handled explicitly with safe fallback behavior.
- Update documentation when behavior, configuration, or workflow changes.
- Update test coverage for every code change.
- Build passes locally before handoff.

---

## NFR Priority Matrix

- **P1 — Behavior Preservation:** Preserve existing behavior unless the user explicitly requests a redesign.
- **P2 — Safety and Reliability:** Defensive coding, validate external inputs, explicit range-validated conversions, check callbacks, handle error paths safely.
- **P3 — Regression Prevention:** Do not introduce regressions; verify changed paths behave as expected.
- **P4 — Architecture and Maintainability:** Keep modules focused, avoid monolithic growth, centralize config, remove obsolete code after replacement.
- **P5 — Deterministic Embedded Runtime:** Keep critical paths lightweight/predictable, avoid blocking in critical loops, protect hardware state transitions.
- **P6 — Process and Traceability:** Keep documentation current, validate meaningful changes with a build, follow project file-management constraints.

---

## Related Skills

- [Embedded Firmware Coding](embedded-firmware-coding.md) — microcontroller hardware safety, register discipline, static memory, and debug-surface containment.
- [Validate Embedded Firmware](../operational/validate-embedded-firmware.md) — firmware build, resource, runtime, serial, and debug-channel validation with safety-gate evidence.
- [Cross-Platform Build Guard](../operational/cross-platform-build-guard.md) — compiler and OS parity when shared C/C++ code or build configuration changes.

## Git Line Endings

- Enforce repository line endings via `.gitattributes` (`LF` for source/docs; `CRLF` only for Windows-specific scripts).
- Do not ignore or silence line-ending warnings — fix at source.

---

## Reference Snippets

### Defensive Null-Check Before Callback Invocation

```cpp
if (callback != nullptr) {
    callback(arg);
} else {
    LOG_WARN("callback was null, skipping invocation");
}
```

### Explicit Range-Validated Conversion

```cpp
uint8_t safe_narrow(int value) {
    if (value < 0 || value > UINT8_MAX) {
        return 0; // log, clamp, or return error as appropriate
    }
    return static_cast<uint8_t>(value);
}
```

### Include Group Ordering

```cpp
// 1. Own header
#include "my_module.h"
// 2. Standard library
#include <cstdint>
#include <cstring>
// 3. Project headers
#include "config.h"
// 4. SDK / third-party
#include "freertos/FreeRTOS.h"
```
