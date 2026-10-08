# Skill: Distillate Document

## Purpose

Produce a hyper-compressed, token-efficient document (a **distillate**) from one or more source documents. A distillate preserves every fact, decision, constraint, and relationship from the sources while removing all prose, preamble, redundancy, and human-centric framing that LLMs do not need.

This is **compression, not summarization**. Summaries are lossy. Distillates are lossless compression optimized for LLM consumption as context.

---

## When to Use

- Before feeding a large document into a downstream agent as context.
- When a UX requirements package, architecture doc, or feature doc has grown too large to fit in a single context window efficiently.
- When the user asks to "distill", "compress", or "create a distillate" of one or more documents.
- **Proactively at handoff time.** If a document produced in the current phase exceeds ~300 lines, the producing agent should offer to distillate it before handing off to the next agent. Key handoff points: UX Requirements Engineer → UX Architect (requirements package), UX Architect → Interaction Designer (architecture doc), Figma-GUI Designer → Usability QA (if an implementation summary doc was written).

---

## Inputs

| Input | Required | Description |
|---|---|---|
| `source_documents` | Yes | One or more file paths or inline content to distill |
| `downstream_consumer` | No | What workflow or agent will consume this distillate (e.g., "information architecture", "usability test planning"). Helps judge signal vs noise. |
| `output_path` | No | Where to save the distillate. Default: adjacent to source with `-distillate.md` suffix. |

---

## Steps

### Step 1: Validate Inputs

- Confirm source documents exist and are readable.
- Note the downstream consumer if provided.
- Determine the output path.

### Step 2: Read Source Documents

- Read all source documents fully.
- Build a mental inventory: sections, headings, named entities, decisions, constraints, relationships.

### Step 3: Compress

Apply these compression rules strictly:

**Strip entirely:**
- Introductory paragraphs and context-setting prose
- Transition sentences and connective tissue
- Repetition and redundancy (state each fact once)
- Motivational or explanatory language ("this is important because...")
- Headers that are purely decorative or empty

**Preserve always:**
- Every requirement, constraint, and acceptance criterion
- Every decision and its rationale (compress rationale to 1 line max)
- Every named entity, relationship, and state transition
- Every non-obvious rule or business logic
- Every explicit open question or known gap

**Format rules:**
- Bullets only — no prose paragraphs
- No decorative formatting (no bold just for emphasis, no horizontal rules between bullets)
- Each bullet is self-contained and parseable in isolation
- Group under `##` headings by theme, not by original document structure
- Use consistent terminology — same word for the same concept throughout

### Step 4: Completeness Check

- Scan the original section headings and named entities.
- Verify each appears in the distillate (directly or by implication).
- Fill any gaps found.

### Step 5: Save and Report

- Save the distillate to the determined output path with frontmatter:

```yaml
---
type: tars-distillate
sources:
  - "<relative path to source 1>"
downstream_consumer: "<consumer or 'general'>"
created: "<date>"
---
```

- Report: source document(s), distillate path, approximate compression ratio.

---

## Output Format

```markdown
---
type: tars-distillate
sources:
  - "docs/tars-ux/ux/requirements/my-feature.md"
downstream_consumer: "UX architecture"
created: "2026-04-21"
---

## [Theme 1]
- Fact or constraint
- Decision: <decision> — Rationale: <1-line reason>

## [Theme 2]
- ...
```

---

## Quality Bar

A good distillate passes this test: feed only the distillate to a downstream agent and ask it to reconstruct the key facts. If any requirement, decision, or constraint is missing or ambiguous, the distillate is incomplete.
