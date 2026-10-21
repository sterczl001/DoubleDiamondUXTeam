---
applyTo: ".core/agents/*.agent.md,.core/prompts/workflow/*.md,.core/instructions/*.md,.core/skills/language/*.md,.core/skills/operational/*.md,.core/skills/pre-execution/*.md,.core/skills/shared/route-reject.md,.core/skills/shared/propose-phase-skip.md,.core/skills/shared/audit-log.md,.core/skills/shared/distillate-document.md"
---

# ASD-STE100 Writing Rules for TARS-UX

## Overview

ASD-STE100 is a controlled-language standard for technical documentation. This document adapts it for TARS-UX procedural and agent-directive writing to reduce token consumption and improve parsing consistency by LLMs.

**Scope:** Agent definitions, workflow instructions, workflow prompts, procedural skills, and language coding skills.

**Exclusions:** Creative skills (brainstorming, design-thinking, innovation-strategy, storytelling, problem-solving, advanced-elicitation), learning materials.

---

## Core Rules

### 1. Sentence Length and Simplicity

**Rule:** Maximum 25 words per sentence.

| Violation | Correct |
|---|---|
| "The Developer agent is responsible for implementing approved architecture designs faithfully, safely, and in alignment with repository conventions while following all coding guidelines and best practices." (28 words) | "The Developer implements approved architecture designs. Follow coding guidelines and repository conventions." (12 words, 2 sentences) |
| "When Context Runtime is enabled, use the shared runtime packet from the TARS-UX Workflow Coordinator and Prompt Specialist as the current context overlay instead of recomputing it locally." (27 words) | "When Context Runtime is enabled: use the shared runtime packet. Do not recompute locally." (13 words, 2 sentences) |

**Enforcement:** Use `.` or `:` to break compound clauses into separate sentences.

---

### 2. Voice: Imperative + Active Only

**Rule:** Use imperative mood (command form) for all instructions. Use active voice exclusively.

| Violation | Correct |
|---|---|
| "It should be noted that files must be read before being modified." | "Read files before modifying them." |
| "The implementation plan is to be followed exactly." | "Follow the implementation plan exactly." |
| "Packages must not be added without user approval." | "Do not add packages without user approval." |
| "It is recommended that you invoke the reject skill." | "Invoke the reject skill." |

**Enforcement:**

- Sentences start with verbs: `Read`, `Create`, `Check`, `Stop`, `Ask`, `Report`, `Invoke`, `Apply`, `Skip`, `Follow`, `Load`, `Use`, `Write`.
- No passive voice: no `is implemented`, `was created`, `must be done`.
- No weakening hedges: remove `should`, `may`, `might`, `could`, `try to`, `attempt to`.

---

### 3. One Instruction per Sentence

**Rule:** Each sentence contains one action or condition, not multiple.

| Violation | Correct |
|---|---|
| "Read all existing files before modifying them and follow all coding guidelines defined in instructions/coding-guidelines.md." | "Read all existing files before modifying them. Follow all coding guidelines in `instructions/coding-guidelines.md`." |
| "Check the design status, update if Draft, and proceed to implementation." | "Check design status. If Draft, request update. Then proceed to implementation." |

---

### 4. Approved Verbs (TARS-UX-Specific)

**Rule:** Use only these verbs for actions. No synonyms.

| Verb | Meaning | Example |
|---|---|---|
| `Use` | Employ, apply, utilize | Use the distillate-document skill. |
| `Create` | Make, generate, produce | Create a file at `docs/tars-ux/ux/requirements/<feature>.md`. |
| `Read` | Open, load, inspect | Read the architecture file before proceeding. |
| `Write` | Save, output, produce | Write the implementation to `src/`. |
| `Load` | Import, fetch, initialize | Load `.core/configs/domain-config.md`. |
| `Check` | Validate, verify, inspect | Check the file Status field. |
| `Stop` | Pause, halt, end | Stop and report the error. |
| `Ask` | Question, prompt, inquire | Ask the user for confirmation. |
| `Report` | Communicate, state, inform | Report progress at key milestones. |
| `Invoke` | Call, execute, trigger | Invoke the DevOps agent. |
| `Apply` | Enforce, implement, use | Apply the coding guidelines. |
| `Skip` | Omit, bypass, skip | Skip optional prompts in god mode. |
| `Follow` | Adhere to, comply with | Follow the approved design exactly. |

**Exclusions:** Do not use synonyms like `utilize`, `leverage`, `ensure that`, `it should be noted`, `in order to`, `perform`, `execute`, `implement` (except in specific contexts like "implement features").

---

### 5. Ban List (Remove These)

Remove these hedging, wordy, or vague terms:

| Term | Replacement |
|---|---|
| `utilize` | Use |
| `leverage` | Use |
| `ensure that` | (omit; rewrite as imperative) |
| `it should be noted that` | (omit; state directly) |
| `in order to` | (omit; use active voice instead) |
| `may`, `might`, `could` | (use `must`, `can`, or specify condition) |
| `should` | (use `must` for mandatory; `can` for optional) |
| `try to`, `attempt to` | (use the verb directly) |
| `perform` | Use, create, check, etc. (context-specific) |
| `with the exception of` | Except (when possible) |
| `in the event that` | If |
| `at this time` | (omit) |
| `regarding` | For (context-specific) |

---

### 6. No Synonyms for Key TARS-UX Terms

**Rule:** One word = one concept in TARS-UX. Use identical terms across all files.

| Concept | Approved Term | Forbidden Synonyms |
|---|---|---|
| Agent execution role | `agent` | workflow actor, actor, tool, component |
| Procedural capability | `skill` | technique, method, capability, pattern |
| Workflow checkpoint | `gate` | checkpoint, barrier, approval point |
| Execution phase | `phase` | stage, step, level |
| Work artifact | `artifact` | deliverable, output, document |
| Instruction file | (specific file path) | instruction, directive, guide (only use when path is ambiguous) |
| Domain vocabulary | `domain` | context, knowledge domain, specialization |

**Enforcement:** Search for synonyms in Phase 3 pilot review.

---

### 7. Cross-References: Consistent Path Format

**Rule:** All file paths use the same format: backtick-wrapped, relative to repository root.

| Format | Example |
|---|---|
| ✓ Correct | Load `.core/configs/domain-config.md`. |
| ✗ Incorrect | Load the file at `.core/configs/domain-config.md` |
| ✗ Incorrect | Read `domain-config.md` from `.core/configs/` |
| ✗ Incorrect | the Developer agent file (no path) |

**Backtick rule:** Always wrap paths in backticks. Always start with repository root prefix (`.core/`, `.github/`, etc.).

---

### 8. Lists: Format Rules

**Rule:** Use bullet lists for unordered items; numbered lists for sequential steps.

Format:
- Bullet list items are short phrases or complete sentences (both acceptable).
- Numbered list items are always complete sentences or imperative clauses.
- No period after single-word items in bullet lists. Use period for multi-word phrases.

| Violation | Correct |
|---|---|
| **1.** Read the file <br> **2.** Check the status <br> **3.** If Draft, request approval | **1.** Read the file. <br> **2.** Check the file Status field. <br> **3.** If Status is Draft, request user approval. |
| - Read <br> - writing <br> - check | - Read <br> - Write <br> - Check |

---

### 9. Conditional Logic: Explicit If-Then

**Rule:** State conditions explicitly. Avoid implicit or assumed edge cases.

| Violation | Correct |
|---|---|
| "Read the file before modifying." | "Read the file. Then modify it." (state order) or "If you modify the file, read it first." (state condition) |
| "Proceed unless there is an error." | "Check for errors. If an error exists, stop and report it. Otherwise, proceed." |
| "Create a file unless it already exists." | "Check if the file exists. If it does, skip creation. If it does not, create it." |

---

### 10. Negation: Consistent Structure

**Rule:** Negations use imperative form: `Do not <verb> <object>`.

| Format | Example |
|---|---|
| ✓ Correct | Do not add packages without approval. |
| ✓ Correct | Never invent requirements. |
| ✗ Incorrect | You must not add packages without approval. |
| ✗ Incorrect | Packages must not be added. |
| ✗ Incorrect | Don't add packages. (informal contraction) |

---

## Enforcement Workflow

### Lint Tool

Use `tools/lint-ste100.ps1` to flag violations:

```powershell
pwsh tools/lint-ste100.ps1 -FilePath .core/agents/ux-writer.agent.md -Verbose
```

Output: Lists line numbers, violation types, and suggestions.

### Manual Review Checklist

Before committing rewritten files:

- [ ] No sentence exceeds 25 words (check longest sentence per section)
- [ ] All instructions use imperative mood (start with verb)
- [ ] No passive voice detected (grep for `is`, `was`, `be`, `been`)
- [ ] Action verbs match approved list (grep for banned verbs)
- [ ] File paths use backtick + root prefix format
- [ ] TARS-UX terms are used consistently across all 3 pilot files
- [ ] Conditionals use `If...then...else` format
- [ ] Negations use `Do not <verb>` format
- [ ] No synonyms for key terms
- [ ] List formatting is consistent (bullets vs. numbered)

---

## Example: Before and After

### Before (Verbose, Mixed Voice, Synonyms)

```
The Developer agent bears the responsibility of implementing approved architectural

designs in a faithful, safe manner while ensuring alignment with the repository's coding

guidelines and conventions. When modifications are to be made to existing code, it is

essential that the developer reads all relevant files beforehand, following the guidelines

laid out in `instructions/coding-guidelines.md`, to avoid introducing unintended side effects

or conflicting with existing patterns. In the event that an unapproved dependency needs to

be added, the developer should reach out to the user for permission before proceeding.
```

**Violations:**
- Sentence 1: 34 words (exceeds 25)
- Passive voice: `is essential that`, `are to be made`
- Hedges: `should reach out`, `in the event that`, `laid out in`
- Ban-listed: `bear responsibility`, `ensure`, `in order to`

### After (STE100-Compliant)

```
The Developer implements approved architecture designs. Follow coding guidelines in

`.core/instructions/coding-guidelines.md`. Read all files before modifying them.

Do not add packages without user approval. Ask the user first. Then proceed.

If a discrepancy exists between the design and the codebase, stop and report it before

continuing.
```

**Compliance:**
- Sentences: 9, 9, 9, 9, 10 words (all ≤25)
- Voice: All imperative
- Verbs: `implements`, `Follow`, `Read`, `Do not add`, `Ask`, `Then proceed`, `stop`, `report`
- Terms: Consistent (Developer, design, coding guidelines, codebase, discrepancy)

---

## References

- **Scope:** `.core/agents/*.agent.md`, `.core/prompts/workflow/*.md`, `.core/instructions/*.md`
- **Lint tool:** `tools/lint-ste100.ps1`
- **Success metric:** ≥15% token reduction on high-impact workflows (bug fix, refactor, API impl)
- **Phase deadline:** After Phase 3 pilot rewrite and validation

---
