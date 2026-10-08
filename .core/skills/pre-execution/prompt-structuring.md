# Skill: Prompt Structuring

## Purpose

Transform the output of `prompt-analysis` into a precise, optimized execution prompt. The prompt must be clear enough that any agent can execute it without further clarification, and concise enough to avoid unnecessary token overhead.

---

## When to Use

Use this skill when:
- A `prompt-analysis` output is available and complete.
- All critical ambiguities have been resolved (or noted as open questions for the first agent).
- The selected agents and execution sequence have been determined by `agent-orchestration`.

Do not use this skill when:
- The analysis is incomplete or critical information is still missing.

---

## Steps

### 1. Write the task summary

Write 1–2 sentences that describe the task precisely. Use domain terms from the analysis.

Rules for the summary:
- State what must be achieved, not how.
- Use the domain concept names identified in the analysis.
- Do not repeat the raw user request verbatim — rephrase it in clear, professional language.

### 2. List the selected agents in execution order

Take the sequence produced by `agent-orchestration`. State it clearly.

Example: `ux-requirements-engineer → ux-architect → interaction-designer → figma-gui-designer → usability-qa`

### 3. Build the execution sequence table

For each agent in the sequence, create one row:

| Phase | Agent | Skill to load | Goal |
|---|---|---|---|
| 1 | ux-requirements-engineer | `elicit-ux-requirements`, `define-ux-acceptance-criteria` | Clarify requirements and produce an approved UX requirements package |
| 2 | ux-architect | `design-information-architecture`, `resolve-design-system-context` | Produce an approved UX architecture and design-system alignment |
| 3 | interaction-designer | `model-user-journeys`, `model-ui-states-and-transitions` | Produce approved interaction flows and state models |
| 4 | figma-gui-designer | `apply-design-system-patterns` | Produce approved high-fidelity UI designs |
| 5 | usability-qa | `review-accessibility`, `validate-design-system-conformance` | Validate usability, accessibility, and design-system conformance |

Adjust rows based on the actual selected agents. Include only the phases that are relevant.

### 4. List instruction files to load

Based on the affected layers and domain concepts, list the instruction and glossary files that the first executing agent must read before starting:

- Always include `coding-guidelines.md` and `repository-rules.md` for any implementation task.
- Include the relevant section of `domain-glossary/` for each domain concept involved.
- Include `workflow.md` for multi-phase tasks.
- Omit files that are clearly irrelevant to the task.

### 5. Write the constraints section

List what must NOT be done. Include:

- Scope limits stated or implied by the user.
- Sibling folder access rule: never inspect sibling folders without explicit user approval — see Critical Rule 6 in `copilot-instructions.md`. Sibling folder naming conventions are platform-specific and defined in `.core/configs/<platform>.config.md`.
- Safety flags: if the active domain has safety-critical surfaces (check `.core/instructions/domain-glossary/<domain>/safety.md`) and the task touches those surfaces, flag it explicitly with: _"This task is potentially safety-relevant. Explicit user review is required before any change is submitted."_ Skip if `domain: none`.
- Any patterns or dependencies that must not be introduced.

If there are no constraints beyond default repository rules, write: _"Follow standard repository rules."_

### 6. Write the deliverable

State precisely what the execution should produce. Be specific:

- For features: "An approved UX requirements package, approved UX architecture, validated interaction and GUI designs, and a usability/accessibility sign-off."
- For bug fixes: "Fixed source files deployed to the bin folder, verified by direct API test."
- For reviews: "A structured review report with blocking and non-blocking findings."
- For prompts: "A saved `.prompt.md` file in `docs/prompts/`."

### 7. Write the quality criteria

List 2–4 criteria that define when the task is done correctly:

- Each acceptance criterion from the UX requirements package is covered by at least one usability or accessibility check.
- No changes are made outside the approved scope.
- The deployed artifact reflects the change (not just compilation).
- Domain terms are used correctly throughout.

### 8. List open questions

Include any unresolved ambiguities from the analysis that the first agent must resolve before proceeding.

If there are none, omit this section.

### 9. Optimize the prompt

Before finalizing, review the assembled prompt and apply these checks:

- **Remove redundancy:** If the same constraint or requirement appears in two places, keep it in one.
- **Remove obvious defaults:** Do not state things that are already covered by existing repository rules (e.g., "read the file before modifying it" — this is already in the developer agent rules).
- **Tighten language:** Replace wordy phrases with direct ones. Prefer "implement X" over "you should consider implementing X".
- **Verify completeness:** Confirm the prompt contains enough information for the first agent to start without asking additional questions (except for the listed open questions).

---

## Expected Output

A complete execution prompt in the format defined in the `prompt-writer` agent's _Expected Output Format_ section.

The prompt should be under 400 words unless the task genuinely requires more detail.
