# Skill: Standards-Backed Reasoning

## Purpose

Use governing references when they materially improve a consequential technical
decision, finding, plan, or dispute. Prefer verified standards, official
specifications, vendor manuals, official documentation, and project-owned
policy. Use quasi-standards only when the configured source scope allows them,
and label their force honestly.

This capability **improves authority; it does not create compliance,
certification, legal approval, or artificial certainty.**

> **Canonical source note.** This skill is the TARS-UX port of Vigil Intelligence's
> Standards-Backed Reasoning capability. Adaptation deltas from the source:
> (1) it lives as a shared cross-cutting skill, not a governance instruction;
> (2) OWASP is named as the default security authority to align with TARS-UX
> Critical Rule 5; (3) the active domain's `safety.md` may sit at authority
> Tier 1; (4) the reference output contract is embedded here; (5) a
> safety-critical source escalation (TARS-UX-specific) is added.

---

## When to Use

Apply in proportion to risk, when references could change confidence, severity,
design, compatibility, scope, or owner routing:

- architecture decisions involving protocol behavior, platform guarantees,
  security controls, portability, safety, interoperability, or durable
  maintainability conventions,
- firmware or hardware behavior where manuals, datasheets, errata, or vendor
  documentation define correct operation,
- security, data integrity, persistence, migration, release, or
  compliance-sensitive recommendations,
- quality findings strengthened by a recognized rule or project policy,
- disputed recommendations where an authority hierarchy can reduce ambiguity,
- implementation plans where governing references change scope, gates, or
  validation evidence.

### Do Not Invoke

Do not invoke for trivial mechanical edits, local style preferences,
exploratory brainstorming without a recommendation, or cases where reference
lookup would add cost without changing risk. Trivial work stays lightweight —
this skill must never fight the default terse TARS-UX tone.

---

## Capability Settings

This skill is configured by `.core/configs/reasoning.config.md` (active, local)
or its template `.core/configs/templates/reasoning.config.template.md`. When no active
config exists, use the Core defaults below.

Core defaults:

```yaml
mode: normal
source_scope: official-and-quasi
safety_source_escalation: ask
```

`mode` values:

- `off`: Do not invoke this capability unless the user explicitly asks or a
  narrower instruction requires it.
- `normal`: Apply for consequential architecture, safety, security,
  interoperability, compatibility, firmware, release, persistence, data
  integrity, legal/compliance-sensitive, or disputed technical decisions.
- `strict`: For consequential plans, reviews, findings, and architecture
  recommendations, include governing references or explicitly state
  `not-checked` or `not-applicable`.

`source_scope` values:

- `official-only`: Use project-owned binding policy, applicable legal or
  regulatory requirements, formal standards, official specifications, vendor
  manuals, datasheets, official SDK documentation, and official platform or
  framework documentation.
- `official-and-quasi` (default): Prefer official sources first, then allow
  quasi-standards, process models, industry guidance, and established
  engineering literature when clearly labeled as advisory or project-adopted.
- `project-adopted-only`: Use quasi-standards only when project policy
  explicitly adopts them.

`safety_source_escalation` values (active only when the domain resolves
safety-critical — see **Safety-Critical Source Escalation**):

- `ask` (default): When a consequential safety-critical claim cannot reach
  `verified-exact`, ask the user to provide the backing standard section.
- `marker-only`: Do not ask; emit the explicit uncertainty marker instead.
- `off`: Disable the escalation.

---

## Precedence

Apply profile-controlled behavior in this order:

1. Platform and safety constraints.
2. Active repository instructions, Draft Gates, and Phase Entry Gates.
3. Active `reasoning.config.md`, when present and valid.
4. Core capability defaults above.
5. User task direction, within the above constraints.

Stricter behavior than the defaults is always allowed. Lighter behavior is
allowed only when no higher-priority rule requires it. Unknown or malformed
config values fail safely to Core defaults; surface them only when they affect
the decision.

---

## Authority Priority

When several sources apply, prefer the highest applicable authority:

1. Project-owned binding policy — including the active domain's
   `.core/instructions/domain-glossary/<domain>/safety.md` when a domain is
   active.
2. Legal or regulatory requirement explicitly applicable to the project.
3. Formal standard or official specification.
4. Vendor manual, datasheet, official SDK, platform, or framework
   documentation.
5. Project-adopted quasi-standard or guideline.
6. Widely accepted quasi-standard, process model, or industry guidance.
7. Engineering literature or expert judgment with explicit uncertainty.

Project-owned binding policy is first because project adoption, exclusions, and
compliance boundaries determine how external sources apply inside that project.

> **Security baseline.** When no domain is active, OWASP guidance is the default
> security authority (TARS-UX Critical Rule 5). It is a quasi-standard at Tier 6
> unless project policy adopts it higher.

---

## Citation Quality

When reporting a governing reference, include only fields that are useful for
the task:

- source name,
- source type,
- version, revision, or date when relevant,
- section or subsection when verified,
- force,
- applicability,
- decision effect,
- confidence.

Confidence labels:

- `verified-exact`: source **and** exact section were checked directly.
- `verified-source`: source was checked, but exact section was not established.
- `project-adopted`: project policy adopts or narrows the external guidance.
- `not-checked`: a suitable reference likely exists but was not consulted.
- `not-applicable`: standards lookup would not materially improve the decision.

Force labels:

- `mandatory`
- `project-adopted`
- `recommended`
- `informative`
- `unknown`

**Referencing granularity rule.** Cite `source → section → subsection` only
when the locator was genuinely verified (`verified-exact`). When the exact
locator was not established, cite the source and emit `verified-source` or
`not-checked` — **never fabricate a section or subsection number.**

---

## Quasi-Standard Rules

Examples of quasi-standards or advisory guidance include ASPICE, Clean Code,
C++ Core Guidelines, OWASP guidance, C4, ADR conventions, SemVer, Conventional
Commits, and Twelve-Factor App. Treat each according to source type and project
adoption.

- Prefer official and formal sources before quasi-standards when both apply.
- Label quasi-standards as quasi-standard, process model, engineering
  guideline, or project-adopted policy as appropriate.
- Do not present a quasi-standard as a formal standard.
- Do not imply legal, certification, safety, or compliance status unless the
  project has accepted criteria and a compliance process.
- Treat quasi-standards as advisory unless project policy explicitly adopts
  them.
- Do not convert style advice into a defect without project adoption or direct
  evidence of harm.

---

## Anti-Fabrication Rules

- Do not invent standard names, section numbers, quotation text, compliance
  status, certification status, or legal force.
- Do not launder weak authority through vague phrases such as "industry
  standard" without naming the source type and confidence.
- Do not quote copyrighted or paywalled standards at length.
- If a paid or proprietary standard is required and unavailable, say that the
  user must provide it or accept `not-checked` uncertainty.
- If sources conflict, identify the conflict and the decision owner rather than
  silently choosing the convenient source.

---

## Safety-Critical Source Escalation

In functional-safety domains, change the default from *passively accept
`not-checked`* to *actively ask for the backing standard*. The organization
typically owns the licensed standards (ISO 26262, DO-178C, IEC 61508, IEC
62304, EN 50128, ISO 25119, …) and can supply the exact clause. A weak citation
is worse than a question.

### Domain Activation

Resolve by reading `.core/configs/domain-config.md` directly (no agent
domain-block changes needed):

1. If `safety_critical` is **explicitly set** in domain config → it wins
   (`true` = escalate, `false` = suppress), regardless of inference.
2. If **unset** → fall back to the inferred signal: a
   `.core/instructions/domain-glossary/<domain>/safety.md` exists, or the
   active domain is self-evidently functional-safety → escalate.

If `domain: none` or no domain config exists, this escalation is inert.

### Trigger — all three must hold

1. The output is consequential **and** touches a safety-critical surface.
2. The claim **materially changes** the decision (severity, design, gate).
3. Best achievable confidence is **below `verified-exact`**
   (`verified-source` or `not-checked`).

### Behavior

- **Batch, do not nag.** Collect all unverifiable safety references for the
  artifact and ask **once**, as a list. One interruption per artifact, never
  per clause.
- **Three user choices:**
  - *Provide* the section → upgrade to `verified-exact` **only if the provided
    section is actually read**, never on trust alone.
  - *Proceed with explicit `not-checked`* → allowed; the uncertainty stays
    visible.
  - *Drop / soften the claim* → remove the dependency.
- **Copyright handling.** Provided standard text is used **transiently for
  reasoning only**. Cite the **locator + a paraphrase**; do **not** write long
  verbatim standard text into committed repo artifacts.
- **God Mode — NOT suppressible.** Safety is not a joke. In safety-critical
  domains, God Mode may **not** skip this question and may **not** silently
  accept `not-checked`. The escalation is fully enforced regardless of mode.
  (This differs from the general capability, where God Mode may suppress only
  non-safety interruptions.)

---

## Output Contract

Use this shape for each material reference:

```text
Governing reference:
- Source: <name>
- Source type: formal-standard | official-spec | vendor-authority | official-docs | project-policy | project-adopted-quasi | quasi-standard | engineering-literature | expert-judgment
- Version/revision/date: <value or unknown>
- Section: <verified section or not verified>
- Force: mandatory | project-adopted | recommended | informative | unknown
- Applies because: <context-specific reason>
- Decision effect: <what this changes>
- Confidence: verified-exact | verified-source | project-adopted | not-checked | not-applicable
```

Use one of these statements when appropriate:

```text
No suitable reference found.
Reference likely exists but was not checked.
Official source unavailable in workspace.
User must provide paid/proprietary standard.
Project policy overrides or narrows reusable guidance.
Standards lookup is not applicable to this task.
```

Keep the result narrow. Cite only references that change confidence, risk,
scope, severity, validation, compatibility, or owner routing.

---

## Validation

- The active `reasoning.config.md` (or Core defaults) was considered when this
  capability was relevant.
- Official or formal sources outrank quasi-standards when both apply.
- Quasi-standards are labeled and not overstated.
- Exact sections or quotations are included only when verified.
- `not-checked` and `not-applicable` are used honestly.
- Safety-critical source escalation fired when its three-part trigger held and
  the domain resolved safety-critical; it was not suppressed in God Mode.
- Trivial work remained lightweight.
