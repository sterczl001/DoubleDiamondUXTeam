# Skill: Plan Implementation

## Purpose

Translate an approved architecture design into a precise, ordered implementation plan that the Developer can execute without ambiguity. The plan must be detailed enough that no architectural decisions need to be made during implementation.

---

## When to Use

Use this skill when:
- The architecture design has been approved.
- A step-by-step implementation plan is needed before development begins.
- The user explicitly requests an implementation plan for a defined feature.

Do not use this skill when:
- The architecture design has not been approved.
- The scope of the feature is still unclear.

---

## Steps

0. **Phase Entry Gate.** Before creating the implementation plan, invoke
`resolve-approval` for `phase-entry`.

1. **Read the architecture design.** Open `docs/design/<feature-name>.md`,
read its actual status, and invoke `resolve-approval` for
`architecture-approval`. Once accepted, read all design sections.

2. **Identify all files to create or modify.** For each file:
   - State the full relative file path.
   - State whether it is a new file or a modification of an existing file.
   - Briefly describe what will change and why.

3. **Define the implementation order.** Use the following default order unless the design specifies otherwise:
   - Domain model (entities, value objects, enums)
   - Persistence layer (schema migrations, repositories, EF configurations)
   - Application / service layer (commands, queries, handlers, services)
   - API layer (controllers, DTOs, validators, route configuration)
   - Frontend (components, service calls, state management)
   - Infrastructure (DI registration, settings, startup configuration)

4. **Flag risks and dependencies.** For each step, note:
   - Any dependency on a previous step that must be completed first.
   - Any risk of conflict with existing code that the Developer should check before starting.
   - Any step that requires a migration to be run (database schema changes).

5. **Identify checkpoints.** Mark steps where the Developer should pause and confirm with the user before continuing (e.g., after domain model, after service layer, before touching any surface identified as safety-critical in the active domain's `safety.md` — skip if `domain: none`).

6. **Create an informal plan document with header metadata.** Save the implementation plan to `docs/design/<feature-name>-implementation-plan.md` using the template below. The header metadata is mandatory for every plan:
   - `Status: Informal`
   - `Author: TARS | Architect`
   - `Date: YYYY-MM-DD`
   - `PRD Reference: docs/prd/<feature-name>.md`
   - `Architecture Reference: docs/design/<feature-name>.md`
   - `Purpose: Supporting implementation plan (non-gating artifact)`

   The plan body must lead with an **Execution Checklist** before detailed phase prose. For non-trivial or parallelized work, include an **Architecture Overview** before the checklist. Every checklist item must carry an owner, observable outcome, dependency, and verification method. Close with a **Readiness Checklist** and a **Course Correction** section.

7. **Present the plan as supporting guidance.** Show or summarize the saved plan to the user and confirm implementation scope alignment. Do not treat this document as a Draft Gate artifact.

---

## Expected Output

```markdown
# Implementation Plan: [Feature Name]

**Status:** Informal  
**Author:** TARS | Architect  
**Date:** YYYY-MM-DD  
**PRD Reference:** `docs/prd/<feature-name>.md`  
**Architecture Reference:** `docs/design/<feature-name>.md`  
**Purpose:** Supporting implementation plan (non-gating artifact)

---

## Summary
- [What is being implemented — one sentence]
- [Total scope: N files to create, M files to modify]
- [Key dependency or sequencing constraint]
- [Checkpoints requiring user confirmation]
- [Key risk to watch for during implementation]

## Execution Checklist
*(High-level, ordered, checklist-first view. Status markers are optional local tracking aids: `[_]` not started, `[>>>]` in progress, `[v]` done.)*
- [_] 1. [Work package] — owner: [unit] — outcome: [observable result] — verify: [method] — depends: [none/step]
- [_] 2. [Work package] — owner: [unit] — outcome: [observable result] — verify: [method] — depends: [step]

## Architecture Overview
*(Include for non-trivial or parallelized work; omit for trivial changes.)*
- Affected components and ownership: [list]
- Interfaces/contracts: [list]
- Data flow and dependency direction: [summary]

## Source Documents
- PRD: [path or reference]
- Architecture Design: [path or reference]

## Files to Create or Modify

| # | File | Action | Summary |
|---|---|---|---|
| 1 | `path/to/File.cs` | Create | New domain entity for ... |
| 2 | `path/to/Migration.cs` | Create | Schema migration adding ... |
| 3 | `path/to/Service.cs` | Modify | Add method for ... |

## Implementation Steps

### Step 1: Domain Model
- **Files:** [list of files]
- **What to do:** [detailed description]
- **Dependencies:** None
- **Risks:** [any conflicts to check]

### Step 2: Persistence Layer
- **Files:** [list of files]
- **What to do:** [detailed description]
- **Dependencies:** Step 1 complete
- **Migration required:** Yes / No
- **Risks:** [any conflicts to check]

### Step 3: Service Layer
- **Files:** [list of files]
- **Owner:** [work unit / developer]
- **What to do:** [detailed description]
- **Observable outcome:** [what is true when done]
- **Verification:** [test/check method]
- **Dependencies:** Steps 1–2 complete
- **Checkpoint:** Confirm with user before proceeding
- **Risks:** [any conflicts to check]

### Step 4: API Layer
- **Files:** [list of files]
- **What to do:** [detailed description]
- **Dependencies:** Steps 1–3 complete
- **Risks:** [any conflicts to check]

### Step 5: Frontend
- **Files:** [list of files]
- **What to do:** [detailed description]
- **Dependencies:** Step 4 complete
- **Risks:** [any conflicts to check]

### Step 6: Infrastructure
- **Files:** [list of files]
- **What to do:** [DI registrations, configuration, startup]
- **Dependencies:** All prior steps complete
- **Risks:** [any conflicts to check]

## Checkpoints
- After Step 1: Developer confirms domain model with user.
- After Step 3: Developer confirms service layer behavior matches design.
- [Add safety-relevant checkpoints for any step that touches surfaces identified as safety-critical in the active domain's `safety.md` — skip if `domain: none`.]

## Open Risks
- [Risk]: [Recommended action before starting affected step]

## Readiness Checklist
- [ ] Outcome, scope, and exclusions are explicit.
- [ ] Owner identified for each work package.
- [ ] Every checklist item has an observable outcome and verification method.
- [ ] Dependencies and high-risk items appear early.
- [ ] Interfaces/contracts identified for parallel work.
- [ ] Required gates (PRD, Architecture) confirmed approved.

## Course Correction
*(Use when implementation reveals a material change: invalid assumption, changed dependency, new requirement, or contract break.)*
- Trigger: [what changed]
- Impact: [affected steps/contracts]
- Action: pause affected steps, re-route decision to the right owner, update plan, then resume.
```

---

## Guardrails

- Do not produce a plan without an approved architecture design.
- Every implementation plan must include the required header metadata fields.
- Always initialize implementation plans with `Status: Informal`.
- Every file mentioned in the architecture design must appear in the plan.
- Do not assume the Developer knows which files to touch — list them explicitly.
- Do not write implementation code in the plan — describe what to do, not how to code it.
- If an active domain is configured and a step touches surfaces in `.core/instructions/domain-glossary/<domain>/safety.md`, mark it explicitly as safety-relevant and add a confirmation checkpoint. Skip if `domain: none`.
- Do not treat the implementation plan as a replacement for required PRD/Architecture approval gates.
- Lead with the Execution Checklist; include Architecture Overview for non-trivial/parallel work; end with Readiness Checklist and Course Correction.

---
