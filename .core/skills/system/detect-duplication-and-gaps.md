# Skill: Detect Duplication and Gaps

## Purpose

Find where the same guidance appears in multiple files (duplication) and where needed guidance is entirely absent (gaps), so that the improvement effort targets the highest-value changes with the least disruption to what is already working.

---

## When to Use

Use this skill **instead of (or in addition to)** `review-ai-system` in these specific situations:
- A specific concern about content overlap between two or more files has been raised.
- A large batch of changes was applied and cross-file consistency needs to be verified.
- Two agents or skills appear to cover overlapping responsibilities and a resolution is needed.
- The `review-ai-system` audit flags a duplication or gap concern but does not resolve it in detail.

Do **not** use this skill as a substitute for `review-ai-system`. Use `review-ai-system` for full structural health checks; use this skill for targeted overlap and gap analysis.

---

## Part 1 — Duplication Check

Duplication wastes space, creates drift when files are updated independently, and causes confusion when copies diverge. Work through each pattern below.

### Pattern A — Agent ↔ Instruction duplication

A rule is stated in both an agent file and an instruction file.

**How to find it:** Read each agent's Rules section. For every rule, check whether an equivalent rule already exists in `.core/instructions/repository-rules.md` or `.core/instructions/coding-guidelines.md`.

**Resolution:** Keep the rule in the instruction file only. In the agent file, replace the duplicated rule with a reference: _"See `instructions/coding-guidelines.md` — [rule name]."_

### Pattern B — Agent ↔ Agent overlap

Two agents share a responsibility without a clear boundary between them.

**How to find it:** List the Responsibilities section of every agent side by side. Identify any responsibility that appears in two agents without a boundary condition.

**Resolution:** Define the exact handoff point. State in agent A: "your scope ends at X." State in agent B: "you begin from X." Both agents must name the boundary explicitly.

### Pattern C — Skill ↔ Skill overlap

Two skills cover the same procedure or share more than 50% of their content.

**How to find it:** Compare skill Purpose statements. If two purposes are nearly identical, read both files in full.

**Resolution:** If content overlap exceeds 50%, merge into the file whose name better represents the combined scope. Update `invokedBy` fields and all agent Workflow references accordingly.

### Pattern D — Prompt ↔ Prompt overlap

Multiple prompt files share near-identical preambles or instructions.

**How to find it:** Read each prompt file. Identify lines or paragraphs that appear in two or more prompt files with no meaningful variation.

**Resolution:** Extract the shared content into the relevant agent description or instruction file. Reduce each prompt to its minimal unique entry point.

### Pattern E — Duplicate rule numbering within an agent file

The same number appears twice in a Rules section (e.g., two items both labeled "11."). A variant is a numbered rule that appears in the `## Rules` section AND again in another section (e.g., inside `## CLI Mode Adaptations` or `## Expected Output`).

**How to find it:** Read the Rules section of every agent file. Verify that rule numbers form a contiguous sequence with no repeats. Also scan the full file for any `^\d+\. **` patterns — a rule number appearing outside the `## Rules` section indicates it was added to the wrong location (e.g., during a fork merge).

**Resolution:** Renumber to restore the correct sequence. Confirm no references in the agent body use the old number. If a rule appears both in `## Rules` and in another section, remove the copy outside `## Rules` — the canonical location is always the numbered Rules list.

---

## Part 2 — Gap Check

Gaps are procedures that agents are expected to follow but that are not documented anywhere in the skill library.

### How to identify gaps

1. Read each agent's Rules section. Find any rule that says "use this procedure," "follow this sequence," or "load this skill" — then verify the referenced skill file exists.
2. Read the Workflow Phases table in `copilot-instructions.md`. For each phase, confirm a skill file exists that covers the core activity.
3. Check agent Workflow sections for references to skills that are not in `.core/skills/`.
4. Count all `.md` files in `.core/prompts/`. Verify each one appears in **both** the `## Prompts` section of `copilot-instructions.md` AND the `## Prompts Reference` section of `README.md`. Prompt files added to disk without updating registration files are a recurring gap.
5. For each prompt file found in step 4, verify it also has a corresponding wrapper in `.claude/commands/`. A prompt without a Claude Code wrapper means the command is unavailable to Claude Code users. Flag as Medium severity.
6. Count all `.md` files in `.claude/commands/`. Verify each wrapper references a prompt that actually exists in `.core/prompts/`. A wrapper pointing to a non-existent prompt is a broken command. Flag as High severity.
7. Ask: are there recurring failure patterns described in instruction files that do not have a corresponding debug skill?
8. **Document storage convention cross-file consistency.** Verify that all artifact locations (`docs/tars-ux/briefs/`, `docs/tars-ux/ux/research/`, `docs/tars-ux/ux/requirements/`, `docs/tars-ux/ux/architecture/`, `docs/tars-ux/ux/interaction/`, `docs/tars-ux/ux/gui/`, `docs/tars-ux/ux/content/`, `docs/tars-ux/ux/validation/`, `docs/tars-ux/features/`, `docs/tars-ux/adr/`, `docs/tars-ux/state/`, `docs/prompts/`) are listed consistently across the three canonical storage convention tables: `copilot-instructions.md` § Document Storage Convention, `instructions/workflow.md` § Document Storage Convention, and `instructions/repository-rules.md` § Document Storage. An artifact location present in one file but absent from another is a silent inconsistency — agents that check only one of these files will not know about the missing location. Also verify that the **Multi-repository rule** (the rule anchoring `docs/` to the TARS-UX repo root when working with multiple repositories) is present in all three canonical tables. If the rule is present in one or two but absent from another, flag as Medium severity.
9. **Gate stop/yield completeness.** Scan every file that defines a Phase Entry Gate or compact gate format — including `TARS-UX-CLI.md`, inline prompt templates, and any skill file with an explicit gate step. For each gate definition found, verify it contains **both**: (1) the question to ask, and (2) an explicit instruction to stop and yield after asking. A gate that describes the prompt but omits the halt instruction is incomplete — the LLM will continue generating phase output in the same turn, bypassing the gate. Flag as Medium severity.
10. **Role-switch/gate protocol unification.** In every file that defines a sequential multi-agent workflow (e.g., `TARS-UX-CLI.md`, `copilot-instructions.md` CLI section), check whether the step that transitions from one agent to the next **embeds gate enforcement inline** — specifically: Draft Gate check → Phase Entry Gate question → STOP/YIELD → wait for explicit reply → only then proceed. A file where the role-switch protocol (e.g., numbered step: "announce completion and proceed to next agent") and the gate protocol (e.g., separate section: "ask gate question, stop") exist in independent sections has a structural conflict — the LLM follows the numbered transition step's continuation instruction and treats the gate section as optional context, not a required checkpoint at each transition. Flag as High severity.
11. **Agent gate rule completeness — policy vs. response-termination.** For every agent file that defines a Phase Entry Gate or Draft Gate rule, verify that each gate rule contains **both**: (1) a policy statement ("I will not hand off until confirmed"), and (2) an explicit response-termination instruction ("End your response here. Wait for the user's next message."). A gate rule that contains only the policy statement is incomplete in CLI unified-agent mode — the LLM reads "do not proceed" as a behavioral declaration while still generating full pipeline output in the same response turn. Response termination must be explicitly commanded, not inferred from the policy. Flag any gate rule missing the response-termination instruction as Medium severity.
12. **Gate pressure-resistance completeness.** For every Phase Entry Gate and Draft Gate rule in every agent file, verify that the rule contains an explicit instruction for handling user pressure after the gate is raised — specifically, a "do not yield" statement with a restatement script (e.g., *"If the user applies pressure to proceed without explicit confirmation (e.g., 'I don't care', 'just go ahead'), do not yield — restate: '...'"*). A policy statement and response-termination instruction are insufficient on their own — when the user responds with "I don't care" or "just go ahead", the LLM may interpret that as confirmation unless explicitly rejected. Every gate must specify the pressure-rejection response. Reference: `usability-qa.agent.md` Rule 0 as the canonical baseline pattern. Flag any gate rule missing this instruction as Medium severity.
13. **Gate ordering — Draft Gate before Phase Entry Gate.** For every agent file and every skill file that contains both a Draft Gate and a Phase Entry Gate, verify that the Draft Gate rule/step is numbered **before** the Phase Entry Gate rule/step. The canonical sequence is: (1) Draft Gate (file-system read), (2) Existing-document scan, (3) Phase Entry Gate. If a Phase Entry Gate is numbered before its corresponding Draft Gate, the LLM will ask permission to proceed before verifying the prerequisite document exists and is approved — effectively bypassing the Draft Gate. Also verify that every Draft Gate rule explicitly says to **open the file from the file system** (not from conversation context). Flag ordering violations as High severity; flag missing file-system read language as Medium severity.

### Gap severity classification

| Severity | Condition |
|---|---|
| **High** | An agent's Rules or Workflow section references a skill file that does not exist |
| **Medium** | A workflow phase has no covering skill; agents are expected to act without guidance |
| **Low** | A useful operational pattern is known but not yet captured in any skill |

---

## Output

Produce a structured findings list:

```
## Duplication Findings

- [File A] + [File B]: [Description of duplicated content]
  → Resolution: keep in [preferred file], remove or reference from [other file]

## Gap Findings

| Severity | Missing skill or instruction | Evidence |
|---|---|---|
| High | [skill name] | [Agent X] Rule N references it but the file does not exist |
| Medium | [skill name] | Phase Y has no covering skill |
| Low | [description] | Pattern observed in session history, not yet documented |
```

Apply only changes confirmed by the user. When removing duplication, always confirm the authoritative location before deleting content from any file.
