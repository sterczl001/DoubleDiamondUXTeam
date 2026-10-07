# Document Templates

This folder contains templates for all workflow artifacts. Use these templates when creating new documents in the `docs/` folder.

---

## Template Usage

| Document Type | Location | Template Section |
|---|---|---|
| Feature Brief | `docs/briefs/<feature-name>.md` | [Feature Brief Template](#feature-brief-template) |
| Product Requirements Document | `docs/prd/<feature-name>.md` | [PRD Template](#prd-template) |
| Architecture Design | `docs/design/<feature-name>.md` | [Architecture Design Template](#architecture-design-template) |
| Implementation Plan | `docs/design/<feature-name>-implementation-plan.md` | [Implementation Plan Template](#implementation-plan-template) |
| Feature Documentation | `docs/features/<feature-name>.md` | [Feature Documentation Template](#feature-documentation-template) |
| Architecture Decision Record | `docs/adr/NNN-<title>.md` | [ADR Template](#adr-template) |
| Workflow State | `docs/state/<feature-name>.md` | [Workflow State Template](#workflow-state-template) |
| Import Manifest | `docs/state/import-manifest-<timestamp>.md` | [Import Manifest Template](#import-manifest-template) |
| System Reconstruction Report | `docs/review/<scope>-system-reconstruction.md` | [System Reconstruction Report Template](#system-reconstruction-report-template) |
| Rework Log | `docs/state/<feature-name>-rework.md` | [Rework Log Template](#rework-log-template) |
| Rework Context Block | Injected in agent rework pass | [Rework Context Block Template](#rework-context-block-template) |

**Naming Convention:** Use lowercase kebab-case matching the feature name.

---

## Draft Gate Rule

All status-bearing phase artifacts created by agents (Feature Brief, PRD,
Architecture Design, Feature Documentation) **must be initialized with
`Status: Draft`**. Resolve the later status change through the active approval
preset. The possible Status values during the workflow are:

| Status | Meaning | Next Step |
|---|---|---|
| `Draft` | Document created, awaiting approval or rejection | Update to `Approved` or `Rejected` |
| `Approved` | Document approved by user; workflow advances | Next phase begins |
| `Approved (verbal)` | User approved in conversation; TARS recorded it | Next gate begins |
| `Approved (automatic)` | TARS completed self-review and recorded approval | Next gate begins |
| `Rejected` | Document rejected at Draft Gate; artifact returned for rework | Target agent performs rework pass |
| `Rejected (verbal)` | User rejected in conversation; TARS recorded it | Target agent performs rework pass |
| `Rejected (automatic)` | TARS recorded an unresolved blocker | Target agent performs rework pass |

**Implementation Plan exception:** `docs/design/<feature-name>-implementation-plan.md` is a supporting artifact with `Status: Informal`. It is not a Draft Gate artifact and does not require `Approved` to proceed.

**Agent responsibilities when creating status-bearing phase artifacts:**
1. Always create the artifact with `Status: Draft`. Resolve later status writes through `.core/skills/shared/resolve-approval.md`.
2. Fill in `Author` with the creating agent's name (e.g., `TARS | Product Owner`, `TARS | Analyst`).
3. Fill in `Date` with today's date in `YYYY-MM-DD` format.
4. Fill in the document ID (`Brief ID`, `Feature ID`, etc.) — ask the user if the correct sequential number is unknown.
5. Set `Approved by` to `—` (where the field exists).
6. After saving the document, invoke `resolve-approval`. Render the canonical
   review card for `written` or `verbal`; run normal checks and self-review for
   `automatic`.

For `docs/design/<feature-name>-implementation-plan.md`, use `Status: Informal` and treat it as a supporting non-gating artifact.

**Agent responsibilities before starting any phase:**
- Read the preceding phase's document from `docs/`.
- Check its `Status` field.
- If `Status` is still `Draft` (or `Proposed` for ADRs), resolve the configured
   approval action; do not infer approval.
- If the status is a canonical rejection status, route a rework pass with its
   mandatory reason.
- Proceed only after the shared resolver accepts the exact status for the
   configured mode or a stricter mode.

**Two complementary gates apply at every phase boundary:**

The Draft Gate (above) is the artifact approval gate. A second, separate gate
also applies at every phase boundary:

- **Phase Entry Gate:** Resolve the active `phase-entry` rule after artifact
   approval. `written` and `verbal` require their own separate human action;
   `automatic` may continue without a prompt. Artifact approval never satisfies
   both gates.

### Rejection at Draft Gate

When a document is rejected at a Draft Gate:

1. **Status action:** Resolve rejection through the active preset and write
   `Rejected`, `Rejected (verbal)`, or `Rejected (automatic)`.
2. **User action:** Add a new row to the document's [Rejection History](#rejection-history-in-documents) section (or create the section if it doesn't exist yet). The agent will provide you with the exact row content to add.
3. **In the rework log:** A new row is appended to `docs/state/<feature-name>-rework.md` (the agent handles this)
4. **Routing:** The artifact is routed to the target agent (default: previous phase's agent) for rework
5. **Rework pass:** The target agent receives a [Rework Context Block](#rework-context-block-template) with the rejection reason

When the rework pass completes, resolve approval or rejection again through the
active preset.

### Rejection History in Documents

The **Rejection History** section tracks all rejection events. It is mandatory in every governed document from creation — initially empty — and appears at the top of the document after the frontmatter (Status, Author, Date, etc.).

**How to use Rejection History:**

1. **On first creation:** Initialize all documents with `Rejection History: None` in the frontmatter and an empty `## Rejection History` placeholder section (do not omit the section).
2. **On first rejection:** Fill in the Rejection History section with a table row for each rejection event.
3. **On subsequent rejections:** Add a new row to the table with the iteration number, rejecting agent, date, reason, and link to the rework log.
4. **Keep the frontmatter field updated:** Change `Rejection History: None` to `Rejection History: See section below` after the first rejection.

**Example progression:**

*Initial creation:*
```
**Rejection History:** None
```

*After first rejection by Analyst:*
```
**Rejection History:** See section below

---

## Rejection History

| Iteration | Rejected by | Date | Reason | Rework Log |
|---|---|---|---|---|
| 1 | TARS \| Analyst | 2026-06-15 | Missing acceptance criteria for dark mode | `docs/state/my-feature-rework.md` |
```

*After second rejection by Architect (same feature, reworked PRD):*
```
**Rejection History:** See section below

---

## Rejection History

| Iteration | Rejected by | Date | Reason | Rework Log |
|---|---|---|---|---|
| 1 | TARS \| Analyst | 2026-06-15 | Missing acceptance criteria for dark mode | `docs/state/my-feature-rework.md` |
| 2 | TARS \| Architect | 2026-06-15 | Architecture diagram lacks data validation layer | `docs/state/my-feature-rework.md` |
```

**Important:** This section is a quick reference in the document. The complete audit trail is in the [Rework Log](#rework-log-template) (`docs/state/<feature-name>-rework.md`), which is the single source of truth for all rejection events across all artifacts in the feature.

---

## Feature Brief Template

```markdown
# Feature Brief: [Feature Name]

**Status:** Draft  
**Author:** [Agent or person]  
**Approved by:** —  
**Date:** YYYY-MM-DD  
**Brief ID:** FB-NNN  
**Rejection History:** None

---

## Rejection History

*(Initially empty; populate if this document is rejected and enters rework.)*

| Iteration | Rejected by | Date | Reason | Rework Log |
|---|---|---|---|---|
| 1 | TARS \| Product Owner | YYYY-MM-DD | <rejection reason> | `docs/state/<feature-name>-rework.md` |

**Note:** This section tracks rejections at the Draft Gate. See the rework log for complete audit history.

---

## Summary
One paragraph describing what should be built and why it matters.

---

## Problem Statement
What business problem or user pain does this feature solve?
Who is currently affected and how?

---

## User Persona
List all personas who interact with the feature. Each may have a distinct relationship to it (owner, actor, monitor).

| Persona | Role | Relationship to Feature |
|---|---|---|
| [e.g., Production Specialist] | [Plans resource preparation] | [Owns the package — creates, monitors, triggers release] |
| [e.g., Tool Technologist] | [Assembles and provisions tools] | [Performs lifecycle transitions on tools inside the package] |

---

## Business Outcome
What measurable or observable improvement is expected when this feature ships?
- ...

> **Note:** These are success metrics (business observables). Acceptance criteria (testable conditions per requirement) are defined by the Analyst in the PRD.

---

## Priority and Context
- **Priority:** High / Medium / Low
- **Urgency:** [Deadline or driving event, if any]
- **Business context:** [Project, customer request, regulatory requirement, etc.]

---

## Functional Requirements
The following describe **what the system must be capable of** — not how or where it is implemented.

1. ...
2. ...

---

## Non-Functional Requirements
The following describe **observable qualities the solution must exhibit** — not implementation decisions.

1. ...
2. ...

---

## Delivery Increments
The following sequence defines the prioritized delivery order. Each increment must be designed so the next one can be added without breaking the previous.

| Increment | Scope | Description |
|---|---|---|
| **MVP 1** | ... | ... |
| **MVP 2** | ... | ... |

---

## Known Future Extensions
These are out of scope for this feature but are the known extensibility targets against which the architecture must be validated.

| Type / Extension | Notes |
|---|---|
| ... | ... |

---

## Known Constraints
- ...

---

## Out of Scope
Explicitly list what this feature does NOT include.
- ...

---

## Open Questions
| # | Question | Owner | Status |
|---|---|---|---|
| 1 | ... | | Open |
```

---

## PRD Template

```markdown
# PRD: [Feature Name]

**Status:** Draft  
**Author:** [Agent or person]  
**Date:** YYYY-MM-DD  
**Feature ID:** PRD-NNN  
**Rejection History:** None

---

## Rejection History

*(Initially empty; populate if this document is rejected and enters rework.)*

| Iteration | Rejected by | Date | Reason | Rework Log |
|---|---|---|---|---|
| 1 | TARS \| Analyst | YYYY-MM-DD | <rejection reason> | `docs/state/<feature-name>-rework.md` |

**Note:** This section tracks rejections at the Draft Gate. See the rework log for complete audit history.

---

## Summary
One paragraph summarizing the feature: what it does and why it is needed.

---

## Problem Statement
What problem does this feature solve? Who is affected and how?

---

## Goals
- The system shall...
- The system shall...

## Non-Goals
Explicitly list what this feature does NOT include.

---

## Domain Concepts Involved
List the domain concepts (from `.core/instructions/domain-glossary/`) relevant to this feature.

---

## Functional Requirements

Each requirement follows the format: "The system shall [action] when [condition]."

| ID | Requirement |
|---|---|
| FR-001 | The system shall ... when ... |
| FR-002 | The system shall ... when ... |

---

## Non-Functional Requirements

| ID | Requirement | Category |
|---|---|---|
| NFR-001 | ... | Performance |
| NFR-002 | ... | Reliability |
| NFR-003 | ... | Security |
| NFR-004 | ... | Auditability |

---

## Acceptance Criteria

| ID | Criterion | Linked FR |
|---|---|---|
| AC-001 | Given ... When ... Then ... | FR-001 |
| AC-002 | Given ... When ... Then ... | FR-002 |

---

## Open Questions

| # | Question | Owner | Status |
|---|---|---|---|
| 1 | ... | | Open |
```

---

## Architecture Design Template

```markdown
# Architecture Design: [Feature Name]

**Status:** Draft  
**Author:** [Agent or person]  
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

## Implementation Plan Template

```markdown
# Implementation Plan: [Feature Name]

**Status:** Informal  
**Author:** [Agent or person]  
**Date:** YYYY-MM-DD  
**PRD Reference:** `docs/prd/<feature-name>.md`  
**Architecture Reference:** `docs/design/<feature-name>.md`  
**Purpose:** Supporting implementation plan (non-gating artifact)

---

## Summary
- [What is being implemented - one sentence]
- [Total scope: N files to create, M files to modify]
- [Key dependency or sequencing constraint]
- [Checkpoints requiring user confirmation]
- [Key risk to watch for during implementation]

---

## Source Documents
- PRD: `docs/prd/<feature-name>.md`
- Architecture Design: `docs/design/<feature-name>.md`

---

## Files to Create or Modify

| # | File | Action | Summary |
|---|---|---|---|
| 1 | `path/to/File.ext` | Create/Modify | [What changes and why] |

---

## Implementation Steps

### Step 1: [Layer or work package]
- **Files:** [list]
- **What to do:** [detailed description]
- **Dependencies:** [none or prior step]
- **Risks:** [conflicts/constraints to check]

### Step 2: [Layer or work package]
- **Files:** [list]
- **What to do:** [detailed description]
- **Dependencies:** [prior step]
- **Risks:** [conflicts/constraints to check]

---

## Checkpoints
- [Checkpoint with explicit user confirmation condition]

---

## Open Risks
- [Risk]: [Recommended action before starting affected step]
```

---

## Feature Documentation Template

```markdown
# Feature: [Feature Name]

**Status:** Draft  
**Author:** [Agent or person]  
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

## Workflow State Template

**Purpose:** Optional per-feature artifact that tracks the current workflow phase, artifact statuses, gate states, and invalidation notes. Most useful for features that span multiple sessions or involve many artifacts. Not required for single-session or patch-scope work.

**Location:** `docs/state/<feature-name>.md`

**When to create:** At the start of any Feature or Architectural workflow when the feature is expected to span more than one session, or when multiple artifacts will be produced.

**Who maintains it:** The human. Agents may read it as context but must not update it autonomously.

```markdown
---
feature-id: FB-NNN
feature-name: feature-name
current-phase: "0-feature-brief"
# Valid phases: 0-feature-brief | 1-requirements | 2-prd | 3-architecture | 4-planning | 5-implementation | 6-testing | 7-review | 8-documentation
last-updated: YYYY-MM-DD

artifacts:
  feature-brief: "—"       # —  | Draft | Approved | Stale
  prd: "—"                 # —  | Draft | Approved | Stale
  architecture: "—"        # —  | Draft | Approved | Stale
  implementation-plan: "—" # —  | Draft | Approved | Stale
  feature-docs: "—"        # —  | Draft | Approved | Stale

gates:
  feature-brief-to-requirements:  { status: "—", confirmed-by: "—", date: "—" }
  prd-to-architecture:             { status: "—", confirmed-by: "—", date: "—" }
  architecture-to-planning:        { status: "—", confirmed-by: "—", date: "—" }
  planning-to-implementation:      { status: "—", confirmed-by: "—", date: "—" }
  implementation-to-testing:       { status: "—", confirmed-by: "—", date: "—" }
  testing-to-review:               { status: "—", confirmed-by: "—", date: "—" }
  review-to-documentation:         { status: "—", confirmed-by: "—", date: "—" }
# Gate status values: — (not reached) | Open (waiting for human approval) | Closed (approved, phase may proceed)
---

# Workflow State: [Feature Name]

## Invalidation Notes

_Record here when a later change makes an earlier artifact stale._
_Example: "2026-04-27 — PRD revised (scope expanded); architecture is now Stale — must be reworked before Phase 5."_

| Date | Change | Affected Artifacts |
|---|---|---|
| — | — | — |

## Session Log

_Optional. Brief notes per session to aid continuity._

| Date | Agent(s) | Summary |
|---|---|---|
| — | — | — |
```

---

## ADR Template

**Next ADR number:** 001 (update this when adding new ADRs)

**Naming convention:** `docs/adr/NNN-<decision-title>.md`

**Example:** `docs/adr/001-use-masstransit-for-messaging.md`

```markdown
# ADR-NNN: [Decision Title]

**Status:** Proposed  
**Date:** YYYY-MM-DD  
**Author:** [Agent or person]

---

## Context

What situation, requirement, or constraint prompted this decision?
What forces were at play (technical, organizational, domain-specific)?

---

## Decision

What was decided? State the decision clearly and unambiguously.

---

## Rationale

Why was this option chosen over alternatives?
List the alternatives considered and explain why they were rejected.

| Option | Reason Rejected |
|---|---|
| [Alternative 1] | [Reason] |
| [Alternative 2] | [Reason] |

---

## Consequences

### Positive
- [Positive outcome 1]
- [Positive outcome 2]

### Negative
- [Tradeoff or limitation 1]
- [Tradeoff or limitation 2]

### Neutral
- [Neutral observation]

---

## Related
- [PRD or feature that triggered this decision]
- [Other ADRs this supersedes or is related to]
```

---

## Import Manifest Template

**Purpose:** Documents analysis of external agentic systems and provides structured comparison with TARS capabilities, used by the Maintainer agent when importing patterns from external systems.

**Naming convention:** `docs/state/import-manifest-<YYYYMMDD-HHMMSS>.md`

**Example:** `docs/state/import-manifest-20260527-143022.md`

```markdown
# Import Manifest: [External System Name]

**Status:** Draft  
**External System:** [Name and Version]  
**Analysis Date:** YYYY-MM-DD  
**Analyzed By:** TARS | Maintainer  
**Approved By:** —

---

## Source System Analysis

**Name:** [External system name]  
**Version:** [Version or commit hash]  
**Source:** [URL, repository, or documentation link]  
**Architecture:** [Brief description of how the system is organized]  
**Scope:** [What domains or problem spaces it covers]  
**Maturity:** [Assessment of completeness and validation]  
**Compatibility:** [Structural alignment with TARS — agent-based? skill-driven? phase-gated?]

---

## Discovered Components

### Agents

| Name | Description | TARS Equivalent | Relationship |
|---|---|---|---|
| [Agent Name] | [What it does] | [TARS agent name or "—"] | Identical / Overlapping / Gap / Incompatible |

### Skills

| Name | Description | TARS Equivalent | Relationship |
|---|---|---|---|
| [Skill Name] | [What it does] | [TARS skill name or "—"] | Identical / Overlapping / Gap / Incompatible |

### Prompts

| Name | Description | TARS Equivalent | Relationship |
|---|---|---|---|
| [Prompt Name] | [What it does] | [TARS prompt name or "—"] | Identical / Overlapping / Gap / Incompatible |

**Relationship definitions:**
- **Identical** — functionality and scope are the same; no import needed
- **Overlapping** — partial overlap; may enhance existing TARS component
- **Gap** — external component covers something TARS does not; candidate for import
- **Incompatible** — structural or philosophical mismatch; import would require major TARS rework

---

## Decision Tree

For each external component, provide structured comparison:

### [External Component Name]

**TARS Equivalent:** [Name or "—"]  
**Overlap Analysis:** [What overlaps, what differs]  
**Gap Assessment:** [What TARS currently lacks]  
**Value Proposition:** [What importing this would enable]  
**Integration Effort:** Trivial / Low / Medium / High / Breaking  
**Risk Assessment:** [Compatibility concerns, breaking changes, maintenance burden]  
**Recommendation:** Import / Enhance Existing / Reject  
**Priority:** High / Medium / Low  
**Justification:** [Why this recommendation]

---

## Recommended Imports

Ordered by priority (high → medium → low):

1. **[Component Name]** — Priority: High / Medium / Low  
   - **Type:** Agent / Skill / Prompt  
   - **Justification:** [Why this should be imported]  
   - **Target Location:** `.core/agents/` or `.core/skills/<group>/` or `.core/prompts/<group>/`  
   - **Integration Notes:** [Any adaptation required to conform to TARS structure]

2. **[Component Name]** — Priority: High / Medium / Low  
   - ...

---

## Risk Assessment

### Integration Complexity
[Assessment of how difficult these imports will be]

### Breaking Changes
[Will any imports require changes to existing TARS components?]

### Maintenance Burden
[Ongoing cost of maintaining imported components]

### Compatibility Risks
[Any philosophical or structural conflicts with TARS principles]

---

## Import Execution Plan

If approved, execute imports in this order:

1. **Agents** — [List agents to import]
   - Create `.core/agents/<name>.agent.md` and `.yaml` files
   - Add to `.core/registry/agents.yaml`
   - Update reference tables and counts

2. **Skills** — [List skills to import]
   - Create `.core/skills/<group>/<name>.md` and `.yaml` files
   - Add to `.core/registry/skills.yaml`
   - Update reference tables and counts

3. **Prompts** — [List prompts to import]
   - Create `.core/prompts/<group>/<name>.md` and `.yaml` files
   - Add to `.core/registry/prompts.yaml`
   - Update reference tables and counts
   - Create Claude Code command wrappers if applicable

4. **Validation**
   - Run `tools/validate-system-health.ps1`
   - Run `tools/validate-registry.ps1`
   - Run `docs/migration-scripts/v2.0.0/tars-validate-migration.ps1`

5. **Documentation**
   - Apply `system-versioning` skill
   - Update `user-manual/08-architecture-and-system-reference.md` if system structure changed
   - Update `README.md` if key features changed
   - Produce audit log entry

---

## Notes

[Any additional context, assumptions, or clarifications]
```

---

## System Reconstruction Report Template

**Purpose:** Records evidence-backed behavior, candidate product intent, as-built architecture, implementation-independent design, and reconstruction coverage without replacing TARS product, architecture, or QA gates.

**Naming convention:** `docs/review/<scope>-system-reconstruction.md`

```markdown
# System Reconstruction Report: [Scope]

**Status:** Draft
**Author:** TARS | [Analyst / Architect / QA / Maintainer]
**Date:** YYYY-MM-DD
**Repository/Revision:** [identity and revision]
**Requested Layers:** [behavior / product intent / architecture / design / coverage]

---

## Reconstruction Contract

- Scope and exclusions:
- Evidence sources allowed:
- Analysis depth and sampling:
- Uninspected or inaccessible areas:
- Output authority and next TARS gate:

## Evidence Ledger

| Evidence ID | Kind | Location | Observation | Supports | Confidence | Limits |
|---|---|---|---|---|---|---|
| EV-001 | source/test/runtime/configuration/document | `path:symbol` | [direct observation] | BH-001 | high/medium/low | [evidence limit] |

## Observable Behaviors

### BH-001: [Observable behavior]

- Evidence state: Observed / Inferred / Unknown
- Trigger and evidenced actor/caller:
- Preconditions and configuration:
- Inputs and validation:
- Processing summary:
- Outputs and state/external effects:
- Failure, recovery, and observability:
- Variants and boundary cases:
- Evidence:
- Confidence, limits, and alternatives:

## Candidate Product Intent

| Candidate | Disposition | Observable statement | Acceptance outcome | Evidence | Unknowns / next authority |
|---|---|---|---|---|---|
| CR-001 | Candidate / Refine / Rejected / Obsolete | [implementation-independent capability or constraint] | [verifiable result] | EV-001, BH-001 | [Product Owner or Analyst action] |

Candidate outcomes route to a Draft Feature Brief. Candidate requirements route to a Draft PRD. Implementation evidence never constitutes approval.

## As-Built Architecture

| Component | Evidence state | Responsibility | Interfaces and dependencies | Data/state owner | Runtime/failure/trust boundary | Evidence and limits |
|---|---|---|---|---|---|---|

## Implementation-Independent Design

### Design: [Component or behavior]

- Responsibilities and invariants:
- Interface semantics:
- Algorithm or decision logic:
- Language-neutral data model:
- State, interaction, concurrency, and timing:
- Error and recovery behavior:
- Configuration/platform variants:
- Evidence and unknowns:

## Deviations

| ID | Approved allocation/constraint | Observed as-built behavior | Affected components | Evidence | Consequence | Disposition / ADR |
|---|---|---|---|---|---|---|

## Reconstruction Coverage

| Source | Target layer/item | Relationship | Status | Evidence | Severity/impact | Gap, conflict, or limit |
|---|---|---|---|---|---|---|

Allowed statuses: covered, partial, missing, conflicting, orphaned, redundant, obsolete, dead, inaccessible, not applicable, unresolved.

## Open Questions and Next Investigations

| # | Question or missing evidence | Affected conclusion | Owner | Next investigation |
|---|---|---|---|---|
```

---

## Rework Log Template

**Purpose:** Per-feature audit log recording all artifact rejections, rework routing decisions, and phase skips. Auto-created on the first reject or skip event for a feature.

**Naming convention:** `docs/state/<feature-name>-rework.md`

**Created by:** `.core/skills/shared/route-reject.md` (on reject) or `.core/skills/shared/propose-phase-skip.md` (on phase skip)

```markdown
# Rework Log: [Feature Name]

| # | Date | Event | Artifact | From Agent | To Agent | Reason |
|---|---|---|---|---|---|---|
| 1 | YYYY-MM-DD | Rejected | `docs/prd/<feature-name>.md` | TARS \| Analyst | TARS \| Product Owner | <rejection reason> |
| 2 | YYYY-MM-DD | Phase Skip | — | TARS \| Product Owner | TARS \| Developer | Skipped phases: 1, 2, 3, 4; user confirmed |
```

**Event types:**
- `Rejected` — artifact rejected at Draft Gate; routed back for rework
- `Phase Skip` — one or more phases omitted by explicit user confirmation

### How to Write a Rejection Reason

**Rejection Reason Definition:** A mandatory, non-empty free-text explanation provided by the user when selecting `Rejected` at a Draft Gate. The reason is:
1. Captured by the agent at rejection time
2. Appended to the rework log in the `Reason` column
3. Surfaced to the target agent in the **Rework Context Block** (see below)
4. Permanent — never deleted or edited

**Guidelines for writing effective rejection reasons:**

| Characteristic | Example |
|---|---|
| **Specific** — Name the artifact field/section with the issue | `"PRD Section 2.3: Acceptance Criteria missing for the dark mode toggle feature"` |
| **Actionable** — State what needs to be changed | `"Add 3–5 ACs covering normal/contrast/accessibility states"` |
| **Not generic** — Avoid vague language | ❌ `"Not good enough"` → ✅ `"Retry logic doesn't address timeout strategy"` |
| **Concise** — 1–2 sentences | ✅ `"Feature flag rollout strategy missing. Add deployment phases and rollback plan."` |

**Rejection reason examples by phase:**

| Phase | Agent | Example Reason |
|---|---|---|
| 1–2 | Analyst | Functional requirements lack error handling strategy for invalid API responses |
| 3–4 | Architect | Architecture diagram omits data validation layer for external inputs; add flow chart |
| 5 | Developer | Implementation missing error message links to help documentation |
| 6–7 | QA | Test coverage 65%; need 80% minimum. Add coverage for retry scenarios |
| 7 | Security | SQL query construction allows injection. Use parameterized queries |
| 8 | Docs | API documentation examples outdated; update for v2.0 endpoint changes |

### Rework Context Block

When an artifact is rejected and routed to the target agent, the agent receives the **Rework Context Block** at the start of its rework pass:

```markdown
> **Rework pass** — this artifact was rejected.
> **Reason:** <rejection reason from above>
> **Rejected by:** TARS | <RejectingAgent>
> **Iteration:** <rework iteration number>
> **Rework log:** `docs/state/<feature-name>-rework.md`
```

**Example:**

```markdown
> **Rework pass** — this artifact was rejected.
> **Reason:** Functional requirements lack error handling strategy for invalid API responses
> **Rejected by:** TARS | Analyst
> **Iteration:** 1
> **Rework log:** `docs/state/payment-system-rework.md`
```

The target agent uses this context to understand what to revise. The rejection reason is verbatim from the log.

**Rules:**
- Entries are append-only; never delete or overwrite rows.
- Row numbers are sequential integers starting at 1.
- The log is a permanent audit artifact for the feature's development cycle.

---

## Rework Context Block Template

**Purpose:** Inject this context block at the START of every rework pass to inform the target agent of the rejection reason, iteration number, and log location.

**When to use:** Agents receive this block injected by `.core/skills/shared/route-reject.md` at the start of their rework turn. The block appears before any other agent content.

**Template:**

```markdown
> **Rework pass** — this artifact was rejected.
> **Reason:** <rejection reason>
> **Rejected by:** TARS | <RejectingAgent>
> **Iteration:** <iteration number>
> **Rework log:** `docs/state/<feature-name>-rework.md`
```

**Placeholder definitions:**

| Placeholder | Source | Format | Example |
|---|---|---|---|
| `<rejection reason>` | User input at rejection time | Plain text, 1–2 sentences | `"Missing acceptance criteria for dark mode toggle"` |
| `<RejectingAgent>` | Agent that invoked route-reject | Agent name | `Analyst`, `Architect`, `Developer` |
| `<iteration number>` | Monotonically increasing counter | Integer (1, 2, 3, ...) | `1`, `2`, `3` |
| `<feature-name>` | Feature identifier (from Brief/PRD) | Slug format | `payment-system`, `ui-redesign` |

**Usage:**
- Inject this block at the VERY START of the agent's rework response, before any other content
- The block is read-only — the agent does not modify it
- The block persists in the chat history so the user can always see the rework reason
- On subsequent rework iterations, a NEW Rework Context Block is injected with an incremented `<iteration number>`

**Example sequence (3 rework iterations):**

*Iteration 1:*
```markdown
> **Rework pass** — this artifact was rejected.
> **Reason:** Functional requirements lack error handling strategy
> **Rejected by:** TARS | Analyst
> **Iteration:** 1
> **Rework log:** `docs/state/payment-system-rework.md`

[Agent revises artifact]
```

*Iteration 2:* (if rejected again)
```markdown
> **Rework pass** — this artifact was rejected.
> **Reason:** Architecture diagram omits data validation layer
> **Rejected by:** TARS | Architect
> **Iteration:** 2
> **Rework log:** `docs/state/payment-system-rework.md`

[Agent revises artifact further]
```

*Iteration 3:* (if rejected again)
```markdown
> **Rework pass** — this artifact was rejected.
> **Reason:** Implementation missing error message links to help documentation
> **Rejected by:** TARS | Developer
> **Iteration:** 3
> **Rework log:** `docs/state/payment-system-rework.md`

[Agent revises artifact]
```
