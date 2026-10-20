# Skill: Create Feature Brief

## Purpose

Phase 0, owned by the UX Requirements Engineer. Turn the user's confirmed feature problem and business need into an MLP-focused, reviewable Feature Brief with product-level acceptance criteria. Desk Research builds on it, and the UX Requirements Engineer later refines it into detailed UX requirements and criteria. The user owns every business decision in the brief; the agent asks and records, never invents.

## When to Use

Use this skill when:
- A feature or architectural change needs business framing before requirements work.
- Personas, outcomes, scope boundaries, and delivery increments must be made explicit.
- The user can supply enough context to draft the brief after clarification.

Do not use this skill when:
- The user explicitly asks to skip the brief and gives a concrete task; follow `.core/instructions/standalone-tasks.md`.
- The business problem or user need remains materially ambiguous.
- The request asks for architecture, implementation, testing, or deployment.

## Steps

1. Read `.core/configs/domain-config.md` and apply the active domain vocabulary.
2. Classify the request as Patch, Feature, or Architectural. Every delivery workflow starts with this brief. Skip it only when the user explicitly asks to and gives a concrete task; never skip it on your own judgment, even for Patch scope.
3. Ask only the missing questions needed to establish business problem, personas, outcome, priority, constraints, exclusions, MLP boundary and persona-specific lovability expectations, product-level acceptance criteria, delivery increments, future extensions, and quality constraints.
4. Read relevant repository evidence to understand the current problem. Do not prescribe target components, repositories, or implementation approach.
5. Summarize the problem, personas, MLP scope, lovability expectations, business outcome, product-level acceptance criteria, constraints, and delivery increments. Confirm understanding before drafting.
6. Scan `docs/tars-ux/briefs/` for an existing matching brief. Present its path and status; wait for update-versus-start-fresh selection when one exists.
7. Produce the Feature Brief using the expected output format below. Keep requirements and product-level acceptance criteria observable and non-prescriptive. Assign product criteria stable IDs and verification methods; leave detailed UX criteria to the UX Requirements Engineer.
8. Save the document through `resolve-docs-path` with `document-type: brief`, `feature-scope: unknown`, `Status: Draft`, `Author: TARS-UX | UX Requirements Engineer`, today’s date, `Approved by: —`, and a sequential `Brief ID`.
9. Include the Feature Brief in a one-artifact Phase 0 `phase-review` through `.core/skills/shared/resolve-approval.md`; the resolver opens it in VS Code for review when available. On rejection, route through `.core/skills/shared/route-reject.md`.
10. After approval, hand off MLP boundaries, product criteria, decision questions, and known data-owner references to Phase 1: UX Desk Researcher plus conditional UX Data Analyst, then the skippable UX Research Synthesizer. Resolve phase entry through the active preset and follow the research join in `workflow.md` before UX Requirements.
11. Log significant decisions and phase transitions with `.core/skills/shared/audit-log.md`.

## Guardrails

- Describe the problem and required outcomes, never the implementation.
- Do not identify target components, repositories, services, or technical patterns.
- Define product-level acceptance criteria, not detailed UX behavior criteria. The UX Requirements Engineer derives linked UX criteria and raises conflicts rather than silently redefining product intent.
- Keep success metrics separate from acceptance criteria. Define the smallest complete, valuable, lovable experience, not merely a functional minimum or an unrestricted feature list.
- Do not promote reconstructed behavior into approved intent without user review.
- Preserve `Status: Draft` until the approval resolver records the configured approval.
- Never save workflow artifacts inside `.github/`.

## Expected Output

```markdown
# Feature Brief: [Feature Name]

**Status:** Draft

**Author:** TARS-UX | UX Requirements Engineer

**Approved by:** —

**Date:** YYYY-MM-DD

**Brief ID:** FB-NNN

**Rejection History:** None

---

## Rejection History

*(Initially empty; populate if this document is rejected and enters rework.)*

| Iteration | Rejected by | Date | Reason | Rework Log |
|---|---|---|---|---|
| 1 | TARS-UX | YYYY-MM-DD | <rejection reason> | `docs/tars-ux/state/<feature-name>-rework.md` |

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

## Minimum Lovable Product
Define the smallest end-to-end experience that delivers meaningful value and is worth using again for the target personas. State persona-specific lovability expectations, the scope boundary, and what is deferred without prescribing a design.

## Product-Level Acceptance Criteria
Observable acceptance conditions for product outcomes and the MLP boundary, separate from success metrics and detailed UX criteria.

| ID | Linked outcome or requirement | Acceptance condition | Verification method |
|---|---|---|---|
| PAC-001 | ... | ... | ... |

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
| **MLP** | ... | Smallest complete, valuable, lovable experience |
| **Increment 2** | ... | Builds on the MLP without weakening it |

## Known Future Extensions
Out-of-scope extensions the architecture should be able to support.

## Known Constraints
- ...
```
