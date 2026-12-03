# DDUXT — Double Diamond UX Team for UX Design

DDUXT is a UX-focused system built by Gábor Róbert Sterczl. It supports UX practitioners, Product owners, or developers with specialized agents and workflows; it does not replace UX expertise, research, or validation. The main goal to help to make a better design process during the SW development lifecycle.

Current system version: **6.4.0** — see [CHANGELOG.md](CHANGELOG.md).

**Breaking namespace change:** use the `DDUXT` command prefix and host agents
`dduxt-*`. Shared product projects use `.dduxt/` and `docs/dduxt/`;
old configurations/artifacts are not silently reused. Read the
[coexistence guide](docs/coexistence.md) before updating an existing setup.

**New to DDUXT?** Start with the [step-by-step guide for UX practitioners](docs/ux-practitioner-guide.md).
DDUXT supports UX professionals; it does not replace research, professional
judgment, or user validation. Better outcomes require evidence and human review,
not merely more AI-generated artifacts.

## What DDUXT Does

DDUXT coordinates **17 specialized agents** and **83 governed skills** across an **8-phase UX design lifecycle**. It turns a UX request — a new feature, flow, or screen — into traceable design work with explicit approval gates, not a one-shot answer.

| Capability | What DDUXT provides |
|---|---|
| Feature Brief & research | The UX Requirements Engineer drafts the Feature Brief with you (you own the business decisions; skip it only on explicit request with a concrete task), then the UX Desk Researcher gathers secondary-research evidence before design starts. |
| Quantitative UX evidence | UX Data Analyst checks available analytics, data quality, and authorized access, then produces reproducible findings alongside desk research when useful data exists. |
| Insight synthesis | UX Research Synthesizer integrates the insights you collected (interviews, workshops, usability notes, survey comments, tickets) with desk research and analytics into evidence-linked themes; skippable, or run standalone. |
| Requirements & architecture | UX Requirements Engineer and UX Architect produce testable requirements, acceptance criteria, information architecture, and approved user flows; no AI-authored journey maps. |
| Interaction & visual design | Interaction Designer and Figma-GUI Designer specify states, transitions, feedback, and apply design-system components, tokens, and patterns. Choose Figma or Open Design for GUI design; a product-root `DESIGN.md` (written by the Design System Author) is passed to Open Design as the design system. Accessibility intentions are recorded as native Figma annotations or in the specification for other tools. Native desktop/mobile work includes confirmed per-platform conventions. |
| Content | UX Writer uses the writing guidance you confirm (design guide or style guide) across GUI, CLI, spoken, and AI surfaces, with truthful messages, localization, stable content IDs, and evidence-linked handoffs. |
| Validation | Usability QA executes authorized browser/Playwright UX checks, reviews WCAG 2.2 accessibility and design-system conformance, and links visual findings to screenshots when capture is permitted and available. Optional persona-based AI walkthroughs require user-defined preflight choices; representation checks stay separate from WCAG. |
| Documentation & maintenance | Documentation Writer produces evidence-linked handoffs and requested editable FigJam companions. Any agent may make necessary authorized, versioned documentation/board updates with preserved history and renewed approval of changed content. |
| Coordination | DDUXT Prompt Specialist, DDUXT Workflow Coordinator, DDUXT System Optimizer, and DDUXT Learning Coach route work, govern the system, and support adoption. |
| Approval governance | Built-in presets configure written, verbal, or automatic approval at every canonical gate (18 approval gates); the default uses one human review bundle per phase and automatic phase entry. |

The skill library supplies reusable procedures for each workflow phase, shared cross-cutting mechanisms (approval, traceability, domain context), and UX-specific design methods (information architecture, user-flow modeling, design-system conformance, accessibility review).

**Desk Research review pilot:** Research briefs start with a compact source-checking
view: what was inspected, direct evidence links, observations versus recommendations,
visual evidence, limitations, and decisions needed. The full source inventory and
research details remain available below and in the linked catalog. The agent asks
exactly where the report should go in FigJam (or whether to skip it), then publishes
the quick review there through the Figma MCP tools; the Markdown brief remains
authoritative. This pilot does
not change other agents or add approval steps; practitioner validation is pending.

### The 17 agents

Not sure where to start? Ask the **DDUXT Prompt Specialist** (agent 12). It turns an unclear request into a ready-to-run workflow prompt and tells you which agent to use.

| # | Agent | Use when |
|---|---|---|
| 1 | UX Research Synthesizer | You have interviews, workshop notes, or usability observations to combine with desk research |
| 2 | UX Data Analyst | You need analytics, funnel, or retention analysis (not interview material) |
| 3 | UX Desk Researcher | You need source-checked evidence on competitors, standards, or domain questions |
| 4 | UX Requirements Engineer | You are starting a new feature: business need to Feature Brief and acceptance criteria |
| 5 | UX Architect | You need information architecture, navigation, or high-level user flows |
| 6 | Interaction Designer | You need states, transitions, feedback, error recovery, and accessibility behavior |
| 7 | Figma-GUI Designer | You need screen visuals, components, or tokens (asks which design system to follow) |
| 8 | UX Writer | You need microcopy, error messages, empty states, or tone of voice |
| 9 | Usability QA | You want a finished experience checked against requirements and accessibility |
| 10 | Documentation Writer | You need handoff documentation for approved UX work |
| 11 | DDUXT Knowledge Maintainer | You want session lessons turned into reviewed updates to agents, skills, or instructions |
| 12 | DDUXT Prompt Specialist | Your request is unclear or you do not know which agent to use |
| 13 | DDUXT Learning Coach | You want to learn how to use AI and DDUXT workflows (teaching only) |
| 14 | DDUXT System Optimizer | You want to audit or redesign the DDUXT agents, skills, or workflow |
| 15 | DDUXT Workflow Coordinator | You want a full multi-agent workflow run end to end |
| 16 | UX Persona Builder | You want virtual personas built from real research files, with walkthrough briefs for Usability QA |
| 17 | Design System Author | You want a `DESIGN.md` design-system file (tokens and usage rules) that DDUXT, Open Design and coding agents follow |

## How DDUXT Works

### Visual outputs, not just text

Agents include visuals when these help explain the actual task:

- **Default:** UX Architect (hierarchy/navigation/flows), Interaction Designer
  (flows/states), Figma-GUI Designer (screens/variants), UX Research Synthesizer
  (affinity/evidence maps), UX Data Analyst (charts), and Documentation Writer
  (reused diagrams or an experience overview).
- **Conditional:** UX Desk Researcher, UX Requirements Engineer, Usability QA,
  UX Writer, System Optimizer, Workflow Coordinator and Learning Coach.
- **Exceptional:** Prompt Specialist and Knowledge Maintainer reuse or correct
  existing visuals only when their task needs it.

Outputs retain editable source, evidence links and a textual equivalent (charts
also have accessible data tables). Mermaid, authorized annotated images and
editable Figma/FigJam views are supported as appropriate to the role. Canvas
writes require a confirmed target. Rendered inspection and canvas readback are
recorded separately; missing tools mean an explicit pending deliverable, not
claimed visual completion. No journey maps or invented implementation architecture.
See [Visual Outputs](.core/instructions/visual-outputs.md).

If Figma/FigJam access or any required operation fails, the agent always offers
a local HTML alternative (for example an HTML/SVG flow diagram, research board
or GUI prototype). It waits for your choice and output location; it never
silently replaces the requested canvas. HTML does not count as Figma publication
or testing of an inaccessible design. UX Architect now also runs the shared
Figma access check before canvas operations.

### Choose the GUI design tool

The Figma-GUI Designer asks which tool you want to use:

| Tool | Deliverable and prerequisites |
|---|---|
| **Figma** (default) | Editable frames/components and native accessibility annotations; requires verified access and an authorized file/page. |
| **Open Design** | HTML/JSX design artifacts through its local MCP server; requires the installed app, running daemon and a user-level connection. |

Open Design runs its own AI agent/model: authorize data handling before sending
project content. Its outputs are prototypes, not editable Figma files or
production implementation. Any design-system MCP you provide is a source of
components and tokens, not a design canvas. All choices
retain Draft status, existing approval gates, accessibility/design-system checks
and Usability QA. Unavailable tools trigger an explicit choice, never a silent
switch. See [optional design-tool setup](.core/configs/mcp-setup.md#optional-design-tools-user-local)
and the [practitioner guide](docs/ux-practitioner-guide.md#choosing-the-gui-design-tool).

### Research access and platform-specific design

- **SharePoint research:** Desk Research can read the exact authorized local
  folder synchronized through OneDrive. Existing access is reused; no Work IQ
  or SharePoint MCP is installed. The SharePoint Embedded extension does not
  provide ordinary library access. Keep source documents outside this Git
  repository. See [source setup](.core/configs/mcp-setup.md#sharepoint-research-sources-onedrive-sync).
- **Native desktop/mobile:** confirm platforms, versions and devices first.
  Interaction and GUI design cover platform navigation, shortcuts, safe areas,
  text sizing, offline/sync and permission states; QA records platform-specific
  coverage and unverified environments. Packaging, signing and store releases
  remain engineering work. See [platform guidance](docs/ux-practitioner-guide.md#native-desktop-and-mobile-apps).

### Optional persona-based AI walkthrough

Usability QA can run a research-backed persona walkthrough after you define the
persona/task, urgency, whether a five-second check is needed and whether
cultural/nationality context is relevant. Missing answers block the walkthrough.
AI interpretations stay separate from observed evidence and cannot substitute
for participant testing or mandatory accessibility/runtime checks. See
[walkthrough preparation](docs/ux-practitioner-guide.md#optional-persona-based-ai-walkthrough).

### Delivery workflow

1. A request enters through `DDUXT` and is routed to the responsible UX agent or workflow phase.
2. The workflow creates reviewable artifacts for business intent, UX research, requirements, architecture, interaction design, GUI design, content, validation, and documentation — saved under `docs/dduxt/ux/`.
3. **Phase-end review bundles** collect pending human artifact decisions once per phase. Each listed artifact keeps its own approval status; targeted rejection sends only the named artifact for rework. The default continues automatically to the next phase after prerequisites resolve.
4. Completion includes accessibility/design-system validation, an engineering handoff package, and maintained release context.

Read [`.core/instructions/dduxt-activation.md`](.core/instructions/dduxt-activation.md) for the detailed routing table, and [`.core/instructions/reference.md`](.core/instructions/reference.md) for the full agent/skill/prompt catalog.

## Start Here

1. Open this repository in VS Code.
2. Open GitHub Copilot Chat, Copilot CLI, Claude Code, or AWS Kiro, then enter `DDUXT`.
3. Accept the startup defaults or select a humor/execution mode.
4. Submit a concrete request, for example `DDUXT feature` or `DDUXT figma-gui-designer`.

DDUXT uses explicit Draft Gates and Phase Entry Gates. `DDUXT approval` shows the active policy; urgency text never changes it.

## Starting with an Existing Product

Keep the DDUXT Core in its own folder and session; do not copy its `.core/`
or platform instructions into the product repository. Register the existing
product as a separate target:

1. For a read-only first look, ask `DDUXT repository register <product-path> --read-only`.
   For authorized UX work, register it as writable with
   `DDUXT repository register <product-path>`. If the project lacks
   `.dduxt/project.json`, DDUXT must ask before initializing it; initialization
   is an explicit write, not an automatic setup step. For a read-only review,
   request findings in chat only; do not ask it to save a report into the product.
2. Check `DDUXT repository status`, then select the intended project with
   `DDUXT repository select <project-id>`.
3. Start from one existing flow or screen, not the whole product:
   `DDUXT reverse engineer <flow-or-screen>`. Ask for observed behavior,
   available UX evidence, existing approved guidance, unknowns, and questions.
   Current implementation is evidence of what happens today, not approval of
   what the experience should be.
4. Once the scope is clear, describe the user problem, intended outcome,
   available evidence, and constraints to start the UX workflow. Name any
   files or Figma nodes that may be read or changed; no product or design-file
   writes are implied by analysis.

The [UX-practitioner guide](docs/ux-practitioner-guide.md) includes a ready-to-use
prompt and step-by-step guidance for working in an existing product.

## Standalone Tasks

The full workflow starts with the Feature Brief. You can also ask one agent for
a bounded task, for example "publish this research report to FigJam" or "review
this screen for accessibility". If an upstream input such as the Feature Brief
is missing, the agent offers to work standalone instead of refusing; if you have
already said "without a brief", it does not ask again.

Standalone output stays `Draft`, discloses the missing inputs and assumptions,
and resolves no phase gate. The agent ends with one to three suggested next
agents and tasks, but never starts them; you decide. See
[`.core/instructions/standalone-tasks.md`](.core/instructions/standalone-tasks.md).

## Accessibility (WCAG 2.2)

- **Design time:** the Figma-GUI Designer checks contrast, non-color cues, focus
  appearance, target size, reflow, text spacing and labels while designing, and
  writes accessibility annotations on the exact Figma nodes in four
  `Accessibility · …` categories (name and role, states and announcements,
  structure, focus and keyboard).
- **Review:** Usability QA evaluates against WCAG 2.2 with an itemized checklist
  (A1–A8 names and ARIA labels, B1–B10 roles, states, headings and landmarks,
  C1–C15 keyboard, focus and navigation). Designs can only be `Specified`;
  runtime results come from the browser accessibility tree, keyboard tests and
  guided screen-reader checks.
- **Evaluation environment:** every report records the operating system,
  browser and tool versions. Tools: NVDA (minimum 2025.1.1), Windows Narrator,
  Accessibility Insights for Web and HeadingsMap (Chrome extensions), and Colour
  Contrast Analyser. If a tool is missing or outdated, the agent asks you to
  install it from the official source and waits. On macOS, VoiceOver results are
  labeled as a substitute and NVDA/Narrator coverage stays open.
- **Inclusive imagery:** a separate advisory R1–R7 representation review checks
  images of people for invented identity, stereotyped or duplicated depictions,
  contextual accuracy, realistic assistive devices and appropriate alt text.
  It does not change WCAG results or establish community acceptance.
- **Finding screenshots:** visual review findings link to the actual target
  state, with a marked area or locator, finding/environment IDs and revision.
  Re-tests capture an after image. Storage requires privacy/access/retention
  authorization; unavailable capture is recorded explicitly. Screenshots do not
  replace keyboard, accessibility-tree or screen-reader evidence. See
  [review evidence guidance](docs/ux-practitioner-guide.md#screenshot-evidence-for-review-findings).

## UX Data Analyst

Use `DDUXT ux-data-analyst <question>` (CLI: `DDUXT:ux-data-analyst <question>`)
for scoped analysis, or let the feature workflow check analytics availability.
Provide authorized exports/report links, metric definitions, relevant periods,
and the decision to support; no particular vendor or connector is required.

In Phase 1, the analyst is a conditional peer of UX Desk Researcher. The DDUXT Workflow Coordinator
waits for active research reports to be approved before requirements. Confirmed
absent/irrelevant data is recorded without blocking; access or quality failures
require a decision about restoration or explicitly limited/excluded coverage.
Analytics does not establish user motivation, causation, or usability approval.

Reports default to `docs/dduxt/ux/research/<feature>-analytics.md`, with permitted
aggregate charts and reproduction references. Reports may appear in the same
Phase 1 review bundle, but each uses the existing research approval rule
independently. No new numbered phase or approval gate is introduced.
Connections and read permissions must be verified at execution time.
The source agent and its three skills live in [`.core/agents/ux-data-analyst.agent.md`](.core/agents/ux-data-analyst.agent.md).
Run `node --test tools/test-ux-data-analyst.js` for integration-contract checks.

## UX Research Synthesizer

Use `DDUXT synthesize insights <inputs>` (CLI: `DDUXT:synthesize-insights <inputs>`)
to synthesize research you collected: interview notes or transcripts, workshop
or FigJam stickies, usability test notes, open-ended survey responses, support
tickets, or stakeholder interviews. In the feature workflow it runs after desk
research and analytics in Phase 1 and integrates all three; you may skip it.

It anonymizes participants, clusters observations into themes, links every
insight to source locators, and reports breadth as counts in the sample, not
population prevalence. Stakeholder opinion stays separate from user evidence.
Reports default to `docs/dduxt/ux/research/<feature>-insights.md` and use the
existing research approval rule; FigJam boards are read or written only at the
exact target you confirm. See [`.core/agents/ux-research-synthesizer.agent.md`](.core/agents/ux-research-synthesizer.agent.md)
and run `node --test tools/test-ux-research-synthesizer.js`.

## DDUXT Knowledge Maintainer: session knowledge capture

The [DDUXT Knowledge Maintainer](.core/agents/maintainer.agent.md) turns observed session experience
into scoped, reusable guidance. It records evidence, confidence, limitations and
counterexamples; proposes changes for approval; and adds, corrects, consolidates
or retires guidance without turning one-off fixes into global rules.
System-wide audit/redesign belongs to the DDUXT System Optimizer; external imports require
a separate explicit request and their approval/licensing checks.

Knowledge capture updates only affected existing surfaces and preserves recoverable
revisions. Missing PowerShell checks must be disclosed; Node/static checks are
partial evidence, not proof of live agent, browser or Figma behavior. Unresolved
required checks prevent a complete closure. No commit, push or board write is implied.
Run `node --test tools/test-maintainer.js` for the maintenance-contract regressions.

## Status Gate and Evaluation

Rule 9 is enforced outside the model. A pre-tool hook (Claude Code and VS Code
Copilot), a git `commit-msg` hook and a CI workflow block any agent write that
introduces `Approved`, `Accepted` or `Published`. A human approves by editing the
status and committing with an `Approved-by:` trailer. Run
`git config core.hooksPath .githooks` once per clone. See
[docs/status-gate.md](docs/status-gate.md).

The [`eval/`](eval/README.md) folder holds a fixed feature scenario and an
adversarial prompt set that measure gate violations per platform and model,
with and without the hooks.

## Platform Entrypoints

**Reported limitations — GitHub Copilot CLI / Figma MCP (2026-11-02):**
Figma MCP use is reported as blocked in the user's Copilot CLI setup. Separately,
open [Copilot CLI issue #5025](https://github.com/github/copilot-cli/issues/5025)
reports missing Code Connect data in versions 1.0.89, 1.0.90, 1.0.90-7 and
1.0.92-2 while other Figma calls reportedly worked. The issue does not establish
a general Figma MCP outage or the cause of the user's blocker; its root cause
and a fixed version are unconfirmed. Verify required Figma/FigJam operations and
always offer a local HTML alternative when blocked. A result in VS Code does not
establish CLI support, or vice versa.

- GitHub Copilot (VS Code): [`.github/copilot-instructions.md`](.github/copilot-instructions.md)
- GitHub Copilot CLI (`gh copilot`): [`.github/DDUXT-CLI.md`](.github/DDUXT-CLI.md)
- Claude Code: [`CLAUDE.md`](CLAUDE.md) + [`.claude/`](.claude/)
- AWS Kiro: [`.kiro/steering/dduxt.md`](.kiro/steering/dduxt.md)

All platforms resolve agents, skills, instructions, and prompts from [`.core/`](.core/).

### Copilot agent model selection

GitHub agent adapters omit `model` so agents inherit the currently selected
Copilot model. The internal `ai.model: auto` setting is not a provider model ID
and must not be emitted as `model: auto` in adapter frontmatter.

After updating adapters in an open session, reload VS Code with
**Developer: Reload Window** if agent launches still report an unavailable
`auto` model. Check adapter model inheritance with
`node --test tools/test-agent-model-inheritance.js`.

## Read Next

- [`.core/instructions/dduxt-activation.md`](.core/instructions/dduxt-activation.md) — activation protocol, Welcome Message, routing table
- [`.core/instructions/reference.md`](.core/instructions/reference.md) — full agent, skill, and prompt reference
- [`.core/instructions/workflow.md`](.core/instructions/workflow.md) — 8-phase UX workflow definition
- [`.core/instructions/approval-governance.md`](.core/instructions/approval-governance.md) — approval presets and gate configuration
- [`.core/instructions/standalone-tasks.md`](.core/instructions/standalone-tasks.md) — single-agent tasks outside the workflow
- [`docs/ux-practitioner-guide.md`](docs/ux-practitioner-guide.md) — step-by-step guide for UX practitioners
- [`.core/configs/mcp-setup.md`](.core/configs/mcp-setup.md) — Figma and optional design-system MCP setup
- [`AGENTS.md`](AGENTS.md) — vendor-neutral bootstrap anchor and platform dispatch
