# Reasoning Configuration — Template

> **This is a template.** To customize Standards-Backed Reasoning locally, copy
> this file to `reasoning.config.md` in the same directory, then edit the values
> below.
>
> `reasoning.config.md` is **gitignored** (auto-ignored by the `.core/configs/**`
> rule) — each team manages its own local copy. When no active
> `reasoning.config.md` exists, the Core defaults below apply.

This file configures the `standards-backed-reasoning` shared skill
(`.core/skills/shared/standards-backed-reasoning.md`). It is configuration for
agent behavior, not product runtime configuration.

---

## SETUP

1. Copy this file: `.core/configs/templates/reasoning.config.template.md` → `.core/configs/reasoning.config.md`
2. Set the values below to match your project's risk posture.
3. For functional-safety projects, also set `safety_critical: true` in
   `.core/configs/domain-config.md` (or rely on the inferred `safety.md` signal).

---

## Settings

```yaml
schema_version: 1

# mode: off | normal | strict
# off    - capability disabled unless explicitly requested
# normal - proportional default; applies only when references materially change outcome
# strict - consequential plans/reviews/findings must include references or an explicit non-use marker
mode: normal

# source_scope: official-only | official-and-quasi | project-adopted-only
# official-only        - project policy, law/regulation, formal standards, official specs, vendor/official docs
# official-and-quasi   - prefer official first, then labeled quasi-standards (default)
# project-adopted-only - quasi-standards only when project policy adopts them
source_scope: official-and-quasi

# safety_source_escalation: ask | marker-only | off
# Active ONLY when the active domain resolves safety-critical (see resolution below).
# ask          - when a consequential safety-critical claim cannot reach verified-exact, ask for the backing standard (default)
# marker-only  - do not ask; emit the explicit uncertainty marker instead
# off          - disable the escalation
safety_source_escalation: ask
```

---

## Safety-Critical Domain Resolution

The safety-source escalation activates when the active domain resolves
safety-critical. Resolution (OR, with the explicit flag authoritative):

1. If `safety_critical` is **explicitly set** in `.core/configs/domain-config.md`
   → it wins (`true` = escalate, `false` = suppress), regardless of inference.
2. If **unset** → fall back to the inferred signal: a
   `.core/instructions/domain-glossary/<domain>/safety.md` exists, or the active
   domain is self-evidently functional-safety → escalate.

This gives zero-config coverage for obvious safety domains plus a precise manual
override in both directions. If `domain: none` or no domain config exists, the
escalation is inert.

---

## Precedence

Apply in this order:

1. Platform and safety constraints.
2. Active repository instructions, Draft Gates, and Phase Entry Gates.
3. This active `reasoning.config.md`, when present and valid.
4. Core capability defaults defined in the skill.
5. User task direction, within the above constraints.

Stricter behavior than the defaults is always allowed. Lighter behavior is
allowed only when no higher-priority rule requires it. Unknown or malformed
values fail safely to Core defaults and are surfaced only when they affect a
decision.

> **Note.** `safety_source_escalation` is **not** suppressible by God Mode when
> the domain resolves safety-critical. See the skill's Safety-Critical Source
> Escalation section.
