# Skill: Review Structure

## Purpose

Review a document's structure and propose substantive changes to improve clarity, flow, and information density. Produces a prioritized list of structural recommendations.

Run this skill **before** copy-editing (Review Prose). Structure must be sound before polishing prose.

**Principle:** Brevity is clarity. Every section must justify its existence. Cut anything that delays understanding.

---

## Inputs

| Input | Required | Description |
|---|---|---|
| `content` | Yes | Document to review (markdown, plain text) |
| `purpose` | No | Document's intended purpose (e.g., "architecture design", "feature PRD", "tutorial") |
| `target_audience` | No | Who reads this? |
| `reader_type` | No | `humans` (default) or `llm` |
| `length_target` | No | Target reduction (e.g., "30% shorter") |

---

## Structure Models

Select the model that best matches the document's purpose before analyzing:

| Model | Document Types | Key Principle |
|---|---|---|
| **Tutorial/Guide** | How-to, walkthrough | Prerequisites before steps; strict sequence |
| **Reference** | API docs, glossary, config | Random access; no narrative required; consistent schema |
| **Explanation** | Architecture doc, concept guide | Abstract to concrete; overview before detail |
| **Strategic/Pyramid** | PRD, research, ADR, proposal | Conclusion/recommendation first; evidence below |
| **Task Definition** | Skill file, prompt, system instruction | Meta/context first; inputs before instructions |

---

## Steps

### Step 1: Validate Input

- If content fewer than 3 words: halt.
- Identify document type and current section count.

### Step 2: Understand Purpose

- Use provided `purpose` and `target_audience`, or infer them.
- State: "This document exists to help [audience] accomplish [goal]."
- Select the appropriate Structure Model.

### Step 3: Structural Analysis

Map the document:
- List each major section (`##` or equivalent) with approximate word count.
- Evaluate against the selected model's primary rules.
- For each section, answer: "Does this directly serve the stated purpose?"

Identify sections that should be:
- **Cut entirely** — no material loss to the reader
- **Merged** — two sections covering the same thing
- **Moved** — out of sequence with logical dependencies
- **Split** — one section covering two distinct concerns

### Step 4: Information Density Check

Identify:
- Repeated information (state each fact once)
- Buried lead (key information deep in a section when it should be first)
- Scope creep (content that belongs in a different document)
- Missing context that would prevent a reader from acting

### Step 5: Output Recommendations

Produce a structured recommendations list:

```markdown
# Structural Review: [Document Name]

**Model Applied:** [selected model]
**Current sections:** [count] | **Estimated words:** [count]

## Recommendations

### High Impact
1. **[Action]: [Section name]** — [reason] — [expected benefit]

### Medium Impact
2. **[Action]: [Section name]** — [reason]

### Low Impact (Optional)
3. **[Action]: [Section name]** — [reason]

## Summary
[1-2 sentences: overall structural health and biggest single improvement]
```

Do not apply changes. Produce recommendations only — the user decides what to accept.
