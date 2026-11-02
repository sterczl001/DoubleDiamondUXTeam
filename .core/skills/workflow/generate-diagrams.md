# Skill: Generate Diagrams

## Purpose

Create and maintain source-linked UX diagrams that explain hierarchy, navigation,
flows, states and interactions. Follow `.core/instructions/visual-outputs.md`
for role-specific expectations, evidence, accessible alternatives and verification.
Mermaid is the default local diagram source, not the only permitted output.

## When to Use

- The owning UX task has diagram-worthy structure or behavior, including a Draft
  specification being developed in the same task.
- A source revision changes an existing diagram.
- Documentation needs a visual explanation or the user requests one.

Do not invent a design just to draw it. If source inputs are insufficient, clarify
them or label the affected scope unknown. Standalone work can use the user's
authorized inputs without an approved upstream document, under
`.core/instructions/standalone-tasks.md`; it resolves no workflow gate.

## Supported Views

| View | Preferred representation | Scope |
|---|---|---|
| Hierarchy / navigation | Mermaid `flowchart` or native editable nodes | Information structure, screens and navigation |
| High-level user flow | Mermaid `flowchart` or native editable nodes | Task entry, decisions, role handoffs, exit and recovery boundaries |
| Detailed interaction | Mermaid `flowchart` or `sequenceDiagram` | Actions, system feedback, timing and supported recovery |
| State model | Mermaid `stateDiagram-v2` or native editable nodes | States, triggers, guards and transitions |
| UX context | Mermaid `flowchart` or native editable nodes | Actors, surfaces and verified external dependencies |

Charts, affinity maps, screenshots and screen designs follow their owning agent's
procedure and the shared visual-output contract; do not force them into Mermaid.
C4, ER and technical sequence views are only appropriate when requested and
derived from authorized technical sources, not invented implementation architecture.
Never create, complete or reconstruct user journey maps.

## Procedure

1. **Read inputs and existing visuals.** Identify the owning artifact, its current
   revision, relevant requirement/state IDs and glossary terms. Respect configured
   docs placement, target authorization, privacy and licensing restrictions.
2. **Choose a useful view.** Match the visual to the decision or handoff. Reuse an
   accurate existing diagram rather than producing a duplicate. Cover supported
   branches and recovery without inventing behavior.
3. **Record an inventory.** In the owning artifact or task response, record diagram
   ID, purpose/type, source/revision, location and `needed`, `needs-update` or
   `up-to-date`. An already authorized local visual needs no extra approval round;
   external targets and changed scope still require confirmation.
4. **Select the output.** Use Mermaid inline for a small view, or a companion beside
   the owning artifact for a larger one. For requested Figma/FigJam, run
   `ensure-figma-mcp-access`, confirm the exact file/board and editable area, and use
   the owning agent's authorized publication procedure. Load the host's required
   Figma skills before the corresponding tools (`figma-generate-diagram` before
   `generate_diagram`; `figma-use` and FigJam guidance before `use_figma`).
   Tool-specific syntax limits take precedence over this format inventory.
5. **Generate editable source.** Label observed, proposed and unverified content.
   Link the source revision and IDs; distinguish unknowns and safety-critical
   transitions with explicit text, not color alone. Use exact source terminology.
6. **Validate structure and fidelity.** Check syntax with available tools, then
   compare nodes, edges, labels, guards and branches to the source. Never report
   a parser check as performed unless it actually ran.
7. **Render and inspect.** Open the actual rendered view and check clipping,
   overlaps, labels, direction, grouping, contrast and non-color cues. Supply a
   short textual equivalent. For canvas writes, read back changed nodes and inspect
   the actual view or screenshot; retain exact file/node links.
8. **Handle missing capabilities explicitly.** Preserve editable source and report
   the exact unavailable renderer/tool or failed operation. Mark rendering or
   publication pending and ask for an authorized integration or explicit limited
   scope. Whenever Figma/FigJam is blocked, always offer an HTML alternative per
   `.core/instructions/visual-outputs.md` § HTML Alternative, including after a
   failed write or inspection. Do not silently substitute source code for a finished visual or use an
   unapproved public renderer.
9. **Link and synchronize.** Link companions and the owning artifact both ways.
   Reuse matching revisions for Markdown and canvas views. Update affected visuals
   when sources change or mark them stale with the missing action and owner.
   Preserve unrelated content and recoverable prior versions.

## Output

Default companion location:
`docs/tars-ux/ux/<architecture|interaction|gui>/diagrams/<diagram-id>.md`,
adjusted to the configured docs location and owning artifact.

Include:

- Title, purpose and diagram ID.
- `Status: Draft`, source path/link and revision, date and editing agent.
- Observed/proposed/unverified classification.
- Editable Mermaid source or exact editable canvas link.
- Rendered view/reference and short textual equivalent.
- Verification performed, limitations and synchronization state.

In the final handoff list diagrams created, updated, reused or deliberately omitted,
with a reason for omission. Separate generated source, rendered/inspected output
and verified canvas publication; these are different completion claims.
