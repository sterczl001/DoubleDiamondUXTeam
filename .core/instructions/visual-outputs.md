# Visual Outputs

Apply this contract to delivery and standalone work. Visuals explain structure,
behavior, evidence or decisions; they are not decoration or a substitute for a
precise specification. No new phase, approval gate, role or skill is introduced.

## Role-specific expectations

**Default:** when the task contains the relevant structure, flow, evidence or
data, include a visual without waiting for a separate request. For a small,
text-only correction or unsuitable input, record briefly why no visual helps.
Do not manufacture content to fill a diagram quota.

**Conditional:** include a visual only when it materially improves understanding
of the result or the user requests it. **Exceptional:** reuse or update existing
visuals only when necessary for the authorized task.

| Agent ID | Expectation | Appropriate visual output |
|---|---|---|
| ux-architect | Default | Information hierarchy, navigation map, high-level user flow, role/surface relationships |
| interaction-designer | Default | Detailed flow with decisions and recovery, state diagram, handoff or interaction sequence |
| figma-gui-designer | Default | Editable screens, state variants, responsive layouts, annotated details; reuse upstream flow diagrams |
| ux-research-synthesizer | Default | Affinity map or evidence-to-theme-to-insight map with source IDs and contradictions |
| ux-data-analyst | Default | Question-appropriate trends, comparisons, funnels or segment charts with accessible data tables |
| documentation-writer | Default | Reused current diagrams, annotated screens or an overview of the documented experience |
| ux-desk-researcher | Conditional | Annotated authorized examples, visual comparison or source-linked research theme map |
| ux-requirements-engineer | Conditional | Scope boundary, actor/task map or requirement dependencies; not premature solution design |
| usability-qa | Conditional | Per-finding screenshots (see Finding Screenshots), tested flow with failure points, focus order or coverage map |
| ux-writer | Conditional | Dialogue tree, message/state map or annotated content placement derived from the behavior contract |
| design-system-author | Conditional | Token preview: colour swatches with contrast ratios, type and spacing scales; accessible tables, no decorative art |
| ux-persona-builder | Conditional | Evidence-to-cluster map with source IDs and sample sizes; accessible tables, no decorative personas art |
| agent-system-optimizer | Conditional | Actual agent/skill dependencies or current versus proposed orchestration |
| orchestration | Conditional | Active branches, dependencies, gates and blockers for a complex workflow |
| learning | Conditional | Concept map or explanatory flow, inline in the lesson; preserve the no-file-write boundary |
| prompt-writer | Exceptional | Reuse an existing workflow visual if needed to clarify a complex prompt |
| maintainer | Exceptional | Correct an existing evidence-linked visual when the authorized knowledge update affects it |

## Scope and evidence

- UX architecture means information, navigation, roles and surfaces, not deciding
  service, database or infrastructure architecture. Show technical context only
  from authorized technical sources and identify the technical owner.
- Never create, complete or reconstruct user journey maps. A user flow is not
  evidence of observed behavior, emotions or motivations.
- Label content as observed, proposed or unverified. Keep current and proposed
  views separate. Link sources, requirement/state/insight IDs and source revisions.
  Show gaps and contradictions rather than inventing missing nodes or connections.
- Charts retain definitions, denominators, periods, units, uncertainty and
  reproduction references. Qualitative counts are sample breadth, not prevalence.
- QA illustrations are not test evidence unless tied to actual observations;
  explanatory sketches must be labeled as such. Redact personal or restricted data.
- Preserve ownership, existing approvals and role boundaries. New or changed
  status-bearing outputs stay Draft; a picture never resolves a gate.

## Finding Screenshots

Applies to review work: Usability QA, `review-accessibility`,
`validate-design-system-conformance`, `design-test-plan` cases and the
representation review, whichever agent runs them.

- **Every visual finding gets a screenshot.** For each failed check, nonconformance
  or open finding observed on a Figma node, prototype or running interface, capture
  the problem state when it is observed. Capture again at re-test, so resolved
  findings show before and after on comparable revision, viewport and data.
- **Use the actual target.** Use the Figma screenshot tool on the exact node, or the
  browser screenshot tool after reaching the state (element-level when supported).
  Never recreate, mock up or edit a screenshot into evidence; an HTML alternative
  or illustration is not an observation.
- **Make the problem identifiable.** Mark the affected area with an outline, callout
  or crop using authorized local means, and keep the unmarked original. If marking
  is not possible, give the element locator and position in the caption.
- **Name, caption and link.** Store the image as
  `<report-folder>/<feature>-evidence/<finding-id>-<before|after>-<environment-id>.png`.
  The caption names the finding ID, target/revision, environment, state or steps,
  time and what to look at. Link it from the finding row and verify the file exists.
- **Privacy first.** Capture only after storage, access and retention are confirmed
  (Usability QA evidence lifecycle). Use synthetic data and exclude credentials,
  tokens and unrelated content. If capture is not permitted or possible, write
  `Screenshot: not captured — <reason>` and keep the finding.
- **Non-visual findings.** Screen-reader output, keyboard sequences, CLI and spoken
  findings use the user-reported observation, transcript or log instead.
  A screenshot supports a finding; it does not replace accessibility-tree,
  assistive-technology or runtime evidence.

## Format and location

- Choose the simplest useful format: Mermaid for flows/hierarchies/states,
  editable chart source plus a rendered chart for quantitative data, authorized
  annotated images for observations, or native Figma/FigJam nodes for canvas work.
  Use the diagram skill for agents already wired to it; this contract does not
  authorize invoking undeclared skills or launching other agents.
- Prefer an inline visual in the owning artifact for a small explanation. Put
  larger companions beside that artifact, linked both ways, using the configured
  docs location. Do not scatter duplicate versions across reports and boards.
- A Mermaid code block alone is diagram source, not a verified rendered visual.
  Keep an editable source and provide a rendered view or exact canvas link.
- Figma/FigJam publication is not automatic: confirm the exact file/board and
  editable area, audience and recoverable prior revision. Follow the owning
  agent's Figma access and versioned-update procedures and required host skills.
  Do not create a new file or board merely to satisfy the visual requirement.
- External rendering/upload requires authorized tools and data handling. Do not
  send confidential inputs to public renderers or install tooling without consent.
- When rendering or canvas access is missing, report the exact blocker. Supply
  source only as an explicitly limited deliverable; mark rendering/publication
  pending, never claim a finished or verified visual.

## Verification and handoff

1. Check nodes, edges, states, labels and values against the named source revision.
2. Render/open the result with available authorized tools. Inspect the actual view
   for clipping, overlaps, legible labels, arrow direction and useful grouping;
   syntax checks alone do not prove readability.
3. Use meaningful labels and non-color cues, sufficient contrast, a short textual
   equivalent for diagrams and accessible tables for charts. Do not rely on an
   image alone to convey required content.
4. For canvas writes, read back the created/changed nodes and inspect the rendered
   result or screenshot. Record exact file/node links and verification evidence.
5. In the handoff record the visual's purpose, editable source or node link,
   source revision, observed/proposed/unverified status and checks actually done.
   Record rendering or synchronization gaps explicitly.
6. When the source changes, update affected visuals in the same authorized task
   or mark them stale with the missing action and owner. Preserve unrelated work.

## HTML Alternative

Whenever Figma/FigJam cannot be used for any reason, always propose an HTML-based
alternative alongside access restoration. This applies to discovery, authentication,
permissions, unsupported capabilities, and failed read/write/upload/inspection.
Offer it even if producing it would require additional sources or permissions;
explain those prerequisites rather than claiming the alternative is already feasible.

- Ask whether the user wants the HTML alternative and confirm its output location.
  Honor an explicit prior choice for this task; do not ask repeatedly. Do not
  switch formats silently or treat this general fallback rule as write permission.
- Match the result to the role: a scope/navigation/flow diagram, affinity board,
  chart report, annotated content view or GUI prototype. Use semantic HTML/CSS
  and inline SVG for diagrams, with local assets and optional minimal JavaScript
  for explicitly specified interactions. No CDN, remote renderer, analytics,
  external upload or dependency installation by default.
- Save a browser-openable `.html` companion beside the owning artifact. Include
  editable source, Draft/revision/source metadata, meaningful headings, a textual
  equivalent and keyboard-accessible controls; do not convey meaning by color alone.
- Read only available authorized evidence. Missing Figma read access cannot be
  replaced by invented screenshots, design tokens or observations. Ask for an
  authorized export/screenshot when essential; label proposed content and gaps.
- Preserve role limits: an HTML prototype is a design artifact, not production
  implementation. QA must not claim to have tested the unavailable original from
  an alternative. No-file-write roles propose HTML and request a separately
  authorized handoff; this rule does not grant them file-writing or delegation.
- Open the HTML with an available authorized browser and inspect layout, SVG
  labels/connectors, keyboard behavior and applicable responsive states. Record
  checks actually performed; if no browser is available, mark preview unverified.
- Keep Figma publication `pending` or explicitly `not delivered — HTML alternative
  chosen`, recording partial canvas changes separately. HTML is not a Figma file
  and does not restore access, prove equivalence or satisfy a Figma-specific
  acceptance criterion. Preserve canonical Markdown approvals and synchronization.
