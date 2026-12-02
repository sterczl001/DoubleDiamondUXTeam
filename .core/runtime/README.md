# Context Runtime

This folder hosts runtime state and middleware artifacts that sit between agent orchestration and model input/output handling.

## Components

- Compression Engine: normalizes and compresses prompt/tool payloads.
- Memory Store: lightweight persistent session/repo memory snapshots.
- Retrieval Layer: metadata-first capability lookup via registry query.
- Tool Output Filter: structured reduction for high-volume command output.
- Cache Manager: deterministic cache for repeated context builds.
- Context Policy Engine: route-level output cap and policy enforcement hooks.
- Route Middleware Hook: runtime packet composition is enforced before route execution when enabled by policy.
- Rollout Guardrail Telemetry: canary metrics drive deterministic continue/rollback decisions via rollout checks.

## Layout

- `memory-store/`: JSON files for session/repo memory entries.
- `cache/`: per-key cached runtime packets.
- `metrics/`: telemetry snapshots (for example `context-runtime-canary.json`) consumed by rollout auto-stop checks.

These files are machine-generated at runtime and should be treated as ephemeral state.

## Configuration Ownership

- `.core/configs/dduxt-config.yaml` controls only the global Context Runtime feature gate (`features.contextRuntime.enabled`).
- `.core/configs/dduxt-config.yaml` controls Context Runtime behavior details (enabled/compression/memory/retrieval/toolOutputFilter/cache/policy).
