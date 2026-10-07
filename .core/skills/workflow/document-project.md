# Skill: Document Project

## Purpose

Analyze an existing codebase and produce a structured project knowledge document that gives AI agents and new contributors the context they need to work effectively. This is distinct from `write-documentation.md` (which documents a new feature) — this skill documents what **already exists**.

---

## When to Use

- When onboarding to an existing project that has no AI-readable documentation.
- When the codebase has drifted from its documentation and the docs need rebuilding.
- When a new agent needs to understand the current system before architecture or implementation work begins.
- When the user says "document this project", "explain the codebase", or "generate project docs".

---

## Steps

### Step 1: Scope Agreement

Clarify with the user:
- Full project scan, or a specific subsystem / folder?
- What is the primary consumer of this documentation — AI agents, new developers, or both?
- Are there any subsystems to exclude?

### Step 2: Structural Discovery

Explore the workspace structure:
1. List top-level directories and identify their purpose.
2. Identify the technology stack from project files (`*.csproj`, `package.json`, `*.sln`, `requirements.txt`, `go.mod`, etc.).
3. Identify entry points (startup files, main modules, API surface).
4. Identify test locations and test framework.
5. Identify configuration patterns (environment variables, config files, feature flags).

### Step 3: Architecture Overview

For each major component identified:
- What is its responsibility?
- What does it depend on?
- What depends on it?
- What are its key abstractions (interfaces, base classes, core data types)?

Produce a component map — text-based is sufficient, Mermaid diagram optional.

### Step 4: Key Patterns and Conventions

Identify the patterns the existing codebase enforces:
- Project structure conventions (where files go)
- Naming conventions in use
- Dependency injection patterns
- Error handling approach
- Logging approach
- Data access patterns
- Authentication/authorization patterns

These are especially important for AI agents — they must follow existing patterns, not invent new ones.

### Step 5: Domain Concepts in Code

Map the domain concepts to their code representations:
- What are the core domain entities and where are they defined?
- What are the key workflows and where are they implemented?
- What are the integration boundaries (external APIs, databases, message queues)?

### Step 6: Known Constraints and Gotchas

Identify anything non-obvious that would trip up an AI agent:
- Non-standard patterns that exist for historical reasons
- Areas with known technical debt
- Parts of the codebase that are particularly fragile or need care
- Build or test quirks

### Step 7: Produce Project Documentation

Output the project documentation as a structured markdown document:

```markdown
# Project Documentation: [Project Name]

**Generated:** [date]
**Technology Stack:** [languages, frameworks, major libraries]

## Architecture Overview
[Component map and responsibility summary]

## Directory Structure
[Annotated top-level structure]

## Key Patterns and Conventions
[Patterns that all contributors must follow]

## Domain Concepts in Code
[Entity → file/class mapping]

## Integration Boundaries
[External dependencies and their contracts]

## Known Constraints and Gotchas
[Non-obvious facts that prevent mistakes]

## Entry Points
[Application start, key API surfaces]

## Test Setup
[Test location, test framework, how to run tests]
```

---

## Output

A structured project documentation file (`docs/project-knowledge.md` or equivalent) that an AI agent can read to understand the existing system before making changes.
