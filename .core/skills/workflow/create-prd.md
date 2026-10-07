# Skill: Create PRD

## Purpose

Transform a confirmed feature description into a structured, reviewable Product Requirements Document (PRD) that the Architect can use as the basis for technical design.

---

## When to Use

Use this skill when:
- The user has described a feature or change and the Analyst has confirmed understanding.
- A PRD is needed before architecture design can begin.
- The user explicitly requests requirements documentation.

Do not use this skill when:
- Requirements have not yet been clarified through conversation.
- The user is still exploring the idea — use conversational clarification first.

---

## Steps

0. **Draft Gate — file-system verification.** Open the Feature Brief from
`docs/briefs/`, read its actual `Status`, and invoke
`.core/skills/shared/resolve-approval.md` for `feature-brief-approval`. Stop on
a missing file, rejected status, or unresolved gate.

0a. **Existing-document scan.** Scan `docs/prd/` for any existing PRD matching the feature name. If one exists, present it to the user with its current `Status` and ask: *"An existing PRD was found. Would you like to review and update it, or start fresh?"* Wait for the user's reply before proceeding.

0b. **Phase Entry Gate.** After the artifact gate and existing-document scan,
invoke `resolve-approval` for the separate `phase-entry` event.

1. **Confirm input.** Verify that the feature description has been confirmed with the user. If not, perform requirements clarification first.

1a. **Handle reconstructed input.** When input comes from a System Reconstruction Report, treat behavior and implementation evidence as support for candidate requirements, not as approved intent. Keep evidence links outside normative requirement prose and route unsupported outcomes or value claims back to the Product Owner.

2. **Identify domain concepts.** List all domain concepts involved in the feature. If an active domain is configured, map informal user language to precise domain terms from `.core/instructions/domain-glossary/<domain>/`. If `domain: none`, describe the affected system concepts in clear general terms.

3. **Define the problem statement.** Write a concise description of the problem or need driving this feature.

4. **Define goals.** List what the feature must achieve, stated as observable outcomes.

5. **Define non-goals.** Explicitly list what is out of scope. This prevents scope creep during design and implementation.

6. **Write functional requirements.** Write specific, testable statements of what the system must do. Use the format: _"The system shall [action] when [condition]."_

7. **Write non-functional requirements.** Capture reliability, performance, traceability, auditability, or safety requirements relevant to this feature.

8. **Write acceptance criteria.** Define the conditions under which the feature is complete. Each criterion must be independently verifiable.

9. **Record open questions.** List any unresolved questions that must be answered before or during design.

10. **Present the PRD for review.** Present the completed document to the user. Revise based on feedback. Do not proceed until the user explicitly approves.

11. **Save the PRD as Draft.** Invoke `.core/skills/shared/resolve-docs-path.md` with parameters: `document-type: prd`, `feature-name: <feature-name>`, `feature-scope: unknown` (Phase 2, no implementation yet). Use the returned path as the save destination. **Save the complete document following the Expected Output format exactly**, which includes:
    - **Frontmatter:** `Status: Draft`, `Author: TARS | Analyst`, `Date: YYYY-MM-DD`, `Feature ID: PRD-NNN`, `Rejection History: None`
    - **Rejection History section** (with the template table, even if empty initially)
    - **All content sections:** Summary, Problem Statement, Goals, Non-Goals, Domain Concepts, Functional Requirements, Non-Functional Requirements, Acceptance Criteria, Open Questions
    
    Never save documentation artifacts inside `.github/`. After saving, invoke
    `resolve-approval` for `prd-approval`. Render the canonical review card for
    human modes or complete automatic self-review and status writing.

---

## Expected Output

```markdown
# PRD: [Feature Name]

**Status:** Draft  
**Author:** TARS | Analyst  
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

## Guardrails

- Do not begin writing a PRD without a confirmed feature description.
- Do not include implementation details — the PRD describes _what_, not _how_.
- Do not promote reconstructed behavior to a requirement merely because the implementation exists. Apply the `reconstruct-system` implementation-independence checks and preserve evidence separately.
- Do not write vague requirements. Every functional requirement must be independently testable.
- Do not proceed to architecture design without explicit user approval of the PRD.
- If the user tries to skip the PRD, invoke `propose-phase-skip` and resolve its
    approval through the active `phase-skip` rule.

---
