# Skill: Validate Embedded Firmware

## Purpose

Validate embedded firmware changes from build-input discovery through artifact resource usage and runtime health, turning the [Embedded Firmware Coding](../language/embedded-firmware-coding.md) foundation into explicit evidence instead of relying on a successful compile.

**Trigger:** Use when changing firmware, board configuration, partition layouts, hardware I/O, serial diagnostics, debug control channels, PlatformIO or vendor-SDK builds, OTA preparation, or release evidence for a microcontroller target.

Embedded applicability signals include RTOS and bare-metal targets, including FreeRTOS, SafeRTOS, and other `*RTOS` variants.

Apply [Embedded Firmware Coding](../language/embedded-firmware-coding.md) and the active repository's board, toolchain, test, and delivery policy first.

---

## Workflow

1. Identify the target board, environment, toolchain, build profile, hardware dependencies, and requested operation.
2. Inventory the **build-critical inputs** affected by the change (see below).
3. Classify the risk: compile-only, hardware behavior, persistent state, connectivity, boot or partitioning, debug surface, resource budget, or delivery.
4. Run the **Firmware Safety Review** (below) when the change can affect hardware behavior, persistent state, connectivity, boot behavior, partitioning, resource limits, debug surfaces, or delivery readiness. Record pass, fail, not applicable, or not tested for each relevant gate.
5. Run the repository's canonical build **without silently changing** optimization, board, partition, or dependency settings.
6. Record artifact identity and resource evidence: firmware path, source revision when available, profile, RAM, flash or binary size, and change from a comparable baseline.
7. Run the narrowest meaningful automated checks, then broaden for affected hardware and integration boundaries.
8. Run **Runtime and Debug Validation** (below) when behavior requires a device, serial output, network services, persisted state, or a debug control channel.
9. Verify **postconditions, not only command exit status.** Confirm the expected firmware identity and observable behavior on the intended target.
10. Treat flash, OTA upload, remote reset, persisted-state mutation, and device control as delivery or external side effects. Execute only when explicitly authorized by the active repository and customer.
11. Report untested boards, unavailable hardware, missing telemetry, retained state, safety-gate exceptions, and other residual risk.

---

## Build-Critical Input Inventory

Trace the files that materially determine the binary before reorganizing or validating a firmware build:

- build entrypoints and environment manifests,
- board and framework selection,
- compiler flags and optimization profile,
- partition tables, linker scripts, and memory maps,
- SDK configuration and generated configuration inputs,
- pre-build scripts and generated headers,
- source registration and include paths,
- dependency versions and lockfiles,
- embedded assets, certificates, and binary blobs.

Moving one of these inputs is a **build-system change even when its contents do not change.** Update every reference and rebuild from the canonical entrypoint.

---

## Comparable Resource Evidence

Compare like with like: same board, profile, toolchain, partition layout, and feature set. Report units and capacity, not only percentages.

```text
Build: success | target=<board/environment> | profile=<profile>
RAM:   <used>/<capacity> KiB (<percent>) | delta=<signed change>
Flash: <used>/<capacity> KiB (<percent>) | delta=<signed change>
Image: <artifact path> | size=<bytes> | revision=<revision or unknown>
```

Treat resource growth as evidence to assess, not an automatic defect. Escalate when a budget, partition boundary, stack margin, heap reserve, or release threshold is crossed.

**Validation notes:** Clean builds help when generated configuration or source discovery changed, but do not delete caches outside verified build roots. A successful compile does not prove the expected partition table, generated header, or firmware image was used. Preserve warnings that indicate truncation, overflow, section placement, stack pressure, or deprecated SDK behavior. Record the first actionable failure and its command output; do not bury it under repeated retries.

---

## Firmware Safety Review

Record pass, fail, not applicable, or not tested for each relevant area. `Not tested` is acceptable only when the report states the residual risk and the evidence needed to close it.

| Area | Evidence to check |
|---|---|
| Target and recovery | Board, silicon, SDK/framework, toolchain, build profile, power/electrical assumptions, destination, recovery mode, and rollback or reflash path are known. |
| Build-critical inputs | Board selection, compiler flags, optimization profile, partition tables, linker scripts, memory maps, SDK configuration, generated headers, dependency lockfiles, embedded assets, certificates, and binary blobs are inventoried when affected. |
| Manual-backed registers | Register access is hidden behind generic wrappers; every wrapper names the reference manual, revision or date, section, and table or figure when it defines fields or timing. |
| Hardware bounds | Pin, channel, scene, register, address, array, buffer, and peripheral indexes are range-checked before hardware access. |
| Sensor and external inputs | Serial, network, storage, protocol, ADC, analogue sensor, and calibration inputs are validated; raw ADC readings are never used directly as denominators. |
| Safe output states | Outputs have defined startup, reset, timeout, disconnect, degraded, and failure states. |
| Deterministic runtime | Interrupts, callbacks, timing-critical loops, watchdog service, retry, backoff, and degraded-mode paths are bounded and avoid blocking work. |
| Memory discipline | Firmware paths have no dynamic allocation, hidden heap allocation, unbounded containers, or uninitialized variables. |
| Conversion safety | Firmware paths have no implicit casts (including implicit narrowing, signed/unsigned, integer-to-enum, and float-to-integer conversions); conversions are explicit and range-validated at boundaries. |
| Persistent compatibility | Nonvolatile data, schema, calibration, pairing, credential, partition, and OTA changes preserve compatibility or include an accepted migration and recovery path. |
| Fault handling | Brownout, reset storm, peripheral timeout, sensor disconnect, malformed input, storage corruption, network loss, watchdog recovery, and partial update are tested or explicitly deferred. |
| Debug surface | Test and debug channels are build-gated or runtime-gated, armed, authenticated or physically controlled, allowlisted, argument-bounded, rate-limited, redacted, and disabled or contained outside test use. |
| Resource budgets | RAM, flash or image size, stack margin, heap reserve if required, partition usage, and comparable deltas are reported against the same board, profile, toolchain, and layout. |
| Runtime identity | The running target exposes firmware identity matchable to the built artifact: version, source revision or build ID, board profile, partition or layout identity, and build channel where available. |
| Runtime postconditions | Hardware initialization, safe output state, expected service availability, command response, telemetry, and liveness are observed on the intended target or a named representative simulator. |
| Delivery separation | Build, flash, OTA, remote reset, persisted-state mutation, and release readiness are separate operations with explicit authorization, destination, credentials, and recovery path. |

**Review method:** Start from the affected behavior and classify the firmware risk. Search for direct register access, raw pointer peripheral access, dynamic allocation, hidden heap use, implicit casts in firmware paths, unbounded logging in hot paths, unchecked hardware indexes, and debug commands that mutate state. Verify postconditions and firmware identity rather than relying only on exit status. Report untested hardware, missing telemetry, retained state, unavailable manuals, unavailable fixtures, and absent authorization as residual risk.

```text
Safety gate: pass | pass-with-risk | fail
Target: <board/environment> | profile=<profile> | artifact=<path or unknown>
Evidence: <build/resource/runtime/debug evidence reviewed>
Findings: <severity-ordered findings or none>
Residual risk: <untested boards, unavailable hardware, missing telemetry, retained state>
Delivery: <not performed | performed operation with explicit authorization>
```

---

## Runtime and Debug Validation

### Runtime Health

Choose checks from the changed behavior. Typical evidence: boot banner with firmware version or build identity; reset reason and expected boot mode; configuration or persistent-state load result; hardware initialization and safe output state; network acquisition and service startup; expected retry or degraded-mode behavior; periodic liveness or bounded health metrics; command response and resulting hardware state. Ignore warm-up samples when startup transients make them unrepresentative; state the sampling period and observation count when reporting runtime metrics.

### Serial Diagnostics

- Discover the actual port; do not encode a reusable host-specific default.
- Treat access-denied or busy errors as ownership problems. Identify the process holding the port before terminating anything.
- Use explicit baud, timeout, line framing, and text encoding.
- Keep normal startup output concise and event-driven.
- Capture enough context to correlate the log with firmware identity and test action.

### Debug Control Channel

A test or debug channel that can mutate firmware state should use layered gates: (1) build or feature gate, (2) runtime arming gate, (3) authenticated or physically controlled entry gate, (4) command allowlist with argument and rate limits. Prefer deterministic request/response framing:

```text
id=<number> <command> [arguments]
ok id=<number> <payload>
err id=<number> code=<stable-code> msg=<short-text>
```

The syntax is illustrative — preserve the active protocol when one exists. Never provide arbitrary function invocation. Redact credentials and sensitive persistent-state values. Keep destructive restore, reset, and hardware-output commands unavailable in normal operation.

### Debug Interface Audit

When auditing an existing debug/test-control surface, check: build-time and runtime availability; arming, authentication, physical-access, and single-use gates; explicit command allowlist and argument bounds; line, frame, payload, timeout, retry, and rate limits; stable request correlation and machine-readable errors; reuse of production domain behavior instead of duplicated debug logic; secret, credential, personal-data, and persistent-state redaction; destructive-command containment and safe fallback; behavior during malformed, partial, replayed, repeated, or unauthorized requests; production disablement or documented residual exposure; and whether the interface is the minimum surface needed for reliable testing. Verdict: `acceptable`, `acceptable with risk`, or `not acceptable`.

### Testability Review

Before adding a new control surface, determine whether existing public interfaces, telemetry, simulators, hardware fixtures, or debug commands can execute and verify the scenario. Add only the smallest bounded interface required for reliable validation, and document how it is disabled or protected outside test use.

---

## Stop Conditions

Stop before a consequential device operation when the target, artifact, destination, credentials, recovery path, or authorization is unclear. Stop validation when a debug interface could expose secrets or perform unbounded arbitrary calls.

---

## Output Contract

Report: target and build environment; build-critical inputs considered; build and test commands; safety-gate evidence and exceptions; artifact identity and resource usage; runtime checks and evidence; delivery operations performed or deliberately not performed; failures with the first actionable cause; unvalidated hardware and residual risk.

## Acceptance Gates

- Canonical build succeeds for the intended target.
- Resource usage is reported against a comparable baseline when one exists.
- Changed hardware, persistence, connectivity, or boot behavior has observable validation.
- Firmware safety gates are explicitly passed, marked not applicable, or reported as not tested with residual risk.
- Embedded conversion safety is verified: no implicit casts in firmware paths and all boundary conversions are explicit and range-validated.
- Debug and test controls remain gated, bounded, allowlisted, and secret-safe.
- Produced and executed firmware identities match.
- No upload or device mutation is inferred from build authorization.
