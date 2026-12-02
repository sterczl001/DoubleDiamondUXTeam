# Feature Brief: DDUXT Support-Agent Name Disambiguation

**Status:** Approved

**Author:** DDUXT | Product Owner

**Approved by:** —

**Date:** 2026-10-08

**Brief ID:** FB-001

**Rejection History:** None

---

## Rejection History

*(Initially empty; populate if this document is rejected and enters rework.)*

| Iteration | Rejected by | Date | Reason | Rework Log |
|---|---|---|---|---|

## Summary

Make the user-facing names and references for DDUXT's cross-cutting support
agents clearly distinguishable from similarly named agents in other Cores or
systems, reducing selection and communication confusion when teams use both.
Keep internal role IDs and canonical file paths stable.

## Problem Statement

People working with DDUXT and other Cores may encounter common, general-purpose role
names and references such as Orchestration, Prompt Writer, Learning, Maintainer,
and System Optimizer. Even when Core folders and sessions are separate, these
generic labels do not tell users which system or UX context an agent belongs to.
Users need to identify the intended DDUXT support agent in selectors, help,
routing, documentation, and handoffs without changing stable internal identity.

## User Persona

| Persona | Role | Relationship to Feature |
|---|---|---|
| UX practitioner using DDUXT | Selects agents and reads workflow guidance, sometimes alongside other Cores | Primary user |
| DDUXT maintainer | Updates agent catalogs, routing, platform adapters, and documentation | Maintains consistency |

## Business Outcome

Reduce wrong-agent selection and ambiguity in cross-system references while
preserving existing routing and project work. No quantitative baseline is
currently available; do not claim measured reduction until observed.

## Minimum Lovable Product

The five cross-cutting DDUXT support agents have unambiguous DDUXT-qualified
user-facing names and references wherever users discover, select, or receive
handoffs to them:

- Orchestration
- Prompt Writer
- Learning
- Maintainer
- System Optimizer

Internal canonical role IDs and file paths remain stable. UX-specialist role
names are not in scope. A user can distinguish the five support agents as
belonging to DDUXT from their displayed identity and contextual references.

## Product-Level Acceptance Criteria

| ID | Linked outcome or requirement | Acceptance condition | Verification method |
|---|---|---|---|
| PAC-001 | Distinguishable agent identity | Each of the five in-scope support agents has a consistent, user-visible DDUXT/UX-qualified name and description in every supported agent-selection surface. | Inspect canonical metadata and generated platform adapters; run relevant adapter checks. |
| PAC-002 | Consistent references | Help, routing, and user-facing agent references use the same qualified labels; no in-scope agent is presented as an unqualified generic role in those surfaces. | Search and review supported discovery, routing, and help sources; add regression assertions. |
| PAC-003 | Stable internal identity | Internal canonical role IDs and file paths remain unchanged, and existing routing resolves to the same agents. | Compare canonical IDs/paths and exercise or validate routing references. |
| PAC-004 | Scope protection | UX-specialist agent labels remain unchanged; no upstream Core files or identifiers are modified. | Review change list against the approved scope. |

## Priority and Context

- **Priority:** Medium
- **Urgency:** Reduce avoidable confusion for teams using both systems.
- **Business context:** DDUXT is a UX-specialized support system designed to
  coexist with other Cores in separately scoped Core folders and sessions.

## Functional Requirements

- Qualify user-facing names, descriptions, and references for the five listed
  cross-cutting support agents.
- Preserve each support agent's existing internal role identity and behavior.
- Keep names consistent across agent selection, help, routing, and handoffs.

## Non-Functional Requirements

- Existing agent invocation and workflow routing must remain reliable.
- The change must not require users to understand internal registry IDs or paths.
- DDUXT documentation must not imply that any other Core was inspected or changed.

## Delivery Increments

| Increment | Scope | Description |
|---|---|---|
| **MLP** | Five cross-cutting support agents | Establish consistent user-facing names and references while retaining stable internal IDs and paths. |
| **Increment 2** | None defined | Defer unless validation identifies a distinct user need. |

## Known Future Extensions

- Validate naming clarity with practitioners who use DDUXT alongside other Cores.
- Consider further naming changes only if evidence identifies additional collisions.

## Known Constraints

- No other Core repository has been inspected; the scope is limited to the
  five user-selected DDUXT support roles.
- Existing DDUXT agent launch identifiers are already namespaced; this brief
  concerns consistency of their user-facing labels and references.
- This brief does not authorize renaming internal IDs, paths, or unrelated roles.
- Implementation requires a separately approved UX architecture and preserves
  all existing phase and artifact gates.
