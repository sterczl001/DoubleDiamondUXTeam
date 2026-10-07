# Skill: Design Solution

## Purpose

Translate an approved PRD into a precise technical design that the Developer can implement without architectural ambiguity.

---

## When to Use

Use this skill when:
- The PRD for a feature has been approved.
- An architecture design is needed before implementation begins.
- A significant change requires a design review before touching existing code.

Do not use this skill when:
- The PRD has not been approved.
- The change is a trivial configuration fix or typo correction that requires no design.

---

## Mode Selection: Greenfield vs. Incremental

**Before starting any design work**, determine which mode applies:

| Signal | Mode |
|---|---|
| No existing `docs/design/` document for this feature area | **Greenfield** — design from scratch |
| An existing design document covers the affected components | **Incremental** — update in place |
| A PRD targets a new top-level feature with no prior architecture | **Greenfield** |
| A PRD extends or modifies an existing feature | **Incremental** |

### Greenfield Mode
Proceed through all steps below in order. All sections of the design document are new.

### Incremental Mode

When an existing architecture design document is present:

1. **Read existing design documents first.** Never modify what you have not read.
2. **Identify the change trigger.** Which requirement or PRD is driving the change?
3. **Scope the update.** Determine which sections, components, or views are affected. List them explicitly before writing anything.
4. **Update in place.** Modify only affected sections — do **not** rewrite or discard unaffected sections.
5. **Preserve traceability.** Extend traceability tables; never remove previously traced items unless they have been formally removed from requirements.
6. **Skip unaffected steps** in the procedure below (e.g., if only the service layer changes, skip domain model and persistence steps).
7. **Re-run the completion checklist.** Verify all checks still pass after the update.

---

## Steps

0. **Draft Gate — file-system verification.** Open the PRD from `docs/prd/`,
read its actual `Status`, and invoke `resolve-approval` for `prd-approval`.
Stop on a missing file, rejected status, or unresolved gate.

0a. **Existing-document scan.** Scan `docs/design/` for any existing architecture design matching the feature name. If one exists, present it to the user with its current `Status` and ask: *"An existing design was found. Would you like to update it (incremental mode), or start fresh?"* Wait for the user's reply before proceeding. If the user chooses incremental mode, follow the Incremental Mode procedure above.

0b. **Phase Entry Gate.** After the artifact gate and existing-document scan,
invoke `resolve-approval` for the separate `phase-entry` event.

1. **Read the approved PRD.** Confirm all requirements and acceptance criteria are understood before starting.

1a. **Partitioning contract for parallel execution.** When parallel implementation is intended (Execution Mode > 0), emit explicit disjoint-unit artifacts: a Work Unit Map (unit id, goal, acceptance, dependencies), a File Ownership Map (no overlapping files), and an Interface Contract Table (versioned input/output). Units are disjoint only if file ownership does not overlap, shared mutable state is controlled, and each unit can build/test in isolation. If disjointness fails, re-partition or fall back to sequential.

2. **Ask about sibling folder inspection.** Before inspecting any code, ask the user:

   > "Do you want me to search for similar examples in sibling folders first?  
   > Backend and frontend projects follow the platform-specific naming conventions defined in `.core/configs/<platform>.config.md`."

   - If yes: read `.core/configs/<platform>.config.md` directly using its full path (do not search for it) to identify backend and frontend sibling folders, then inspect them for architectural patterns. Use patterns as reference only — do not copy code.
   - If no: proceed using only repository-internal patterns.

3. **Inspect existing repository code.** Read the existing code in areas affected by this feature. Understand current patterns before proposing anything new.

3a. **Use as-built reconstruction when available.** If a System Reconstruction Report exists, read its evidence limits, architecture findings, and deviations. Preserve as-built facts separately from this target-state design; do not normalize observed implementation to match the proposed architecture.

4. **Design the domain model.** Define new entities, value objects, or relationships. Document properties, types, invariants, and relationships to existing entities.

5. **Design the API.** Define new or modified endpoints. Specify routes, HTTP methods, request schemas, response schemas, error responses, and versioning.

6. **Design the persistence layer.** Define schema changes, migrations, and repository interface changes.

7. **Design the service layer.** Define new services, commands, queries, or handlers. Describe their responsibilities and dependencies.

8. **Design frontend changes (if applicable).** Define new or modified components, service calls, and state management impact.

9. **Identify integration points.** Document dependencies on other modules, shared services, or external systems. For event-driven integrations (message consumers/publishers), document: startup ordering (sequence violations cause silent message loss or no consumer registered), idempotency (whether duplicate messages must be handled), dead-letter strategy (retry policy, DLQ, or discard), error handling (requeue vs. discard), and consumer registration path.

10. **Identify technical risks.** Document known risks, unresolved decisions, or constraints that may affect implementation.

11. **Present the design.** Present the architecture document to the user. Revise based on feedback. Do not proceed until the user explicitly approves.

12. **Save the design as Draft.** Invoke `.core/skills/shared/resolve-docs-path.md` with parameters: `document-type: design`, `feature-name: <feature-name>`, `feature-scope: <detected-value>` (single-layer | multi-layer | unknown—detected from codebase analysis or default to multi-layer). Use the returned path as the save destination. **Save the complete document following the Expected Output format exactly**, which includes:
    - **Frontmatter:** `Status: Draft`, `Author: TARS | Architect`, `Date: YYYY-MM-DD`, `PRD Reference: docs/prd/<feature-name>.md`, `Rejection History: None`
    - **Rejection History section** (with the template table, even if empty initially)
    - **All content sections:** Overview, Domain Model Changes, API Changes, Persistence Impact, Service Layer Changes, Frontend Changes, Integration Points, Technical Risks, Implementation Notes
    
    For Architectural-scope changes that require an ADR, invoke
    `resolve-docs-path` and save the ADR with `Status: Proposed`. Never save
    documentation inside `.github/`. Invoke `resolve-approval` for
    `architecture-approval` on the design and keep ADR lifecycle separate.
    **Do not proceed to implementation until the user explicitly confirms the status has been updated.**

---

## Expected Output

```markdown
# Architecture Design: [Feature Name]

**Status:** Draft  
**Author:** TARS | Architect  
**Date:** YYYY-MM-DD  
**PRD Reference:** `docs/prd/<feature-name>.md`  
**Rejection History:** None

---

## Rejection History

*(Initially empty; populate if this document is rejected and enters rework.)*

| Iteration | Rejected by | Date | Reason | Rework Log |
|---|---|---|---|---|
| 1 | TARS \| Architect | YYYY-MM-DD | <rejection reason> | `docs/state/<feature-name>-rework.md` |

**Note:** This section tracks rejections at the Draft Gate. See the rework log for complete audit history.

---

## Overview
Brief description of the technical approach. One to three paragraphs.

---

## Domain Model Changes
- **[Entity/Value Object]:** [Properties, types, invariants, relationships to existing entities]
- Rationale: [Why this change is necessary]

---

## API Changes

| Method | Route | Description |
|---|---|---|
| POST | `/api/v1/[resource]` | [Description] |

**Request Schema**

| Field | Type | Required | Description |
|---|---|---|---|

**Response Schema (200)**

| Field | Type | Description |
|---|---|---|

**Error Responses**

| Status | Condition |
|---|---|
| 400 | [Condition] |
| 404 | [Condition] |
| 409 | [Condition] |

---

## Persistence Impact
- [Table/collection changes]
- [Migration requirements — backward-compatible? rollback strategy?]
- [Repository interface changes]

---

## Service Layer Changes
- **[Service name]:** [Responsibility, new methods, changed dependencies]

---

## Frontend Changes
- [New or modified component or service — omit section if not applicable]

---

## Integration Points

| Module / Service | Dependency Type | Notes |
|---|---|---|
| [Module] | [Sync / Async / Event] | [Startup ordering, idempotency, dead-letter, failure behavior] |

---

## Technical Risks

| Risk | Likelihood | Impact | Mitigation |
|---|---|---|---|
| [Risk description] | Low / Medium / High | Low / Medium / High | [Mitigation strategy] |

---

## Implementation Notes
- Suggested implementation order: [list layers]
- Patterns to reuse from existing codebase: [list patterns]
- Constraints to observe: [list constraints]
- Safety-relevant areas: [list any surfaces identified as safety-critical in the active domain's `safety.md`, if applicable — skip if `domain: none`]
```

---

## Guardrails

- Do not begin design without an approved PRD.
- Do not propose new patterns without justifying why existing patterns are insufficient.
- Do not propose new dependencies without presenting justification to the user first.
- Do not begin the design by writing code — produce a design document first.
- Do not present reconstructed as-built behavior or architecture as a target-state decision. Record deviations explicitly and route consequential choices through the normal design and ADR gates.
- Do not proceed to implementation without explicit user approval of the design.
- If an existing system constraint makes a requirement infeasible, raise it explicitly rather than silently working around it.

---
