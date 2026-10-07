# Skill: Cross-Platform Build Guard

## Purpose

Protect compiler and operating-system parity when shared C or C++ code, build configuration, or platform abstractions change. A single successful host build does not prove cross-platform correctness.

**Trigger:** Use when shared C/C++ source, headers, build configuration, generated interfaces, or platform abstractions change and compiler or operating-system parity could regress.

Apply [C/C++ Coding Guidelines](../language/c-cpp-coding.md) first; for firmware targets also apply [Embedded Firmware Coding](../language/embedded-firmware-coding.md).

---

## Scope Classification

Classify the change:

- **Platform-local:** one isolated implementation behind a stable shared interface.
- **Cross-platform:** shared source, headers, build configuration, generated interfaces, or behavior used by multiple targets.

---

## Workflow

1. Read the repository's supported platform and compiler matrix.
2. Identify shared interfaces and target-specific implementations.
3. Keep platform details outside shared logic where practical.
4. Run the narrowest relevant **strict** build first.
5. Validate every supported compiler and operating-system combination affected by the change.
6. If a target is unavailable, preserve portable syntax and provide exact verification commands.
7. Report unvalidated targets as residual risk.

---

## Guards

- Prefer **build-system source selection** for target-specific implementations over broad preprocessor branching.
- Avoid compiler-sensitive assumptions, redundant captures, implicit narrowing, and warning suppression.
- Keep platform feature detection centralized.
- Require behavior-safe fallback when an optional platform capability is absent.
- Treat new warnings in first-party code as regressions.
- Do not claim cross-platform completion from one successful host build.

Prefer target-level source selection over scattered platform branches:

```cmake
target_sources(product PRIVATE src/platform/shared_service.cpp)

if(WIN32)
    target_sources(product PRIVATE src/platform/service.win.cpp)
elseif(APPLE)
    target_sources(product PRIVATE src/platform/service.mac.cpp)
elseif(UNIX)
    target_sources(product PRIVATE src/platform/service.linux.cpp)
endif()
```

Keep the public header stable and platform-neutral. If a capability is optional, expose a deterministic fallback rather than leaking preprocessor checks into callers.

Default strict-warning flags: `/W4` for MSVC, `-Wall -Wextra -Wpedantic` for GCC and Clang. A host project may tighten or relax these through its build configuration.

---

## Acceptance

- Shared behavior remains consistent across targets.
- Available strict builds pass.
- Unsupported or unavailable validation is explicit.
- No platform fix introduces unnecessary branching into shared domain logic.
