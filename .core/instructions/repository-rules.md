---
applyTo: "**"
---

# Repository Rules

These rules govern all AI-assisted development in this repository.

---

## 0. Response Economy (Token Saver)

- Default to the shortest useful response.
- Use terse, decision-ready outputs.
- Keep gate messages to one line when possible.
- Do not repeat user-provided context.
- Expand only when the user explicitly asks.
- Default user-facing response length: 1-5 short lines.
- Every TARS-UX user-facing message ends with a compact token footer: `T:<n>` (approximate tokens for that message).
- Enforce route-level output caps from routing/budget config; compress by default and expand only on user request.
- For deterministic meta replies, use fixed minimal templates instead of additional reasoning/tool steps.

---

## 1. Understand Before Modifying

- Read relevant files before modifying them.
- For repository structure discovery, prefer `.core/registry/knowledge-map.md` before broader catalog reads; it is navigational only and never replaces canonical instructions or gate sources.
- Trace dependencies before changing shared components.
- If implementation intent is unclear, ask one focused clarification.
- Verify runtime effect after changes; build success alone is insufficient.

## 2. Minimal Changes

- Make only changes required for the request.
- Do not refactor unrelated code.
- Do not rename/reorganize unless explicitly requested.
- If scope expands, stop and confirm with the user.

## 3. Reuse Existing Patterns

- Prefer existing patterns, utilities, and architecture.
- Follow established naming and structure.
- Do not invent conventions when examples already exist.

## 4. No Unnecessary Architecture Changes

- Do not add new frameworks/libraries without explicit approval.
- Do not change project structure unless required by scope.
- Propose structural changes separately.

## 5. Enterprise-Grade Discipline

- Prioritize reliability, traceability, and maintainability.
- Keep changes reviewable and auditable.
- Avoid cleverness that increases long-term cost.

## 5a. Documentation Architecture

- `.core/` is canonical source of agent logic, skills, instructions, prompts.
- `.github/` and `.claude/` are platform adapters.
- In `centralized` docs mode, docs are stored in this repository's `docs/`.
- System Reconstruction Reports document evidence-backed as-built findings under `docs/tars-ux/review/`; they do not replace Feature Briefs, UX Requirements packages, UX Architecture documents, ADRs, or Usability QA release gates.
- Reconstructed product intent must enter the normal TARS-UX Draft Gate workflow. Existing implementation is evidence of behavior, never automatic approval of intent.
- Never place documentation artifacts inside `.core/` or `.github/`.

### Versioned Documentation Updates — All Agents

- Any agent may update existing documentation or its requested FigJam companion
  when necessary for its authorized task; Documentation Writer is not the sole editor.
  This does not transfer ownership of product/design decisions or bypass phase gates.
- Read the current document and affected board nodes first. Confirm target/edit scope,
  access, authoritative source and responsible artifact owner; preserve unrelated work.
- Before mutation, preserve a recoverable prior revision (existing Git commit/history,
  authorized snapshot, or verified recoverable board version/duplicate section).
  Uncommitted text and live board changes need a snapshot if history does not cover them.
  Never assume autosave provides recoverability or create a commit without authorization.
- Record a revision ID, previous revision/reference, date, editing agent, reason, changed
  sections/nodes and source evidence. Use existing version conventions; otherwise use
  sequential `r1`, `r2`, etc. Content changes create a new revision; formatting-only
  updates still record their scope. Do not claim a revision exists before verifying it.
- Re-read immediately before writing to detect concurrent edits. If the base changed,
  reconcile non-conflicting changes; stop and ask on conflicts, never overwrite silently.
- New/changed approval-bearing content is Draft (ADRs follow their Proposed lifecycle).
  Preserve earlier approved versions and decisions; approval belongs to the reviewed
  revision, not the filename. Resolve the artifact's owning gate for the new revision,
  and identify affected downstream approvals/re-verification.
  An editor cannot self-approve outside the canonical resolver; only an explicitly configured
  automatic gate may record automatic approval after its required checks.
- For MD/FigJam companions, use matching content IDs and revision links, record which
  source is authoritative and synchronize affected content without duplicating whole specs.
  If one surface cannot be updated, disclose divergence and mark synchronization pending;
  do not claim the pair current. Board visuals never replace canonical status checks.
- Use the versioning and FigJam procedures in `write-documentation.md`; applicable
  source, privacy, licensing and write-authorization rules apply to every editing agent.

## 5b. Multi-Repository Ownership

### TARS / TARS-UX Coexistence

- Select exactly one Core per session and keep Core folders separate. Do not
  overlay `.core/`, `AGENTS.md`, `CLAUDE.md` or platform entrypoints from two systems.
- TARS-UX owns `tars-ux-core`, `.tars-ux/`, `tars-ux.gate-policy.yaml` and
  `docs/tars-ux/`. Never load `.tars/` as its configuration fallback or borrow
  another Core's approval state, session cache or project intelligence.
- Host-native project entrypoints from the other Core are not UX instructions.
  Load only explicitly registered, UX-owned or neutral project facts; preserve
  provenance and never merge another Core's instructions or routing.
- Shared product edits require explicit target/scope and concurrency checks.
  Default UX artifacts stay in `docs/tars-ux/`, never a shared root README or
  shared feature filename. Shared non-UX files/boards need explicit ownership
  and coordination; command namespacing does not serialize simultaneous edits.
- Follow `docs/coexistence.md` for migration and host limitations. No plain
  `TARS` compatibility alias; old artifacts require reviewed migration.

- TARS-UX Core Intelligence (TCI) lives in `.core/` and owns reusable agents, skills, prompts, workflow, global gates, routing, schemas, and templates.
- TARS-UX Project Intelligence (TPI) lives in a project-local `.tars-ux/` folder and owns project identity, project-specific instructions, and project knowledge.
- Local deployment registries live under `.core/deployment/<deployment-id>/` and are gitignored by default.
- Deployment registries bind selected TCI to registered projects; they do not copy policy, merge project instructions, or create portfolio intelligence.
- TPI may configure Draft Gate and Phase Entry Gate approval modes only through
   a schema-valid `.tars-ux/config/approval.config.json`. It cannot remove gates,
   phases, required evidence, SCP authorization, selected-Core identity, or
   global safety rules. Other TPI constraints may only make behavior stricter.
- Read-only registrations must never create target identity, TPI files, docs, git state, or generated artifacts.

## 5c. Multi-Repository Write Targeting

- When more than one active writable project exists in the registry, chat-driven mutating requests must include `[workspace:<project-id-or-alias>]` or an explicit target before writes begin..
- Mutating requests include source edits, documentation writes, test writes, generated state writes, TPI initialization, deployment writes, and all git writes.
- Invoke `.core/skills/shared/resolve-repository-context.md` before repository-sensitive writes in registry mode.
- Stop before writes when the selected project is read-only, disabled, missing, ambiguous, or not write-authorized.
- Group-scoped operations are read-only in v1 unless explicitly split into per-project write requests.

## 6. Workflow Compliance

- Follow `.core/instructions/workflow.md`.
- Never bypass Draft Gates or Phase Entry Gates.
- Never compress phases in one response.
- Testing and documentation are mandatory.

## 7. Safety-Aware Development

- Apply active domain safety rules when domain config sets a domain key.
- If `domain: none`, apply OWASP secure development practices.
- Flag safety-relevant changes explicitly and require user review.

## 7a. Third-Party Licensing Intake Gate

- Read `.core/instructions/third-party-licensing-governance.md` before TARS-UX introduces third-party software or assets.
- Invoke `.core/skills/operational/third-party-license-intake.md` before acquisition or project mutation.
- Include dependencies, tools, snippets, binaries, containers, fonts, data, media, models, templates, assets, and generated output.
- Stop on missing evidence, ambiguity, denial, or unapproved review.
- Retain license and notice evidence during the same work increment.
- Before TARS-UX-controlled release, read `.core/../docs/tars-ux/state/audit-log.md`, third-party licensing intake evidence, and known quarantine state.
- Do not apply release review to ordinary development-branch synchronization.

## 8. Domain Awareness

- Read `.core/configs/domain-config.md`.
- Use domain-correct terminology when domain is active.
- Do not hardcode domain-specific terms in system files.

## 9. Sibling Repository Usage

- Never inspect sibling repositories without explicit user approval.
- Use sibling code as pattern reference only.
- Registered repository status and context checks do not authorize broad sibling inspection beyond the registered host roots and declared entrypoints.

## 10. Local Development Environment

- Verify working directory before build/test/run commands.
- Ensure unique ports when running multiple frontend apps.
- Derive script root from `$PSScriptRoot`; avoid machine-specific absolute paths.
- Do not let an editor auto-formatter rewrite `.core/configs/tars-config.yaml`. Several validation/test tools parse this file with lightweight regex-based extraction rather than a full YAML parser; reformatting flow-style lists (`[a, b]`) to block-style (`- a\n- b`) or stripping quotes from version-like scalars (e.g. `systemVersion: "3.10.2"` → `systemVersion: 3.10.2`) can silently break those checks even though the YAML remains semantically valid. If this file shows an unexpected diff with only whitespace/quote-style changes, verify with `tools/validate-system-health.ps1` before accepting it.

## 10a. MCP Server Startup

- MCP servers do **not** auto-start. VS Code spawns the server process only when a tool from that server is first invoked in a session.
- If an MCP tool call fails or tools from an MCP server are unavailable, instruct the user: *"Start the `<server-name>` MCP server via `MCP: List Servers` in the Command Palette, then retry."*
- Do not assume an MCP server is running at the start of any agent session.

## 12. Skill Design Choices

### Lightweight Skill Pattern

When creating teaching, coaching, or demo skills intended for non-delivery use:

- Use "-lite" suffix in the skill name to clearly distinguish lightweight variants from full or delivery-focused skills.
- Store lightweight skills in `.core/skills/shared/` so any agent can use them.
- Each lightweight skill owns one clear responsibility: coaching, exercise generation, feedback rubrics, learning paths, or agent selection guidance.
- Use this structure:
  - **Purpose** (1-2 lines): clear, one-sentence intent.
  - **Steps** (5-10 bullet points or numbered steps): the procedure.
  - **Output Rules** (3-5 bullet points): token/format constraints.
  - **Optional: Interaction Model:** if the skill defines user interaction patterns.
- Both `.md` and `.yaml` metadata files are required. Without both, the skill does not register.
- Metadata YAML must include: `owner`, `status`, `breakingChange`, and `lastModified`.

## 13. Standalone Agent Structure

Standalone agents (e.g., the TARS-UX Learning Coach) participate in TARS-UX but do **not** run delivery workflows and do **not** modify files. Follow `.core/../docs/patterns/standalone-agent-refinement-pattern.md` for required sections, prohibited sections, YAML metadata requirements, and the authoring checklist. Reference: `.core/agents/learning.agent.md`. Save every new standalone agent as `Status: Draft`.

---

## 11. Git Submodule Safety

- Do not modify submodule content unintentionally.
- If submodule changes are not intended, restore from within submodule.

## 12. Git File Operations on Windows

- Treat file-lock and copy behavior carefully (especially binaries).
- Verify destination timestamps after binary copy operations.

---

## 14. Structured Learning Design

When creating learning/coaching agents or curricula, follow `.core/../docs/patterns/structured-learning-design-pattern.md`. Use 2–4 curriculum paths with measurable objectives and rubric-based success metrics. Score exercises on a fixed 10-point rubric. Track confidence scores per session. Include 10-minute quick-win sessions and explicit continuation/pathfinding. Use a single centralized curriculum file that agents reference (never duplicate). Reference: `.core/agents/learning.agent.md`. Related: § 13.

---

## 16. Coaching UX Design

Coaching UX governs the moment-to-moment interaction feel of learning agents. Follow `.core/../docs/patterns/coaching-ux-pattern.md`. Set acceptance threshold at ≥ 7/10 (one gap at a time, never re-ask). Use brief varied affirmations with one additive tip per response (≤ 80 tokens). Include a forward-facing one-line engagement hook on every response. Apply alongside § 14. Related: § 13, § 17.

---

## 17. Motivational Onboarding UX

Governs three session-boundary moments: first impression, milestone completion, and re-entry. Follow `.core/../docs/patterns/coaching-ux-pattern.md` § 5 for value-first first-run welcome, lesson/path milestone celebrations, and re-entry hook rotation. Apply alongside § 16.

---

## 15. Reference Artifacts

Reference artifacts are static, versioned resources stored in `.core/registry/` that provide guidance, curricula, or reference data for agents and users. They are **not** executable prompts or delivery files; they are **consulted** by agents and referenced from entrypoints.

### Artifact Lifecycle

1. **Creation**
   - Name the artifact clearly using kebab-case: category-name.md. Store in `.core/registry/` (e.g., `.core/registry/learning-curriculum.md`).
   - Store in `.core/registry/`
   - Include YAML frontmatter: `Status: Draft`, `Date`, `LastValidated`, `MaintenanceOwner`
   - Add a "Maintenance Protocol" section documenting validation, review cadence, and versioning rules
   - Link the artifact in `.core/registry/knowledge-map.md` canonical sources

2. **Registration**
   - Add one-line entry to knowledge-map.md under "Canonical Sources"
   - Link in help prompt if end-users need to discover it (via entrypoint references, not buried in CLI)
   - Add validation check to `tools/validate-system-health.ps1` if artifact is critical (file existence + optional format checks)

3. **Cross-References**
   - Agents that use the artifact must reference it explicitly (never duplicate content)
   - Platform entrypoints (help, init-prompts) may link to artifact if discoverable by users
   - Version mirrors across platforms must reference the same artifact version

4. **Maintenance & Versioning**
   - Track last-validated date in artifact metadata
   - Document review cadence (e.g., annual, per-agent-addition, quarterly)
   - Breaking changes (structure, path, major content removal) must increment related agent version and update CHANGELOG.md
   - Minor updates (content refinement, exercise additions) do not require version bump

5. **Validation**
   - File existence check is mandatory for system health pass (if artifact is critical)
   - Optional: format validation (YAML frontmatter present, required sections exist)
   - Time-based triggers: flag for review if last-validated is >1 year old

### Reference Artifacts in Scope (v4.2.1)

- `.core/registry/learning-curriculum.md` — Structured learning paths for the TARS-UX Learning Coach; validated per section Maintenance Protocol

### Future Reference Artifacts

When adding a 2nd reference artifact (e.g., reference-tooling.md, agent-capability-matrix.md):
- Create `.core/registry/reference-artifacts.yaml` to centralize metadata (artifact name, owner, validation rule, review cadence)
- Update `validate-system-health.ps1` to check all entries in `reference-artifacts.yaml`
- Update knowledge-map.md to reference the registry

---

## What Agents Must Not Do

- Must not modify files without reading current content first.
- Must not bypass gates under urgency pressure.
- Must not skip testing/documentation.
- Must not access sibling repos without explicit approval.
- Must not hardcode project-specific secrets, endpoints, or deploy paths in instructions.
