# Skill: Create Feature Brief

## Purpose

Transform a confirmed feature problem and business need into a structured, reviewable Feature Brief that the Analyst can use to clarify requirements.

## When to Use

Use this skill when:
- A feature or architectural change needs business framing before requirements work.
- Personas, outcomes, scope boundaries, and delivery increments must be made explicit.
- The Product Owner has enough context to draft the brief after clarification.

Do not use this skill when:
- The request is patch scope; hand off to the Analyst.
- The business problem or user need remains materially ambiguous.
- The request asks for architecture, implementation, testing, or deployment.

## Steps

1. Read `.core/configs/domain-config.md` and apply the active domain vocabulary.
2. Classify the request as Patch, Feature, or Architectural. For Patch scope, hand off to the Analyst without creating a brief.
3. Ask only the missing questions needed to establish business problem, personas, outcome, priority, constraints, exclusions, delivery increments, future extensions, and quality constraints.
4. Read relevant repository evidence to understand the current problem. Do not prescribe target components, repositories, or implementation approach.
5. Summarize the problem, personas, scope, business outcome, constraints, and delivery increments. Confirm understanding before drafting.
6. Scan `docs/briefs/` for an existing matching brief. Present its path and status; wait for update-versus-start-fresh selection when one exists.
7. Produce the Feature Brief using the expected output format below. Keep requirements problem-level and observable; leave acceptance criteria to the Analyst.
8. Save the document through `resolve-docs-path` with `document-type: brief`, `feature-scope: unknown`, `Status: Draft`, `Author: TARS | Product Owner`, today’s date, `Approved by: —`, and a sequential `Brief ID`.
9. Resolve `feature-brief-approval` through `.core/skills/shared/resolve-approval.md`. On rejection, route through `.core/skills/shared/route-reject.md`.
10. After approval, confirm handoff to the Analyst. Resolve any separate phase-entry gate before routing.
11. Log significant decisions and phase transitions with `.core/skills/shared/audit-log.md`.

## Guardrails

- Describe the problem and required outcomes, never the implementation.
- Do not identify target components, repositories, services, or technical patterns.
- Do not define acceptance criteria; that belongs to the UX Requirements Engineer's UX Requirements Package.
- Do not promote reconstructed behavior into approved intent without Product Owner review.
- Preserve `Status: Draft` until the approval resolver records the configured approval.
- Never save workflow artifacts inside `.github/`.

## Expected Output

```markdown
# Feature Brief: [Feature Name]

**Status:** Draft  
**Author:** TARS | Product Owner  
**Approved by:** —  
**Date:** YYYY-MM-DD  
**Brief ID:** FB-NNN  
**Rejection History:** None

---

## Rejection History

*(Initially empty; populate if this document is rejected and enters rework.)*

| Iteration | Rejected by | Date | Reason | Rework Log |
|---|---|---|---|---|
| 1 | TARS | YYYY-MM-DD | <rejection reason> | `docs/state/<feature-name>-rework.md` |

## Summary
One paragraph describing what should be built and why it matters.

## Problem Statement
What business problem or user pain does this feature solve? Who is affected and how?

## User Persona
| Persona | Role | Relationship to Feature |
|---|---|---|
| [Persona] | [Role] | [Owner / Actor / Monitor] |

## Business Outcome
Observable business outcomes and success metrics.

## Priority and Context
- **Priority:** High / Medium / Low
- **Urgency:** [Deadline or driving event]
- **Business context:** [Project, customer request, or constraint]

## Functional Requirements
Problem-level capabilities the system must provide, without implementation details.

## Non-Functional Requirements
Observable performance, reliability, scalability, safety, auditability, or security constraints.

## Delivery Increments
| Increment | Scope | Description |
|---|---|---|
| **MVP 1** | ... | ... |

## Known Future Extensions
Out-of-scope extensions the architecture should be able to support.

## Known Constraints
- ...
```
