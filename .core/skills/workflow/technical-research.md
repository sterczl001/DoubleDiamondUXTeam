# Skill: Technical Research

## Purpose

Conduct structured technical research to evaluate technologies, frameworks, architecture patterns, or tools — producing a referenced report that supports informed technical decisions before architecture or implementation commits are made.

---

## Prerequisites

**Web search capability required.** If web search is unavailable, notify the user and offer to proceed with knowledge-based analysis only — clearly labeling all claims as non-verified.

---

## When to Use

- Phase 1–3, when a technical decision needs evidence before it is committed in architecture.
- When evaluating competing technology options.
- When the user says "research this technology", "compare X and Y", "what are the options for...", or "evaluate this approach".

---

## Steps

### Step 1: Topic Discovery

Ask the user:
- "What technology, tool, framework, or architecture area do you want to research?"
- "What specific question should the research answer?"
- "What constraints exist — performance, licensing, integration requirements?"

Confirm the research scope and decision context before proceeding.

### Step 2: Research Framework

Structure the research across dimensions relevant to the question:

| Dimension | What to research |
|---|---|
| **Technology overview** | What it is, what problem it solves, core design principles |
| **Maturity and adoption** | Version history, production adoption, community size |
| **Performance characteristics** | Benchmarks, known bottlenecks, scalability profile |
| **Integration and compatibility** | Ecosystem fit, supported platforms, compatibility constraints |
| **Security posture** | Known CVEs, security model, audit history |
| **Licensing and cost** | License type, commercial support, pricing |
| **Operational complexity** | Setup, maintenance burden, monitoring story |
| **Alternatives comparison** | How it compares to primary alternatives on key dimensions |

Select dimensions most relevant to the stated decision.

### Step 3: Research Execution

For each selected dimension:
1. Invoke the shared `web-search` skill (`.core/skills/shared/web-search.md`) and run specific, focused queries.
2. Collect factual findings from authoritative sources (official docs, CVE databases, benchmarks, community sources).
3. Note source and date for every factual claim.
4. Flag conflicting information or outdated benchmarks.

Do not invent performance figures or compatibility claims. Label unverified estimates explicitly.

### Step 4: Alternatives Comparison

If multiple options are being evaluated, produce a comparison matrix:

| Criterion | Option A | Option B | Option C |
|---|---|---|---|
[Weighted comparison across key criteria]

Mark the recommended option based on the stated constraints and goals, with explicit rationale.

### Step 5: Synthesis

Connect findings to the project context:
- Which option best fits the stated constraints?
- What risks does each option carry?
- What assumptions are being made that still need validation?
- What would change this recommendation?

### Step 6: Research Report

```markdown
## Technical Research Report: [Topic]

**Research Date:** [date]
**Research Question:** [decision to be made]
**Constraints:** [stated constraints]

### Technology Overview
[Core description of the subject technology or area]

### Maturity and Adoption
[Version, adoption signals, community health]

### Key Characteristics
[Performance, integration, security, operational notes]

### Alternatives Comparison
[Comparison matrix if multiple options evaluated]

### Recommendation
**Recommended:** [option]
**Rationale:** [why, given stated constraints]
**Risks and caveats:** [what could invalidate this recommendation]

### Sources
[Numbered list with URL and access date]
```

---

## Output

A structured technical research report with sourced claims, comparison matrix where applicable, and a clear recommendation with rationale tied to the project's specific constraints.
