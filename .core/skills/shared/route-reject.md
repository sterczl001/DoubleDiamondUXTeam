# Skill: Route Reject

## Purpose

Extend any Draft Gate to support artifact rejection with mandatory reason, rework routing, and audit logging. Invoked by agents when a user selects `Rejected` at a Draft Gate.

---

## When to Use

Invoke this skill whenever `resolve-approval` returns a canonical rejection
status instead of approval.

Do not invoke it for a canonical approval status.

---

## Reject Routing Table

Default target agent when an artifact is rejected (i.e., the previous phase's agent):

| Rejecting Agent | Phase(s) | Default Reject Target |
|---|---|---|
| UX Requirements Engineer (Feature Brief) | 0 | — (no previous agent; escalate to user — see Step 4) |
| UX Desk Researcher | 1 | UX Requirements Engineer (Feature Brief) |
| UX Data Analyst | 1-parallel | UX Requirements Engineer (Feature Brief) for scope; UX Data Analyst for data/calculation corrections |
| UX Research Synthesizer | 1-synthesis | UX Requirements Engineer (Feature Brief) for scope; owner of the defective Phase 1 input report for input corrections |
| UX Requirements Engineer | 2 | UX Desk Researcher |
| UX Architect | 3 | UX Requirements Engineer |
| Interaction Designer | 4 | UX Architect |
| UX Writer | cross-phase (4–5) | Interaction Designer |
| Figma-GUI Designer | 5 | Interaction Designer |
| Usability QA | 6 | Figma-GUI Designer |
| Documentation Writer | 7 | Usability QA |

For a quantitative evidence defect raised by UX Requirements Engineer or
Usability QA, target UX Data Analyst rather than the default previous-phase agent.
For a qualitative synthesis defect, target UX Research Synthesizer.
Re-enforce the corrected report's research approval after correction.

---

## Steps

### Step 1: Resolve rejection

Invoke `resolve-approval` for `rejection-decision` and `rejection-status`.
Written mode expects `Rejected`; verbal mode writes `Rejected (verbal)` after
the human decision; automatic mode writes `Rejected (automatic)` for an
unresolved blocker. Do not proceed to routing until Steps 2 through 4 complete.

### Step 2: Require a reason

For written or verbal rejection, prompt the user:

> "Please provide a reason for rejection. This will be shared with the target agent."

- If the user provides an empty string or does not respond with content: re-prompt once.
- If the user still provides no reason on the second prompt: halt and state: *"A rejection reason is required. Please provide at least a brief explanation before the artifact can be returned."*
- Do not accept whitespace-only input as a valid reason.
- For automatic rejection, use the unresolved blocker as the non-empty reason.
  Stop if no concrete blocker can be recorded.

### Step 3: Confirm or override the target agent

Display the default target from the routing table:

> "Default routing target: **TARS-UX | \<DefaultAgent\>**.

> Override? Enter an agent name, or press Enter to accept the default."

- If the user accepts the default (or enters nothing): use the default target.
- If the user enters an agent name: use that agent as the target. Display available agents if the user is uncertain:
  - UX Desk Researcher, UX Data Analyst, UX Research Synthesizer, UX Requirements Engineer, UX Architect, Interaction Designer, UX Writer, Figma-GUI Designer, Usability QA, Documentation Writer

### Step 4: Handle Phase 0 escalation

If the Feature Brief (Phase 0) is rejected, there is no previous phase to route to.

Display:

> "⚠ No previous phase exists. The Feature Brief was rejected at Phase 0.

> Options:
> 1. Clarify the business context so the UX Requirements Engineer can revise the Feature Brief.
> 2. Discard the feature and close the workflow.
> Please choose."

Wait for user decision. Log the outcome to the rework log (Step 5) and halt workflow until the user acts.

### Step 5: Append to rework log

Append a new row to `docs/tars-ux/state/<feature-name>-rework.md`. Auto-create the file if it does not exist, using the header below.

**Auto-create header (first entry only):**

```markdown
# Rework Log: <Feature Name>

| # | Date | Event | Artifact | From Agent | To Agent | Reason |
|---|---|---|---|---|---|---|
```

**Row to append:**

```
| <n> | <YYYY-MM-DD> | Rejected | `<artifact-path>` | TARS-UX \| <RejectingAgent> | TARS-UX \| <TargetAgent> | <reason> |
```

Where `<n>` is the next sequential row number.

### Step 6: Inject Rework Context Block

At the start of the target agent's turn, inject the following block before any other content:

```
> **Rework pass** — this artifact was rejected.
> **Reason:** <rejection reason>
> **Rejected by:** TARS-UX | <RejectingAgent>
> **Iteration:** <n>
> **Rework log:** `docs/tars-ux/state/<feature-name>-rework.md`
```

### Step 7: Resume workflow at the target agent

Invoke the target agent's phase entry protocol **with full gate enforcement**:
1. The target agent must re-check all Draft Gate conditions on prerequisite documents (status, existence, etc.) before proceeding.
2. The target agent must resolve the Phase Entry Gate through the active preset,
   even if it was previously resolved. Rework context does not exempt the gate.
3. All other agent rules apply without exception.

All gate rules apply on the rework pass without exception — Draft Gates and Phase Entry Gates are **not skipped** because this is a rework iteration.

### Step 8: Update document Status and Rejection History

Write status according to the resolved mode:

```text
written   -> Rejected
verbal    -> Rejected (verbal)
automatic -> Rejected (automatic)
```

For written mode, tell the user:

> "The artifact has been routed to **TARS-UX | \<TargetAgent\>** for rework.

> Before the rework begins, please update TWO fields in the document:
>

> 1. **Update Status field** to `Rejected`:
> ```
> **Status:** Rejected
> ```
>

> 2. **Add a row to the Rejection History table** in the document (located in the Rejection History section after the frontmatter):
> ```
> | <iteration-number> | TARS-UX \| <RejectingAgent> | YYYY-MM-DD | <rejection reason> | `docs/tars-ux/state/<feature-name>-rework.md` |
> ```
> Replace placeholders with actual values:
>    - `<iteration-number>`: The current row count in the Rejection History table + 1
>    - `<RejectingAgent>`: The agent that rejected the document (e.g., UX Requirements Engineer, UX Architect, Usability QA)
>    - `YYYY-MM-DD`: Today's date
>    - `<rejection reason>`: The reason you provided in Step 2
>    - `<feature-name>`: The actual feature name (kebab-case)
>

> When the rework is complete and re-submitted, you will update Status back to `Approved`."

For verbal or automatic mode, TARS-UX updates the status and Rejection History.
The rework log remains authoritative in every mode.

---

## Guardrails

- A rejection reason is mandatory. Empty reasons are not accepted.
- **All gate rules must be re-enforced on EVERY rework pass.** Re-resolve Draft
  and Phase Entry Gates through the active preset; never reuse a prior result.
- Phase 0 rejection has no default routing target — it always escalates to the user.
- The rework log is a permanent audit artifact; entries must never be deleted or overwritten.
