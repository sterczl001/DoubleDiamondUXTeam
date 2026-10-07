# Skill: Generate Project Context

## Purpose

Produce a lean, LLM-optimized `project-context.md` file that captures the unobvious implementation rules, patterns, and constraints an AI agent must follow to produce consistent, high-quality code. This file acts as a standing instruction that all agents load before implementing.

The key word is **unobvious** — do not repeat things any senior developer already knows. Focus on project-specific conventions, constraints, and decisions that cannot be inferred from reading the code.

---

## When to Use

- After architecture design is complete — to encode the key architectural decisions as agent rules.
- When starting AI-assisted work on an existing project that has implicit conventions.
- When agent outputs are inconsistent because the project rules are not explicit.
- When the user says "generate project context", "create project context", or "set up agent rules".

---

## Steps

### Step 1: Source Discovery

Identify what inputs are available:
- Architecture document (`docs/design/`)
- Existing codebase (analyze key patterns)
- PRD (`docs/prd/`)
- Domain glossary (`.core/instructions/domain-glossary/`)

Ask the user if any additional sources should be consulted.

### Step 2: Collect Technical Rules

From the architecture and codebase, extract:

**Stack and framework rules:**
- Which framework versions are mandated?
- What library is used for X (e.g., logging, DI, validation, HTTP)?
- What is forbidden even if the framework allows it?

**Project structure rules:**
- Where do new files of each type go?
- What naming convention is enforced?
- What namespace or module pattern is used?

**Pattern rules:**
- What DI pattern is used — constructor injection, service locator, factory?
- What error handling pattern is enforced?
- What logging pattern is used and what must always be logged?
- What async/await pattern is required?

**Architectural constraints:**
- What layer structure must be preserved?
- What dependencies are forbidden across layers?
- What interfaces must be respected?

### Step 3: Collect Domain Rules

From the PRD and domain glossary:
- What domain terms must be used in code (and what synonyms are forbidden)?
- What business invariants must always be enforced in code?
- What safety-critical areas require explicit human review before changes go live?

### Step 4: Identify Agent-Specific Rules

Things that AI agents commonly get wrong in this project:
- Common drift patterns to prevent ("agents tend to X — do not do this")
- Test requirements (coverage threshold, test location, test naming)
- Commit message format
- What must never be auto-generated or guessed by the agent

### Step 5: Draft and Review

Draft the `project-context.md` file. Present it to the user and ask:
- "Is anything missing that agents routinely get wrong?"
- "Are any of these rules outdated?"
- "Is there anything here that is obvious and can be removed?"

Revise based on feedback.

### Step 6: Write Output

Write the final file to `docs/project-context.md`:

```markdown
# Project Context

> This file is loaded by all AI agents before implementation. It contains non-obvious project-specific rules that override general best practices.

**Last updated:** [date]
**Stack:** [key technologies]

## Project Structure Rules
[Where files go, naming conventions]

## Framework and Library Rules
[Mandated approaches, forbidden alternatives]

## Pattern Rules
[DI, error handling, logging, async, testing patterns]

## Architectural Constraints
[Layer rules, forbidden dependencies, interface contracts]

## Domain Rules
[Canonical terms, business invariants, safety-critical flags]

## Agent-Specific Rules
[Common drift patterns to prevent, test requirements, commit format]
```

---

## Output

A lean `project-context.md` file — ideally under 200 lines — that encodes only what is non-obvious and project-specific. Agents load this file at the start of every implementation session.
