# Skill: Write Documentation

## Purpose

Produce clear, maintainable documentation for a designed experience that enables engineers, content maintainers, and future designers to understand, build, and extend it — including the engineering handoff package needed to implement it faithfully.

---

## When to Use

Use this skill when:
- A feature's UX requirements, UX architecture, interaction design, GUI design, content, and Usability QA review have all been produced and approved.
- Documentation is required as the final step of the UX workflow.
- Existing documentation needs to be updated because experience behavior has changed.

Do not use this skill when:
- The UX artifacts are not yet complete.
- The Usability QA review has not passed.

---

## Steps

0. **Phase Entry Gate.** Before writing documentation, invoke
`resolve-approval` for `phase-entry`.

1. **Read the UX requirements package.** Understand the purpose, requirements, and acceptance criteria.

2. **Read the UX architecture.** Understand information architecture, navigation, and journey decisions.

3. **Read the interaction design and GUI design.** Understand state models, transitions, visual decisions, and design-system conformance.

4. **Read the Usability QA report.** Verify that documentation reflects the actual validated experience, not the intended design. Note any divergences between design and validated outcome.

5. **Check for existing documentation.** Identify any existing documentation files describing related features. Update them if this feature changes their described behavior.

6. **Write the feature overview.** One to three paragraphs describing what the experience does, why it exists, and which domain concepts and personas it involves.

7. **Document the information architecture and journey changes.** Summarize navigation, content hierarchy, and journey changes introduced by the feature. Reference the UX architecture artifact rather than duplicating its tables.

8. **Summarize interaction and visual decisions.** Summarize key states, transitions, and visual decisions. Reference the interaction design and GUI design artifacts for full detail.

9. **Write the engineering handoff package.** Document the screen/state inventory, component and token references, content strings, and accessibility requirements engineers need to implement the feature faithfully.

10. **Summarize UX architecture decisions.** For any significant design decision, write a short Architecture Decision Record (ADR) capturing the context, decision, and consequences.

11. **Document configuration.** If the feature introduces new configuration settings, document their names, types, default values, and effects.

12. **Document usage.** Describe how a user accomplishes the task via this feature. Include a concrete example journey.

13. **Document assumptions and limitations.** Explicitly list what was assumed during design, and what the feature does not handle.

14. **Present documentation for review.** Present the draft to the user and revise based on feedback.

15. **Save documentation as Draft.** Invoke `.core/skills/shared/resolve-docs-path.md` for each document being saved:
    - For feature documentation: pass parameters `document-type: feature`, `feature-name: <feature-name>`, `feature-scope: <detected-value>`
    - For ADRs: pass parameters `document-type: adr`, `feature-name: <feature-name>`, `feature-scope: <detected-value>`

    **Save the complete feature documentation following the Expected Output format exactly**, which includes:
    - **Frontmatter:** `Status: Draft`, `Author: TARS | Documentation Writer`, `Date: YYYY-MM-DD`, `UX Requirements Reference: docs/ux/requirements/<feature-name>.md`, `UX Architecture Reference: docs/ux/architecture/<feature-name>.md`, `Interaction Design Reference: docs/ux/interaction/<feature-name>.md`, `GUI Design Reference: docs/ux/gui/<feature-name>.md`, `Usability QA Reference: docs/ux/validation/<feature-name>.md`, `Rejection History: None`
    - **Rejection History section** (with the template table, even if empty initially)
    - **All content sections:** Feature Overview, Information Architecture, Interaction and Visual Summary, Engineering Handoff, Experience Decision Summary, Configuration, Usage, Assumptions, Known Limitations, Future Considerations

    Save feature documents with `Status: Draft` and ADRs with
    `Status: Proposed`. Never save documentation inside `.github/`. Invoke
    `resolve-approval` for `documentation-approval` on feature documents and
    keep ADR lifecycle separate.
    **Do not mark the feature complete or suggest further phases until the user acknowledges.**

---

## Expected Output

See `.core/templates/templates.md` § Feature Documentation Template for the full
frontmatter, section structure, and § ADR Template for the ADR structure.

---

## Guardrails

- Do not document what you assume was designed — always read the actual approved UX artifacts and Usability QA report first.
- Do not document internal design-tool details that are irrelevant to consumers of the feature.
- Do not write vague or generic descriptions. Every section must contain specific, useful information.
- Do not copy-paste large specification tables into documentation — summarize and reference the source artifacts instead.
- If the validated experience diverges from the approved UX architecture or interaction design, document the divergence and its reason explicitly.
- Assumptions and Known Limitations sections must not be left empty — only write "No assumptions" or "No known limitations" when genuinely true after careful review.

---
