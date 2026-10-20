---
applyTo: "**"
---

# Development Workflow

This file defines mandatory phase order and gate behavior for TARS-UX.
All agents must follow these rules on all platforms.

Load `.core/configs/tars-config.yaml` to control prompt budget.
Use the smallest viable profile by default.

---

## Context Strategy (Distillate-Only Default)

- Use distillates as the default and primary cross-phase handoff artifact.
- For repository orientation, prefer `.core/registry/knowledge-map.md` before `.core/instructions/reference.md`; use the map as navigation only.
- Read full artifacts only when information is missing, ambiguous, contested, or required by Draft Gate checks.
- Draft Gate checks must always read the canonical status-bearing file from disk.

---

## Hard Stop Protocol (All Platforms)

By default, one response covers exactly one workflow phase. Resolve every gate
through `.core/skills/shared/resolve-approval.md`. Collect that phase's
status-bearing deliverables and present one `phase-review` bundle at phase end;
do not ask for a separate artifact prompt after each document.

- For `written` or `verbal` approval, render the canonical approval card and
   end the response. One extra final footer line `T:<n>` is allowed.
- After asking a `written` or `verbal` Phase Entry Gate question, end the
   response immediately. Add one final footer line `T:<n>`.
- An `automatic` artifact or phase-entry approval is a resolved gate, not a
   bypass. TARS-UX may continue in the same turn after normal completion checks,
   self-review, correction of resolvable issues, and the canonical status write.
- Human artifact review remains mandatory under the active preset. One bundle
   decision applies to the exact listed revisions only; targeted rejection
   applies to the named artifact, and unchanged approved artifacts are not
   re-submitted after its rework.
- User pressure text does not satisfy any gate.
- God Mode does not change boundaries; it skips optional within-phase prompts only.

## Downstream Transition Rule

After all artifacts in a phase bundle resolve, determine the target phase's
`phase-entry` mode through `resolve-approval` before rendering a completion response.

- For `automatic`, route to the target phase in the same response. The target
   resolves its phase-entry event, then continues its work. Do not emit a
   terminal "Handing off" response.
- For `written` or `verbal`, route to the target phase so it can render the
   canonical Phase Entry Gate. End the response only when that gate requires a
   human action; do not substitute a handoff announcement for the gate.

---

## Phase Gates vs Phase Skips

| Concept | Definition | What satisfies it |
|---|---|---|
| **Phase skip** | Omitting a phase by scope decision. | The configured `phase-skip` approval rule via `propose-phase-skip`. |
| **Phase gate** | Mandatory approval checkpoint between phases. | The active preset's configured gate rule. |
| **Reject routing** | Returning an artifact to a previous agent for rework. | The configured rejection rule plus a mandatory non-empty reason. |

Gate bypass is never allowed. Automatic resolution is not bypass.

---

## Reject Routing

At a phase review, the user may reject a listed artifact. Rejection rules:

1. A non-empty reason is mandatory — empty reasons are not accepted.
2. Default target: the agent of the previous phase (see routing table in `.core/skills/shared/route-reject.md`).
3. The target may be overridden by the user at rejection time.
4. **Re-enforce the configured artifact gate for rework.** Re-review the changed artifact after revision; unchanged artifacts already approved in the bundle retain their approval. Resolve every other applicable phase and safety gate normally.
5. Log every rejection to `.core/../docs/tars-ux/state/<feature-name>-rework.md` (auto-created on first event).
6. Phase 0 (Feature Brief) has no previous phase; rejection escalates to the user to decide.

**Invoking agents:** At phase review, present the canonical bundle card with `Approved` and targeted `Rejected: <exact path> — <reason>` options. On rejection, invoke `.core/skills/shared/route-reject.md` for the named artifact only.

---

## Phase Skip

Any agent may propose skipping to a non-default next agent. Skip rules:

1. The agent proposes and resolves `phase-skip` through the active preset.
2. If any omitted phase is mandatory (UX Architecture Phase 3, Interaction Design Phase 4, Usability QA Phase 6): display a Skip Consequence Warning listing the omitted phases and their risks before confirmation.
3. `written` or `verbal` mode requires its configured human action.
   `automatic` mode records consequences and applies an eligible skip without
   confirmation. Pressure or silence never substitutes for a required action.
4. Log every confirmed skip to `.core/../docs/tars-ux/state/<feature-name>-rework.md`.
5. **A phase skip does not exempt subsequent phases from their own gates.** Run the target phase's full gate sequence without exception.

**Mandatory phases:** 3 (UX Architecture), 4 (Interaction Design), 6 (Usability QA).

**Invoking agents:** When proposing a non-default next agent, invoke `.core/skills/shared/propose-phase-skip.md`.

---

## Workflow Overview

| Phase | Name | Agent | Skill |
|---|---|---|---|
| 0 | Feature Brief | UX Requirements Engineer | `create-feature-brief` |
| 1 | Desk Research | UX Desk Researcher | `plan-ux-desk-research`, `synthesize-ux-research` |
| 1-parallel | Conditional UX Data Analysis | UX Data Analyst | `assess-ux-data-quality`, `analyze-ux-data`, `report-ux-data-findings` |
| 1-synthesis | Research Insight Synthesis (skippable) | UX Research Synthesizer | `prepare-qualitative-insights`, `synthesize-research-insights` |
| 2 | UX Requirements | UX Requirements Engineer | `elicit-ux-requirements`, `define-ux-acceptance-criteria` |
| 3 | UX Architecture | UX Architect | `design-information-architecture`, `model-user-journeys` |
| 4 | Interaction Design | Interaction Designer | `model-ui-states-and-transitions` |
| 5 | GUI Design | Figma-GUI Designer | `apply-design-system-patterns` |
| 5-parallel | Content & Copy | UX Writer | `write-ux-content` (primary), `review-prose` (optional copy-edit) |
| 6 | Usability QA | Usability QA | `review-accessibility`, `validate-design-system-conformance` |
| 7 | Documentation | Documentation Writer | `write-documentation` |

The workflow starts with Phase 0: the UX Requirements Engineer drafts the Feature Brief with the user (`create-feature-brief`). Skip it only when the user explicitly asks to and gives a concrete task; that work runs as a standalone task (`standalone-tasks.md`). UX Writer runs in parallel with Interaction Design and GUI Design (phases 4-5), consuming each artifact as it is drafted and converging before Usability QA.

Draft content collaboration begins after architecture and applicable Phase Entry
approval; final content approval waits for the applicable approved interaction
revision and reconciles GUI placement where relevant. GUI feasibility consultation
may accompany Interaction Design, but Figma authoring of the same scope waits for
interaction approval. Before QA, join all applicable design/content approvals;
approved non-GUI skips do not remove content or mandatory validation.

### Conditional Quantitative Research Contract

Phase 1 always checks whether relevant quantitative data is available. UX Data Analyst is a conditional peer of UX Desk Researcher, not a new numbered phase.
After their Phase Entry gates resolve, independent read-only work may run in parallel; use sequential execution if the host cannot safely parallelize.
Do not duplicate either agent's source collection or write to the same artifact.

The TARS-UX Workflow Coordinator owns the join and records analytics coverage in `docs/tars-ux/state/<feature-name>-research-coverage.md` (resolve `state` with feature name `<feature-name>-research-coverage`).
Record source checks, disposition, limitations, decision owner/date, report path,
and approval state. Do not store raw data there. In standalone analytics work,
the analyst records its own coverage; no unrelated delivery phases start.

| Data disposition | Branch action | Phase 2 behavior |
|---|---|---|
| `ready` | Analyze the usable scope; save report as Draft and resolve its research gate | Wait for the analytics report's approval and other active research branches |
| `unavailable` | Confirm absence with source owner/inventory and record coverage only | No analytics report required; absence alone does not block |
| `not-relevant` | Record why data cannot inform the scoped decision | No analytics report required |
| `blocked-access` | Explain access/tool/authorization gap; request restoration or explicit exclusion | Wait for the user's scope decision; do not relabel as unavailable |
| `blocked-quality` | Explain unsupported questions; request correction or explicit limited/excluded scope | Wait for scope decision; approve any produced partial report normally |
| `pending` | Availability or analysis is unresolved/running | Wait; a slow or failed branch is not an absent branch |

After an explicit exclusion, retain the original blocked disposition plus the
user's decision; do not require a fabricated report. Missing analytics alone
never blocks understanding-based requirements work, but genuine functional
understanding gaps and other phase gates remain binding.

Use the existing `ux-desk-research-approval` rule for **each** research artifact,
including the analytics report, with its own path, revision, and status. Include
all completed Phase 1 reports in one `phase-review` decision; this records
approval separately on each listed report and adds no gate. A targeted rejection
blocks its active branch; route corrections to that report's owner. Do not create a
nineteenth gate or new approval preset. Coverage-only notes are operational state,
not analysis artifacts or bypasses of gates for reports that actually exist.

**Insight synthesis (skippable).** After the desk research and analytics branches reach a Draft report or a coverage disposition, UX Research Synthesizer integrates them with user-collected primary insights in `<feature-name>-insights.md`. It joins the same Phase 1 review bundle and `ux-desk-research-approval` gate. The user may skip it; record `insight synthesis: skipped by user` in the coverage record. A changed input report marks the synthesis stale until it is updated.

Before Phase 2, UX Requirements Engineer reads the coverage record and all active,
approved research artifacts. If coverage is missing, ask the TARS-UX Workflow Coordinator/analyst to
complete the check; do not assume no data. Preserve the absence/exclusion note in requirements. Desk Researcher, Research Synthesizer, Requirements Engineer, Architect, Interaction/Figma-GUI Designers, UX Writer, Usability QA, and Documentation Writer use approved findings with provenance and limitations, never as automatically accepted intent.

---

## Phase Execution Notes

Read `.core/agents/*.agent.md` and `.core/skills/*/*.md` for detailed step-by-step behavior.

For each phase:
1. Confirm entry condition.
2. Execute the mapped skill.
3. Save artifact with `Status: Draft` where applicable.
4. When all expected deliverables for the phase are ready, resolve one phase-end
   review bundle; in a standalone task, the bundle contains one artifact.
5. Resolve Phase Entry for the next phase. The default mode is automatic after
   the human artifact review succeeds; never infer artifact approval.

### Repository Target Check (multi-repository mode)

Before any phase writes source files, tests, documentation, or git state: resolve repository context using `.core/skills/shared/resolve-repository-context.md` when a deployment registry exists.

- Centralized docs mode continues to save workflow artifacts to the selected TARS-UX repository `docs/` tree.
- Distributed docs mode uses `resolve-docs-path`, which performs registry-aware resolution when configured.
- Read-only, disabled, missing, ambiguous, or non-write-authorized projects stop before writes.
- Group-scoped workflow output is read-only in v1 unless split into explicit per-project write requests.
- TPI content can enrich selected project context but cannot satisfy Draft Gates or override TARS-UX Core workflow rules.

---

## Document Storage Convention

All agents may make necessary, authorized versioned updates to existing documents
and requested FigJam companions under Repository Rules § Versioned Documentation
Updates. Ownership and gates remain unchanged; revised content cannot inherit an
earlier revision's approval. FigJam is an optional user-requested companion, not
a replacement for canonical status-bearing files or approval evidence.

Documentation placement is configurable via `.core/configs/docs-location.config.md`.

- `centralized` (default): save to this repository's `docs/` folder.
- `distributed`: co-locate docs with implementation code via `resolve-docs-path`.
- `repository-resolution: registry` (optional): resolve the selected registered project before distributed smart placement.
- `fallback` (optional): controls behavior when registry-aware docs placement cannot select one writable project (`tars`, `current-path`, or `error`).

Default centralized locations:

| Artifact | Location |
|---|---|
| Feature Briefs | `docs/tars-ux/briefs/` |
| Desk Research | `docs/tars-ux/ux/research/` |
| UX Data Analysis | `docs/tars-ux/ux/research/<feature-name>-analytics.md` and permitted companions |
| Insight Synthesis | `docs/tars-ux/ux/research/<feature-name>-insights.md` and permitted companions |
| UX Requirements | `docs/tars-ux/ux/requirements/` |
| UX Architecture | `docs/tars-ux/ux/architecture/` |
| Interaction Design | `docs/tars-ux/ux/interaction/` |
| GUI Design | `docs/tars-ux/ux/gui/` |
| UX Content/Copy | `docs/tars-ux/ux/content/` |
| Usability QA Reports | `docs/tars-ux/ux/validation/` |
| UX Design Documentation | `docs/tars-ux/features/` |
| ADRs | `docs/tars-ux/adr/` |
| Workflow State (optional) | `docs/tars-ux/state/` |
| Saved prompts (optional) | `docs/prompts/` |

### Reconstruction Artifacts

- System Reconstruction Reports save to `.core/../docs/tars-ux/review/<scope>-system-reconstruction.md` in centralized mode or the selected project's `docs/tars-ux/review/` folder in distributed mode.
- Evidence state (`Observed`, `Inferred`, `Unknown`) is not artifact approval. Durable reports are created with `Status: Draft`.
- Candidate outcomes route to the user and candidate requirements route to the UX Requirements Engineer; requirements use the normal UX requirements Draft Gate.
- As-built experience structure remains separate from target-state UX architecture. Target-state changes require the normal approved UX requirements, UX architecture, and design Draft Gate flow.
- Reconstruction coverage does not replace Usability QA's release-oriented `traceability-matrix` decision.

---

## Workflow Rules

- Do not start phase N+1 before phase N is complete and cleared.
- Never begin GUI authoring before architecture (information architecture and approved user flows) and applicable interaction approvals clear.
- Usability validation (accessibility + design-system conformance) is mandatory for all UX changes.
- Documentation is mandatory for feature completion.
- If user asks to skip a phase: acknowledge risk and require explicit confirmation.
- If concerns appear in any phase: raise and resolve before proceeding.
- **Communication must be terse by default.** Keep all user-facing phase messages as short as possible while preserving required gate semantics.
- **Two-Step Response Mode (default):** First message = minimal answer only. Emit expanded reasoning/details only when the user asks (e.g., "details", "expand", "why").
- **User communication length cap (default):** 1-5 short lines unless the user explicitly asks for detail.
- **Mandatory compact token footer:** Every TARS-UX user-facing message must end with one short line in this format: `T:<n>`. `<n>` is an approximate token count for that message.
- **Route output caps are mandatory.** Apply intent-level output caps from routing/budget config. When output exceeds cap, return a compressed response and wait for user to ask for detail.
- **Template-first deterministic responses:** For deterministic meta outputs (gate text, proceed question, status ack), use fixed minimal templates and avoid extra tool calls/reasoning loops.
- **God Mode:** optional within-phase prompts are skipped; all phase gates remain fully enforced.
- **Context Runtime as shared middleware:** When context runtime runs, the TARS-UX Workflow Coordinator and TARS-UX Prompt Specialist compose or refresh the runtime packet before routing. Every downstream agent consumes the packet's policy, retrieval, memory, and tool-output hints instead of recomputing them independently.

### Rollout Strategy for Standalone Agents

When adding a new standalone agent (one that does not participate in delivery phases), follow this pattern to prevent regressions:

1. **Define regression test cases first.** Before or concurrent with implementation, write test cases covering all key boundaries (e.g., routing, no-delivery-execution, no-workflow-attach, quick/reset modes).
2. **Use the centralized regression pack.** Add test cases to `.core/../tools/gate-regression-prompts.md` under a new section using the agent initials: `<AgentInitials>-01`, `<AgentInitials>-02`, etc.
3. **Each test validates one boundary.** Tests should not overlap; each one tests a specific isolation rule or routing behavior.
4. **Tests are independent and rerunnable.** Each test must have no side effects and be executable in any order.
5. **Update validation checks.** After adding regression tests, ensure `tools/validate-system-health.ps1` includes checks for:
   - Agent file presence (`.md` and `.yaml`)
   - Regression test coverage markers in the gate-regression file
   - Correct agent count in the registry
6. **Verify via `validate-registry.ps1` and `validate-system-health.ps1`.** All checks must pass before considering the agent rollout complete.

### Draft Gate (mandatory)

- Save phase artifacts as `Status: Draft`.
- Before next phase, open prerequisite file from disk and read its `Status` field.
- Resolve the gate through `.core/skills/shared/resolve-approval.md`.
- Valid approval statuses are `Approved`, `Approved (verbal)`, and
   `Approved (automatic)`, compared as exact trimmed values without case
   sensitivity. `Accepted` and `Published` are not approval aliases.
- Apply approval strength `git-authoritative > written > verbal > automatic`: a
   gate accepts its configured mode or a stricter status and preserves
   stricter status.
- For `written`, the human updates the artifact to `Approved`.
- For `verbal`, render the canonical review card, wait for explicit approval,
   then TARS-UX writes `Approved (verbal)`.
- For `automatic`, TARS-UX performs normal completion checks and self-review,
   resolves correctable issues, then writes `Approved (automatic)` without
   asking. Surface unresolved blockers and human-owned decisions.
- For `git-authoritative`, `resolve-approval.md` step 9a delegates to
   `.core/skills/shared/verify-authoritative-approval.md` unchanged and fails
   closed with `GIT_POLICY_DISABLED_FOR_PRESET` when the underlying git-gate
   policy resolves disabled — see `.core/instructions/approval-governance.md`.
- Every approval request uses `.core/templates/approval-review-message.md`.

### Phase Entry Gate (mandatory)

- Resolve `phase-entry` only after the artifact gate clears.
- `written` and `verbal` modes require their configured human action, end the
   response after asking, and wait for a separate response.
- `automatic` mode records the resolved transition and may continue in the same
   turn without a confirmation prompt.
- Artifact approval never also satisfies Phase Entry approval.

### Additional gate protections

- Existing-document scan: before creating new brief/requirements/design files, check for matching existing artifact and ask update vs start-fresh.
- **Phase Token Summary — opt-in only:** Detailed token breakdowns are opt-in (`TARS-UX token usage`). The mandatory `T:<n>` footer still applies to every TARS-UX message.
- **Session Context Handoff — domain and docs-mode caching:** emit `<!-- TARS-UX-SESSION-CONTEXT -->` once, then reuse cached values instead of reloading the same context skills.
