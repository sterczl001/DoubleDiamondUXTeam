# Token Optimization Log

Purpose: track production-safe token optimizations and measured impact over time.

Owner: TARS-UX | Knowledge Maintainer

## Update Rule
- The TARS-UX Knowledge Maintainer must update this file in every pass that changes token behavior, output policy, routing budgets, handoff context size, or prompt structure.
- Each update must include measured before/after numbers from `tools/token-benchmark.ps1`.
- Keep only entries that improved token efficiency in practice (or are validated as clear reductions). Do not keep entries with net token increase.

## Entry Format
- Date
- Change
- Scope
- Expected impact
- Measured impact
- Risk
- Validation

## Optimization History

| Date | Change | Scope | Expected Impact | Measured Impact | Risk | Validation |
|---|---|---|---|---|---|---|
| 2026-07-15 | Shared Context Runtime packet contract across all agents + agent inventory coverage checks in runtime smoke test | Context handoff policy and runtime regression coverage | Preserve/standardize downstream context consumption while preventing silent coverage drift | token-benchmark delta after baseline: Always-loaded 12,034 -> 12,034 (0; 0%), workflow domain:none 56,195 -> 56,195 (0; 0%), workflow domain:active 79,757 -> 79,757 (0; 0%) | Low | `tools/token-benchmark.ps1` (baseline + delta), `tools/test-context-runtime.ps1`, full `tools/test-*.ps1` suite |
| 2026-06-16 | Generated knowledge map + first-stop navigation swap | Repo orientation and entrypoint navigation | Moderate reduction for repo-discovery sessions without changing gate semantics | First-stop navigation read: 3,018 -> 574 tokens (-2,444; -81.0%) by replacing `.core/instructions/reference.md` with `.core/registry/knowledge-map.md` in GHCP startup guidance; workflow benchmark baseline initialized at domain:none 48,357 / domain:active 68,559 for future deltas | Low | `build-registry`, `validate-registry`, `validate-system-health`, direct file-size token measurement, `token-benchmark` baseline init |
| 2026-06-07 | Core compaction + entrypoint compaction + regression-hardening bundle (incl. bootstrap anchor and activation matrix) | Always-loaded/core instructions and platform entrypoints | Large structural reduction with low gate risk | Always-loaded: 18,539 -> 6,895 (-62.8%); workflow domain:none: 56,842 -> 45,239 (-20.4%); workflow domain:active: 77,044 -> 65,441 (-15.1%) | Low | `validate-system-health` green, `validate-registry` green, `lint-prompts` green, `token-benchmark` |
| 2026-06-02 | Two-step response mode + distillate-first handoff + terse startup/communication defaults + prompt budget fast-path/caveman routing for low-risk intents | Response policy, handoff policy, routing budget policy | Session-level reduction while preserving gates | Typical session savings estimated 20-35%; handoff/docs/metadata-heavy flows estimated up to 35-55% (workload-dependent) | Low | System health validation: 662 passed, 0 failed |