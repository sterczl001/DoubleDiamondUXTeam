# TARS-UX: A Guide for UX Practitioners

**Status: Draft — pending review by UX professionals and first-time users.**

**Revision:** r14 · **Date:** 2026-11-02 · **Author:** TARS-UX System Optimizer

Previous revision: r13, preserved in Git commit `a93dd8f`. Change: document
inclusive imagery checks, finding screenshot evidence and design-tool recovery.
Sources: the user documentation correction, `review-accessibility`
§ Representation Review and `visual-outputs.md` § Finding Screenshots.
r13 added design-tool selection; r12 added native platform conventions.

**System:** 6.4.0 · **Primary environment:** VS Code + GitHub Copilot

If you also use TARS, start it in a separate folder and chat session. This
system expects the **`TARS-UX`** command, not `TARS`. In the agent selector,
look for the distinct TARS-UX display names: TARS-UX Workflow Coordinator,
TARS-UX Prompt Specialist, TARS-UX Learning Coach, TARS-UX Knowledge Maintainer,
and TARS-UX System Optimizer. See the detailed
[coexistence and migration guide](coexistence.md).

## In brief: support, not replacement

TARS-UX organizes AI assistants around a transparent UX process. It can help
organize information, ask questions, prepare alternatives, identify gaps, and
document work in a traceable way.

**It does not replace UX practitioners.** It does not replace contact with
users, research, professional judgment, or responsible decision-making. AI
prepares suggestions; the team must assess whether they fit the real situation.

The goal is not to produce more screens faster. It is to support a more
consistent design process and better-evidenced outcomes. This is an opportunity
for support, not a guarantee: better quality must be demonstrated through real
work and appropriate validation.

> TARS-UX is the TARS subproject specialized in UX work; it is backed by the same
> TARS development team.
> It is not an approved or offered Siemens FT D EU Agentic AI solution.
> Before using it, check your organization's AI, data-handling, and access policies.

## When can it be useful?

| Situation | How it can help | What remains your responsibility |
|---|---|---|
| Information is scattered | Summarize and organize sources and open questions | Verify sources and interpretations |
| We start drawing screens too soon | Clarify the problem, value, and requirements | Decide whether we are solving the right problem |
| States are being missed | Review errors, feedback, interruption, and recovery | Assess the real context and consequences |
| UI or content is inconsistent | Review design-system and UX-writing considerations | Choose a solution that fits the context |
| Work is hard to hand off or resume | Connect decisions, sources, and changes | Resolve ownership, approvals, and open items |

You do not need the full process for every task. The full workflow starts with
the Feature Brief, but you can give one agent a concrete task on its own (see
[Working on a single task](#working-on-a-single-task)). Required approvals of
the full workflow cannot simply be skipped; phase skipping is governed.

## Five concepts you need to know

- **Agent:** an AI assistant prepared for a particular role. It is not a human
  expert and can make mistakes.
- **Skill:** a reusable method the assistant follows.
- **Workspace:** the working folder opened in VS Code.
- **Draft:** a version awaiting review, not an approved outcome.
- **MCP:** a connection between AI and, for example, Figma or a design-system
  knowledge source. A connection does not automatically grant access or write
  permission.

## How do the assistants work together?

| Step | Assistant | What to expect |
|---|---|---|
| 0. Why and for whom? | UX Requirements Engineer, with you | Feature Brief: problem, value, scope, and product-level success criteria. You own the business decisions; skip only by explicitly asking with a concrete task |
| 1. What do we know? | UX Desk Researcher; UX Data Analyst when useful; UX Research Synthesizer unless you skip it | Secondary sources, authorized analytics, and a synthesis with the insights you collected, with their limitations |
| 2. What must be true? | UX Requirements Engineer | Testable UX requirements and acceptance criteria |
| 3. How should it be organized? | UX Architect | Information architecture, navigation, and high-level user flows |
| 4. How should it work? | Interaction Designer | States, actions, feedback, control, and recovery |
| 5. How should it look and read? | Figma-GUI Designer; UX Writer | Editable design and context-appropriate content, when tools are available |
| 6. What works, and what remains uncertain? | Usability QA | Checks, completed tests, and remaining gaps |
| 7. How do we hand it off? | Documentation Writer | Traceable documentation and, when requested and access permits, a FigJam companion |

The UX Writer can collaborate during interaction design; final content should
match the agreed behavior. Figma design follows approval of the interactions
within the agreed scope. The other assistants support coordination, learning,
and system maintenance. You do not need to start all 15 agents yourself.

**Important distinctions:** desk research is not a user interview; analytics
does not prove motivation; an AI click-through test is not a usability test with
users. Source compliance, expert review, and user validation are separate forms
of evidence.

## Getting set up: VS Code + GitHub Copilot

You do not need to be a programmer. You may need IT or technical help the first
time, especially for enterprise access, PowerShell, and MCP.

### 1. Access and software

Request or check that you have:

- **GitHub Copilot access** approved by your organization, with the appropriate
  account;
- access to the [TARS-UX repository](https://code.siemens.com/evosoft_proudct_designer_team/tars-ux);
- approved installations of [Visual Studio Code](https://code.visualstudio.com/download)
  and [Git](https://git-scm.com/downloads);
- an approved **Node.js 20+** environment. Activation hooks and Core-target
  verification use it; ask for technical help if needed;
- **PowerShell 7 (`pwsh`)** for TARS-UX configuration and verification tools.
  On Windows, this is different from the older Windows PowerShell;
- permissions for any Figma, design-system, or test environments you will use.

Your Copilot account and Siemens Git access are separate. Do not use a personal
AI subscription with company data unless explicitly authorized. Model usage may
have costs or limits; check with the responsible person.

### 2. Clone the repository

1. Open the repository webpage and copy the address from **Clone**, using the
   method recommended by IT. If you are new to this, ask for help choosing
   HTTPS or SSH.
2. In VS Code, open **View → Command Palette**.
   Shortcut: Windows `Ctrl+Shift+P`, macOS `Cmd+Shift+P`.
3. Find **Git: Clone**, paste the address, and choose a local folder.
4. Sign in in the authentication window, then open the cloned folder.
5. Trust the folder only if you recognize and are authorized to use its source.

**You are in the right place when:** the README and system folders, including
`.github` and `.core`, appear in the Explorer on the left. Do not open just one
document on its own. Do not choose **Publish to GitHub**: that is not how to
publish an internal project.

### 3. Enable Copilot

1. In the VS Code Copilot menu, select **Use AI Features** or the sign-in
   option, then follow the steps for your account.
2. Open the **Chat** view. If you cannot find it, use the **View** menu.
3. Choose a model that your team allows and that is actually available to your
   account.
4. In the chat agent selector or **Chat: Open Customizations**, check that the
   repository agents appear, for example `tars-ux-ux-desk-researcher`.

Names in the interface may vary by version. Do not create new agents as part
of setup: their definitions are already in the repository. Do not run `/init`
just to start TARS-UX; it may create unnecessary files alongside the existing
instructions.

### 4. Start TARS-UX and check configuration

In the chat for this workspace, enter:

```text
TARS-UX
```

**You are ready to continue when:** the TARS-UX welcome appears with version,
domain, docs, approval, and execution settings. Agent responses start with
`TARS-UX | …`. This does not yet prove that every external tool or agent launch
works.

To get started, keep the displayed defaults and use execution mode `0` for
parallel execution. If a setting is missing, ask for guided help in chat:

```text
TARS-UX config setup quick
```

If the system reports that `pwsh` is missing or a check has failed, stop and
ask for technical help. Do not treat a skipped check as successful setup. Do
not start by changing domain, licensing, or automatic-approval settings.

## Getting started with an existing product

You do not need to copy TARS-UX Core into the product repository. Keep Core in
its own folder and chat session; register the existing product as a separate
target. If you also use TARS, keep its Core and session separate as well.

1. **Start with read-only access.** In the TARS-UX chat, provide the full local
   path to the product repository:

   ```text
   TARS-UX repository register <product-repository-path> --read-only
   ```

   The target project is now initially non-writable. If you later request
   changes, first agree which files or Figma areas may be edited. Ask for the
   initial review in chat only; do not save a report into the product
   repository.
2. **Check the selected project.** Ask for the result of
   `TARS-UX repository status`, then select the project ID:

   ```text
   TARS-UX repository select <project-id>
   ```

   The selection applies only to the current session. If the target repository
   is unclear, do not guess.
3. **Review one specific flow or screen.** For example:

   ```text
   TARS-UX reverse engineer the current sign-in and password-reset flow
   ```

   Ask the assistant to separate observable current behavior, approved UX
   documents, available research evidence, unknowns, and questions. The
   existing interface shows what happens today; by itself, it does not prove
   that this is the desired or approved solution.
4. **Only then describe the UX work to be done.** Include the user problem,
   people affected, desired outcome, available evidence, and constraints. For
   example:

   ```text
   TARS-UX We want to make password reset clearer for first-time users. Use the
   current flow and authorized feedback as evidence. First summarize the facts,
   gaps, and questions; do not design or write files until we have agreed on scope.
   ```

If `.tars-ux/project.json` does not yet exist, TARS-UX must not create it
silently. For a project where writing is authorized,
`TARS-UX repository init-tpi <path>` is a separate initialization that requires
approval; ask for technical help if the target or permission is unclear. Do not
use or modify the other Core's `.tars/` settings. See
[TARS and TARS-UX coexistence](coexistence.md).

### 5. A safe first exercise

Start TARS-UX in a new chat, then send this after startup:

```text
TARS-UX I want to clarify a UX task for a fictional internal event-registration
flow. Participants need to know whether their registration succeeded.
For now, work only on the problem, target users, and open questions.
Do not write to Figma, use real personal data, commit, or push.
Label unknown claims; do not invent research findings.
```

**Check that the assistant:** asks about gaps; separates facts from unknowns;
respects the scope; and, if a Draft was created, lets you open it. If any of
these checks fails, the exercise was not successful. Do not approve content
just to make the process continue.

## How to work with it on your own task

Explain **what decision you need help with, who is affected, what you already
know, which sources may be used, and what the agent must not do.** Reference
specific documents and authorized Figma targets. State missing information
explicitly.

For example: “We want to improve recovery from an error. Here is the current
behavior and these are our research observations. First list unknowns and risks;
do not design a new screen yet.” Discuss the result with your team.

### Working on a single task

You can ask one assistant for one concrete job, for example:

```text
TARS-UX ux-desk-researcher Publish the existing research report
docs/tars-ux/ux/research/checkout.md to FigJam. No Feature Brief; work standalone.
```

- If an input such as the Feature Brief is missing, the assistant offers to work
  without it instead of refusing. If you already said "without a brief" or
  "standalone", it does not ask again.
- The result is a `Draft` with a **Standalone task** block that lists what was
  missing, what was used instead, and the limitations.
- It does not open or close a workflow phase and does not start other
  assistants. Instead it ends with **Suggested next steps**: one to three
  assistants, the concrete task and why. You decide whether to continue.

### Approval: a content decision, not a Next button

- `TARS-UX approval` shows the active rules. By default, TARS-UX gathers the
  phase's pending human-review documents into one review bundle and opens them
  in VS Code when available. Use the `Open` links if a document did not open.
- Read the listed documents and decide whether you accept them. Reply
  `Approved` to approve all listed revisions, or
  `Rejected: <exact document path> — <reason>` to reject one item. TARS-UX
  records approval separately on each document; you do not need to edit status
  fields for verbal approval.
- A targeted rejection sends only that document for rework. Unchanged
  documents already approved in the bundle keep their approval.
- After all required artifacts resolve, the default proceeds to the next phase
  without asking a second time. This does not approve artifacts automatically:
  each human-reviewed document still needs your explicit acceptance.
- Other presets may require you to edit a file or may configure automatic
  artifact approval. **An automatic status is not human review or user
  validation.** Check the active rules before relying on it.

Documents are plain-text `.md` files. VS Code's Markdown Preview provides a
reader-friendly view. By default, briefs go under `docs/tars-ux/briefs/`, UX
work under `docs/tars-ux/ux/`, and handoff documentation under
`docs/tars-ux/features/`; other locations can be configured.

## Figma and other tools: only when needed

### What visual results should you expect?

You do not have to request every diagram separately. For relevant tasks, the
UX Architect includes hierarchy/navigation and high-level flow views; the
Interaction Designer shows detailed flows and states; the Figma-GUI Designer
creates editable screens and variants. Research synthesis includes an affinity
or evidence-to-insight map, quantitative analysis includes appropriate charts,
and documentation reuses current visuals or adds a useful overview.

Other agents add visuals when useful, for example an annotated QA screenshot,
a scope map or a dialogue tree. A tiny text correction does not require a
decorative diagram. User journey maps and invented technical architecture are
not outputs.

Expect an editable source, a short textual explanation, source references and
the checks actually performed. Charts also need accessible data tables. If the
assistant can supply only Mermaid source but cannot render it, rendering stays
pending; it is not a verified finished diagram. FigJam writes still require
your confirmed target and actual readback. The same rules apply to standalone
tasks. See [Visual Outputs](../.core/instructions/visual-outputs.md).

If Figma access, writing, upload or inspection fails, the assistant always offers
an **HTML alternative** alongside restoring access: a browser-openable diagram,
visual report or prototype made from authorized available sources. You choose
whether to use it and where to save it. It is not a Figma file, and it cannot
prove that an inaccessible original design works. Missing source material is
still a gap; if browser preview is unavailable, the HTML stays visually unverified.

### Choosing the GUI design tool

The Figma-GUI Designer asks which tool to design with: **Figma** (default,
editable frames), **Open Design** (HTML/JSX artifacts through its local MCP
server) or the **Siemens iX Agent** (an Angular + iX code prototype generated
through its command line after you approve the exact command). Open Design and
the iX Agent must be installed on your machine and connected per user; see
[MCP setup](../.core/configs/mcp-setup.md) § Optional Design Tools. Both run
their own AI model, so the assistant asks before sending project content. Their
output is labeled as not an editable Figma design, and it goes through the same
accessibility, design-system and QA checks.

The **Siemens iX MCP** supplies component documentation and icons; it is not the
**Siemens iX Agent** application and cannot generate a prototype by itself.
Installing an app or configuring a server does not prove that the agent can
reach it. The assistant checks the chosen tool, records its actual capabilities,
and confirms the target and data/model permissions before work. If it fails,
you choose whether to restore access, use another tool or use local HTML;
switching is never automatic. Accessibility notes for non-Figma outputs go in
the specification, not in claimed Figma annotations. Outputs remain Draft and
engineering owns production implementation.

### Tool access

You do not need Figma or a Siemens MCP connection for the initial
problem-clarification exercise. Integrations may be offered at startup: use
only approved providers, and ask for help disabling unused local connections.

- **Figma:** the repository specifies the remote Figma MCP server
  (`https://mcp.figma.com/mcp`); you sign in to Figma yourself in the browser
  window that opens. If an assistant cannot reach Figma, it offers to help set up
  the connection, gives short steps, or continues without Figma. The local
  Desktop server is an alternative for reading only; ask someone to check
  current plan and access requirements.
- **VS Code MCP:** use **MCP: List Servers** or **MCP: Add Server** with
  technical assistance to check discovery and connectivity. A configuration
  file's existence does not prove that a server is working.
- **Siemens iX / Element:** this requires an approved Node.js 20+ environment,
  an appropriate token, and settings compatible with the project's design
  system version. Do not guess or paste tokens into chat.
- **Read and write are separate:** first try reading an authorized file. Before
  editing, name the target file and editable area, and preserve a recoverable
  prior version. A design library is not automatically an authorized work
  target.
- **FigJam:** you can request a visual companion, with one idea per sticky.
  This needs an available write tool and separate target authorization; Markdown
  does not automatically become a board. Open and verify created content.
- **Browser testing:** this requires an authorized test environment and test
  data. Do not authorize deletion of production data, purchases, or real
  messages.

For technical background, see [MCP setup](../.core/configs/mcp-setup.md).

## Optional persona-based AI walkthrough

Usability QA can review an approved task from a research-backed persona's
perspective. Before starting, it asks you to define the persona/task and:

- **Urgency:** no time pressure or the actual task pressure; whether interface
  urgency/persuasion cues are relevant, their legitimate purpose and limits.
- **Five-second check:** no or yes. If yes, choose an AI first-impression
  heuristic or an actual authorized participant test, with a defined target.
- **Cultural/nationality relevance:** no or yes. If yes, identify the relevant
  context/groups, research question and available supporting evidence.

Missing answers are not defaulted; the walkthrough waits. These choices do not
waive mandatory accessibility, runtime or participant checks. The report keeps
observed interface evidence separate from simulated interpretations. AI does not
measure a person's five-second reaction, establish national psychology or prove
user behavior. Relevant personas can be compared and rerun after changes, with
uncertainties preserved. This extends Usability QA, not the agent count or gates.

## Native desktop and mobile apps

If your target is an installed desktop or mobile app, tell TARS-UX which
platforms, versions and devices you support. Without this, it asks rather than
guessing. Interaction Designer then specifies each platform separately (menus,
shortcuts such as Cmd versus Ctrl, back navigation, gestures, safe areas, system
text size), offline work with visible sync status, and OS permission requests
with denied and revoked paths. Figma-GUI Designer presents these per platform and
annotates them for VoiceOver, TalkBack, Narrator or Orca. Usability QA tests the
release-configured build on the platform matrix and reports untested platforms
as unverified. Signing, packaging and store release remain engineering work.
Browser-only web products do not use this skill.

## Accessibility reviews (WCAG 2.2)

- **While designing,** the Figma-GUI Designer checks contrast, non-color cues,
  focus visibility, target size, reflow, and labels, and adds accessibility
  annotations to the Figma layers: accessible name, role, states, headings,
  landmarks, focus order, and keyboard behavior. Check them in Figma's
  annotation view; they are proposals for review, not verified behavior.
- **During review,** Usability QA works through an itemized WCAG 2.2 checklist
  of names and ARIA labels, roles and structure, and keyboard and focus. A design
  can only show that something is *specified*; real behavior needs a running
  build.
- **Every report starts with the evaluation environment:** operating system,
  browser, and tool versions. Prepare these tools, or the assistant will ask you
  to install them from the official source and wait:

| Tool | Used for | Platform |
|---|---|---|
| NVDA (2025.1.1 or newer) | Screen reader | Windows |
| Narrator | Built-in screen reader | Windows |
| Accessibility Insights for Web | Automated and assisted checks | Chrome extension |
| HeadingsMap | Headings and landmarks | Chrome extension |
| Colour Contrast Analyser | Contrast measurement | Windows, macOS |

On a Mac, VoiceOver can be used as a substitute, but the report labels it as
such, and NVDA/Narrator testing stays an open item.
Always check the available write capabilities and costs in the client you are
using; a Figma read connection does not prove editing is available.

### Inclusive imagery: separate from WCAG

When photos, illustrations or generated images depict people, the designer and
reviewer also check representation (R1–R7): identities must not be inferred or
invented; group faces must not be duplicated; roles must avoid stereotypes;
text and cultural symbols must be accurate; assistive devices, clothing and
physical interaction must be realistic; the setting must fit the stated
context; and alt text must not guess sensitive identity attributes.

These are advisory judgments, reported as `Pass`, `Concern`, `Unverified` or
`Not applicable — <reason>`, separately from WCAG results. The reviewer links
concerns to the image source or generation record and a responsible owner.
AI cannot establish acceptance by the depicted community; that remains
unverified until relevant people provide feedback. Approved or authorized real
assets are preferred; generating imagery requires confirmation of use and cost.

### Screenshot evidence for review findings

For each visual problem found in a Figma design, prototype or running UI,
reviewers capture the actual problem state when authorized and technically
possible. This applies to usability, accessibility and design-system reviews,
not only the final QA report.

- Expect a finding ID, target/revision, environment, state or reproduction
  steps, capture time and a linked screenshot. The affected area is marked,
  with the original retained, or identified by a locator and caption.
- Evidence is stored beside the report in `<feature>-evidence/`, named
  `<finding-id>-<before|after>-<environment-id>.png`. A re-test captures the
  after state with comparable viewport and data, recording the tested revision.
- Confirm storage, access and retention before capture. Use synthetic data;
  exclude credentials, personal information and unrelated content.
- If capture is forbidden or unavailable, the finding stays and explicitly
  says `Screenshot: not captured — <reason>`. A recreated image or HTML
  alternative must never stand in for observed evidence.
- Non-visual issues need appropriate evidence: keyboard sequences,
  accessibility-tree values, logs or user-reported screen-reader observations.
  A screenshot alone does not prove accessibility or runtime behavior.

## If you get stuck

| Symptom | First safe step |
|---|---|
| You cannot clone the repository | Request Git access; check corporate network/VPN and authentication |
| Copilot is unavailable | Ask someone to check your account, subscription, and organization permissions |
| Agents do not appear, or Figma does not work | Open the `tars-ux` folder itself as the workspace (**File → Open Folder**), not a parent folder that contains it; register the product folder with `TARS-UX repository register <path>` |
| An agent fails with "Model … is not available" | A personal agent (for example in `~/.github/agents`) names a model that does not exist; remove its `model:` line so it inherits the selected model |
| Agent launch reports a model error | Try **Developer: Reload Window** and check available models; do not add `model: auto` to an adapter |
| TARS-UX does not respond as TARS-UX | Check the workspace and loaded instructions; try a new chat and report persistent failures |
| MCP returns 401/403 or requests sign-in | Check permissions and authentication; do not treat a denied source as reviewed |
| Figma writing or browser access is unavailable | Request the appropriate integration or agree to an explicitly narrower review; this is not a completed test |
| Open Design or the iX Agent cannot be reached | Check the installed app/daemon or CLI and the per-user setup; choose access restoration, another design tool or local HTML explicitly |
| A review finding has no screenshot | Check the reported capture limitation and storage permissions; keep the finding and its available evidence rather than inventing an image |
| The assistant says a Feature Brief or other input is missing | Choose standalone work for a concrete task, or let it create the missing input first |
| An accessibility tool is missing or outdated | Install it from the official link the assistant gives; until then, the dependent checks stay unverified |
| It would change many files or write to the wrong target | Stop, clarify the target folder and scope, and do not approve the operation |

When reporting a problem, include system and client versions, the step, expected
and actual results, and a redacted error message. Do not send tokens or
sensitive screenshots.

Agent launch through model inheritance in VS Code has not been established for
all configurations in this project; reloading the window is a suggestion, not
a guaranteed fix.

## Data, saving, and collaboration

Share only authorized data. Before using interviews, analytics, or screenshots,
check required anonymization, access, and retention conditions. Your company's
AI policy matters more than whether a file can technically be uploaded.

Saving creates a local file. A **commit** records a local version; a **push**
uploads it to the specified remote repository. Neither is UX approval. Do not
push outside your team's process, and do not click **Discard Changes** on
changes you do not recognize. Before updates, save and reconcile your own work;
ask for help when conflicts occur. Do not change TARS-UX Core behavior to suit
one project's preference.

### Using existing SharePoint documents in Desk Research

The Desk Researcher can inspect a bounded SharePoint document library that you
already have permission to access by using its OneDrive-synchronized local
folder. Use the library's **Sync** or **Add shortcut to OneDrive** action, wait
for the requested files to be locally available, and add only that folder to
the VS Code workspace (**File → Add Folder to Workspace**). Then give the agent
the exact folder and file scope. Keep confidential source files outside the
TARS-UX Git repository.

This reuses your existing SharePoint/OneDrive access; it does not create a new
MCP connection, grant permissions, or guarantee license availability. The
agent verifies that file contents are readable, preserves original SharePoint
links when available, and reports local-path/provenance limitations. It searches
only the folder you authorize, not the whole SharePoint tenant. Follow company
AI, data-handling, and retention policies. The SharePoint Embedded extension is
for developing Embedded apps and does not provide access to ordinary SharePoint
libraries. See [MCP and internal research source setup](../.core/configs/mcp-setup.md#sharepoint-research-sources-onedrive-sync).

## Other environments at a glance

- **GitHub Copilot CLI:** a terminal-based interface; get technical help with
  setup and follow the [CLI guide](../.github/TARS-UX-CLI.md).
  **Reported limitations (2026-11-02):** Figma MCP is blocked in the user's CLI
  setup. Separately, [Copilot CLI issue #5025](https://github.com/github/copilot-cli/issues/5025)
  reports missing Code Connect data in specific versions while other Figma calls
  worked. It does not establish a general outage or the cause of this user's
  blocker. When blocked, the assistant offers a local HTML alternative and
  waits for your choice. Figma publication remains pending.
- **Claude Code:** separate access and costs; follow the
  [Claude entrypoint](../CLAUDE.md) and its commands.
- **AWS Kiro:** the [Kiro entrypoint](../.kiro/steering/tars-ux.md) provides
  routing; in the CLI, also follow the TARS-UX CLI bootstrap rules.

The roles share a canonical source, but models, tools, and permissions differ.
A successful trial on one platform does not prove another platform works.

## When are you ready for a real task?

- [ ] You have an authorized account and data; the repository and chat open.
- [ ] TARS-UX loads, and an actual agent task completes without error.
- [ ] You can open, review, and approve a Draft according to the applicable rules.
- [ ] You have tested the capabilities and target permissions of any external tools you plan to use.
- [ ] You know what remains unverified, who will decide about it, and whom to ask for help.

If a necessary item is not met, work only within the scope that has been
verified and authorized. This guide has not been validated with first-time
users; refine it based on the team's first setup experience.

## Sources and updates

Official sources checked for the VS Code/Copilot interface, 2026-10-08
(not rechecked in r7):
[Copilot setup](https://code.visualstudio.com/docs/setup/copilot),
[Git clone](https://code.visualstudio.com/docs/sourcecontrol/repos-remotes),
[custom agents](https://code.visualstudio.com/docs/agent-customization/custom-agents),
[MCP management](https://code.visualstudio.com/docs/agent-customization/mcp-servers).
Microsoft Learn search was unavailable in this session; the cited VS Code
documentation was read directly.

TARS-UX rules: [README](../README.md),
[activation](../.core/instructions/tars-activation.md),
[workflow](../.core/instructions/workflow.md), and
[approval](../.core/instructions/approval-governance.md),
[standalone tasks](../.core/instructions/standalone-tasks.md), and
[accessibility review](../.core/skills/ux/review-accessibility.md).
When updating this guide, preserve the previous version and record the reason
and source.
