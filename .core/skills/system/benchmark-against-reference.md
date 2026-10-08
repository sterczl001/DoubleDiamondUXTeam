# Skill: Benchmark Against Reference System

## Purpose

Identify what a reference system does better than TARS-UX, or what it contains that TARS-UX lacks entirely — then decide systematically whether to import, adapt, or skip each gap. Prevents both blind copying (importing things TARS-UX already covers) and blind ignorance (missing genuinely valuable patterns).

The output is a scored gap table and an implementation plan, not a feature request list.

---

## When to Use

- A new agent framework, workflow template, or AI testing system has been identified as a potential source of improvements.
- The team suspects a capability area (e.g., testing, documentation, planning) is weaker in TARS-UX than in comparable systems.
- A periodic benchmark review is due after a major version increment.
- A TARS-UX Knowledge Maintainer session extracted lessons that reference external systems or patterns.

Do not use this skill to reverse-engineer a competitor—use it to identify *principles and patterns* worth encoding, not implementation specifics.

---

## Step 1: Define the Reference System

Identify and document what is being benchmarked against:

```markdown
## Reference System
- **Name**: [e.g., agentic-testing-template, LangGraph, AutoGen]
- **Source**: [URL, repo path, or document]
- **Primary focus**: [what the reference system does well — e.g., testing lifecycle, planning, observability]
- **TARS-UX domain of comparison**: [which part of TARS-UX this benchmarks — e.g., QA skills, workflow, agent roles]
```

If the reference system is a file-based repository, read:
1. Its README or top-level overview document
2. Its agent/role definitions
3. Its skill or procedure files
4. Any example outputs or walkthroughs

---

## Step 2: Inventory Both Systems

Build a side-by-side capability inventory for the domain being compared.

### Reference System Capabilities
List every distinct capability, skill, pattern, or concept the reference system contains in the comparison domain:

```markdown
| # | Capability | What it does |
|---|---|---|
| 1 | [name] | [one-line description] |
| 2 | ... | ... |
```

### TARS-UX Capabilities (same domain)
List every TARS-UX skill, agent rule, or instruction that covers the same domain:

```markdown
| TARS-UX file | Coverage summary |
|---|---|
| `skills/workflow/X.md` | [what it covers] |
| `agents/usability-qa.agent.md` — Rule N | [what it covers] |
```

---

## Step 3: Map Coverage

For each reference capability, determine whether TARS-UX already covers it:

| Reference Capability | Covered by TARS-UX? | Coverage quality |
|---|---|---|
| [capability] | ✅ Full | Equivalent depth and detail |
| [capability] | ⚠️ Partial | TARS-UX covers the concept but lacks [specific aspect] |
| [capability] | ❌ None | No equivalent exists |

> **Rule**: Only mark ✅ Full if TARS-UX provides equivalent *depth and actionability* — not just a mention of the topic. A one-line bullet in an existing skill does not constitute full coverage of a multi-step procedure.

---

## Step 4: Score Each Gap

For every ⚠️ Partial or ❌ None row from Step 3, score it on three dimensions:

### Necessity Score (1–10)
What breaks or degrades without this capability?

| Score | Meaning |
|---|---|
| 9–10 | Core workflow fails or produces inconsistent results without it |
| 7–8 | Significant quality gap; agents will free-style where they should follow a defined procedure |
| 5–6 | Noticeable gap but agents can work around it |
| 3–4 | Nice to have; low impact on output quality |
| 1–2 | Marginal; unlikely to matter in practice |

### Risk If Missing (High / Medium / Low)
What is the consequence of not importing this?

| Rating | Meaning |
|---|---|
| High | Real defects, inconsistent agent behaviour, or silent coverage gaps in a critical area |
| Medium | Reduced quality or inconsistency in a non-critical area |
| Low | Cosmetic or edge-case impact only |

### Implementation Effort (Low / Medium / High)
How much work is required to build this into TARS-UX?

| Rating | Meaning |
|---|---|
| Low | < 4 hours; logic already partially exists; mainly extraction and formalization |
| Medium | 4–8 hours; new content required but scope is clear |
| High | > 8 hours; requires significant research, cross-file changes, or platform-specific work |

---

## Step 5: Build the Gap Table

Consolidate into a single scored table:

```markdown
## Gap Analysis — [Reference System Name] vs TARS-UX ([domain])

| # | Capability | What breaks without it | Necessity | Risk | Effort | Decision |
|---|---|---|---|---|---|---|
| 1 | [name] | [consequence] | 9 | High | Low | ✅ Import |
| 2 | [name] | [consequence] | 7 | High | Medium | ✅ Import |
| 3 | [name] | [consequence] | 5 | Medium | Medium | ⚠️ Adapt |
| 4 | [name] | [consequence] | 3 | Low | High | ❌ Skip |
```

### Decision keys

| Decision | Meaning |
|---|---|
| ✅ Import | Create a new TARS-UX skill or augment an existing one — implement as-is or with minor adaptation |
| ⚠️ Adapt | The pattern is valuable but needs significant rethinking for TARS-UX context — design before implementing |
| ❌ Skip | Necessity too low, effort too high, already covered, or out of scope for TARS-UX |

---

## Step 6: Verify Against TARS-UX Context

Before finalising any Import or Adapt decision, apply these checks:

**Already covered check** — Re-read the TARS-UX files in the comparison domain one more time. A capability that appears missing from the inventory may actually be buried in an existing skill or agent rule. Mark it Full Coverage if found and remove from the import list.

**Scope check** — Is this capability within TARS-UX's purpose? TARS-UX is an AI agent orchestration system for software development workflows. Capabilities specific to a narrow domain (e.g., hardware testing, load testing infrastructure, contract testing for microservices) belong in domain-specific extensions, not TARS-UX core.

**Language/platform check** — If the reference system's skill contains language-specific examples (Python, C#, specific framework APIs), strip them. TARS-UX skills are language-agnostic: principles, decision trees, tables, and output formats only. Language-specific guidance belongs in `.core/skills/language/`.

---

## Step 7: Produce Implementation Plan

For each ✅ Import and ⚠️ Adapt item, produce a concrete plan:

```markdown
## Implementation Plan

### Wave 1 — High necessity, low effort (implement first)
- [ ] **[Capability name]** → New skill: `skills/workflow/[skill-name].md`
  - Core content: [what the skill needs to contain]
  - Register in: [which agent files and README rows to update]

### Wave 2 — High necessity, medium effort
- [ ] **[Capability name]** → [New skill / Augment existing skill X]
  - Core content: [brief]
  - Register in: [files]

### Wave 3 — Medium necessity or needs design first
- [ ] **[Capability name]** → [Action + notes]

### Skipped (with rationale)
- **[Capability name]** — [one sentence: why skipped]
```

---

## Step 8: Validate After Implementation

After each wave is implemented:

1. Run `detect-duplication-and-gaps.md` to confirm no overlap was introduced with existing skills.
2. Run `system-versioning.md` to bump version and write CHANGELOG entry.
3. Verify all new skills are registered in:
   - The invoking agent's optional skills list
   - `write-tests.md` or the relevant core skill's reference table (if applicable)
   - `README.md` skills table
   - `copilot-instructions.md` skill count

---

## Guardrails

- Do not import a skill because it exists in the reference system. Import it because TARS-UX has a real gap that it fills.
- Do not mark TARS-UX coverage as ⚠️ Partial just to have something to improve. If the coverage is genuinely equivalent, mark it ✅ Full and move on.
- Do not copy language-specific code examples from reference systems into TARS-UX skills — strip to principles.
- Do not skip Step 6 (TARS-UX context verification). The most common error is importing something TARS-UX already covers under a different name.
- Do not implement Wave 2 or 3 items without completing and validating Wave 1 first.

---

## CLI Summary
> **For CLI mode — compressed version.**
>
> 1. Define reference system: name, source, comparison domain.
> 2. Inventory reference capabilities and TARS-UX coverage in that domain.
> 3. Map each reference capability: ✅ Full / ⚠️ Partial / ❌ None.
> 4. Score each gap: Necessity (1–10), Risk (High/Medium/Low), Effort (Low/Medium/High).
> 5. Build gap table with decision: Import / Adapt / Skip.
> 6. Verify before finalising: already-covered check, scope check, language check.
> 7. Produce wave-ordered implementation plan.
> 8. After implementation: run detect-duplication-and-gaps + system-versioning.
