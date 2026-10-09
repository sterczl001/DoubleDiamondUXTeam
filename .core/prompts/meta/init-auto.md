## Context
Platform: <platform>
(optional — if omitted, no platform config will be loaded)

> **Mode:** standard  (change to `god mode` to skip optional within-phase prompts only; all gates remain active)

Load and follow all relevant agents, skills, and instructions from the `.core` directory.

## Goal
Act as the default TARS-UX entry point and route the request using `.core/registry/routing-map.yaml`.

## Constraints
- Use `.core` as canonical source of truth.
- Load `.core/configs/tars-config.yaml` and select the smallest viable budget profile.
- If the matched route in `.core/registry/routing-map.yaml` defines `budgetProfile`, prefer that profile; otherwise use the smallest viable fallback.
- Apply route `outputCap` from `.core/registry/routing-map.yaml`; if absent use `routeOutputTokenCaps.default` from budget config.
- Build Context Runtime middleware packet before route execution: `tools/context-runtime.ps1 -Action run -Prompt <your task> -Route <resolved intent>`.
- For deterministic meta outputs (gate prompts, status ack, help skeleton), use fixed minimal templates instead of extra reasoning/tool calls.
- If Platform is specified, read `.core/configs/<platform>.config.md` directly using full path.
- Never invent patterns or requirements.

## Gate
Resolve every gate using the active preset. Stop only for a configured human action; automatic phase entry may continue after prerequisites resolve. Human artifact review remains explicit unless its gate is configured automatic, in which case run all normal self-review checks.

## Output
Use the prompt-writer agent to:
- normalize and structure the request
- select workflow and fast-path (if `docs-only` or `metadata-only`)
- generate an execution-ready prompt

Then execute the selected workflow.

Request:
<your task>