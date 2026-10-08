# Execution Mode — Template

> **This is a template.** To set a default Execution Mode locally, copy this file to `execution-mode.config.md` in the same directory and set the value. The active config is local-only (gitignored).

---

## SETUP

1. Copy this file: `.core/configs/templates/execution-mode.config.template.md` → `.core/configs/execution-mode.config.md`
2. Set `mode` to one of `0`, `1`, `2`, `3`
3. TARS-UX restores this configured mode at startup when present; otherwise it defaults to `0` (sequential)

---

# Execution Mode

Controls parallel Figma-GUI Designer + Usability QA fan-out. Mode is a **cap**, not a target: actual squad size = `min(mode cap, architecture-allowed disjoint units)`.

```
mode: 0
```

| Mode | Name | Figma-GUI Designer squad | Usability QA squad |
|---|---|---|---|
| 0 | Sequential (default) | 1 | 1 |
| 1 | Scrum team | up to 3 (1 integrator + 2 workers) | up to 3 (1 consolidator + 2 workers) |
| 2 | Scrum team x2 | up to 5 (1 + 4) | up to 5 (1 + 4) |
| 3 | Large scale | up to 10 (1 + 9) | up to 10 (1 + 9) |

## Rules

- First Figma-GUI Designer is always the Integrator; first Usability QA is always the Consolidator.
- CLI mode and safety-critical surfaces force Mode 0 regardless of setting.
- This file provides the persisted startup default; a session override applies only for the current session unless written back here.
- Fan-out is main-thread only (subagent depth = 1); workers never spawn workers.
