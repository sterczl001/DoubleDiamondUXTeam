# Skill: Embedded Firmware Coding

## Purpose

Define the hardware-safety, deterministic-runtime, memory-discipline, manual-backed register access, testability, and debug-surface foundations for embedded firmware. This skill **extends** [C/C++ Coding Guidelines](c-cpp-coding.md) — apply that skill first, then layer these firmware rules on top.

**Trigger:** Load this skill when editing firmware source, board configuration, partition layouts, linker scripts, memory maps, hardware I/O, or serial diagnostics. Also load for debug channels, vendor-SDK or PlatformIO builds, OTA preparation, and release evidence for a microcontroller target.

The active repository defines the board, silicon, SDK, framework, toolchain, pin map, electrical constraints, build commands, and supported delivery methods. This skill provides the reusable safety baseline; the project supplies the concrete hardware facts.

---

## Important: Patterns, Not Templates

These are patterns to adapt, not copy-paste templates.

- Example register comments, sections, and thresholds are illustrative.
- Always adapt to the project's actual silicon, manual revision, and pin map.
- Keep underlying principles stable: treat hardware as untrusted, memory as finite and static, every register access as manual-backed, and every output as having a safe state.

---

## Applicability Discovery (mandatory gate)

Do **not** apply this skill from file naming alone. Firmware scope requires a **positive embedded-development signal** and **no stronger host-application signal**.

**Positive firmware signals:** a microcontroller or embedded processor, board SDK, RTOS or bare-metal runtime (FreeRTOS, `*RTOS`), linker script, partition table, or a firmware source directory.

**Host-application signals (stop):** conventional desktop, server, web, backend, or host-only simulation; Windows, macOS, or Linux userspace builds; x86 or arm64/aarch64 targets confirmed as host applications.

When discovery is ambiguous, ask before applying firmware constraints to host code.

---

## Covered Architectures

This skill applies to firmware targeting **any** microcontroller or embedded processor. The families below are illustrative, not a gate; unknown or future architectures remain in scope when discovery shows firmware work.

- **Arm:** Cortex-M0/M0+/M3/M4/M7/M23/M33/M55/M85, Cortex-A/R, ARMv6-M…ARMv9-A
- **AVR / Microchip:** ATtiny, ATmega, ATxmega, AVR Dx; PIC10–PIC32, dsPIC30/33
- **STMicroelectronics:** STM8; STM32 F0/F1/F2/F3/F4/F7/G0/G4/H5/H7/L0/L1/L4/L5/U5/WB/WL/MP1
- **Espressif:** ESP8266; ESP32 / S2 / S3 / C3 / C6 / H2 / P4
- **Raspberry Pi:** RP2040, RP2350
- **TI:** MSP430, MSPM0, C2000/F28x, Hercules RM4/TMS570, Sitara
- **Microchip SAM, NXP** (LPC, Kinetis, i.MX RT), **Nordic** (nRF51/52/53/54), **Silicon Labs** (EFR32/EFM32), **GigaDevice/WCH** (GD32, CH32), **Renesas** (RA/RX/RL78), **Infineon** (TriCore/AURIX), **Xilinx** (Zynq), **RISC-V / Xtensa**

Host projects may extend this list through project-specific guidance.

---

## Hardware and Runtime Safety

- **Validate external input** from serial, network, storage, sensors, and control protocols before use.
- **Treat raw ADC and analogue readings as untrusted.** Design ADC calculations so raw values are numerators, never denominators. When division is unavoidable, use a validated nonzero constant or calibration term.
- **Define safe output states** for startup, reset, timeout, disconnect, degraded, and failure conditions.
- **Bounds-check** every channel, pin, array, scene, register, and address index before hardware access.
- **Keep timing-critical loops, callbacks, and interrupt handlers bounded, deterministic, and free of avoidable blocking work.**
- **Make watchdog, retry, backoff, and degraded-mode behavior explicit.**
- **Preserve persistent-data and over-the-air compatibility** unless the user accepts a migration and recovery path.

---

## Conversion Safety (non-negotiable)

- **Do not use implicit casting in embedded firmware paths.** This covers implicit narrowing, signed/unsigned conversions, integer-to-enum conversions, and floating-point to integer conversions.
- Make all conversions explicit and range-validated at the boundary where the source value enters a new domain.
- For sensor, protocol, and hardware-register values, validate bounds before conversion and handle invalid ranges with deterministic safe fallback behavior.
- Do not rely on compiler defaults or warning suppression to justify conversion safety.

---

## Register Access Discipline (non-negotiable)

- **Do not use direct register access.** Do not read or write hardware registers through raw pointers, macros, or vendor headers in domain code. Wrap every register interaction in a setter or getter function with a **generic, hardware-agnostic name**. This isolates the hardware layer, enables mocking, and contains porting blast radius.
- **Every register-access wrapper carries a structured manual-reference comment** naming the reference manual, revision or date, and the section defining register layout and constraints. Place the comment at the wrapper definition, not at every call site.

```c
/*
 * RM: <manual name> Rev <revision> (<date>)
 * Section <X>.<Y>.<Z> - <section title>
 * Table <N> - <table title>   [when a table defines bit fields]
 * Figure <N> - <figure title>  [when a figure defines timing or state]
 */
```

The manual name, revision, and section are **mandatory**. Table and figure references are required when they define the register or field layout. When a register access changes behavior or bit layout, re-verify the reference against the current manual revision.

### Manual Authority

- The **reference manual / user manual** for the target silicon is authoritative for register definitions, field widths, reset values, access permissions, and constraints.
- **Vendor headers are advisory, not a specification.** They may be incomplete, incorrect, or out of date. Verify every production register definition against the manual.
- When a **header and the manual conflict, the manual controls.** Document the conflict and the resolving manual reference.
- When a register or field appears in the manual but is **absent from the header**, add it from the manual. Add a comment noting the gap.
- When a header defines a register or field the **manual does not document**, do not use it without manual confirmation (newer revision or errata).
- When the relevant manual is not in the workspace and register behavior matters, try vendor-site retrieval. If that fails, **ask the user** for the exact silicon, peripheral, and register range. A wrong register write can damage hardware.

---

## Memory Discipline (non-negotiable)

- **Do not use dynamic allocation** in firmware paths: `malloc`, `calloc`, `realloc`, `free`, `new`, `delete`, and their standard-library wrappers. Allocate all memory statically, in pre-sized pools, or on the stack with bounded lifetime.
- **Hidden heap use is also forbidden** — standard containers, strings, or third-party code that allocates internally.
- **Initialize every variable** at or immediately after its definition. When initialization depends on a not-yet-completed computation, initialize with a safe sentinel and set the real value at the earliest possible point. Zero-initialization, default construction, or an explicit value are all acceptable when the initial state is deterministic and safe for the variable's domain.
- **Order linker sections by safety criticality.** Place constants and variables in separate sections. Highest safety-critical constants occupy the lowest addresses in the constant region; highest safety-critical variables occupy the lowest addresses in the data region. As addresses increase, less safety-critical data follows. This contains accidental overflow: an overrun advances into *less* critical memory rather than corrupting a higher-criticality neighbor.

---

## Composition and Testability

- Keep the firmware entrypoint focused on startup order and dependency wiring.
- Put domain behavior in the narrowest responsible module.
- Design observable state and bounded test controls **with** the component, not after implementation.
- Reuse production behavior behind a test adapter rather than duplicating domain logic in a debug handler.
- Treat missing observability that prevents verification as a design risk.

---

## Debug Surface

- Keep state-changing debug commands **allowlisted and bounded**.
- Apply layered gating in proportion to risk: compile-time gate → runtime arming gate → authentication or physical-access gate → command allowlist with argument and rate limits.
- Use stable machine-readable success and error responses when automation consumes the channel (deterministic `id` / `ok` / `err` framing).
- **Never** provide arbitrary function invocation. Redact credentials and sensitive persistent-state values.
- Keep destructive restore, reset, and hardware-output commands unavailable in normal operation.
- Never commit operational secrets or hidden production control endpoints into reusable policy. Do not emit passwords, tokens, private keys, or complete credential stores in logs or dumps.

---

## Build and Runtime Validation

For consequential firmware changes, use [Validate Embedded Firmware](../operational/validate-embedded-firmware.md).

- Build with the repository's canonical environment and profile; do not silently change optimization, board, partition, or dependency settings.
- Verify partition tables, linker scripts, SDK configuration, generated headers, and pre-build inputs when affected.
- Record firmware identity and **comparable** RAM, flash, or binary-size evidence against a like-for-like baseline.
- Validate runtime postconditions on hardware or a named representative simulator when behavior depends on them.
- **Separate** build success, device upload, runtime verification, and release readiness. Treat flash, OTA, remote reset, and persisted-state mutation as authorized delivery side effects only.

---

## Definition of Done

- Outputs enter a safe state on boot and on relevant failures.
- Critical paths remain bounded and non-blocking.
- External values and hardware indexes are range-checked.
- Raw ADC or analogue readings are never used directly as denominators; zero, minimum, and out-of-range readings are covered by tests and static analysis.
- All register access goes through generic-named setter/getter functions; no raw register reads or writes exist outside the hardware-abstraction layer.
- Every register-access wrapper carries a structured manual-reference comment (manual, revision, section); no register operation relies on vendor headers alone.
- No dynamic allocation, heap use, or hidden allocation through libraries or standard containers exists in any firmware path.
- Every variable is explicitly initialized at or immediately after definition.
- No implicit casts exist in firmware paths; conversions are explicit, range-validated, and boundary-checked.
- Linker sections separate constants from variables and order both by descending safety criticality at ascending addresses.
- Persistent-state changes include compatibility or recovery handling.
- Debug controls are unavailable or constrained outside their intended mode.
- Firmware identity and runtime evidence correspond to the built artifact.

---

## NFR Priority Matrix

- **P1 — Hardware Safety:** Safe output states, bounds-checked hardware access, validated external and sensor inputs, ADC-as-denominator prohibition.
- **P2 — Manual-Backed Correctness:** All register access wrapped and manual-referenced; manual authoritative over headers.
- **P3 — Memory Discipline:** No dynamic/hidden allocation, explicit initialization, safety-criticality section ordering.
- **P4 — Deterministic Runtime:** Bounded non-blocking ISRs/callbacks; explicit watchdog/retry/backoff/degraded behavior.
- **P5 — Testability & Debug Containment:** Observable state by design; layered, allowlisted, bounded, secret-safe debug surface.
- **P6 — Delivery Separation:** Build, flash, runtime verification, and release readiness are distinct authorized operations.

---

## Related Skills

- [C/C++ Coding Guidelines](c-cpp-coding.md) — the engineering substrate this skill extends.
- [Validate Embedded Firmware](../operational/validate-embedded-firmware.md) — build, resource, runtime, serial, and debug-channel validation procedure plus safety-gate and debug-audit checklists.
- [Cross-Platform Build Guard](../operational/cross-platform-build-guard.md) — compiler and OS parity when shared C/C++ code or build configuration changes.
