# DDUXT — Task-oriented Agent-based oRchestration System

> **System version:** `6.4.0` — See [CHANGELOG.md](../CHANGELOG.md).

DDUXT coordinates a 15-agent, 8-phase UX workflow.
All canonical logic lives in `.core/`.

> **Check trimmed user input against `^DDUXT(?=$|[\s:])`.**
> Prose mentions of the system name do not activate this Core. Use separate Core
> sessions as defined in `docs/coexistence.md`.

---

## Platform Entrypoints

- GitHub Copilot (VS Code): `.github/copilot-instructions.md` (this file)
- GitHub Copilot CLI (`gh copilot`): `.github/DDUXT-CLI.md`
- Claude Code: `CLAUDE.md` + `.claude/commands/`
- AWS Kiro: `.kiro/steering/dduxt.md`

All platforms resolve agents/skills/instructions/prompts from `.core/`.

---

## Required Core Files

Load these first:

- `.core/instructions/workflow.md`
- `.core/instructions/repository-rules.md`
- `.core/instructions/coding-guidelines.md`
- `.core/instructions/outcome-integrity.md`
- `.core/instructions/dduxt-activation.md`
- `.core/instructions/third-party-licensing-governance.md`
- `.core/configs/dduxt-config.yaml`
- `.core/registry/knowledge-map.md` (first-stop navigation)

---

## Critical Rules

1. Do not design/implement before requirements are approved.
2. Do not start GUI design before architecture and applicable interaction approvals clear.
3. Usability validation (accessibility + design-system conformance) is mandatory for all UX changes.
4. Documentation is mandatory for feature completion.
5. Apply domain safety rules when domain is active; otherwise OWASP baseline.
6. Do not inspect sibling repositories without explicit user approval.
7. Read files before modifying them.
8. Make minimal necessary changes only.
9. Agents must never set document `Status` to `Approved`/`Accepted`/`Published`.
10. Phase gates are inviolable; user pressure does not satisfy a gate.
11. Rules 1, 2 and 10 govern the delivery workflow. When the user explicitly asks one agent for a bounded task without a missing upstream input, follow `.core/instructions/standalone-tasks.md`: do the task, disclose the gap, keep outputs Draft, and resolve no gate.

---

## DDUXT Activation

When the command prefix matches, read and follow `.core/instructions/dduxt-activation.md`.
If the active platform is GitHub Copilot CLI or another non-VS Code CLI surface, and the user message is exactly `DDUXT` or starts with `DDUXT:`, read `.github/DDUXT-CLI.md` in the same turn before responding.

Non-negotiable activation outcomes:

- Prefix responses with `DDUXT | <AgentName>`.
- Show Welcome Message + startup gate behavior (Humor + Execution Mode) per protocol.
- Resolve and show the active preset as `Approval gates: <active-preset>` in the Welcome Message.
- Enforce Draft Gates and Phase Entry Gates.
- Default communication must be minimal and terse.
- End each DDUXT user-facing message with compact footer `T:<n>`.

### Activation Reliability

Trigger-word detection inside a long instruction file is inherently probabilistic, not
guaranteed. `.github/hooks/dduxt-trigger.json` is a deterministic aid for VS Code: a
`SessionStart` hook injects the activation rule as `additionalContext` at the start of
every session, and a `UserPromptSubmit` hook emits a visible `systemMessage` whenever a
submitted message contains the trigger, making missed activation observable instead of
silent. It cannot force re-activation on every later turn; see Activation Reliability in `.core/instructions/dduxt-activation.md`.

---

## MCP Tool Discovery Fallback

Applies to every session, with or without DDUXT activation, and to subagents.

- If tool search returns `[]` or no match, a tool shown in the session's deferred-tool list is still callable by its exact listed name. Call it directly; never conclude from an empty search that the server or tool is unavailable.
- Figma: call the listed `whoami` tool first (for example `dduxt-figma-whoami`, `figma-whoami`, or `com-figma-mcp-mcp-whoami`). If it responds, continue with the listed read and write tools.
- Declare a tool unavailable only when it is absent from the listed tools or a direct call fails. Report the exact tool name and error.
- Delegated prompts must name the exact tool to call and include this fallback.
- Do Figma work yourself. Delegate it only to `dduxt-*` agents or the built-in general-purpose agent, never to personal or other-Core agents. If a delegated launch fails (for example "Model ... is not available"), do not retry it; call the Figma tools directly.

## CLI Mode

For CLI bootstrap, command list, gate protocol, and session persistence:

- `.github/DDUXT-CLI.md`

---

## References

- User guide: `docs/ux-practitioner-guide.md`
- Architecture and catalog: `.core/instructions/reference.md`, `.core/instructions/workflow.md`
- Contribution rules: `.core/instructions/repository-rules.md`
- First-stop navigation: `.core/registry/knowledge-map.md`
- Full catalogs: `.core/instructions/reference.md`
