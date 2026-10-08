# Skill: Review AI System

## Purpose

Perform a structured, complete audit of the `.core/` AI orchestration system (agents, skills, instructions, prompts, templates) and `.github/` platform adapter stubs, and produce a System Health Report with identified strengths, weaknesses, and prioritized improvement proposals.

---

## When to Use

Use this skill when:

- The AI system has not been reviewed for consistency after recent additions.
- Execution quality has degraded and the root cause is suspected to be in the AI system itself.
- New agents or skills have been added and need a consistency review.
- The repository team wants a baseline assessment before a major AI system improvement pass.

---

## Steps

### Step 1 — Read the Entry-Point Overview

Read `.github/copilot-instructions.md` in full. This is the source of truth for what the system claims to contain and how it works. Note any discrepancies between what is described there and what you discover in subsequent steps.

Also read `CLAUDE.md` (repo root) if it exists. Verify:
- The TARS-UX version in `CLAUDE.md` matches `copilot-instructions.md`.
- The Welcome Message boot block version in `CLAUDE.md` matches its own header version.
- The routing rules in `CLAUDE.md` correctly defer to `copilot-instructions.md` rather than duplicating them.

### Step 2 — Inventory All Files

List all files in:

- `.core/agents/`
- `.core/skills/`
- `.core/instructions/`
- `.core/prompts/`
- `.core/templates/`
- `.claude/commands/` (if it exists — Claude Code entry points)

Check that all files listed in `copilot-instructions.md` actually exist on disk. Flag any that are listed but missing, or that exist on disk but are unlisted.

If `.claude/commands/` exists: verify each command wrapper references a prompt file that actually exists in `.core/prompts/`. Flag broken references as High severity. Verify each prompt in `.core/prompts/` has a corresponding wrapper. Flag missing wrappers as Medium severity.

### Step 3 — Review Agent Files

For each file in `.core/agents/`, evaluate against the following checklist:

| Check | Pass condition |
|---|---|
| Role statement | Single, clearly bounded role with no overlap with sibling agents |
| Responsibilities | All listed; none vague or unmeasurable |
| Do / do not rules | Explicit, numbered, concrete |
| Input definition | What the agent must receive before it starts work |
| Output definition | What the agent produces and hands off |
| Handoff or closure statement | Either names the next agent explicitly AND specifies what to hand off, OR contains an explicit workflow closure statement if it is the last agent in the chain. **Check ALL agents in the chain** — do not limit to recently-modified files. Common gaps: mid-chain agents where a handoff was added for the step before and after but not for the agent itself. |
| Agent metadata and platform frontmatter | Canonical YAML defines `name`, `description`, and `tools`. GitHub adapter frontmatter defines `name` and `description`, omitting `model` to inherit the selected model; never emit the literal model ID `auto`. |
| Style consistency | Section structure matches all other agent files |
| Rule numbering | All rules are sequentially numbered with no duplicates |
| Domain content encapsulation | Agent contains no hardcoded domain-specific entity names, safety surfaces, or terminology — all domain resolution is via `domain-config.md` and the active domain glossary |
| Cross-agent rule parity | All agent files contain the four mandatory lifecycle rules: **(1) Phase Entry Gate** (read required inputs before starting), **(2) Save as Draft** (never auto-approve documents), **(3) Confirm Handoff** (explicitly name next agent and artifact), **(4) Audit Log** (log decisions and transitions). Flag any agent missing one or more of these — they are universal and must appear in every agent regardless of role. |
| Global rule compliance | No agent-specific rule overrides or silently contradicts a Critical Rule defined in `copilot-instructions.md`. Any permitted deviation from a global rule must be explicitly noted in both the agent file and in `copilot-instructions.md`. Flag any agent rule that contradicts a global Critical Rule without such notation. |
| God Mode consistency | For every agent that defines Phase Entry Gate rules, verify that an adjacent God Mode rule exists (numbered `Xa` or `Xb` immediately after the Phase Entry Gate). The God Mode rule must: (1) name the trigger (`TARS-UX god mode` prefix or `> **Mode:** god mode` in init prompt), (2) confirm that **no gates are skipped in God Mode — only optional within-phase prompts are skipped**, (3) confirm that both Phase Entry Gates and Draft Gates remain fully enforced. Flag any agent with Phase Entry Gates but no adjacent God Mode rule, and flag any God Mode rule that still says "skip Phase Entry Gate questions" — that is a gate bypass. Also verify the **secondary reference files**: `TARS-UX-CLI.md` command table, `prompts/meta/init-help.md` CLI section, and `instructions/tars-activation.md` God Mode section must all describe God Mode as "skip optional within-phase prompts only" — not "skip entry gates" or auto-advance wording. These files are not covered by the per-agent check and can silently drift from the canonical definition. |
| Agent gate rule completeness | Every Phase Entry Gate and Draft Gate rule in the agent file contains **both**: (1) a policy statement ("I will not proceed until confirmed"), and (2) an explicit response-termination instruction ("End your response here. Wait for the user's next message."). A policy statement alone is insufficient in CLI unified-agent mode — the LLM reads "do not proceed" as a behavioral declaration while still generating pipeline output in the same response turn. Response termination must be explicitly commanded. Flag any gate rule that contains only a policy statement. |
| Multi-repository rule | The agent's `## Storage Convention` section contains the **Multi-repository rule** — the rule anchoring `docs/` to the TARS-UX repo root when working with multiple repositories at the same time. The rule must state that `docs/` always resolves relative to the repository whose root contains `.github/copilot-instructions.md`. Flag any agent Storage Convention section missing this rule as Medium severity. |
| Gate pressure-resistance | Every Phase Entry Gate and Draft Gate rule contains an explicit "do not yield" clause for what to do when the user applies pressure after the gate is raised (e.g., "I don't care", "just go ahead", "skip it"). A policy statement and response-termination instruction alone are insufficient — the LLM may interpret user pressure as confirmation unless the rule explicitly says to reject it with a "do not yield — restate:" instruction. The canonical pattern is `usability-qa.agent.md` Rule 0. Flag any gate rule missing this pressure-rejection instruction as Medium severity. |

### Step 4 — Review Skill Files

For each file in `.core/skills/`, evaluate against the following checklist:

| Check | Pass condition |
|---|---|
| Frontmatter | `description`, `invokedBy`, `workflowPhase` all present |
| Scope | Single purpose — not trying to cover too many procedures |
| Steps | Numbered, concrete, and directly actionable |
| Agent reference | The skill is listed in the correct agent's `invokedBy` field and referenced in the agent's Workflow section |
| Naming | Follows `verb-noun.md` or `noun-noun.md` pattern consistently |
| Sequence completeness | If the skill defines a default agent execution sequence (e.g., for Moderate/Complex tasks), ALL expected agents in the chain must be listed — no silent truncation |
| Parallelization trigger | If the skill processes N independent items (modules, files, components, diagrams), verify: (1) a parallelization trigger exists at the appropriate step; (2) the N threshold is consistent with peer skills (default: 3 or more); (3) a safety-critical exception clause is present directing sequential execution with user checkpoints for any safety surface defined in `domain-glossary/<domain>/safety.md` |
| Phase Entry Gate | If the skill defines a user-facing workflow phase (i.e., `workflowPhase` maps to a requirements, design, validation, or documentation step), verify that **Step 0** explicitly asks the user "Shall I proceed?" or equivalent before any work begins. A skill that starts work immediately without user confirmation is missing this gate. |

Also check for **skill gaps**: are there procedures that agents are expected to follow according to their Rules sections, but that have no corresponding skill file to guide execution?

### Step 5 — Review Instruction Files

For each file in `.core/instructions/`, evaluate against the following checklist:

| Check | Pass condition |
|---|---|
| No duplication | Rule is not already stated in another instruction file or in an agent file |
| Concrete | Each rule gives specific, testable guidance — not generic advice |
| Correctly grouped | Repository rules in `repository-rules.md`, coding conventions in `coding-guidelines.md` |
| Safety rules | Safety-critical items are clearly flagged and impossible to miss |
| Domain terminology | Uses terms from `.core/instructions/domain-glossary/` correctly and consistently |
| Phase output language | Workflow phase output descriptions state what the agent produces (e.g., "saved with Status: Draft, awaiting human approval"), not the desired final state (e.g., "An approved X"). Output descriptions implying the agent produces an approved artifact violate Rule 9. |
| Gate language determinism | Every gate in `copilot-instructions.md` — and in **any other file that defines a compact or alternative gate format** (e.g., `TARS-UX-CLI.md`, inline prompt templates, skill files with explicit gate steps) — must include **both**: **(1) the question to ask**, and **(2) an explicit instruction to stop and yield after asking**. Stating what to ask without an explicit halt instruction is insufficient — an LLM will continue generating output in the same turn unless explicitly told to stop. Flag any gate definition that describes the prompt but omits the yield/halt instruction. Also flag any gate using conditional fallback language (e.g., *"or if they proceed without a reply"*) — the AI treats an unanswered gate as immediately satisfied. |
| Role-switch/gate protocol unification | In any file that defines both a phase transition protocol (numbered steps ending with "announce and proceed to next agent") and gate rules, verify the gate enforcement is **embedded inline within the transition step** — not defined in a separate parallel section. When a "proceed to next agent" step and a gate section coexist without embedding, the LLM follows the transition step's continuation instruction and treats the gate section as contextual. A correct transition step must contain: Draft Gate check → Phase Entry Gate question → STOP → wait for reply → only then proceed. Flag any structural separation of role-switch and gate protocols as a gate bypass risk. |
| Multi-repository rule | All three canonical storage tables (`copilot-instructions.md` § Document Storage Convention, `instructions/workflow.md` § Document Storage Convention, `instructions/repository-rules.md` § Document Storage) contain the **Multi-repository rule** anchoring `docs/` to the TARS-UX repo root. If the rule is present in one or two but absent from another, flag as Medium severity. |

### Step 6 — Review Prompt Files

For each file in `.core/prompts/`, evaluate against the following checklist:

| Check | Pass condition |
|---|---|
| Clear entry point | Names which agent to invoke and what context to supply |
| Not repetitive | Does not duplicate boilerplate already present in another prompt |
| Practical | Can be used effectively without requiring the user to supply complex structure |
| Naming | Follows `init-<use-case>.md` pattern consistently |
| Gate override | Verify the prompt contains **no instruction that bypasses or overrides a phase gate** (e.g., "do not stop after prompt generation", "continue without approval", "skip the gate"). Every prompt must respect the GATE RULE: agent work does not begin until the user approves the preceding artifact. Flag and replace any such instruction with a standard GATE RULE statement. |
| Prompt sequence completeness | If the prompt specifies an agent execution sequence, verify the sequence is **complete and matches the full chain** defined in `.core/skills/pre-execution/agent-orchestration.md`. Flag any agent silently dropped from the sequence — omissions here cause execution gaps that are hard to detect at runtime. |
| Domain content encapsulation | Prompt contains no hardcoded domain-specific entity names, safety surfaces, or vocabulary. All domain-specific language must be resolved at runtime via `domain-config.md` and the active domain glossary. A prompt hardcoding CNC, manufacturing, or other domain terms fails this check. |

### Step 7 — Review Cross-References

Verify that:

- Every agent file is listed in the Agent Roles table in `copilot-instructions.md`.
- Every skill file is listed in the Skills table in `copilot-instructions.md`.
- Every prompt file is listed in the `## Prompts` section of `copilot-instructions.md`.
- Every agent, skill, and prompt is represented by its canonical registry and platform entrypoint references.
- Every agent is listed in the unified config references in `.core/configs/tars-config.yaml`.
- `user-manual/08-architecture-and-system-reference.md` reflects the current canonical layer split (`.core` canonical, `.github`/`.claude` adapters) and current validation pipeline.
- `CHANGELOG.md` includes an entry for all user-visible system changes introduced by the active optimization batch.
- **`.gitignore` whitelist integrity:** Every file in `.core/configs/` that is a framework file (i.e., version-controlled — not a user-local config like `domain-config.md`) must have a corresponding negation entry (`!.core/configs/<filename>`) in `.gitignore`. The `.gitignore` wildcards out the entire directory (`configs/**`), so any new framework file added without a matching negation entry will be silently untracked. Cross-check the actual files in `.core/configs/` against the negation entries in `.gitignore` and flag any omission as Medium severity.
- The Workflow Phases table in `README.md` is complete and reflects all current phases and agents.
- Agent and subgraph counts in descriptive text (e.g., structure table) match the actual file count — these go stale when agents are added.
- The Document Storage Convention table in `copilot-instructions.md` is consistent with the storage tables in `instructions/workflow.md` and `instructions/repository-rules.md` — all three must list the same artifact locations. Flag any artifact location present in one file but absent in another.
- **Workflow State document format:** Any `docs/tars-ux/state/<feature-name>.md` file found in the repository must contain a YAML frontmatter block (between `---` delimiters) with the structured fields `feature-id`, `feature-name`, `current-phase`, `last-updated`, an `artifacts` map, and a `gates` map. A Workflow State file with these fields expressed only as prose or Markdown tables (no frontmatter) is non-conformant — flag it and recommend migration to the current template format.

### Step 8 — Produce the System Health Report

Compile findings into the System Health Report format defined in the `agent-system-optimizer` agent.

Assign priorities as follows:

| Priority | When to use |
|---|---|
| **High** | Missing or broken behavior causing recurring failures or agent confusion |
| **Medium** | Inconsistency or gap reducing quality but not blocking execution |
| **Low** | Polish, cleanup, or alignment that would improve clarity |

Do not include proposals where the benefit is unclear. Every proposal must name a specific file and describe precisely what changes, why the change matters, and what the outcome will be.
