# Skill: Generate Diagrams

## Purpose

Automate creation and synchronization of technical diagrams in Mermaid format. Diagrams are generated from existing design documents and architecture artefacts, rendered inline in markdown, and stored in `docs/design/diagrams/`.

---

## When to Use

Use this skill when:
- An architecture design has been completed and diagrams are needed to accompany it.
- Existing diagrams are out of sync with updated design documents.
- The Documentation Writer needs visual aids for feature documentation.
- The user explicitly requests diagram generation or updates.

Do not use this skill when:
- No design document or artefact exists to derive diagrams from — design first.
- The user requests a hand-drawn or tool-specific (Visio, Draw.io) format — this skill produces Mermaid only.

---

## Supported Diagram Types

| Type | Mermaid Syntax | Use Cases |
|---|---|---|
| **C4 Context** | `C4Context` | System boundaries, external actors, data flows |
| **Component / Container** | `graph TD` or `C4Container` | Module decomposition, internal component relationships |
| **Sequence** | `sequenceDiagram` | Message flows, API call chains, event-driven interactions |
| **State Machine** | `stateDiagram-v2` | Entity lifecycle, workflow state transitions |
| **ER Diagram** | `erDiagram` | Data model, entity relationships, persistence schema |
| **Flowchart** | `flowchart TD` | Algorithms, decision trees, process flows |

---

## Workflow

### Phase 0 — Inventory (Main Agent)

Before generating any diagrams:

1. **Read the design document(s)** in `docs/design/` relevant to the scope.
2. **Identify diagram-worthy content:**
   - System context / component interactions → C4 / Component diagram
   - API call sequences or event flows → Sequence diagram
   - Entity state lifecycle (e.g., order lifecycle, entity status states — use domain-specific examples from the active domain glossary) → State Machine diagram
   - Data model / relationships → ER diagram
3. **Check for existing diagrams** in `docs/design/diagrams/`:
   - If a diagram file exists and its source artefact has not changed → mark as `up-to-date`, skip.
   - If source has changed → mark as `needs-update`.
   - If no diagram exists yet → mark as `needed`.
4. **Produce a diagram inventory** before generating anything:

```markdown
| Diagram ID | Type | Source Document | Status |
|---|---|---|---|
| seq-tool-lifecycle | Sequence | docs/design/tool-lifecycle.md | Needed |
| state-nc-program | State Machine | docs/design/nc-program-states.md | Needed |
| er-tool-model | ER | docs/design/tool-model.md | Needs update |
```

Present this inventory to the user and confirm before proceeding.

---

### Phase 1 — Generation (Parallel Where Possible)

For each `needed` or `needs-update` diagram, generate Mermaid source.

Independent diagrams can be generated in parallel (use the `parallelize-agents` skill if 3 or more diagrams are needed simultaneously).

#### Output Location

All diagram files are stored at:
```
docs/design/diagrams/<diagram-id>.md
```

Each file contains the Mermaid code block and a one-paragraph description of what the diagram shows.

#### Output Format (per diagram file)

```markdown
# Diagram: [Diagram Title]

**Type:** [Type]
**Source:** [docs/design/source-doc.md]
**Last updated:** YYYY-MM-DD

## Description

[One paragraph explaining what this diagram shows and why it matters.]

## Diagram

```mermaid
[mermaid syntax here]
```
```

---

### Phase 2 — Validation

After generating all diagram files:

1. **Syntax check:** Verify all Mermaid blocks are syntactically valid (no unclosed brackets, valid keywords, valid arrow syntax).
2. **Consistency check:** Verify that entity names, state names, and component names in diagrams match the names used in the source design document.
3. **Completeness check:** Every `needed` item in the inventory must now have a corresponding file.

If any check fails, fix the issue before proceeding.

---

### Phase 3 — Documentation Assembly

After all diagrams are validated:

1. **Update the source design documents** to reference the new diagrams:
   ```markdown
   See [Tool Lifecycle Sequence](../diagrams/seq-tool-lifecycle.md).
   ```
2. **Update the feature documentation** in `docs/features/` if applicable.
3. **Report** to the user: list all diagrams generated, updated, and skipped (up-to-date).

---

## TARS Domain Diagram Conventions

When generating diagrams for this repository, use these domain-specific conventions:

- **State Machine diagrams** for entity lifecycles must align with the lifecycle phases defined in `.core/instructions/domain-glossary/`. Do not invent state names — use exact glossary terms.
- **Sequence diagrams** for API flows must reflect the actual endpoint routes from the architecture design document.
- **Component diagrams** must use the module/layer names from the existing repository structure.
- Safety-critical state transitions (surfaces identified in `.core/instructions/domain-glossary/<domain>/safety.md` — skip if `domain: none`) must be visually distinguished — use a comment or note in the diagram: `note right of State: SAFETY-CRITICAL`.

---

## Guardrails

- Do not invent content not present in the source artefact. Diagrams are derived, not creative.
- Do not use proprietary or external rendering tools — Mermaid only.
- Do not overwrite an `up-to-date` diagram unless the source artefact has changed.
- Diagram entity names must exactly match the names used in design documents and the domain glossary.
- Every generated diagram file must include its source document reference.
