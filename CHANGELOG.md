# Changelog

## 6.4.0 - 2026-11-02

- Complete the user-facing documentation: README now summarizes design-tool
  selection, SharePoint sources, native-platform conventions, persona walkthrough
  preflight, representation review and screenshot evidence. Practitioner guide
  r14 explains inclusive imagery, before/after evidence, privacy and capture
  limitations, and recovery when an optional design tool is unavailable.
- Let the Figma-GUI Designer design with Figma (default), Open Design or the
  Siemens iX Agent (§ Design Tool Selection). Open Design connects through its
  local `od mcp` server as user-level `tars-ux-open-design`; the iX Agent, which
  exposes no MCP/API, runs through its CLI only after the user approves the exact
  command. Outputs are labeled as non-Figma artifacts or code prototypes, require
  data/model consent, and keep the same accessibility, conformance and QA checks.
  Setup in `mcp-setup.md` § Optional Design Tools; practitioner guide r13. The
  shared `.mcp.json` is unchanged.
- Require a screenshot for every visual review finding (`visual-outputs.md`
  § Finding Screenshots): captured from the actual Figma node or running UI,
  marked, named by finding ID and environment, linked from the finding row, with
  an after screenshot at re-test and privacy-gated storage. Applied to Usability
  QA (rule 19), `review-accessibility` v1.1, `validate-design-system-conformance`
  v1.1, `design-test-plan` cases and the QA report template.
- Add an advisory, non-WCAG Representation Review (R1–R7) for images of people to
  `review-accessibility`, and a Figma-GUI Designer rule constraining and reviewing
  generated imagery of people. Practices paraphrased from the MIT-licensed
  agency-agents Inclusive Visuals Specialist (commit `b37b5bb`); no scores, video
  prompting or unverified community-acceptance claims adopted.
- Add `apply-platform-conventions` (skill 81) for confirmed native or installed
  desktop and mobile targets: per-platform conventions, offline and visible sync
  states, OS permission flows, native assistive technology and platform-matrix
  validation. Wired to Interaction Designer, Figma-GUI Designer and Usability QA;
  `model-ui-states-and-transitions` v1.1 adds sync and permission states.
  UX practices adapted from MIT-licensed agency-agents engineering roles
  (commit `b37b5bb`); signing, packaging, IPC, store and release mechanics stay
  engineering scope.
- Extend `design-test-plan` to v1.1 with an optional persona-based AI walkthrough
  inside Usability QA. Require explicit user-defined urgency, five-second-check
  mode and cultural/nationality relevance before execution; retain source-backed
  persona/task cards, observed-versus-simulated evidence, comparisons and reruns.
  Update the QA report, discovery descriptions and practitioner guide r11.
  Preserve existing gates and checks; keep the code-focused edge-case skill
  restricted to authorized test-script code rather than UX scenarios.
- Document the separately reported Copilot CLI / Figma MCP access blocker and
  [Code Connect issue #5025](https://github.com/github/copilot-cli/issues/5025),
  its affected versions and the HTML fallback in the README, CLI guide and
  practitioner guide r9. The issue does not establish a general Figma MCP outage.
- Add a user-authorized, read-only OneDrive-synced SharePoint source workflow for
  Desk Research. Scope reads to the selected local folder, verify file contents,
  preserve original SharePoint provenance, and distinguish SharePoint Embedded
  development tooling from ordinary SharePoint document-library access. No
  Work IQ or SharePoint MCP server is installed or configured.
- Wire UX Architect to the Figma access skill and reciprocal dependency registry.
  Whenever Figma/FigJam access or a required operation fails, always offer a local
  HTML alternative alongside access restoration. Require the user's choice and
  output location, preserve unavailable-source and partial-write limitations, and
  verify the HTML preview without claiming canvas publication or original-design QA.
- Add a shared Visual Outputs contract referenced by all 15 agents: six roles
  include relevant visuals by default, seven conditionally, and two exceptionally.
  Preserve role ownership, Draft gates, standalone behavior and data restrictions.
- Require editable source, evidence/revision links, accessible equivalents,
  rendered inspection, and explicit pending/stale states when capabilities or
  synchronization are missing. Canvas publication still requires authorization
  and readback; diagram source alone is not verified visual completion.
- Expand `generate-diagrams` to UX hierarchy, navigation, flows, states and
  interaction views using Mermaid or authorized editable canvas formats.
  Support in-progress Draft sources without inventing behavior, journey maps or
  implementation architecture. Keep the existing skill wiring and agent count.
- Correct the reference catalog's journey/user-flow terminology and diagram
  invoker list; document the visual expectations in README and practitioner guide r8.

## 6.3.3 - 2026-10-21

- Fix Figma work failing when TARS-UX delegated it to a personal agent with an
  invalid model: Figma work is done directly with the exact listed tool names
  and delegated only to `tars-ux-*` or the built-in general-purpose agent; a
  failed delegated launch is not retried.
- Add a Workspace Root Check to `AGENTS.md`: when the Core is only a subfolder
  of the workspace, its agents, hooks and `.mcp.json` are not loaded, so the
  user is told to open the Core folder as the workspace root.
- Practitioner guide: two new troubleshooting rows.

## 6.3.2 - 2026-10-21

- Refresh user documentation: README gains Standalone Tasks and Accessibility
  (WCAG 2.2) sections and a corrected section structure; the UX practitioner
  guide (r7) covers single-agent tasks with suggested next steps, accessibility
  reviews and tools, Figma annotations, and the remote Figma MCP default.
- Add a standalone-task line to `TARS-UX help`.
- Replace references to files that never existed in TARS-UX (`user-manual/`,
  `docs/patterns/`, the activation design note, the gate-regression pack,
  language coding skills, the v2 migration script) with current sources.
- Remove the unused GitHub Actions workflow `tars-registry-validation.yml`; the
  repository is hosted on GitLab and the workflow called a missing script.

## 6.3.1 - 2026-10-21

- Align the Copilot entrypoint critical rules with the UX workflow: replace the
  leftover "testing is mandatory for all code changes" with mandatory usability
  validation for UX changes, and "do not implement before architecture" with no
  GUI design before architecture and interaction approvals.

## 6.3.0 - 2026-10-21

- Add the `annotate-figma-accessibility` skill to the Figma-GUI Designer. It
  designs for WCAG 2.2 from the first frame (contrast, non-color cues, focus
  appearance, target size, reflow, text spacing, labels, consistent navigation)
  and records accessible names, ARIA roles and states, headings, landmarks,
  focus order, keyboard behavior and announcements as native Figma annotations
  in dedicated Accessibility categories, mapped to the A/B/C checklist IDs.
  Usability QA reads these annotations to mark items `Specified`. Skills: 80.
- Standalone tasks now end with `Suggested next steps`: one to three agents with
  the concrete task, reason and input, including creating a missing Feature
  Brief. The agent never starts them; the user decides. Adds a Typical next
  agents table to `standalone-tasks.md`.

## 6.2.1 - 2026-10-21

- Add an itemized Semantics, Names and Navigation Checklist to
  `review-accessibility`, mapped to WCAG 2.2 success criteria: accessible names
  and ARIA labels (A1–A8), roles, states, properties, headings and landmarks
  (B1–B10), and keyboard, focus and navigation (C1–C15). Usability QA gives every
  item a status; designs can only be `Specified`, and runtime results come from
  the browser accessibility tree, keyboard tests and guided screen-reader checks.

## 6.2.0 - 2026-10-21

- Add the UX Research Synthesizer agent (15 agents) with two new skills,
  `prepare-qualitative-insights` and `synthesize-research-insights` (79 skills).
  It synthesizes the primary insights the user collected (interview notes and
  transcripts, workshop and FigJam stickies, usability test notes, open-ended
  survey responses, support tickets, stakeholder interviews) and integrates
  them with Phase 1 desk research and analytics. It anonymizes participants,
  links each insight to source locators, reports breadth as counts in the
  sample, and keeps stakeholder input separate from user evidence.
- In the workflow it runs in Phase 1 after the desk research and analytics
  branches, under the existing `ux-desk-research-approval` gate (no new gate).
  The user may skip it; it also runs standalone via
  `TARS-UX synthesize insights <inputs>` (new `ux-research-synthesis` route).
  It reads FigJam boards the user names and publishes an affinity map only to
  the exact confirmed target.

## 6.1.0 - 2026-10-20

- Restore Phase 0 Feature Brief as the default workflow start, now owned by the
  UX Requirements Engineer (`create-feature-brief`). The agent drafts the brief
  with the user, who owns every business decision; the agent asks instead of
  inventing. Restore the `feature-brief-approval` gate (18 gates, 77 skills).
  The brief is skipped only when the user explicitly asks to and gives a
  concrete task; that work runs as a standalone task. Add the
  `TARS-UX feature brief` command.

## 6.0.0 - 2026-10-20

**Breaking changes**

- Remove the Product Owner agent, the `init-product-owner` prompt, the
  `create-feature-brief` skill and the `feature-brief-approval` gate. Phase 0 no
  longer exists: the workflow starts at Phase 1 (Desk Research) from the user's
  request. A Feature Brief is now an optional user-provided input; agents use it
  when supplied and ask for missing business context instead of inventing it.
  Phases keep their numbers (1–7). Design thinking, problem solving, brainstorming,
  innovation strategy and storytelling move to the UX Architect; domain and market
  research stay with the UX Desk Researcher. First-phase rejections escalate to
  the user. Now 14 agents, 76 skills, 11 prompts and 17 approval gates.

**Other changes**

- Add standalone tasks (`.core/instructions/standalone-tasks.md`): every delivery
  agent can work on its own. A missing upstream input leads to one offer of
  standalone work instead of a refusal. Outputs stay Draft, resolve no phase gate
  and re-enter the workflow through normal gates.
- Accessibility review evaluates against WCAG 2.2 and records the evaluation
  environment (OS, browser, assistive-technology tool versions).
- When MCP tool search returns nothing, agents call listed tools directly.

- Pilot a compact, evidence-first Desk Research review at the start of each brief:
  direct inspected-source links, observations separate from recommendations, local
  visuals or explicit gaps, and priority decisions. Preserve the complete evidence
  and existing approval gates; other agents are unchanged. Ease of source checking
  still needs practitioner validation.
- Desk Research pilot: publish the quick source review to FigJam through the Figma
  MCP tools after asking the user for the exact board and section (or skip). Reuse
  the versioned FigJam companion procedure, read back the board, record the board
  link, node IDs and sync status in the brief, and keep Markdown authoritative.
- Add shared `ensure-figma-mcp-access` skill. Every Figma/FigJam MCP
  agent verifies the needed access without test writes. When access is missing, the
  agent asks once whether to configure the MCP connection (only with explicit
  permission, no secrets, other entries preserved), give short host-specific setup
  steps, or continue without Figma. The user always signs in, and the agent
  re-verifies access before working.

## 5.1.0 - 2026-10-09

- Reduce approval interruptions with one phase-end review bundle for pending
  human-review artifacts, separate per-artifact status recording, automatic
  VS Code opening with direct `Open` links as fallback, and targeted rework
  that preserves approval of unchanged artifacts.
- Set the default to verbal human artifact review and automatic phase entry;
  neither setting auto-approves a product or UX artifact.
- Align agents, workflow skills, shared approval guidance, and prompts with
  active-mode gate handling; update the UX practitioner guide and regression
  coverage.

## 5.0.0 - 2026-10-08

- Require Desk Research reports to separately inventory sources actually
  inspected and preserve per-source outcomes; require verified local images for
  relevant visual examples when licensing, access, and storage permit, with
  explicit reasons for any gaps.
- Breaking: activate only with the explicit `TARS-UX` command prefix; plain
  `TARS` is not a UX alias. Rename host agents, instruction adapters, Claude
  commands and platform hook identifiers into the `tars-ux-*` namespace.
- Separate selected Core identity, project intelligence (`.tars-ux/`),
  Git policy (`tars-ux.gate-policy.yaml`) and artifact paths (`docs/tars-ux/`).
  Existing settings and approval evidence require explicit reviewed migration.
- Add executable Node activation hooks and namespace/coexistence regressions.
  Separate Core folders and sessions are required; upstream TARS hooks are
  not modified or certified by this repository.
- Clarify that TARS-UX is the TARS subproject for UX work, backed by the same
  development team, and document a read-first path for starting with an existing
  product repository.
- Give the five cross-cutting TARS-UX support agents distinct UX-focused
  display names and descriptions while retaining canonical role IDs and paths.

## 4.3.1 - 2026-10-08

- Add an English UX-practitioner onboarding guide with VS Code/Copilot setup,
  a safe first task, human ownership, approval explanations, optional integrations
  and explicit tool/access/validation limitations. Guide remains Draft pending
  review and novice-user validation.
- Refine Maintainer as evidence-linked session knowledge maintenance, distinct
  from System Optimizer audits and explicitly requested external imports.
- Require scoped authorization, source/confidence/limitations, reconciliation
  and retirement of obsolete guidance, recoverable revisions and truthful closure.
- Replace nonexistent infrastructure obligations with affected-surface checks;
  disclose unavailable validation and prevent unrelated baseline-failure repairs.
- Align Maintainer skill metadata, dependency edges and adapter; add regressions.

## 4.3.0 - 2026-10-08

- Resolve cross-agent review conflicts: behavior approval precedes GUI authoring,
  draft writing collaboration remains possible, and early documentation updates
  are distinct from final QA-cleared handoff. Align UX skill/dependency declarations,
  MLP contracts, readiness criteria and traceability risk decisions. Validate all
  documentation paths before mutation, including custom and cached-context branches.
- Add requested editable FigJam documentation companions with one thought per
  sticky, meaningful visuals and authorized images. Govern necessary MD/FigJam
  updates by any agent with recoverable revisions, concurrent-edit checks,
  synchronized references and revision-specific approval. Documentation now
  separates designed/implemented/verified scope and reports actual gate outcomes.
- Require QA to communicate test-matrix gaps, preserve intermittent failures,
  govern screenshot/trace storage/access/retention, and verify browser capabilities
  in its actual agent context rather than relying on parent-chat access.
- Enable Usability QA to use inherited browser/Playwright tools for authorized
  click-through UX tests. Extend the existing test-plan procedure and add a
  validation template with target/revision evidence, multimodal coverage, safe
  side-effect boundaries and explicit unverified outcomes. Separate eligible
  human-accepted residual Major risks from fixed defects and passing checks.
- Expand UX Writer with required Siemens/iX sources, multimodal content, truthful
  execution messaging, localization, critical-message review, and traceable handoffs.
  Add `write-ux-content` and a shared content template; distinguish conformance,
  expert review, and user validation. Current inventory: 15 agents and 76 skills.
- Standardize the visual-design agent as Figma-GUI Designer, with the
  `figma-gui-designer` command, canonical files, adapter, and routing references.
  Update saved agent selections and external references to this identifier.
  GUI artifact paths and approval gate identifiers remain unchanged.
- Require editable Figma designs and annotated handoffs, separate read/write
  access checks, confirmed edit scope and source precedence, realistic content,
  contextual heuristics, accessibility targets, and actual result inspection.
- Add UX Data Analyst and three quantitative UX skills for data quality,
  reproducible analysis, and source-linked reporting.
- Integrate a conditional Phase 1 analytics branch alongside desk research,
  with explicit availability/access/quality outcomes and a research join before
  requirements. Confirmed absence does not block; access/quality failures require
  an explicit decision before reduced coverage.
- Connect analytics findings to PO, research, requirements, architecture,
  interaction, GUI, content, QA, documentation, and orchestration.
- Reuse the research gate independently per report; retain eight numbered
  phases and 18 approval rules. Inventory: 15 agents and 75 skills.
- Earlier changes in this working session refine MLP/product criteria,
  evidence-based requirements, source-linked desk research, HMW/JTBD and
  architecture hypotheses, and modality-aware interaction design.
- Remove literal `model: auto` from GitHub adapters and their generator;
  model inheritance remains subject to host configuration.
