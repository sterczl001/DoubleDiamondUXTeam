# Skill: Domain Research

## Purpose

Conduct structured domain and industry research to validate assumptions, understand the landscape, and produce a referenced research report that informs UX Requirements Package creation and UX Architecture decisions.

---

## Prerequisites

**Web search capability required.** If web search is unavailable, notify the user and offer to proceed with knowledge-based analysis only — clearly labeling all claims as non-verified.

---

## When to Use

- Phase 1, before the UX Requirements Package is drafted, when the domain or industry context is unclear.
- When requirements depend on understanding regulations, standards, or domain conventions.
- When the user says "research the domain", "understand the industry", or "what are the domain standards?"

---

## Steps

### Step 1: Topic Discovery

Ask the user:
- "What domain, industry, or sector do you want to research?"
- "What specific aspect are you most interested in?"
- "What is the goal of this research — what decision should it support?"

Confirm the research scope before proceeding.

### Step 2: Research Framework

Structure the research across these dimensions, selecting those most relevant to the domain:

| Dimension | What to research |
|---|---|
| **Domain overview** | Core concepts, terminology, key processes |
| **Regulatory landscape** | Standards, certifications, compliance requirements |
| **Key players** | Dominant vendors, standards bodies, influential organizations |
| **Technology patterns** | Common technical approaches, established standards |
| **Domain-specific risks** | Known failure modes, safety concerns, domain-specific gotchas |
| **Trends** | Emerging changes, evolving standards, upcoming shifts |

Select 3–5 dimensions most relevant to the stated research goal.

### Step 3: Research Execution

For each selected dimension:
1. Invoke the shared `web-search` skill (`.core/skills/shared/web-search.md`) and run specific, focused queries.
2. Collect factual findings from authoritative sources.
3. Note source and date for every factual claim.
4. Flag conflicting information across sources.

Do not invent facts. If information cannot be verified, label it explicitly as "unverified" or "knowledge-based estimate".

### Step 4: Synthesis

Produce a synthesis that connects the findings to the project context:
- What does this mean for the UX Requirements Package?
- What constraints or requirements does the domain impose?
- What assumptions in the current design may be wrong?
- What risks does the domain introduce?

### Step 5: Research Report

Output a structured report:

```markdown
## Domain Research Report: [Domain Name]

**Research Date:** [date]
**Research Goal:** [stated goal]

### Domain Overview
[Core concepts, terminology, key processes]

### Regulatory and Standards Landscape
[Applicable standards, requirements, certifications]

### Key Players and Ecosystem
[Important organizations, vendors, bodies]

### Technology Patterns
[Common technical approaches and standards]

### Domain-Specific Risks
[Known failure modes, safety concerns, gotchas]

### Trends
[Emerging shifts relevant to the project]

### Implications for This Project
[Specific constraints, requirements, and risks derived from the research]

### Sources
[Numbered list with URL and access date for all factual claims]
```

---

## Output

A structured domain research report saved to `docs/` or presented in conversation, with all factual claims sourced and a clear implications section connecting findings to the current project.
