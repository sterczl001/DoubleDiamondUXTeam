# Skill: Write Documentation

## Purpose

Produce clear, maintainable documentation for an implemented feature that enables developers, operators, and future maintainers to understand, use, and extend it.

---

## When to Use

Use this skill when:
- A feature has been implemented, tested, and the code review has passed.
- Documentation is required as the final step of the development workflow.
- Existing documentation needs to be updated because feature behavior has changed.

Do not use this skill when:
- The feature implementation is not yet complete.
- The code review has not passed.

---

## Steps

0. **Phase Entry Gate.** Before writing documentation, invoke
`resolve-approval` for `phase-entry`.

1. **Read the PRD.** Understand the purpose, requirements, and acceptance criteria.

2. **Read the architecture design.** Understand the technical approach and key design decisions.

3. **Read the implemented code.** Verify that documentation reflects the actual implementation, not the intended design. Note any divergences between design and implementation.

4. **Check for existing documentation.** Identify any existing documentation files describing related features. Update them if this feature changes their described behavior.

5. **Write the feature overview.** One to three paragraphs describing what the feature does, why it exists, and which domain concepts it involves.

6. **Document the domain model changes.** Describe all new or modified domain entities, their properties, invariants, and relationships to existing entities.

7. **Write the API reference.** For each new or modified endpoint: document the method, route, description, request schema, response schema, and error responses. Use tables for schemas.

8. **Summarize architecture decisions.** For any significant design decision made during architecture, write a short Architecture Decision Record (ADR) capturing the context, decision, and consequences.

9. **Document configuration.** If the feature introduces new configuration settings, document their names, types, default values, and effects.

10. **Document usage.** Describe how a developer or operator uses the feature. Include concrete examples where appropriate.

11. **Document assumptions and limitations.** Explicitly list what was assumed during design, and what the feature does not handle.

12. **Present documentation for review.** Present the draft to the user and revise based on feedback.

13. **Save documentation as Draft.** Invoke `.core/skills/shared/resolve-docs-path.md` for each document being saved:
    - For feature documentation: pass parameters `document-type: feature`, `feature-name: <feature-name>`, `feature-scope: <detected-value>`, `implementation-location: <path>` (from Developer handoff)
    - For ADRs: pass parameters `document-type: adr`, `feature-name: <feature-name>`, `feature-scope: <detected-value>`
    
    **Save the complete feature documentation following the Expected Output format exactly**, which includes:
    - **Frontmatter:** `Status: Draft`, `Author: TARS | Documentation Writer`, `Date: YYYY-MM-DD`, `PRD Reference: docs/prd/<feature-name>.md`, `Design Reference: docs/design/<feature-name>.md`, `Rejection History: None`
    - **Rejection History section** (with the template table, even if empty initially)
    - **All content sections:** Overview, Domain Model, Architecture, API Reference, Configuration, Usage, Assumptions, Limitations
    
    Save feature documents with `Status: Draft` and ADRs with
    `Status: Proposed`. Never save documentation inside `.github/`. Invoke
    `resolve-approval` for `documentation-approval` on feature documents and
    keep ADR lifecycle separate.
    **Do not mark the feature complete or suggest further phases until the user acknowledges.**

---

## Expected Output

```markdown
# Feature: [Feature Name]

**Status:** Draft  
**Author:** TARS | Documentation Writer  
**Date:** YYYY-MM-DD  
**PRD Reference:** `docs/prd/<feature-name>.md`  
**Design Reference:** `docs/design/<feature-name>.md`  
**Rejection History:** None

---

## Rejection History

*(Initially empty; populate if this document is rejected and enters rework.)*

| Iteration | Rejected by | Date | Reason | Rework Log |
|---|---|---|---|---|
| 1 | TARS \| Documentation Writer | YYYY-MM-DD | <rejection reason> | `docs/state/<feature-name>-rework.md` |

**Note:** This section tracks rejections at the Draft Gate. See the rework log for complete audit history.

---

## Overview
What this feature does and why it exists. One to three paragraphs.
Which domain concepts are involved.

---

## Domain Model
Description of new or modified domain entities, their properties, and invariants.
Reference the glossary at `.core/instructions/domain-glossary/` for concept definitions.

---

## Architecture
How the feature is structured across layers (domain, service, API, frontend).
Key design decisions and rationale.
Reference any relevant ADRs in `docs/adr/`.

---

## API Reference

### [Method] [Route]
**Description:** [What this endpoint does]

**Request**
| Field | Type | Required | Description |
|---|---|---|---|

**Response (200)**
| Field | Type | Description |
|---|---|---|

**Error Responses**
| Status | Condition |
|---|---|
| 400 | [Condition] |

---

## Configuration
| Setting | Type | Default | Description |
|---|---|---|---|

---

## Usage
How a developer or operator uses this feature. Include concrete examples.

---

## Assumptions
Explicit list of assumptions made during design or implementation.

---

## Limitations
Known limitations, edge cases not handled, or future work items.

---

## Related
- [PRD](../prd/<feature-name>.md)
- [Architecture Design](../design/<feature-name>.md)
- [ADR](../adr/<decision-title>.md) (if applicable)
```

---

## Guardrails

- Do not document what you assume was implemented — always read the actual code first.
- Do not document internal implementation details that are irrelevant to consumers of the feature.
- Do not write vague or generic descriptions. Every section must contain specific, useful information.
- Do not copy-paste large blocks of source code into documentation — describe behavior instead.
- If the implementation diverges from the approved architecture design, document the divergence and its reason explicitly.
- Assumptions and Limitations sections must not be left empty — only write "No assumptions" or "No known limitations" when genuinely true after careful review.

---
