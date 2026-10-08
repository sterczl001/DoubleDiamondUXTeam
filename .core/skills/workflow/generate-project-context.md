# Skill: Generate Project Context

## Purpose

Produce a lean, LLM-optimized `project-context.md` file that captures the unobvious design-system rules, patterns, and constraints an AI agent must follow to produce consistent, high-quality experience design. This file acts as a standing instruction that all UX agents load before detailed design work.

The key word is **unobvious** — do not repeat things any senior designer already knows. Focus on project-specific conventions, constraints, and decisions that cannot be inferred from reading the design system or codebase alone.

---

## When to Use

- After UX Architecture is complete — to encode the key architectural and design-system decisions as agent rules.
- When starting AI-assisted work on an existing product that has implicit conventions.
- When agent outputs are inconsistent because the project rules are not explicit.
- When the user says "generate project context", "create project context", or "set up agent rules".

---

## Steps

### Step 1: Source Discovery

Identify what inputs are available:
- UX Architecture document (`docs/tars-ux/ux/architecture/`)
- Existing design system and component library (analyze key patterns via `resolve-design-system-context`)
- UX Requirements Package (`docs/tars-ux/ux/requirements/`)
- Domain glossary (`.core/instructions/domain-glossary/`)

Ask the user if any additional sources should be consulted.

### Step 2: Collect Design-System Rules

From the UX Architecture and design system, extract:

**Design system and token rules:**
- Which design-system version or library is mandated?
- What component is used for X (e.g., navigation, forms, feedback, data display)?
- What pattern is forbidden even if the design system allows it?

**File and naming structure rules:**
- Where do new design artifacts of each type go?
- What naming convention is enforced (screens, components, tokens)?
- What file/frame organization pattern is used in the design tool?

**Interaction pattern rules:**
- What navigation pattern is used — tabs, drawer, stepper, breadcrumb?
- What error/empty/loading state pattern is enforced?
- What feedback pattern is used (toasts, inline validation, banners) and what must always be shown?
- What responsive/adaptive pattern is required across breakpoints?

**Architectural constraints:**
- What information-architecture structure must be preserved?
- What navigation flows are forbidden across sections?
- What accessibility contracts must be respected (focus order, contrast, keyboard paths)?

### Step 3: Collect Domain Rules

From the UX Requirements Package and domain glossary:
- What domain terms must be used in content/copy (and what synonyms are forbidden)?
- What business or regulatory invariants must always be enforced in the experience?
- What safety-critical areas require explicit human review before changes go live?

### Step 4: Identify Agent-Specific Rules

Things that AI agents commonly get wrong in this project:
- Common drift patterns to prevent ("agents tend to X — do not do this")
- Validation requirements (accessibility coverage, design-system conformance checks)
- Commit message format (for design-file or handoff-repo changes)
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

> This file is loaded by all UX agents before detailed design work. It contains non-obvious project-specific rules that override general best practices.

**Last updated:** [date]
**Design system:** [key library/version]

## File and Naming Rules
[Where design artifacts go, naming conventions]

## Design System and Token Rules
[Mandated components/tokens, forbidden alternatives]

## Interaction Pattern Rules
[Navigation, error/empty/loading, feedback, responsive patterns]

## Architectural Constraints
[Information-architecture rules, forbidden navigation flows, accessibility contracts]

## Domain Rules
[Canonical terms, business invariants, safety-critical flags]

## Agent-Specific Rules
[Common drift patterns to prevent, validation requirements, commit format]
```

---

## Output

A lean `project-context.md` file — ideally under 200 lines — that encodes only what is non-obvious and project-specific. Agents load this file at the start of every detailed design or build session.
