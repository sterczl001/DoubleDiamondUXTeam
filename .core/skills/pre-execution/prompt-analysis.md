# Skill: Prompt Analysis

## Purpose

Decompose a raw user request — however informal, vague, or incomplete — into a structured set of facts that the `prompt-structuring` skill can use to produce a precise execution prompt.

---

## When to Use

Use this skill when:
- A raw user request has been received and must be converted into an execution prompt.
- The request contains informal language, ambiguous scope, or missing information.
- Multiple interpretations are possible and the correct one must be identified before proceeding.

Do not use this skill when:
- The request is already fully structured and unambiguous.
- The task is a one-word command with no room for misinterpretation (e.g., "stop backend").

---

## Steps

### 1. Identify the primary intent

State in one sentence what the user wants to achieve. Use domain terms where possible.

Ask: _What outcome does the user want? What should be different after this task is done?_

### 2. Identify the task type

Classify the request using one of these categories:

| Type | Description |
|---|---|
| New feature | Adding new capability to the system |
| Bug fix | Correcting incorrect behavior |
| Architecture revision | Changing the structural design of an existing area |
| Code review | Assessing quality or correctness of existing code |
| Refactor | Restructuring code without changing behavior |
| Documentation | Writing or updating documentation |
| Knowledge capture | Recording lessons from a session |
| Prompt generation | Producing a prompt for a sub-task |

### 3. Identify affected domain concepts

List the domain concepts mentioned or implied in the request.

Examples: domain entities, entity lifecycle phases, workflow concepts, configuration surfaces — as defined in the active domain glossary (see `.core/configs/domain-config.md`).

Map informal user language to the correct domain term. Note any mapping that may be wrong and flag it as an open question.

### 4. Identify the affected system layers

For each domain concept identified, note which layers are likely affected:

- Domain model (entities, value objects, enums)
- Persistence (schema, migrations, repositories)
- Application / service layer (commands, queries, services)
- API (endpoints, DTOs, validators)
- Frontend (components, events, providers, OCX SDC UI)
- Infrastructure (configuration, startup, messaging)

### 5. Identify explicit constraints

List any constraints the user stated or strongly implied:

- Scope limits ("only the list view", "don't touch the save button")
- Technology constraints ("use existing pattern", "no new dependencies")
- Safety flags (surfaces identified as safety-critical in `.core/instructions/domain-glossary/<domain>/safety.md` — N/A if `domain: none`)
- Performance or reliability requirements

### 6. Identify missing information

List any information that is not present but is required to produce a reliable execution prompt:

- Unknown acceptance criteria
- Ambiguous feature boundaries
- Unknown affected domain entities
- Unclear expected behavior on error or edge cases

For each missing item, write a single focused clarifying question. If more than two items are missing, ask only the most critical one and note the rest as open questions for the first agent to resolve.

### 7. Assess complexity

Rate the request:

| Level | Criteria |
|---|---|
| Trivial | Single file, no design needed, low risk |
| Simple | Single layer change, clear pattern to follow |
| Moderate | Multiple layers, requires design alignment |
| Complex | New domain concepts, multiple agents needed, safety considerations |

---

## Expected Output

A structured analysis block used as input to `prompt-structuring`:

```
INTENT: [One sentence]
TYPE: [Task type]
DOMAIN CONCEPTS: [List]
AFFECTED LAYERS: [List]
CONSTRAINTS: [List, or "none stated"]
MISSING INFORMATION: [List of open questions, or "none"]
COMPLEXITY: [Trivial / Simple / Moderate / Complex]
```
