# Skill: Import External Patterns

## Purpose

Analyze external agentic systems (competitor frameworks, alternative AI orchestration systems, public agent definitions) to identify agents, skills, prompts, or patterns that could enhance TARS-UX, and produce a structured comparison analysis with user-approved import recommendations.

---

## When to Use

Use this skill when:

- The user provides a reference to another agentic system or AI orchestration framework and wants to evaluate it for potential integration with TARS-UX.
- A competitor framework has introduced a novel pattern or capability that may improve TARS-UX.
- The user wants to standardize or consolidate multiple agentic systems by importing selected components into TARS-UX.
- A session has identified a workflow gap that may already be solved by an existing external system.

Do not use this skill when:

- The external system is a proprietary or confidential system without explicit permission to analyze.
- The request is about integrating external tools or APIs (not about importing agent/skill patterns).
- The user wants to export TARS-UX patterns to another system (this skill is import-only).

---

## Steps

### Step 0 — Accept the External System Reference

Obtain from the user:

1. **External system identification** — name, version, source URL, documentation link, or file path.
2. **Analysis scope** — what to analyze (all components, agents only, skills only, specific capabilities).
3. **Import intent** — what outcome they expect (comparison only, selective import, full integration).

If the external system is not publicly accessible or requires authentication, ask the user to provide the relevant documentation or exported definitions.

---

### Step 1 — Analyze the External System Structure

Read and analyze the external system's:

- Agent definitions (roles, responsibilities, workflow phases)
- Skill or capability definitions (procedures, steps, when-to-use conditions)
- Prompt templates or entry points
- Workflow phase structure and gate definitions
- Instruction files (rules, guidelines, standards)
- Any metadata or registry files

Document the external system's:
- **Architecture** — how agents are organized and coordinated
- **Scope** — what domains or problem spaces it covers
- **Maturity** — how complete and validated the system appears
- **Compatibility** — structural alignment with TARS-UX (agent-based, skill-driven, phase-gated, etc.)

---

### Step 2 — Map External Components to TARS-UX Taxonomy

For each discovered component in the external system, classify it:

| External Component | TARS-UX Equivalent | Relationship |
|---|---|---|
| [Name] | [TARS-UX agent/skill/prompt, or "—" if gap] | **Identical** / **Overlapping** / **Gap** / **Incompatible** |

**Relationship definitions:**

- **Identical** — functionality and scope are the same; no import needed
- **Overlapping** — partial overlap; may enhance existing TARS-UX component
- **Gap** — external component covers something TARS-UX does not; candidate for import
- **Incompatible** — structural or philosophical mismatch; import would require major TARS-UX rework

---

### Step 3 — Generate Comparison Decision Tree

For each external component, produce a structured comparison:

```
External Component: [Name]
TARS-UX Equivalent: [Name or "—"]
Overlap Analysis: [What overlaps, what differs]
Gap Assessment: [What TARS-UX currently lacks]
Value Proposition: [What importing this would enable]
Integration Effort: [Trivial / Low / Medium / High / Breaking]
Risk Assessment: [Compatibility concerns, breaking changes, maintenance burden]
Recommendation: [Import / Enhance Existing / Reject]
Priority: [High / Medium / Low]
```

Prioritize by value-to-effort ratio:
- **High priority** — fills a critical gap, low integration effort
- **Medium priority** — useful enhancement, moderate effort or niche use case
- **Low priority** — marginal value, high effort, or overlaps existing capability

---

### Step 4 — Create Import Manifest

Using the Import Manifest Template (see `.core/templates/templates.md`), create a structured document at:

```
docs/tars-ux/state/import-manifest-<YYYYMMDD-HHMMSS>.md
```

The manifest must contain:

1. **Source System Analysis** — name, version, architecture summary
2. **Discovered Components** — full inventory with TARS-UX mapping
3. **Decision Tree** — comparison matrix with recommendations
4. **Recommended Imports** — ordered list with priority and justification
5. **Risk Assessment** — breaking changes, integration complexity, ongoing maintenance
6. **Import Execution Plan** — ordered steps if approved

**Critical:** Set `Status: Draft` in the manifest frontmatter.

---

### Step 5 — Import Gate (Mandatory Stop)

After creating the import manifest, **stop immediately** and display:

```
Import manifest created at docs/tars-ux/state/import-manifest-<timestamp>.md
Status: Draft

Please review the comparison analysis and recommended imports.
If you approve, update the Status field to "Approved" and confirm here.
I cannot proceed with imports until you do this (TARS-UX Knowledge Maintainer Rule 7, Critical Rule 9).
```

**Do not proceed to Step 6 until the user explicitly confirms.**

End your response here. Wait for the user's next message.

---

### Step 6 — Verify Import Approval (Draft Gate Check)

When the user confirms, read the import manifest file from disk using the file system.

Check the `Status` field:
- If `Status: Draft` or `Status: Proposed` → stop and restate: *"The import manifest is still Draft. Please update the Status field to 'Approved' in the file before I can proceed."*
- If `Status: Approved` (case-insensitive match) → proceed to Step 7.

Never update the Status field yourself. This is exclusively a human action.

---

### Step 7 — Execute Approved Imports

For each component in the "Recommended Imports" section marked as approved:

1. **If importing a new agent:**
   - Create `.core/agents/<agent-name>.agent.md` following TARS-UX agent file structure
   - Create `.core/agents/<agent-name>.yaml` with required metadata
   - Add the agent to `.core/registry/agents.yaml`
   - Update `.core/instructions/reference.md` agent table
   - Update `copilot-instructions.md` agent count and table
   - Update `tars-activation.md` welcome message agent count

2. **If importing a new skill:**
   - Create `.core/skills/<group>/<skill-name>.md` following TARS-UX skill file structure
   - Create `.core/skills/<group>/<skill-name>.yaml` with required metadata
   - Add the skill to `.core/registry/skills.yaml`
   - Update `.core/instructions/reference.md` skill table
   - Update `copilot-instructions.md` skill count for the affected group
   - Update `tars-activation.md` welcome message total skill count

3. **If importing a new prompt:**
   - Create `.core/prompts/<group>/<prompt-name>.md`
   - Create `.core/prompts/<group>/<prompt-name>.yaml` with required metadata
   - Add the prompt to `.core/registry/prompts.yaml`
   - Update `.core/instructions/reference.md` prompt table
   - If applicable, create a Claude Code command wrapper in `.claude/commands/`

4. **If enhancing an existing component:**
   - Read the existing file
   - Apply minimal, targeted additions
   - Document the source of the enhancement in a comment or ADR

**Execution order:**
- Agents first (establish roles)
- Skills second (establish procedures)
- Prompts third (establish entry points)
- Documentation updates last (reflect new system state)

---

### Step 8 — Run Mandatory Validation

After all imports are complete, run the full validation suite:

1. `tools/validate-system-health.ps1`
2. `tools/validate-registry.ps1`
3. `docs/migration-scripts/v2.0.0/tars-validate-migration.ps1`

If any check fails:
- Fix the underlying issue
- Rerun the failed check
- Do not proceed to Step 9 until all checks are green

---

### Step 9 — Update System Documentation

1. **System versioning** — apply the `system-versioning` skill to bump version and update CHANGELOG
2. **Architecture documentation** — if the import changes TARS-UX structure or capabilities, update `user-manual/08-architecture-and-system-reference.md`
3. **README** — if the import changes key features or skill count, update `README.md`
4. **Audit log** — produce a structured log entry using the `audit-log` skill summarizing what was imported and why

---

### Step 10 — Confirm Completion

Display:

```
Import complete. The following components were successfully imported:
- [list imported agents]
- [list imported skills]
- [list imported prompts]

System validation: ALL GREEN
System version: [new version]
Documentation updated: user-manual/08-architecture-and-system-reference.md, README.md, CHANGELOG.md

Import manifest archived at docs/tars-ux/state/import-manifest-<timestamp>.md
```

---

## Rules

1. **Import Gate is mandatory.** Never proceed with imports without explicit user approval of the manifest. The manifest must be saved with `Status: Draft` and the user must manually update it to `Approved`.
2. **Read the manifest from disk before executing imports.** Do not rely on previous conversation context or memory. Always verify the Status field by reading the file.
3. **Minimal integration.** Import only what is approved. Do not add enhancements or interpretations beyond what the manifest specifies.
4. **Maintain TARS-UX structure.** All imported components must conform to TARS-UX file structure, naming conventions, and metadata requirements.
5. **Validate before closing.** All checks must be green before the import is considered complete.
6. **Document the source.** All imported components must include a comment or metadata field identifying the external system they came from.
7. **Preserve TARS-UX philosophy.** If an external component conflicts with a TARS-UX Critical Rule or design principle, reject it or adapt it to conform. Never compromise TARS-UX integrity to accommodate an import.

---

## Expected Output

- **Import manifest** (Status: Draft initially, manually updated to Approved by user)
- **Comparison decision tree** showing external components mapped to TARS-UX taxonomy
- **Imported agents/skills/prompts** (if approved) conforming to TARS-UX structure
- **Updated registry files** reflecting new components
- **Updated documentation** (CHANGELOG, README, ARCHITECTURE)
- **Validated system** (all checks green)
- **Audit log entry** documenting the import
