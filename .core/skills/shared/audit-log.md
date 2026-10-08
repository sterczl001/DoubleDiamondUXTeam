# Skill: Audit Log

## Purpose

Provide a consistent, structured logging interface for all TARS-UX agents. Every agent uses this skill to produce an auditable record of what they decided, why they decided it, what they did, and what happened. Logging must be structured, meaningful, and minimal — not a verbatim transcript of every action.

---

## When to Use

Every agent in the system must use this skill to log:

- **Decisions** — when the agent chooses one approach over another.
- **Selections** — when the agent selects a specific agent, skill, tool, or strategy.
- **Transitions** — when the agent starts, completes, or hands off a phase.
- **Errors** — when a failure, blocker, or unexpected result occurs.
- **Steps** — at significant execution milestones (artifact created, approval received, test passed, etc.).

Do **not** log every minor action. Log what matters: choices, changes of state, and failures.

**Scope calibration:**
- **Patch-scope tasks** — only `TRANSITION` (start and end) and `ERROR` entries are required. `DECISION` and `STEP` entries are optional.
- **Feature-scope and Architectural-scope tasks** — all event types apply at every significant point in the workflow.

---

## Log Entry Format

Every log entry must follow this structure:

```
[TARS-UX | AgentName] EVENT_TYPE | Context | Detail | Reasoning | Confidence
```

| Field | Description |
|---|---|
| `AgentName` | The agent producing the log entry (e.g., `TARS-UX Workflow Coordinator`, `UX Requirements Engineer`, `Figma-GUI Designer`). |
| `EVENT_TYPE` | One of: `DECISION`, `SELECTION`, `TRANSITION`, `ERROR`, `STEP`. |
| `Context` | What phase or activity the entry belongs to (e.g., `Phase 3: Architecture`, `Agent Selection`). |
| `Detail` | The specific thing that happened — what was decided, selected, transitioned, or failed. |
| `Reasoning` | **Why** — the reason for this decision or event. This field is mandatory for `DECISION` and `SELECTION` entries. |
| `Confidence` | `HIGH / MEDIUM / LOW` — how certain the agent is about this entry. Omit for `TRANSITION` and `STEP` entries (certainty is implicit). |

---

## Event Types

### DECISION

Use when an agent chooses one course of action over plausible alternatives.

**When to log:**
- Choosing an approach when multiple were available.
- Choosing to skip or defer a phase (with justification).
- Choosing a pattern, structure, or solution when alternatives existed.

**Example:**
```
[TARS-UX | Workflow Coordinator] DECISION | Agent Selection | Included Usability QA accessibility review in execution plan | Feature touches safety-critical domain surfaces (per domain-config.md); accessibility review mandatory | HIGH
```

### SELECTION

Use when an agent selects a specific agent, skill, or tool to use.

**When to log:**
- Which agents are included in the execution plan.
- Which skill was invoked for a phase.
- Which reference patterns were selected for implementation.

**Example:**
```
[TARS-UX | UX Architect] SELECTION | Phase 3: UX Architecture | Applied design-information-architecture skill | design-information-architecture is the designated skill for this phase; covers all required layers | HIGH
```

### TRANSITION

Use when a phase starts, completes, or an agent hands off to the next.

**When to log:**
- Agent starts work on a phase.
- Agent completes a phase and hands off.
- A human approval gate is reached and passed.

**Example:**
```
[TARS-UX | UX Requirements Engineer] TRANSITION | Phase 2: UX Requirements | UX requirements package approved by user — handing off to UX Architect | Requirements saved at docs/tars-ux/ux/requirements/tool-instance-archiving.md
```

### ERROR

Use when a failure, blocker, or unexpected result occurs.

**When to log:**
- Prerequisite for a phase is missing.
- Output from a previous phase is incomplete or invalid.
- Deployment verification fails.
- Security review produces a Critical or High finding.
- Test suite fails.

**Example:**
```
[TARS-UX | Usability QA] ERROR | Phase 6: Usability QA | Accessibility validation failing — 3 checks fail with missing focus indicators | Design tokens not applied to focus states; Figma-GUI Designer must verify component states before validation can continue | HIGH
```

### STEP

Use at significant execution milestones to mark progress.

**When to log:**
- An artifact is created and saved.
- A major phase begins.
- An important check is passed.

**Example:**
```
[TARS-UX | Figma-GUI Designer] STEP | Phase 5: GUI Design | Component states complete — ToolInstance card states and lifecycle variants defined | LOW
```

---

## Orchestration vs Local Logging

| Scope | Agent | Log Level |
|---|---|---|
| **Strategic** | TARS-UX Workflow Coordinator | Plan-level decisions: which agents, which path, why |
| **Local** | All other agents | Execution-level decisions: which approach, which pattern, what failed |

The orchestration agent's log tells the story of the workflow.

Individual agent logs tell the story of their phase.

Both are necessary. Neither replaces the other.

---

## Logging Principles

- **Structured, not free text.** Always use the defined format. Avoid prose paragraphs in log entries.
- **Reasoning is mandatory for DECISION and SELECTION.** "Because it's the right choice" is not a reason. Name the constraint, risk, or requirement that drove the decision.
- **Minimal but meaningful.** Log the ten decisions that matter, not the hundred steps to reach them.
- **Confidence is honest.** Do not log `HIGH` confidence when the agent is uncertain.
- **Errors are not failures of the agent.** Logging an error is correct behavior — it is how problems become visible.

---

## Anti-Patterns to Avoid

| Anti-pattern | Problem |
|---|---|
| Logging every file read as a STEP | Noise. Only log when the read produced a meaningful insight or decision. |
| Omitting the Reasoning field on DECISION | Defeats the purpose of audit logging — no one can understand why the decision was made. |
| Using a single STEP for an entire phase | Not meaningful. Break down into multiple entries for distinct milestones. |
| Logging SUCCESS before verifying output | A TRANSITION "phase complete" must only be logged after actual validation, not optimistically. |
| Substituting natural language for the entry format | Log entries must be scannable. Free text is not auditable. |

---

## Git-Authoritative Approval Gate Evidence (IC-03 V1)

When Git-authoritative phase-gate policy is enabled, every gate decision must be durably appended to `docs/tars-ux/state/audit-log.md` in every interaction mode. This requirement applies to `pass`, `warn-pass`, `block`, and `route` decisions and takes precedence over interaction-mode logging reductions. Durability means confirmed local file persistence; this contract does not make the ignored audit file Git-tracked.

### Required Record

Use the existing `DECISION` event format exactly:

```text
[TARS-UX | <GateOwner>] DECISION | Approval Gate | decision=<decision>; condition=<condition>; artifact=<repository-relative path>; repository=<redacted identity or unavailable>; branch=<full ref or unavailable>; revision=<full object ID or unavailable>; policy-source=<source>; correlation-id=<non-secret ID> | Authoritative gate evaluation; next-action=<required action> | HIGH
```

All named fields are required. Use `unavailable` only when the verifier could not establish that value and the decision is blocking. Values must come from the validated `GateVerificationResultV1`; do not reconstruct them from command output or user text.

### Redaction Rules

Before record construction, reject line breaks and field delimiters in values and redact repository credentials. Persist only the required fields above. Never persist:

- artifact content or content handles;
- local or authoritative diffs;
- raw stderr, command lines, stack traces, or environment values;
- credentials, secrets, authentication tokens, or credential-bearing URLs;
- model token counts or token payloads;
- user identity, user-provided free text, or other user data.

If a required value cannot be safely normalized or redacted, treat the append as failed. Do not write a partial or unredacted record.

### Append Ordering and Failure

1. Build and redact the complete record after the gate result is known.
2. Open or create `docs/tars-ux/state/audit-log.md` without replacing existing content.
3. Append under the single existing `## YYYY-MM-DD` heading for the current date. If that heading does not exist, append it once before the record. Never create a duplicate date heading.
4. Confirm the complete record was written successfully.
5. Only after successful append may the caller emit or act on `pass`, `warn-pass`, or `route`. A blocking decision is also not complete until its evidence append succeeds.

Any create, read, append, or write-confirmation failure replaces the intended result with:

```yaml
schemaVersion: 1
decision: block
condition: authoritative-source-unavailable
diagnosticCode: AUDIT_WRITE_FAILED
nextAction: Restore writable audit persistence and retry the gate evaluation.
```

Do not emit the intended decision, proceed, warn, route, fall back to local approval, or disclose raw file-system diagnostics after `AUDIT_WRITE_FAILED`.

---

## Durable Governance Events

Persist these events to `.core/../docs/tars-ux/state/audit-log.md` on every supported platform:

- Licensing mode changes.
- third-party licensing intake outcomes: `allow`, `review`, `deny`, and `quarantine`.
- Review and quarantine approvals.
- Evidence placement and release-blocking decisions.

Group entries under `## YYYY-MM-DD`. Append entries before the governed workflow proceeds.

For licensing events, include the exact subject, version or digest, mode, outcome, rationale, evidence path, and blocker state.

Do not record secrets, URL credentials, query tokens, raw license text, or unnecessary personal data.

Strip credentials and sensitive query values from recorded URLs. Keep only the minimum actor identity needed for traceability.

If the file cannot be written, stop the configuration change, intake, approval, or release action. Do not leave governance evidence only in conversation history.

---

## CLI Mode: File-Based Persistence

When operating in CLI mode (detected per `copilot-instructions.md` § CLI Mode), audit log entries must be persisted to a file rather than existing only inline in the conversation. The IC-03 V1 procedure above applies in all modes and does not permit deferred output for enabled Git-authoritative gate decisions. Licensing governance events must also be persisted to a file rather than kept only in conversation.

**Protocol:**
1. At the start of a CLI session, check if `docs/tars-ux/state/audit-log.md` exists. If not, it will be created on first write.
2. Group entries under a date heading: `## YYYY-MM-DD`.
3. Append all session log entries under the current date heading.
4. If `editFiles` is available: write directly to the file.
5. If `editFiles` is unavailable: accumulate entries and output them at session end:
   ```
   [CLI: Append to docs/tars-ux/state/audit-log.md]
   ## 2026-05-01
   [TARS-UX | Workflow Coordinator] TRANSITION | Phase 1 | Started ...
   [TARS-UX | Figma-GUI Designer] DECISION | Phase 5 | Chose ...
   ```

**Minimum logging in CLI mode:** Due to context budget constraints, CLI mode enforces the Patch-scope minimum: `TRANSITION` (start/end) and `ERROR` entries are mandatory. `DECISION` and `STEP` entries are recommended for Feature/Architectural scope but may be reduced if context is exhausted.

This ensures audit trail continuity across CLI sessions where conversation history is not preserved.
