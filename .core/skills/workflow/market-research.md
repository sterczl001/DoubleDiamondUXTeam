# Skill: Market Research

## Purpose

Conduct structured market and competitive research to validate product assumptions, understand the competitive landscape, and produce a referenced research report that informs Feature Briefs and UX Requirements Packages.

---

## Prerequisites

**Web search capability required.** If web search is unavailable, notify the user and offer to proceed with knowledge-based analysis only — clearly labeling all claims as non-verified.

---

## When to Use

- Phase 1, before the UX Requirements Package is drafted, when market or competitive context is unclear.
- When product decisions depend on understanding competitors, user segments, or market dynamics.
- When the user says "research the market", "competitive analysis", "who are our competitors?", or "market sizing".

---

## Steps

### Step 1: Topic Discovery

Ask the user:
- "What market, product category, or competitive space do you want to research?"
- "What is the goal — sizing, competitive positioning, user segment validation, or something else?"
- "What decisions should this research inform?"

Confirm the research scope before proceeding.

### Step 2: Research Framework

Structure the research across these dimensions, selecting those most relevant to the goal:

| Dimension | What to research |
|---|---|
| **Market size and growth** | TAM, SAM, SOM estimates; growth rate; key drivers |
| **Target user segments** | Who uses this product category; key pain points; behaviors |
| **Competitive landscape** | Key competitors; their positioning, strengths, weaknesses |
| **Pricing models** | How competitors price; market expectations |
| **Gaps and whitespace** | Under-served segments; unmet needs; opportunity areas |
| **Market trends** | Emerging technologies, regulatory changes, shifts in demand |

Select 3–5 dimensions most relevant to the stated research goal.

### Step 3: Research Execution

For each selected dimension:
1. Invoke the shared `web-search` skill (`.core/skills/shared/web-search.md`) and run specific, focused queries.
2. Collect factual findings from authoritative sources.
3. Note source and date for every factual claim.
4. Flag conflicting information across sources.

Do not invent market data. If information cannot be verified, label it explicitly as "unverified" or "knowledge-based estimate".

### Step 4: Competitive Analysis

For each identified competitor:
- Core product and positioning
- Strengths and weaknesses (from public sources, reviews, user feedback)
- Pricing model
- Key differentiators

### Step 5: Synthesis

Connect findings to the project:
- What user needs are validated by the research?
- What competitive gaps could this product exploit?
- What assumptions in the current Feature Brief may be wrong?
- What market risks exist?

### Step 6: Research Report

Output a structured report:

```markdown
## Market Research Report: [Market / Product Category]

**Research Date:** [date]
**Research Goal:** [stated goal]

### Market Overview
[Size, growth rate, key drivers]

### Target User Segments
[Who they are, pain points, behaviors]

### Competitive Landscape
| Competitor | Positioning | Strengths | Weaknesses | Pricing |
|---|---|---|---|---|
[entries]

### Market Gaps and Whitespace
[Under-served areas and opportunity signals]

### Market Trends
[Relevant shifts and emerging dynamics]

### Implications for This Product
[Positioning recommendations, validated assumptions, risks]

### Sources
[Numbered list with URL and access date]
```

---

## Output

A structured market research report with competitive analysis, sourced factual claims, and a clear implications section connecting findings to the current product direction.
