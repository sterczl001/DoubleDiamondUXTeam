# Skill: Design Test Plan

## Purpose

Create a risk-based, feature-level usability validation plan that defines what to validate, at what depth, using which methods, and in what order. Prioritizes validation effort proportional to risk — high-risk areas get deep coverage, low-risk areas get lighter coverage.

---

## Inputs

Read before starting:
- Approved UX Requirements Package (acceptance criteria, NFRs)
- Approved UX Architecture (information architecture, navigation, user flows; never reconstruct journeys)
- Interaction Design and GUI Design artifacts (states, transitions, components, tokens)

---

## Steps

### Step 1: Scope Identification

Identify all validatable units from the design:
- Approved user-flow and navigation behaviors
- Screen / surface states and transitions
- Components (interactions, states, error states)
- Content and microcopy
- Cross-cutting concerns (accessibility, authentication-affecting flows, input validation, error handling)
- Safety-critical paths (if an active domain is configured, load `.core/instructions/domain-glossary/<domain>/safety.md` to identify applicable surfaces — flag explicitly; skip if `domain: none`)

### Step 2: Risk Classification

Classify each unit by risk:

| Risk Level | Criteria | Validation Depth |
|---|---|---|
| **P1 — Critical** | Safety-relevant, data loss, accessibility blocker, core flow | Deep coverage of identified states/risks; record remaining uncertainty, never claim exhaustive unknown-edge coverage |
| **P2 — High** | Core feature behavior, acceptance criteria coverage | Primary flow + error states |
| **P3 — Medium** | Supporting features, secondary flows | Primary flow + critical error cases |
| **P4 — Low** | Visual polish, non-critical utilities | Spot check only |

Flag all P1 units explicitly — these require explicit human review of validation coverage.

### Step 3: Validation Type Assignment

For each unit, assign validation types:

| Validation Type | What it covers |
|---|---|
| **Accessibility audit** | Keyboard, focus order, ARIA, contrast, reflow |
| **Design-system conformance check** | Component and token usage against the design system |
| **Heuristic / usability review** | Interaction clarity, error recovery, consistency |
| **Edge-case review** | Boundary, empty, error, and loading states |
| **Manual verification** | Non-automatable paths (hardware, physical state, assistive technology) |
| **Browser / Playwright execution** | Authorized click-through, keyboard, form, navigation, feedback and recovery checks on actual prototypes or working interfaces |
| **Participant research** | Actual authorized user sessions; never simulated participants or invented outcomes |

### Step 4: Coverage Targets

State coverage targets per risk level:
- P1: all states reviewed + accessibility audit passed
- P2: primary flow + error states reviewed
- P3: primary flow + critical error cases reviewed
- P4: spot check — at least one pass

Document non-coverable boundaries explicitly:
```
[NON-COVERABLE] <unit> — Reason: <hardware/external/safety> — Manual verification: <procedure>
```

### Step 5: Validation Execution Order

Prioritize validation execution order:
1. P1 units first — fail fast on critical paths
2. P2 acceptance criteria validation
3. P3 supporting behavior
4. P4 spot checks

### Step 6: Produce Test Plan Document

```markdown
# Usability Validation Plan: [Feature Name]

## Scope
[Surfaces/modalities, target URL/file/node/revision, allowed environment/accounts/data and actions]

## Risk Matrix
| Unit | Risk Level | Validation Types | Coverage Target |
|---|---|---|---|
| ... | P1 | Accessibility audit + Edge-case review | All states reviewed |

## Non-Coverable Boundaries
[List with manual verification procedures]

## Validation Execution Order
1. [Unit] — [validation type] — P1
2. ...

## Entry Criteria
- GUI Design complete and design-system conformance checked (Phase 5-exit)

## Exit Criteria
- All required P1/P2 activities passing; eligible human-accepted residual Major
  risks recorded as failed checks with accepted-risk disposition, not successful tests
- No open Blocker, unresolved Major, or blocking unverified criterion;
  mandatory obligations and safety boundaries cannot be waived
- All non-coverable boundaries documented with manual verification procedures
- Coverage targets met (see Risk Matrix)
```

Save to `docs/tars-ux/ux/validation/test-plan-[feature-name].md` unless specified otherwise.

## Authorized Browser and Playwright Execution

1. Confirm target URL/environment, reviewed artifact revisions, permitted accounts,
   data and side effects. Reuse an authorized open tab or isolated test context;
   avoid touching unrelated tabs/sessions. Prefer fixtures over live personal data.
2. Check actual host browser/Playwright tools and approvals, then app access.
   An adapter without a tools allowlist inherits what the host exposes; this does
   not install tools or grant authentication. If blocked, report the precise cause,
   ask for access or explicitly limited review, and stop. Never bypass sign-in.
3. Use native browser navigation, accessibility snapshots, clicks, typing and
   screenshots first. Use the available Playwright code tool when native actions
   are insufficient; follow its restrictions. If a repository Playwright runner
   is needed, reuse its configuration and commands after inspecting them. Install
   dependencies only after a missing-tool failure or an authorized manifest change.
   Do not add an MCP server or privileged launch settings merely to bypass a block.
4. For each case record ID, requirement, method, preconditions, input, steps and
   expected observable result before execution. Cover core tasks and relevant errors,
   permissions, partial execution, interruption/recovery, long/localized text,
   sparse/missing data, keyboard/focus and responsive boundaries.
5. Locate controls using current snapshots or stable role/label/test-ID selectors.
   Re-read after state changes; avoid guessed coordinates, stale references, fixed
   sleeps and retry loops that mask defects. Assert actual outcomes after actions:
   a successful click is not a passing flow. Follow browser-tool restrictions.
6. Pause for explicit authorization before destructive actions, external sends,
   purchases, production writes, permission changes, or real AI/physical effects
   outside scope. An assertion/read may inspect state; it must not hide mutations.
7. Record expected versus observed results, exact URL/node/build/revision and time,
   privacy-safe screenshots/traces when permitted, errors and reproducible steps.
   Distinguish Figma/prototype transitions from actual application behavior.
   Keep local evidence private; do not capture credentials, tokens or unrelated data.
8. Mark checks passed, failed, or unverified with evidence; skipped, inaccessible
   and inconclusive tests are unverified. Assign severity/owner and blocking status
   from the affected criterion and risk. Re-test corrected approved work and the
   affected adjacent flow; never close a finding solely from the owner's assertion.
9. Clean up only authorized test-created data/resources; preserve existing work.
   Report unsuccessful cleanup explicitly. Recommend real user/assistive-technology
   research where needed without claiming it occurred.

## Coverage, Instability and Evidence Controls

- Confirm browser/version, viewport, locale and user-role combinations from approved
  requirements/project policy. Notify the user of planned coverage and unavailable
  combinations, then execute what is authorized and available. Record each combination's
  actual result; never extrapolate a single browser pass to all targets.
- Run a minimal authorized non-destructive browser/Playwright capability check in the
  actual QA agent context. Parent-chat tools do not prove separately launched agent
  access. Surface launch/model-resolution failures separately from app/tool failures;
  model overrides require authorization, not silent fallback.
- Preserve original failures, diagnostics and every rerun. Set a bounded diagnostic
  rerun plan with rationale; distinguish product, script and environment defects only
  where evidence supports attribution. Mark unresolved intermittent outcomes unverified
  or failed as appropriate and notify the user; never retry-until-green. Repair only
  authorized test-script defects, re-run affected cases and keep the original record.
- Before screenshot/trace capture, confirm governing storage location, access scope,
  retention/deletion policy and owner. Explain unknowns and request missing decisions
  before persistent sensitive capture. Use synthetic data and minimal collection;
  redact only with authorized reliable tools and inspect the resulting evidence.
  Trace files may contain network payloads/secrets; do not assume screenshots alone
  or automatic masking makes them safe. If safe capture is unavailable, record
  sanitized observations and the evidence limitation instead of capturing secrets.
- Track evidence references and lifecycle decisions in the report. Do not upload,
  share, or delete outside authorized scope. Report incomplete redaction/cleanup
  explicitly; never claim retention enforcement when the host cannot enforce it.

## Case Results

| Case / requirement | Target / revision / method | Preconditions / input / steps | Expected | Observed / evidence | Passed / Failed / Unverified | Severity / owner / next action |
|---|---|---|---|---|---|---|

Keep check results separate from finding dispositions (`open`, `resolved` after
re-verification, or eligible human `accepted-risk`). Risk acceptance never rewrites
a failed check as passed and never waives a mandatory obligation or workflow gate.
