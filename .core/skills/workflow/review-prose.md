# Skill: Review Prose

## Purpose

Perform a clinical copy-editing review of text to identify communication issues that impede comprehension. Produces a structured three-column table of issues and suggested fixes.

This skill fixes how ideas are expressed, not what they say. **Content is sacrosanct** — never challenge ideas, only clarify their expression.

---

## Principles

1. **Minimal intervention:** Apply the smallest fix that achieves clarity.
2. **Preserve structure:** Fix prose within existing structure — never restructure.
3. **Skip code/markup:** Detect and skip code blocks, frontmatter, and structural markup.
4. **When uncertain:** Flag with a query rather than a definitive change.
5. **Deduplicate:** Same issue in multiple places = one entry listing all locations.
6. **Respect author voice:** Preserve intentional stylistic choices.

---

## Inputs

| Input | Required | Description |
|---|---|---|
| `content` | Yes | Text to review (markdown, plain text) |
| `reader_type` | No | `humans` (default) or `llm` — calibrates review priorities |

---

## Steps

### Step 1: Validate Input

- If content is empty or fewer than 3 words: halt with "Content too short for editorial review (minimum 3 words required)."
- Identify content type (markdown, plain text).
- Note any code blocks, frontmatter, or structural markup to skip.

### Step 2: Analyze Style

- Note the author's tone, voice, and intentional stylistic choices.
- Calibrate based on `reader_type`:
  - `humans`: Prioritize clarity, flow, readability, natural progression.
  - `llm`: Prioritize unambiguous references, consistent terminology, explicit structure. No hedging.

### Step 3: Review

Review all prose sections (skip code blocks, frontmatter, structural markup). Identify:

- Grammatical errors (subject-verb agreement, tense consistency)
- Unclear pronoun references ("it", "this", "they" without clear antecedent)
- Redundant or filler words and phrases
- Overly complex sentence structures that impede comprehension
- Inconsistent terminology (same concept, different words)
- Passive voice where active is clearer
- Hedging language that reduces precision (`might`, `could possibly`, `in some cases`)

For each issue: determine the minimal fix. Deduplicate repeated instances.

### Step 4: Output Results

If issues found, produce a three-column markdown table:

| Original Text | Revised Text | Changes |
|---|---|---|
| The exact original passage | The suggested revision | Brief explanation |

If no issues found: output "No editorial issues identified."

---

## Output Example

| Original Text | Revised Text | Changes |
|---|---|---|
| The system will processes data and it handles errors. | The system processes data and handles errors. | Fixed verb agreement; removed redundant "it" |
| It is possible that users might experience delays. | Users may experience delays. | Removed hedging; tightened phrasing |
