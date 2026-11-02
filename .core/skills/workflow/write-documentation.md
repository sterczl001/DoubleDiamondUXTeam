# Skill: Write Documentation

## Purpose

Produce clear, maintainable documentation for a designed experience that enables engineers, content maintainers, and future designers to understand, build, and extend it — including the engineering handoff package needed to implement it faithfully.

---

## When to Use

Use this skill when:
- A feature's UX requirements, UX architecture, interaction design, GUI design, content, and Usability QA review have all been produced and approved.
- Documentation is required as the final step of the UX workflow.
- Existing documentation needs to be updated because experience behavior has changed.

Do not finalize Phase 7 documentation when:
- Applicable UX artifacts are incomplete or their approvals unresolved.
- The Usability QA gate is unresolved or its blocking findings/unknowns remain.
  Eligible human-accepted residual risks remain visible; they are not passing checks.

Earlier-phase maintenance of existing documents/boards may use the versioned-update
procedure without claiming final handoff. Preserve Draft state and gaps; use the
owning artifact's approval workflow, not an invented early Phase 7 approval.

---

## Steps

0. **Phase Entry Gate.** Before writing documentation, invoke
`resolve-approval` for the active phase's `phase-entry`; final feature documentation
requires Phase 7 entry and resolved prerequisites.

1. **Read the UX requirements package.** Understand the purpose, requirements, and acceptance criteria.

2. **Read the UX architecture.** Understand information architecture, navigation, and approved user flows. Never create, complete, or reconstruct journey maps.

3. **Read the interaction design and GUI design.** Understand state models, transitions, visual decisions, and design-system conformance.

4. **Read the Usability QA report.** Distinguish designed, implemented, and verified scope; a reviewed design/prototype is not proof of implementation. Preserve tested target/revision, method limitations, unverified checks and accepted residual risks with owners/next actions.

5. **Check for existing documentation.** Identify related MD and FigJam content. Update necessary sections under Repository Rules § Versioned Documentation Updates, preserving recoverable revisions and detecting concurrent edits before writes. Any authorized agent may use this update procedure without assuming another role's decision authority.

6. **Write the feature overview.** One to three paragraphs describing what the experience does, why it exists, and which domain concepts and personas it involves.

7. **Document the information architecture and flow changes.** Summarize navigation, content hierarchy, and approved user flows. Reference the UX architecture artifact rather than duplicating its tables.

8. **Summarize interaction and visual decisions.** Summarize key states, transitions, and visual decisions. Reference the interaction design and GUI design artifacts for full detail.

9. **Write audience-appropriate handoff references.** Cover relevant GUI, CLI, spoken, physical and AI contracts, exact Figma file/node/revision links, component/token sources, content IDs and accessibility expectations. Separate engineering reference, user guidance and decision rationale; do not copy full specification tables.

10. **Summarize UX architecture decisions.** Link existing decisions. Create an ADR only for a consequential decision needing a durable separate record, not automatically for every feature.

11. **Document configuration.** If the feature introduces new configuration settings, document their names, types, default values, and effects.

12. **Document usage.** Describe an approved task flow, labelling examples as illustrative, not observed user behavior.

13. **Document assumptions and limitations.** Explicitly list what was assumed during design, and what the feature does not handle.

14. **Present documentation for review.** Present the draft to the user and revise based on feedback.

15. **Save documentation as Draft.** Invoke `.core/skills/shared/resolve-docs-path.md` for each document being saved:
    - For feature documentation: pass parameters `document-type: feature`, `feature-name: <feature-name>`, `feature-scope: <detected-value>`
    - For ADRs: pass parameters `document-type: adr`, `feature-name: <feature-name>`, `feature-scope: <detected-value>`

    **Save the complete feature documentation following the Expected Output format exactly**, which includes:
    - **Frontmatter:** `Status: Draft`, `Author: TARS-UX | Documentation Writer`, `Date: YYYY-MM-DD`, `UX Requirements Reference: docs/tars-ux/ux/requirements/<feature-name>.md`, `UX Architecture Reference: docs/tars-ux/ux/architecture/<feature-name>.md`, `Interaction Design Reference: docs/tars-ux/ux/interaction/<feature-name>.md`, `GUI Design Reference: docs/tars-ux/ux/gui/<feature-name>.md`, `Usability QA Reference: docs/tars-ux/ux/validation/<feature-name>.md`, `Rejection History: None`
    - **Rejection History section** (with the template table, even if empty initially)
    - **All content sections:** Feature Overview, Information Architecture, Interaction and Visual Summary, Engineering Handoff, Experience Decision Summary, Configuration, Usage, Assumptions, Known Limitations, Future Considerations

    Save feature documents with `Status: Draft` and ADRs with
    `Status: Proposed`. Never save documentation inside `.github/`. Invoke
    `resolve-approval` for `documentation-approval` on feature documents and
    keep ADR lifecycle separate.
    Report only the actual outcome returned by `resolve-approval`; written/verbal
    gates require their canonical card and stop, while automatic gates use the
    resolver's recorded outcome. Do not invent a manual acknowledgment requirement.

---

## Expected Output

See `.core/templates/templates.md` § Feature Documentation Template for the full
frontmatter, section structure, and § ADR Template for the ADR structure.

Use existing documents and the smallest useful scope; required contract sections
may reference existing evidence or state why not applicable instead of inventing
content. If requested, add the editable FigJam companion and revision/node links
using the procedure below. Canonical Markdown remains the approval-bearing record.

## Versioned Updates and FigJam Companion

1. Follow the shared versioned-update contract for every editing agent: read current
   content, confirm ownership/target/scope, preserve a recoverable prior revision,
   record revision/previous revision/date/editor/reason/source and changed sections
   or nodes, and re-read immediately before writes. Stop on conflicting concurrent
   changes. Do not silently overwrite or delete existing content.
2. Confirm whether a FigJam companion is requested, its audience and purpose, and
   target board/section. Check actual read, write, image-upload and screenshot
   capabilities and permissions independently; Figma read access is not FigJam
   write access. Do not modify a source library or unrelated board area.
3. If a required capability/access is missing or any Figma operation fails, explain
   it and always offer a local HTML alternative per `.core/instructions/visual-outputs.md`
   § HTML Alternative, alongside restored access or an authorized target;
   stop and wait for the user's choice. Preserve partial writes and synchronization gaps.
   Never silently substitute text/image-only output for an editable board.
4. Before actual operations, load the platform's `figma-use` and
   `figma-use-figjam` guidance; load `figma-create-new-file` before new-file
   creation and `figma-generate-diagram` before diagram generation when used.
   Verify these tools exist rather than inventing API calls. FigJam is a board
   with one implicit page; organize with sections, not Design-only page creation.
5. Inspect existing board nodes via the FigJam inspection tool (not design-only
   metadata). Plan linked sections with an overview/reading order: purpose,
   approved flows, decisions/evidence, handoff and risks/questions as relevant.
   Use one idea per editable sticky, short meaningful titles and source/content
   IDs; use shapes, connectors and drawings where they clarify relationships.
   Do not reconstruct journeys or fabricate evidence while visualizing content.
6. Add relevant privacy-safe images/screenshots with provenance, caption and
   accessible text explanation; follow licensing intake/authorization rules.
   Follow the actual FigJam image-upload guidance: use the supported asset-upload
   tool when available, not unsupported Design-file image APIs. Missing upload
   capability requires a scoped decision, never a false claim of placed images.
7. Preserve prior MD/board revisions before mutation. For FigJam, verify recoverable
   history or use an authorized versioned section/snapshot; do not assume autosave
   protects the prior revision. Include a visible revision card with previous/current
   links, editor/date/reason, Draft status and corresponding canonical document.
   Keep preserved approved sections distinct from the new Draft.
8. Link MD section/content IDs to board node IDs and the same revision. Specify
   authority per content area and reconcile affected companions. If one cannot be
   updated, record `synchronization pending`, disclose the exact divergence and
   owner; never report both current. Material source changes require affected
   owner review and downstream re-verification, not inherited approval.
9. Read back modified nodes and visually inspect actual output for editability,
   text legibility, links, images/connectors, layout and unintended changes.
   Verify the MD/board revision mapping and preserve open/unverified items.
   A successful write response or rendered screenshot alone is not sufficient.
10. Resolve the owning artifact's existing gate for its new revision; linked MD
    and FigJam are one explicitly scoped review package, not separate invented
    gates. Record which exact revisions were reviewed; no agent self-approval
    outside a configured automatic gate resolved through `resolve-approval`.

---

## Guardrails

- Do not document what you assume was designed — always read the actual approved UX artifacts and Usability QA report first.
- Do not document internal design-tool details that are irrelevant to consumers of the feature.
- Do not write vague or generic descriptions. Every section must contain specific, useful information.
- Do not copy-paste large specification tables into documentation — summarize and reference the source artifacts instead.
- If the validated experience diverges from the approved UX architecture or interaction design, document the divergence and its reason explicitly.
- Assumptions and Known Limitations sections must not be left empty — only write "No assumptions" or "No known limitations" when genuinely true after careful review.

---
