# Skill: Agent Orchestration

## Purpose

Select the correct agents for a task and define their execution order, based on the task type and complexity identified in `prompt-analysis`. The output of this skill is the agent sequence used by `prompt-structuring`.

---

## When to Use

Use this skill when:
- A `prompt-analysis` output is available.
- The task type and complexity level have been determined.
- The execution sequence for the generated prompt needs to be defined.

Do not use this skill when:
- The user has already explicitly specified which agents to use.

---

## Steps

### 1. Apply the default sequence rule

For any task classified as **Moderate** or **Complex**, use the full workflow sequence:

```
[ux-desk-researcher + conditional ux-data-analyst] → skippable ux-research-synthesizer → ux-requirements-engineer → ux-architect → interaction-designer → figma-gui-designer → usability-qa → documentation-writer
```

`ux-writer` runs in parallel to `interaction-designer`/`figma-gui-designer` (cross-phase content work), not as a separate sequential step.

UX Data Analyst and the skippable UX Research Synthesizer follow the Phase 1 contract in `workflow.md`.
Always check data availability for discovery; join active approved research
artifacts before requirements. Confirmed no-data/irrelevance is coverage only,
not a failed phase. Access/quality blocks need explicit user disposition.
For standalone quantitative analysis, select only UX Data Analyst and relevant
skills; do not launch unrelated delivery phases.

This is the default. Do not shorten it unless one of the conditions in step 2 applies.

> **Note on Phase 0:** Every delivery sequence starts with the Feature Brief, drafted by the ux-requirements-engineer with the user (`create-feature-brief`). Omit it only when the user explicitly asks to skip it and gives a concrete task; that work runs as a standalone task.

### 2. Apply shortening rules

Shorten the sequence only when one of these conditions is clearly met:

| Condition | Remove these agents | Resulting sequence |
|---|---|---|
| Comparative/standards research is unnecessary; evidence base already exists | ux-desk-researcher | conditional ux-data-analyst (check quantitative coverage separately) → skippable ux-research-synthesizer → ux-requirements-engineer → ux-architect → interaction-designer → figma-gui-designer → usability-qa → documentation-writer |
| Requirements are fully specified in the request; no ambiguity exists | ux-desk-researcher, ux-requirements-engineer | ux-architect → interaction-designer → figma-gui-designer → usability-qa → documentation-writer |
| Information architecture is already approved and on record | ux-desk-researcher, ux-requirements-engineer, ux-architect | interaction-designer → figma-gui-designer → usability-qa → documentation-writer |
| Change is a targeted visual/content-only update with no new flows or structure | ux-desk-researcher, ux-requirements-engineer, ux-architect, interaction-designer | figma-gui-designer → usability-qa |
| Task is usability/accessibility review only | ux-desk-researcher, ux-requirements-engineer, ux-architect, interaction-designer, figma-gui-designer | usability-qa |
| Task is documentation only | ux-desk-researcher, ux-requirements-engineer, ux-architect, interaction-designer, figma-gui-designer, usability-qa | documentation-writer |
| Task is post-session knowledge capture | all execution agents | maintainer |
| Task is prompt generation for a sub-task | — | prompt-writer |

When shortening, note explicitly in the open questions of `prompt-structuring` why phases were skipped.

These shortening rules also exclude the Phase 1 analytics branch when discovery
is explicitly out of scope. Do not mark applicable-but-unchecked data absent.

### 3. Assign skills to each agent

For each selected agent, list the skills they must load:

| Agent | Skills to load |
|---|---|
| ux-desk-researcher | `plan-ux-desk-research`, `synthesize-ux-research` |
| ux-data-analyst | `assess-ux-data-quality`, then `analyze-ux-data` and `report-ux-data-findings` only for usable data |
| ux-research-synthesizer | `prepare-qualitative-insights`, then `synthesize-research-insights` on permitted inputs |
| ux-requirements-engineer | `create-ux-brief`, `elicit-ux-requirements`, `define-ux-acceptance-criteria` |
| ux-architect | `design-information-architecture`, `model-user-journeys` |
| interaction-designer | `model-user-journeys`, `model-ui-states-and-transitions` |
| figma-gui-designer | `resolve-design-system-context`, `apply-design-system-patterns` |
| ux-writer | `write-ux-content` (primary); `define-ux-acceptance-criteria` as content input, optional `review-prose` |
| usability-qa | `design-test-plan` for runtime checks, `review-accessibility`, `validate-design-system-conformance`, `traceability-matrix` |
| documentation-writer | `write-documentation` |
| maintainer | `maintain-knowledge` |

Only list the skills that are relevant to the task. If the ux-architect is only reviewing (not producing a new structure), omit structure-authoring skills.

### 4. Enforce phase entry conditions

Before listing a phase in the sequence, confirm its entry condition can be met:

| Phase | Entry condition |
|---|---|
| ux-desk-researcher | Approved Feature Brief, or the user explicitly skipped it with a concrete task |
| ux-data-analyst | Approved Feature Brief for delivery, or confirmed scoped analytics question; analysis requires authorized usable data |
| ux-research-synthesizer | Completed Phase 1 Draft reports and/or user-collected primary inputs; skippable by the user; standalone on named inputs |
| ux-requirements-engineer | Phase 0: raw request received. Phase 2: approved Feature Brief and desk-research brief exist |
| ux-architect | Approved UX requirements package exists |
| interaction-designer | Approved information architecture exists |
| figma-gui-designer | Approved interaction/behavior spec exists |
| ux-writer | Architecture and applicable Phase Entry approved; draft collaboration may use provisional states, final content gate requires approved interaction and relevant GUI reconciliation |
| usability-qa | All applicable architecture, interaction, GUI and content artifact approvals resolved; approved non-GUI skips honored, no silent missing artifacts |
| documentation-writer | Experience is designed, content-reviewed, and usability-validated |
| maintainer | Development session has concluded |

If an entry condition cannot be met, note it as a blocker in the open questions of `prompt-structuring`. Do not silently skip the condition.

### 5. Flag safety-relevant phases

If any phase involves changes to surfaces identified as safety-critical in `.core/instructions/domain-glossary/<domain>/safety.md`, add this flag to the phase. Skip if `domain: none`:

> ⚠️ **Safety-relevant phase.** Explicit user review and approval required before proceeding.

---

## Expected Output

An ordered agent sequence with assigned skills and any safety flags:

```
SEQUENCE:
  Phase 1 — ux-desk-researcher      → skills: plan-ux-desk-research, synthesize-ux-research
             ux-data-analyst       → conditional parallel branch; quality check, analysis, report
             ux-research-synthesizer → skippable; integrated insight synthesis after the research branches
             join                 → approved active reports or recorded no-data/exclusion
  Phase 2 — ux-requirements-engineer → skills: create-ux-brief, elicit-ux-requirements
  Phase 3 — ux-architect            → skill: design-information-architecture
  Phase 4 — interaction-designer    → skills: model-user-journeys, model-ui-states-and-transitions
             (ux-writer runs in parallel — content/microcopy)
  Phase 5 — figma-gui-designer            → skills: resolve-design-system-context, apply-design-system-patterns
  Phase 6 — usability-qa            → skills: review-accessibility, validate-design-system-conformance
  Phase 7 — documentation-writer    → skill: write-documentation

SAFETY FLAGS: [none | list of phases with safety flag]
SKIPPED PHASES: [none | reasons for skipped phases]
```
