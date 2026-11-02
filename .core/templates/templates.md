# Document Templates

This folder contains templates for all workflow artifacts. Use these templates when creating new documents in the `docs/` folder.

---

## Template Usage

| Document Type | Location | Template Section |
|---|---|---|
| Feature Brief | `docs/tars-ux/briefs/<feature-name>.md` | [Feature Brief Template](#feature-brief-template) |
| UX Requirements Package | `docs/tars-ux/ux/requirements/<feature-name>.md` | [UX Requirements Package Template](#ux-requirements-package-template) |
| UX Architecture Spec | `docs/tars-ux/ux/architecture/<feature-name>.md` | [UX Architecture Template](#ux-architecture-template) |
| Interaction Design Spec | `docs/tars-ux/ux/interaction/<feature-name>.md` | [Interaction Design Template](#interaction-design-template) |
| GUI Design Spec | `docs/tars-ux/ux/gui/<feature-name>.md` | [GUI Design Template](#gui-design-template) |
| Feature Documentation | `docs/tars-ux/features/<feature-name>.md` | [Feature Documentation Template](#feature-documentation-template) |
| Architecture Decision Record | `docs/tars-ux/adr/NNN-<title>.md` | [ADR Template](#adr-template) |
| Workflow State | `docs/tars-ux/state/<feature-name>.md` | [Workflow State Template](#workflow-state-template) |
| Import Manifest | `docs/tars-ux/state/import-manifest-<timestamp>.md` | [Import Manifest Template](#import-manifest-template) |
| System Reconstruction Report | `docs/tars-ux/review/<scope>-system-reconstruction.md` | [System Reconstruction Report Template](#system-reconstruction-report-template) |
| Rework Log | `docs/tars-ux/state/<feature-name>-rework.md` | [Rework Log Template](#rework-log-template) |
| Rework Context Block | Injected in agent rework pass | [Rework Context Block Template](#rework-context-block-template) |

**Naming Convention:** Use lowercase kebab-case matching the feature name.

---

## Draft Gate Rule

All status-bearing phase artifacts created by agents (Feature Brief, UX
Requirements Package, UX Architecture Spec, Interaction Design Spec, GUI
Design Spec, Feature Documentation) **must be initialized with
`Status: Draft`**. Resolve the later status change through the active approval
preset. The possible Status values during the workflow are:

| Status | Meaning | Next Step |
|---|---|---|
| `Draft` | Document created, awaiting review under its configured gate | Resolve the active approval mode |
| `Approved` | Document approved by user; workflow advances | Next phase begins |
| `Approved (verbal)` | User approved in conversation; TARS-UX recorded it | Next gate begins |
| `Approved (automatic)` | TARS-UX completed self-review and recorded approval | Next gate begins |
| `Rejected` | Document rejected under written approval; artifact returned for rework | Target agent performs rework pass |
| `Rejected (verbal)` | User rejected in conversation; TARS-UX recorded it | Target agent performs rework pass |
| `Rejected (automatic)` | TARS-UX recorded an unresolved blocker | Target agent performs rework pass |

**Agent responsibilities when creating status-bearing phase artifacts:**
1. Always create the artifact with `Status: Draft`. Resolve later status writes through `.core/skills/shared/resolve-approval.md`.
2. Fill in `Author` with the creating agent's name (e.g., `TARS-UX | UX Desk Researcher`, `TARS-UX | UX Requirements Engineer`).
3. Fill in `Date` with today's date in `YYYY-MM-DD` format.
4. Fill in the document ID (`Brief ID`, `Package ID`, etc.) — ask the user if the correct sequential number is unknown.
5. Set `Approved by` to `—` (where the field exists).
6. After saving, include the document in its phase-end `phase-review` bundle.
   Review all expected outputs from that phase together, once they are ready;
   standalone tasks use a one-artifact bundle. The resolver records the human
   decision against each listed artifact separately. For `automatic` artifact
   gates, run normal checks and self-review instead.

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

The Draft Gate (above) is the artifact approval gate. A separate phase-entry
event also applies at every phase boundary:

- **Phase Entry Gate:** Resolve the active `phase-entry` rule after every
   artifact in the phase bundle is accepted. The default is `automatic`, so
   there is no extra prompt. `written` and `verbal` retain their configured
   human action. Artifact approval and phase entry remain separate events.

### Rejection at Draft Gate

When a document is rejected at a Draft Gate:

1. **Status action:** Resolve rejection through the active preset and write
   `Rejected`, `Rejected (verbal)`, or `Rejected (automatic)`.
2. **Rejection History:** The responsible agent appends a row to the document's [Rejection History](#rejection-history-in-documents) section. Under `written` mode, the human includes the row while updating the artifact; under `verbal` or `automatic` mode, TARS-UX records it with the status change.
3. **In the rework log:** A new row is appended to `docs/tars-ux/state/<feature-name>-rework.md` (the agent handles this)
4. **Routing:** The artifact is routed to the target agent (default: previous phase's agent) for rework
5. **Rework pass:** The target agent receives a [Rework Context Block](#rework-context-block-template) with the rejection reason

When the rework pass completes, resolve approval or rejection again through the
active preset.

### Rejection History in Documents

The **Rejection History** section tracks all rejection events. It is mandatory in every governed document from creation — initially empty — and appears at the top of the document after the frontmatter (Status, Author, Date, etc.).

**How to use Rejection History:**

1. **On first creation:** Initialize all documents with `Rejection History: None` in the frontmatter and an empty `## Rejection History` placeholder section (do not omit the section).
2. **On first rejection:** The responsible agent adds a table row for each rejection event; under `written` mode, the human adds it while updating the artifact.
3. **On subsequent rejections:** Append a row with the iteration number, rejecting agent, date, reason, and link to the rework log. Under `verbal` or `automatic` mode, TARS-UX updates the document with the status.
4. **Keep the frontmatter field updated:** Change `Rejection History: None` to `Rejection History: See section below` after the first rejection.

**Example progression:**

*Initial creation:*
```
**Rejection History:** None
```

*After first rejection by UX Requirements Engineer:*
```
**Rejection History:** See section below

---

## Rejection History

| Iteration | Rejected by | Date | Reason | Rework Log |
|---|---|---|---|---|
| 1 | TARS-UX \| UX Requirements Engineer | 2026-06-15 | Missing acceptance criteria for dark mode | `docs/tars-ux/state/my-feature-rework.md` |
```

*After second rejection by UX Architect (same feature, reworked UX Requirements Package):*
```
**Rejection History:** See section below

---

## Rejection History

| Iteration | Rejected by | Date | Reason | Rework Log |
|---|---|---|---|---|
| 1 | TARS-UX \| UX Requirements Engineer | 2026-06-15 | Missing acceptance criteria for dark mode | `docs/tars-ux/state/my-feature-rework.md` |
| 2 | TARS-UX \| UX Architect | 2026-06-15 | Journey map lacks a recovery path for an expired session | `docs/tars-ux/state/my-feature-rework.md` |
```

**Important:** This section is a quick reference in the document. The complete audit trail is in the [Rework Log](#rework-log-template) (`docs/tars-ux/state/<feature-name>-rework.md`), which is the single source of truth for all rejection events across all artifacts in the feature.

---

## Feature Brief Template

Phase 0 artifact, drafted by the UX Requirements Engineer with the user. The user owns its business content; the agent asks and never invents.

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
| 1 | User | YYYY-MM-DD | <rejection reason> | `docs/tars-ux/state/<feature-name>-rework.md` |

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

> **Note:** These are success metrics (business observables), separate from the user's product-level acceptance conditions below. The UX Requirements Engineer derives linked, detailed UX criteria in the UX Requirements Package.

---

## Minimum Lovable Product
Define the smallest complete, end-to-end experience that delivers meaningful value and is worth using again for the target personas. State persona-specific lovability expectations, the scope boundary, and deferred capabilities without prescribing a design.

---

## Product-Level Acceptance Criteria
Observable conditions for accepting the product outcomes and MLP scope.

| ID | Linked outcome or requirement | Acceptance condition | Verification method |
|---|---|---|---|
| PAC-001 | ... | ... | ... |

---

## Priority and Context
- **Priority:** High / Medium / Low
- **Urgency:** [Deadline or driving event, if any]
- **Business context:** [Project, customer request, regulatory requirement, etc.]

---

## Functional Requirements
The following describe **what the experience must be capable of** — not how or where it is implemented.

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
| **MLP** | ... | Smallest complete, valuable, lovable experience |
| **Increment 2** | ... | Builds on the MLP without weakening it |

---

## Known Future Extensions
These are out of scope for this feature but are the known extensibility targets against which the UX architecture must be validated.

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

## UX Requirements Package Template

**Note:** This template's `UX Requirements` and `UX Acceptance Criteria` sections follow the output shapes defined in `.core/skills/ux/elicit-ux-requirements.md` and `.core/skills/ux/define-ux-acceptance-criteria.md`. Do not diverge from those column sets.

```markdown
# UX Requirements Package: [Feature Name]

**Status:** Draft

**Author:** [Agent or person]

**Date:** YYYY-MM-DD

**Package ID:** UXREQ-NNN

**Rejection History:** None

---

## Rejection History

*(Initially empty; populate if this document is rejected and enters rework.)*

| Iteration | Rejected by | Date | Reason | Rework Log |
|---|---|---|---|---|
| 1 | TARS-UX \| UX Requirements Engineer | YYYY-MM-DD | <rejection reason> | `docs/tars-ux/state/<feature-name>-rework.md` |

**Note:** This section tracks rejections at the Draft Gate. See the rework log for complete audit history.

---

## Summary
One paragraph summarizing the experience: what it enables and why it is needed.

---

## Problem Statement
What problem does this feature solve? Who is affected and how?

---

## Goals
- The experience shall...
- The experience shall...

## Non-Goals
Explicitly list what this feature does NOT include.

---

## Domain Concepts Involved
List the domain concepts (from `.core/instructions/domain-glossary/`) relevant to this feature.

---

## Personas, Goals, and Context of Use
Reuse personas from the Feature Brief; add UX-specific goals, pain points, and context of use per persona.

| Persona | Goal/Task | Pain Point | Context of Use |
|---|---|---|---|

---

## Confirmed Understanding and Sources
Summarize users, context, goals, current behavior, expected change, MLP boundary,
domain rules, and verified technical constraints. Record user confirmation before
formalizing requirements.

| Source ID | Origin/role | Exact locator or recorded answer | Date | Research method/context and limitations |
|---|---|---|---|---|

Include PO, user, stakeholder/domain, technology, and Desk Researcher inputs
where available. Record requested but unavailable research. Attribute inherited
unverified claims separately; never fill gaps with agent-generated hypotheses.

---

## UX Requirements

Each requirement describes an observable user or system outcome, not a visual solution or implementation detail.

| ID | Requirement | Rationale and derivation | Priority | Source IDs and exact locators or confirmed answers | Linked product criterion |
|---|---|---|---|---|---|
| UXR-001 | ... | ... | High / Medium / Low | ... | ... |
| UXR-002 | ... | ... | High / Medium / Low | ... | ... |

---

## Non-Functional Requirements

| ID | Requirement | Category |
|---|---|---|
| NFR-001 | ... | Performance |
| NFR-002 | ... | Accessibility |
| NFR-003 | ... | Reliability |
| NFR-004 | ... | Compatibility |

---

## UX Acceptance Criteria

Use observable language; prefer Given-When-Then when behavior depends on state or an action. Cover happy path, error/boundary behavior, feedback, recovery, and accessibility behavior where relevant.

Each criterion must have supporting evidence and an explicit derivation, directly
or through its linked requirement. Unsupported details remain clarification questions.

| ID | Linked requirement | Linked product criterion (or not applicable) | Criterion | Verification method | Priority |
|---|---|---|---|---|---|
| AC-001 | UXR-001 | PAC-001 | Given ... When ... Then ... | Automated / Manual / Assistive-technology / Visual / User validation | High / Medium / Low |
| AC-002 | UXR-002 | ... | Given ... When ... Then ... | Automated / Manual / Assistive-technology / Visual / User validation | High / Medium / Low |

---

## Open Questions

| ID | Question | Source context | Intended respondent | Affected UX decision | Blocking? | Resolution timing | Answer/source and status |
|---|---|---|---|---|---|---|---|
| Q-001 | ... | ... | ... | ... | Yes / No | ... | Open |

## UX Readiness
State whether meaningful downstream UX work can begin, with reasons. Blocking
questions must be resolved before handoff; non-blocking gaps accompany it with
owners and resolution timing. Missing research alone is not automatically a blocker.
```

---

## UX Architecture Template

**Note:** The `Content Model & Hierarchy` and high-level user-flow sections follow the output shapes in `.core/skills/ux/design-information-architecture.md` and the Architect flow-only mode of `.core/skills/ux/model-user-journeys.md`. Never create or reconstruct journeys.

```markdown
# UX Architecture: [Feature Name]

**Status:** Draft

**Author:** [Agent or person]

**Date:** YYYY-MM-DD

**UX Requirements Reference:** `docs/tars-ux/ux/requirements/<feature-name>.md`

**Rejection History:** None

---

## Rejection History

*(Initially empty; populate if this document is rejected and enters rework.)*

| Iteration | Rejected by | Date | Reason | Rework Log |
|---|---|---|---|---|
| 1 | TARS-UX \| UX Architect | YYYY-MM-DD | <rejection reason> | `docs/tars-ux/state/<feature-name>-rework.md` |

**Note:** This section tracks rejections at the Draft Gate. See the rework log for complete audit history.

---

## Overview
Brief description of the structural approach. One to three paragraphs.

---

## Content Model & Hierarchy
- Inventory of user tasks, content objects, and relationships.
- Grouping and prioritization of information by user goal and frequency.
- **Labels and terminology:** [consistent, recognizable, domain-appropriate terms]
- **Findability and disclosure rules:** [hierarchy, grouping, progressive disclosure]

---

## Navigation & Information Architecture

| Surface | Entry Points | Navigation Pattern | Notes |
|---|---|---|---|

---

## How Might We
Required, source-linked questions derived from confirmed problems and requirements.
Do not embed a preferred solution or reopen approved constraints.

| ID | HMW question | Source/requirement links | MLP relevance |
|---|---|---|---|

## Jobs to Be Done (When Useful)
Record supported desired progress and context, with evidence links, or explain
why JTBD is unnecessary. Do not invent emotional or social motivations.

## Structural Hypotheses
Only for genuine uncertainty. Keep unvalidated hypotheses separate from requirements.

| ID | Proposed change, expected outcome, and rationale | Requirement/HMW/JTBD links | Supporting information and sources (or none) | Contradicting information and sources (or none) | Evidence limits/status | Proposed test and support/refutation conditions |
|---|---|---|---|---|---|---|

## High-Level User Flows
Proposed in-product structure, not observed behavior. Include diagrams; user
journey maps must not be created or completed by UX Architect.

### Flow: [Name]
**Role, trigger, and outcome:** [role] / [trigger] / [desired outcome]

| Surface/decision | Entry/exit and next surface | Role/handoff/permission | Interruption/recovery boundary | Requirement/HMW/JTBD/hypothesis links |
|---|---|---|---|---|

**Flow diagram and open questions:** [...]

## Product Fit and Structural Decisions
Explain what stays, what changes, affected existing tasks/surfaces, and trade-offs.
Include alternatives only for meaningful choices, not a quota.

## Recommended Validation Order
Rank uncertain hypotheses by uncertainty, MLP impact, and reversibility. This is
an advisory plan, not business prioritization or evidence of completed validation.

---

## Design-System Alignment
- Structural patterns (navigation, layout regions, content grouping) to reuse from existing surfaces.
- Structural conformance notes to carry into GUI Design; detailed component/token selection is the Figma-GUI Designer's scope.

---

## Experience and Technical Risks

| Risk | Likelihood | Impact | Mitigation |
|---|---|---|---|
| [Risk description] | Low / Medium / High | Low / Medium / High | [Mitigation strategy] |

---

## Implementation Notes
- Suggested design sequence for Interaction Design and GUI Design: [list surfaces/flows in order]
- Patterns to reuse from existing product surfaces: [list patterns]
- Constraints to observe: [list constraints]
- Safety-relevant areas: [list any surfaces identified as safety-critical in the active domain's `safety.md`, if applicable — skip if `domain: none`]
```

---

## Interaction Design Template

**Note:** The `UI State Model` section follows the output shape defined in `.core/skills/ux/model-ui-states-and-transitions.md`. Do not diverge from that column set.

```markdown
# Interaction Design: [Feature Name]

**Status:** Draft

**Author:** [Agent or person]

**Date:** YYYY-MM-DD

**UX Requirements Reference:** `docs/tars-ux/ux/requirements/<feature-name>.md`

**UX Architecture Reference:** `docs/tars-ux/ux/architecture/<feature-name>.md`

**Rejection History:** None

---

## Rejection History

*(Initially empty; populate if this document is rejected and enters rework.)*

| Iteration | Rejected by | Date | Reason | Rework Log |
|---|---|---|---|---|
| 1 | TARS-UX \| Interaction Designer | YYYY-MM-DD | <rejection reason> | `docs/tars-ux/state/<feature-name>-rework.md` |

**Note:** This section tracks rejections at the Draft Gate. See the rework log for complete audit history.

---

## Summary
One paragraph describing the interaction approach and the flows it covers.

---

## Task Flows
List covered flows and interfaces with references to approved high-level user flows, not journeys.

| Flow | High-Level Flow Reference | Entry/Exit | Notes |
|---|---|---|---|

---

## Modalities and Interaction Contracts
Justify applicable and excluded modes from task, environment, accessibility,
evidence, and verified capabilities. GUI is not mandatory; AI behavior can span modes.

| Flow/action | Modality | Input/preconditions | Initiating actor and system action | Feedback/completion/error signals | Next step and user control |
|---|---|---|---|---|---|

## Cognitive Effort and MAYA
Explain which flows benefit from low cognitive effort versus deliberate
evaluation, with proportionate safeguards. Record useful novelty, familiar
anchors, supporting evidence, and acceptance uncertainties requiring validation.

## Multimodal, CLI, and AI Behavior (Where Applicable)
- Context preservation, accessible alternatives, and privacy during mode switching.
- CLI command/argument behavior, help, prompts, output, completion/errors, interruption.
- AI clarification, uncertainty, verification, delegation, autonomy and permission boundaries.
- Misunderstanding, incorrect outputs, tool errors, and partial execution recovery.
- Distinguish proposed, attempted, and evidence-backed completed actions.

## Pattern Evidence and Validation Needs
Link reused patterns to sources and context-specific rationale. Do not claim
unperformed validation or invent user behavior.

---

## UI State Model

| State | Trigger | User feedback | Actions | Transition/recovery | Accessibility notes |
|---|---|---|---|---|---|
| Default | ... | ... | ... | ... | ... |
| Loading | ... | ... | ... | ... | ... |
| Empty | ... | ... | ... | ... | ... |
| Validation error | ... | ... | ... | ... | ... |
| System error | ... | ... | ... | ... | ... |
| Success | ... | ... | ... | ... | ... |

---

## Transitions, Timing, and Feedback
- Timing assumptions (debounce, timeout, latency expectations)
- Confirmation, cancellation, retry, and undo behavior

---

## Recovery and Destructive-Action Safeguards
- Destructive actions and their required safe confirmation or recovery, proportionate to harm
- Error prevention and recovery paths for invalid or failed states

---

## Accessibility Behavior
- Keyboard, focus, touch, pointer, and assistive-technology behavior
- Focus and announcement needs for meaningful state changes
- Non-visual/modal alternatives, physical/voice/text access, and mode-switch continuity where applicable

---

## Progress Checkpoints
- [Checkpoint with explicit confirmation condition, e.g. destructive-action flow confirmed before GUI Design finalizes visual states]

---

## Open Risks
- [Risk]: [Recommended action before GUI Design proceeds on the affected flow]
```

---

## GUI Design Template

**Note:** The `Design-System Application` section follows the output shape defined in `.core/skills/ux/apply-design-system-patterns.md`. Do not diverge from that column set.

```markdown
# GUI Design: [Feature Name]

**Status:** Draft

**Author:** [Agent or person]

**Date:** YYYY-MM-DD

**UX Architecture Reference:** `docs/tars-ux/ux/architecture/<feature-name>.md`

**Interaction Design Reference:** `docs/tars-ux/ux/interaction/<feature-name>.md`

**Rejection History:** None

---

## Rejection History

*(Initially empty; populate if this document is rejected and enters rework.)*

| Iteration | Rejected by | Date | Reason | Rework Log |
|---|---|---|---|---|
| 1 | TARS-UX \| Figma-GUI Designer | YYYY-MM-DD | <rejection reason> | `docs/tars-ux/state/<feature-name>-rework.md` |

**Note:** This section tracks rejections at the Draft Gate. See the rework log for complete audit history.

---

## Summary
One paragraph describing the visual direction and the surfaces it covers.

---

## Design-System Application

| UX need | Component/pattern | Token/layout rules | States | Source | Exception |
|---|---|---|---|---|---|

## Governing Sources and Component-Use Plan
- Confirmed guide/system, version, theme, source precedence, and accountable design owner.
- Read-only source-library links, selected pattern/node references, and resolved/unresolved conflicts.
- Component variants, selection rationale, reuse/new/modify decisions, and proposed deviations.
- Existing-design review and what stays/changes, with reasons.

## Figma Access and Authorized Scope
- Source read, library access/import, screenshots, and target-write checks recorded separately.
- Confirmed target file/page/nodes and allowed edits; explicit authorization for destructive changes.
- Required blocked capabilities, user scope decisions, and incomplete deliverables.

---

## Visual Specification
- **Layout & spacing:** [grid, regions, spacing tokens]
- **Typography:** [type scale, weights]
- **Color & imagery:** [token usage, imagery/iconography rules]
- **Visual hierarchy:** [emphasis, grouping]
- **Rationale:** [relevant Laws of UX/Nielsen heuristics, source-backed mental models, contextual trade-offs]

---

## Component and Asset Inventory

| # | Component / Asset | Action (Reuse / New / Modify) | Notes |
|---|---|---|---|

---

## Responsive and State Behavior
- Rules per breakpoint/viewport
- Visual rules for loading, empty, error, disabled, and success states (presentation of the Interaction Design state model)
- Realistic content checks: long labels, translations, dense/sparse data, missing values, errors; copy references and UX Writer decisions

---

## Accessibility Checks
- EAA applicability, product/market context, confirmed standard/target, accountable owner and unresolved scope questions; industrial classification alone grants no exemption
- Contrast, legibility, density, and consistency
- Non-color cues, reflow, and focus visibility
- Color-vision differences and appropriate target sizes; distinguish design checks from runtime verification needs
- Design-time WCAG 2.2 checks table (SC, level, result, evidence) per `annotate-figma-accessibility`
- Accessibility annotations table: node link, category, accessible name, role/ARIA, states, heading/landmark, focus/keyboard, checklist IDs (A/B/C)
- Open accessibility questions routed to Interaction Designer (behavior) or UX Writer (wording)

## Editable Figma Designs and Handoff
- Exact file/node links, inspected revision/time, and Draft design-package scope.
- Library instances, variables/token bindings, naming, and auto layout/resizing rules.
- In-Figma annotations: component/variant/state references, responsive rules, interaction and copy links, native accessibility annotations (`annotate-figma-accessibility`), deviations and open questions.
- Read-back and screenshot inspection evidence; corrections performed.

| Area/node | Check performed | Evidence | Verified / Unverified / Open | Owner and next action |
|---|---|---|---|---|

Screenshots and text specifications do not substitute for the required editable
Figma designs. Material changes after review require re-review of the linked package.

---

## Approved Deviations

| Deviation | Unmet need | Considered patterns | Risk | Approved by |
|---|---|---|---|---|

---

## Progress Checkpoints
- [Checkpoint with explicit confirmation condition, e.g. Brand Theme installation confirmed before applying brand-dependent tokens]

---

## Open Questions
| # | Question | Owner | Status |
|---|---|---|---|
| 1 | ... | | Open |
```

---

## Usability Validation Template

```markdown
# Usability Validation: [Feature Name]

**Status:** Draft
**Author:** Usability QA
**Date:** YYYY-MM-DD

## Scope, Approvals and Targets
- Current approved requirements/design/content revisions, approved skips and source precedence.
- Actual file/node/URL/build and inspection time; modalities, environment, permitted data/actions.
- Confirmed accessibility target and applicable Siemens/iX sources; access limitations.
- Accessibility evaluation environment per `review-accessibility`: OS, browser and assistive-technology/tool versions, latest-version check, substitutes and gaps.
- Semantics, names and navigation checklist per `review-accessibility` (A1–A8, B1–B10, C1–C15), with a status for every item.
- QA agent-local browser/Playwright capability-check result; separate launch/model/tool/app blockers.

## Test Matrix and Coverage Notice
| Browser / version | Viewport | Locale | Role | Planned / executed cases | Result / unavailable reason | Risk / owner / next action |
|---|---|---|---|---|---|---|

- User notified of tested and untested combinations; no cross-target extrapolation.

## Instability and Evidence Lifecycle
- Original failure and bounded diagnostic rerun records, including successful reruns.
- Product / test-script / environment attribution with evidence, or explicitly unknown.
- Evidence storage, permitted access, retention/deletion policy and accountable owner.
- Data minimization/redaction checks, capture limitations, authorized cleanup outcomes.
- User-facing notices and unresolved decisions; no retry-until-green or silent uploads/deletions.

## Coverage and Execution Evidence
| Case / requirement | Method / target / revision | Preconditions / input / steps | Expected | Observed / evidence | Passed / Failed / Unverified | Blocking? |
|---|---|---|---|---|---|---|---|

Separate specification review, actual Figma/prototype inspection, working-interface
browser/Playwright execution, and actual participant research. None substitutes
for another; do not infer proven usability or legal compliance from proxy checks.

## Optional Persona Walkthrough
- Method: not selected / awaiting preflight / AI cognitive simulation / actual authorized participant check; preserve distinctions when combined.
- Persona/task card: research source, goal, prior knowledge, entry context, constraints, success condition, target/revision, device/input and locale.
- User decisions, source/date and exclusions: urgency/time pressure (none or defined, permitted interface urgency cues and limits); five-second check (no or yes, selected mode and target/questions); cultural/nationality relevance (no or yes, groups, question, sources and gaps).
- Missing decisions: end the response and wait before walkthrough execution; automatic approval and God Mode do not supply them.
- Five-second outcome: omitted if no; untimed first-impression heuristic if AI; actual protocol, consent, timing and response evidence if participants; otherwise unverified, never substituted.

| Step / state | Observed interface / evidence | Simulated persona interpretation (hypothesis) | Discoverability / meaning / feedback | Possible hesitation / next action | Uncertainty / validation need |
|---|---|---|---|---|---|

- Persona comparison: shared task/target, contextual differences, conflicting needs and unresolved assumptions; only for selected personas.
- Before/after: comparable start conditions, old/new revisions, changed assumptions and analyst-familiarity limitation.
- Findings link evidence, owning agent and proposed real validation. Simulation is not participant testimony, measured behavior, or a usability pass; use existing severity and disposition rules.

## Findings and Re-verification
| Finding / case | Severity | Owner | Screenshot before / after (or not captured — reason) | Disposition: Open / Resolved / Accepted-risk | Re-approved revision / re-test evidence | Residual impact / follow-up |
|---|---|---|---|---|---|---|

- Screenshots follow `.core/instructions/visual-outputs.md` § Finding Screenshots; images of people add the `review-accessibility` Representation Review.

## Explicit Human Risk Decisions
| Eligible Major | Accountable human / decision evidence | Scope / rationale | Residual risk / follow-up owner |
|---|---|---|---|

Acceptance is not repair or successful verification. Blockers, mandatory obligations,
safety boundaries, and workflow gates cannot be waived by this disposition.

## Open Checks and Recommendation
- Unverified checks, reasons, blocking assessment and required tools/manual research.
- No open Blocker, unresolved Major, or blocking unverified criterion before downstream transition.
- Bounded recommendation, test cleanup status, evidence privacy and handoff limitations.
```

---

## UX Content Template

```markdown
# UX Content: [Feature Name]

**Status:** Draft
**Author:** UX Writer
**Date:** YYYY-MM-DD

## Scope and Sources
- Approved requirements, architecture/terminology, interaction states and relevant modalities/locales.
- Authoritative content location/revision; inspected Siemens/iX guide sections and versions/access dates.
- Owner-confirmed precedence, product rules, access limitations and explicit limited-scope decisions.

## Terminology and Tone
- Shared glossary references, proposals to UX Architect, context-specific tone and cognitive-effort needs.
- Common source baseline for routine strings; no mandatory per-string rule list.

## Content Inventory

| Content ID | State / outcome | Surface / node | Requirement | Locale | Text | Variables: type / meaning / safe example | Confirmed length / placement constraint |
|---|---|---|---|---|---|---|---|

## Critical Messages and Design Gaps
| ID | Verified impact / scope / reversibility / next action | Evidence / owner | Missing facts or interaction defect | Resolution |
|---|---|---|---|---|

## Localization and Accessibility
- Plurals, complete translatable units, formats/units, address forms and variable edge cases.
- Long translations, missing values, reading order, alternative text and spoken/announced content.

## Consequential Decisions and Deviations
| Decision / exception | Rationale | Source | Accountable owner / approval reference |
|---|---|---|---|

## Verification and Reconciliation
| ID / surface / revision | Guide conformance evidence | Expert-review evidence | User-validation evidence | Unverified / open checks | Owner / next action |
|---|---|---|---|---|---|

- Actual Figma/UI inspection and mismatch resolution against authoritative content.
- Distinguish self-review from user-tested comprehension; record inaccessible checks explicitly.

## Handoff and Open Questions
- Figma-GUI Designer/surface owner, Interaction Designer, engineering/localization and Usability QA.
- Approved revision reference when available; material changes return through the content gate.

## Open Issues and Resolution Actions

Record unresolved items as actionable work, not limitation-only prose. Keep evidence
status separate from decisions; do not mark unvalidated content or uninspected sources
as approved.

| ID | Affected content / decision | Status | Evidence checked | Accountable owner | Decision / input needed | Next action | Blocking scope | Closure evidence |
|---|---|---|---|---|---|---|---|---|

Allowed statuses: `resolved` (closure evidence recorded), `pending-decision`,
`blocked-access`, `unverified`, or `deferred`. `Deferred` requires the accountable
owner's explicit scope decision and retains the limitation. Block only the dependent
content/work; unrelated work may continue if clearly separated and truthful.
```

---

## Feature Documentation Template

```markdown
# Feature: [Feature Name]

**Status:** Draft

**Author:** [Agent or person]

**Date:** YYYY-MM-DD

**UX Requirements Reference:** `docs/tars-ux/ux/requirements/<feature-name>.md`

**UX Architecture Reference:** `docs/tars-ux/ux/architecture/<feature-name>.md`

**Interaction Design Reference:** `docs/tars-ux/ux/interaction/<feature-name>.md`

**GUI Design Reference:** `docs/tars-ux/ux/gui/<feature-name>.md`

**Usability QA Reference:** `docs/tars-ux/ux/validation/<feature-name>.md`

**Rejection History:** None

---

## Rejection History

*(Initially empty; populate if this document is rejected and enters rework.)*

| Iteration | Rejected by | Date | Reason | Rework Log |
|---|---|---|---|---|
| 1 | TARS-UX \| Documentation Writer | YYYY-MM-DD | <rejection reason> | `docs/tars-ux/state/<feature-name>-rework.md` |

**Note:** This section tracks rejections at the Draft Gate. See the rework log for complete audit history.

---

## Feature Overview
What this experience does and why it exists. One to three paragraphs.
Which domain concepts and personas are involved.

### Revision and Evidence Scope
- Revision / previous recoverable revision / editor / date / reason / affected sections.
- Designed versus implemented versus verified scope and exact source revisions.
- Intended audience; relevant modalities and justified document scope.
- Requested FigJam companion: board/section/node links and matching revision, or not requested.
- Authoritative content mapping, synchronization status and concurrent-edit check.
- Accepted residual risks, unverified checks, owners and next actions.

### FigJam Companion (when requested)
- One thought per editable sticky; meaningful sections, drawings/shapes/connectors.
- Authorized images with provenance, captions and text explanations.
- Visible revision card, canonical MD links and preserved previous revision.
- Actual read-back/visual inspection evidence and open capability limitations.

---

## Information Architecture
Summary of navigation, content hierarchy, and approved user-flow changes introduced by the feature; never reconstruct journeys.
Reference `docs/tars-ux/ux/architecture/<feature-name>.md` for full detail — do not duplicate its tables.

---

## Interaction and Visual Summary
Summary of key states, transitions, and visual decisions.
Reference `docs/tars-ux/ux/interaction/<feature-name>.md` and `docs/tars-ux/ux/gui/<feature-name>.md` for full detail.

---

## Engineering Handoff

### Screen / State Inventory
| Screen / Surface | States Covered | Reference |
|---|---|---|

### Component and Token Reference
| Component | Variant / State | Token(s) | Source |
|---|---|---|---|

### Content Reference
| String ID | Copy | Context | Reference |
|---|---|---|---|

### Accessibility Requirements
List of accessibility requirements engineers must implement (keyboard, focus, ARIA, contrast, reflow).

---

## Experience Decision Summary
Key UX architecture, interaction, and GUI decisions and the reasoning behind them.
Reference any relevant ADRs in `docs/tars-ux/adr/`.

---

## Configuration
| Setting | Type | Default | Description |
|---|---|---|---|

---

## Usage
How a user accomplishes an approved task flow; label illustrative examples, not observed behavior.

---

## Assumptions
Explicit list of assumptions made during design.

---

## Known Limitations
Known limitations, edge cases not handled, or future work items.

---

## Future Considerations
Known extensibility targets or deferred scope relevant to future iterations.

---

## Related
- [UX Requirements Package](../ux/requirements/<feature-name>.md)
- [UX Architecture](../ux/architecture/<feature-name>.md)
- [Interaction Design](../ux/interaction/<feature-name>.md)
- [GUI Design](../ux/gui/<feature-name>.md)
- [Usability QA Report](../ux/validation/<feature-name>.md)
- [ADR](../adr/<decision-title>.md) (if applicable)
```

---

## Workflow State Template

**Purpose:** Optional per-feature artifact that tracks the current workflow phase, artifact statuses, gate states, and invalidation notes. Most useful for features that span multiple sessions or involve many artifacts. Not required for single-session or patch-scope work.

**Location:** `docs/tars-ux/state/<feature-name>.md`

**When to create:** At the start of any Feature workflow when the feature is expected to span more than one session, or when multiple artifacts will be produced.

**Who maintains it:** The human. Agents may read it as context but must not update it autonomously.

```markdown
---
feature-id: FB-NNN
feature-name: feature-name
current-phase: "0-feature-brief"
# Valid phases: 0-feature-brief | 1-desk-research | 2-ux-requirements | 3-ux-architecture | 4-interaction-design | 5-gui-design | 6-usability-qa | 7-documentation
last-updated: YYYY-MM-DD

artifacts:
  feature-brief: "—"            # —  | Draft | Approved | Stale | Skipped (user request)
  desk-research: "—"             # —  | Draft | Approved | Stale
  ux-requirements-package: "—"   # —  | Draft | Approved | Stale
  ux-architecture-spec: "—"      # —  | Draft | Approved | Stale
  interaction-design-spec: "—"   # —  | Draft | Approved | Stale
  gui-design-spec: "—"           # —  | Draft | Approved | Stale
  usability-qa-report: "—"       # —  | Draft | Approved | Stale
  feature-docs: "—"              # —  | Draft | Approved | Stale

gates:
  feature-brief-to-desk-research:  { status: "—", confirmed-by: "—", date: "—" }
  desk-research-to-requirements:   { status: "—", confirmed-by: "—", date: "—" }
  requirements-to-architecture:    { status: "—", confirmed-by: "—", date: "—" }
  architecture-to-interaction:     { status: "—", confirmed-by: "—", date: "—" }
  interaction-to-gui:              { status: "—", confirmed-by: "—", date: "—" }
  gui-to-usability-qa:             { status: "—", confirmed-by: "—", date: "—" }
  usability-qa-to-documentation:   { status: "—", confirmed-by: "—", date: "—" }
# Gate status values: — (not reached) | Open (waiting for human approval) | Closed (approved, phase may proceed)
---

# Workflow State: [Feature Name]

## Invalidation Notes

_Record here when a later change makes an earlier artifact stale._
_Example: "2026-04-27 — UX Requirements Package revised (scope expanded); UX architecture spec is now Stale — must be reworked before Phase 4."_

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

**Naming convention:** `docs/tars-ux/adr/NNN-<decision-title>.md`

**Example:** `docs/tars-ux/adr/001-use-progressive-disclosure-for-settings.md`

```markdown
# ADR-NNN: [Decision Title]

**Status:** Proposed

**Date:** YYYY-MM-DD

**Author:** [Agent or person]

---

## Context

What situation, requirement, or constraint prompted this decision?
What forces were at play (experience, organizational, domain-specific)?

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
- [Feature Brief, UX Requirements Package, or UX Architecture spec that triggered this decision]
- [Other ADRs this supersedes or is related to]
```

---

## Import Manifest Template

**Purpose:** Documents analysis of external agentic systems and provides structured comparison with TARS-UX capabilities, used by the TARS-UX Knowledge Maintainer when importing patterns from external systems.

**Naming convention:** `docs/tars-ux/state/import-manifest-<YYYYMMDD-HHMMSS>.md`

**Example:** `docs/tars-ux/state/import-manifest-20260527-143022.md`

```markdown
# Import Manifest: [External System Name]

**Status:** Draft

**External System:** [Name and Version]

**Analysis Date:** YYYY-MM-DD

**Analyzed By:** TARS-UX | Knowledge Maintainer

**Approved By:** —

---

## Source System Analysis

**Name:** [External system name]

**Version:** [Version or commit hash]

**Source:** [URL, repository, or documentation link]

**Architecture:** [Brief description of how the system is organized]

**Scope:** [What domains or problem spaces it covers]

**Maturity:** [Assessment of completeness and validation]

**Compatibility:** [Structural alignment with TARS-UX — agent-based? skill-driven? phase-gated?]

---

## Discovered Components

### Agents

| Name | Description | TARS-UX Equivalent | Relationship |
|---|---|---|---|
| [Agent Name] | [What it does] | [TARS-UX agent name or "—"] | Identical / Overlapping / Gap / Incompatible |

### Skills

| Name | Description | TARS-UX Equivalent | Relationship |
|---|---|---|---|
| [Skill Name] | [What it does] | [TARS-UX skill name or "—"] | Identical / Overlapping / Gap / Incompatible |

### Prompts

| Name | Description | TARS-UX Equivalent | Relationship |
|---|---|---|---|
| [Prompt Name] | [What it does] | [TARS-UX prompt name or "—"] | Identical / Overlapping / Gap / Incompatible |

**Relationship definitions:**
- **Identical** — functionality and scope are the same; no import needed
- **Overlapping** — partial overlap; may enhance existing TARS-UX component
- **Gap** — external component covers something TARS-UX does not; candidate for import
- **Incompatible** — structural or philosophical mismatch; import would require major TARS-UX rework

---

## Decision Tree

For each external component, provide structured comparison:

### [External Component Name]

**TARS-UX Equivalent:** [Name or "—"]

**Overlap Analysis:** [What overlaps, what differs]

**Gap Assessment:** [What TARS-UX currently lacks]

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

   - **Integration Notes:** [Any adaptation required to conform to TARS-UX structure]

2. **[Component Name]** — Priority: High / Medium / Low

   - ...

---

## Risk Assessment

### Integration Complexity
[Assessment of how difficult these imports will be]

### Breaking Changes
[Will any imports require changes to existing TARS-UX components?]

### Maintenance Burden
[Ongoing cost of maintaining imported components]

### Compatibility Risks
[Any philosophical or structural conflicts with TARS-UX principles]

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
   - Run `node tools/validate-ux-tars.js` and `node --test tools/test-*.js`

5. **Documentation**
   - Apply `system-versioning` skill
   - Update `.core/instructions/reference.md` if system structure changed
   - Update `README.md` if key features changed
   - Produce audit log entry

---

## Notes

[Any additional context, assumptions, or clarifications]
```

---

## System Reconstruction Report Template

**Purpose:** Records evidence-backed behavior, candidate product intent, as-built UX architecture, implementation-independent UX design, and reconstruction coverage without replacing TARS-UX product, UX architecture, or Usability QA gates.

**Naming convention:** `docs/tars-ux/review/<scope>-system-reconstruction.md`

```markdown
# System Reconstruction Report: [Scope]

**Status:** Draft
**Author:** TARS-UX | [UX Requirements Engineer / UX Architect / Usability QA / TARS-UX Knowledge Maintainer]
**Date:** YYYY-MM-DD
**Repository/Revision:** [identity and revision]
**Requested Layers:** [behavior / product intent / UX architecture / UX design / coverage]

---

## Reconstruction Contract

- Scope and exclusions:
- Evidence sources allowed:
- Analysis depth and sampling:
- Uninspected or inaccessible areas:
- Output authority and next TARS-UX gate:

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
| CR-001 | Candidate / Refine / Rejected / Obsolete | [implementation-independent capability or constraint] | [verifiable result] | EV-001, BH-001 | [User or UX Requirements Engineer action] |

Candidate outcomes route to a Draft Feature Brief. Candidate requirements route to a Draft UX Requirements Package. Implementation evidence never constitutes approval.

## As-Built UX Architecture

| Component / Surface | Evidence state | Responsibility | Interfaces and dependencies | Data/state owner | Runtime/failure/trust boundary | Evidence and limits |
|---|---|---|---|---|---|---|

## Implementation-Independent UX Design

### Design: [Component or behavior]

- Responsibilities and invariants:
- Interface semantics:
- Behavior or decision logic:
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

**Naming convention:** `docs/tars-ux/state/<feature-name>-rework.md`

**Created by:** `.core/skills/shared/route-reject.md` (on reject) or `.core/skills/shared/propose-phase-skip.md` (on phase skip)

```markdown
# Rework Log: [Feature Name]

| # | Date | Event | Artifact | From Agent | To Agent | Reason |
|---|---|---|---|---|---|---|
| 1 | YYYY-MM-DD | Rejected | `docs/tars-ux/ux/requirements/<feature-name>.md` | TARS-UX \| UX Requirements Engineer | TARS-UX \| UX Desk Researcher | <rejection reason> |
| 2 | YYYY-MM-DD | Phase Skip | — | TARS-UX \| UX Requirements Engineer | TARS-UX \| Figma-GUI Designer | Skipped phases: 1, 2, 3, 4; user confirmed |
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
| **Specific** — Name the artifact field/section with the issue | `"UX Requirements Package Section 2.3: Acceptance Criteria missing for the dark mode toggle feature"` |
| **Actionable** — State what needs to be changed | `"Add 3–5 ACs covering normal/contrast/accessibility states"` |
| **Not generic** — Avoid vague language | ❌ `"Not good enough"` → ✅ `"Recovery path doesn't address the session-timeout scenario"` |
| **Concise** — 1–2 sentences | ✅ `"Feature-flag rollout messaging missing. Add in-product messaging for staged rollout and rollback."` |

**Rejection reason examples by phase:**

| Phase | Agent | Example Reason |
|---|---|---|
| 2 | UX Requirements Engineer | UX requirements lack recovery behavior for failed sync; add an acceptance criterion for the retry path |
| 3 | UX Architect | Journey map omits a recovery path for an expired session; add the alternate flow |
| 4 | Interaction Designer | State model is missing feedback for a failed save; add retry/undo specification |
| 5 | Figma-GUI Designer | Component states don't cover disabled/loading per the design system; add the missing tokens |
| 6 | Usability QA | Accessibility coverage incomplete; contrast ratio below WCAG AA for the primary CTA |
| 7 | Documentation Writer | Engineering handoff missing component/token references for the new states |

### Rework Context Block

When an artifact is rejected and routed to the target agent, the agent receives the **Rework Context Block** at the start of its rework pass:

```markdown
> **Rework pass** — this artifact was rejected.
> **Reason:** <rejection reason from above>
> **Rejected by:** TARS-UX | <RejectingAgent>
> **Iteration:** <rework iteration number>
> **Rework log:** `docs/tars-ux/state/<feature-name>-rework.md`
```

**Example:**

```markdown
> **Rework pass** — this artifact was rejected.
> **Reason:** UX requirements lack recovery behavior for failed sync
> **Rejected by:** TARS-UX | UX Requirements Engineer
> **Iteration:** 1
> **Rework log:** `docs/tars-ux/state/payment-system-rework.md`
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
> **Rejected by:** TARS-UX | <RejectingAgent>
> **Iteration:** <iteration number>
> **Rework log:** `docs/tars-ux/state/<feature-name>-rework.md`
```

**Placeholder definitions:**

| Placeholder | Source | Format | Example |
|---|---|---|---|
| `<rejection reason>` | User input at rejection time | Plain text, 1–2 sentences | `"Missing acceptance criteria for dark mode toggle"` |
| `<RejectingAgent>` | Agent that invoked route-reject | Agent name | `UX Requirements Engineer`, `UX Architect`, `Figma-GUI Designer` |
| `<iteration number>` | Monotonically increasing counter | Integer (1, 2, 3, ...) | `1`, `2`, `3` |
| `<feature-name>` | Feature identifier (from Brief/UX Requirements Package) | Slug format | `payment-system`, `ui-redesign` |

**Usage:**
- Inject this block at the VERY START of the agent's rework response, before any other content
- The block is read-only — the agent does not modify it
- The block persists in the chat history so the user can always see the rework reason
- On subsequent rework iterations, a NEW Rework Context Block is injected with an incremented `<iteration number>`

**Example sequence (3 rework iterations):**

*Iteration 1:*
```markdown
> **Rework pass** — this artifact was rejected.
> **Reason:** UX requirements lack recovery behavior for failed sync
> **Rejected by:** TARS-UX | UX Requirements Engineer
> **Iteration:** 1
> **Rework log:** `docs/tars-ux/state/payment-system-rework.md`

[Agent revises artifact]
```

*Iteration 2:* (if rejected again)
```markdown
> **Rework pass** — this artifact was rejected.
> **Reason:** Journey map omits a recovery path for an expired session
> **Rejected by:** TARS-UX | UX Architect
> **Iteration:** 2
> **Rework log:** `docs/tars-ux/state/payment-system-rework.md`

[Agent revises artifact further]
```

*Iteration 3:* (if rejected again)
```markdown
> **Rework pass** — this artifact was rejected.
> **Reason:** Component states don't cover disabled/loading per the design system
> **Rejected by:** TARS-UX | Figma-GUI Designer
> **Iteration:** 3
> **Rework log:** `docs/tars-ux/state/payment-system-rework.md`

[Agent revises artifact]
```
