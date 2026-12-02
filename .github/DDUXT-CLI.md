# DDUXT CLI Bootstrap

> **System version:** `6.4.0`

Single entrypoint for Copilot CLI / non-VS Code environments.
Canonical behavior is defined in `.core/instructions/dduxt-activation.md`, `.core/instructions/workflow.md`, and `.core/instructions/outcome-integrity.md`.
For low-token repo orientation, prefer `.core/registry/knowledge-map.md` before `.core/instructions/reference.md`, but treat the map as navigational only: mandatory instruction loads, gates, and status checks still resolve from canonical sources.

---

## Quick Start

Use `DDUXT:<command>` format.

Bootstrap contract: in CLI surfaces, trimmed input matching
`^DDUXT(?=$|[\s:])` must load this file before any non-bootstrap reply.
No clarification question may precede bootstrap for a valid UX command prefix.
Use separate Core folders and sessions as described in `docs/coexistence.md`.

Trigger matching is case-sensitive: `DDUXT` (all caps) is the only valid trigger.
Lowercase or mixed-case variants, prose mentions and longer names do not activate.

If bare `DDUXT` does not trigger anything in Copilot CLI, retry with `DDUXT:help` or a direct command such as `DDUXT:feature <desc>`. Some CLI sessions do not reliably auto-load the bootstrap context for the bare trigger.

Examples:

- `DDUXT:feature Add CSV export`
- `DDUXT:validate`
- `DDUXT:document`
- `DDUXT:help`

Bare `DDUXT` is still an activation trigger and must never be treated as generic conversation.

---

## Activation Rules

On first invocation:

1. Show DDUXT Welcome Message.
2. Optionally run `tools/validate-system-health.ps1 -UpdateNotice` once and, when non-empty, append output inline on the top Welcome line after the current version.
3. Apply Humor + Execution Mode startup gate behavior.
4. Read the local licensing mode and show `Licensing: <effective-mode>`.
5. Run `tools/manage-approval-config.ps1 -Action status` and show
	`Approval gates: <active-preset>` without mutation or internal source labels.
6. Read domain config.
7. Route command.

For canonical wording and routing table, use `.core/instructions/dduxt-activation.md`.

---

## CLI Non-Negotiables

- One response = one phase.
- Draft Gate always before Phase Entry Gate.
- After a gate message/question: stop and wait for user reply.
- Never complete phase N and start N+1 in same response.
- God Mode skips optional prompts only; gates stay fully active.
- Explicitly requested, bounded single-agent tasks follow `.core/instructions/standalone-tasks.md`; their outputs stay Draft and resolve no gate.
- Default user communication: minimal, terse, 1-5 short lines unless detail is requested.
- End each DDUXT user-facing message with compact footer `T:<n>`.

---

## CLI Draft Gate Sequence

For every approval-dependent prerequisite:

1. Observe local file existence and status, then invoke `.core/skills/shared/verify-authoritative-approval.md` with the IC-01@1 input. Do not reproduce Git, policy, audit, or authoritative-content logic in the CLI adapter.
2. Consume IC-04@1 exactly as defined by `.core/instructions/workflow.md`: preserve local `Approved`, `Accepted`, and `Published` behavior for `policy-disabled`; require authoritative `Approved` and use authoritative content on enabled `pass` or `warn-pass`; stop on `block`; route only `missing-everywhere`; and treat unknown or incomplete output as blocking.
3. Emit the verifier's compact enabled-policy message unchanged so policy and repository evidence remain present. On `warn-pass`, show the warning before the unchanged Phase Entry Gate. On `block` or `route`, stop the response and do not advance phases.
4. For multiple prerequisites, complete all required verifications and stop all work if any result blocks or routes. Never use local content to replace authoritative content while policy is enabled.

If enabled verification or its durable audit cannot complete in CLI, fail closed. Tool fallback must not weaken this gate.

---

## Command Reference

- `DDUXT:feature <desc>` → full UX workflow
- `DDUXT:validate` → usability QA validation
- `DDUXT:ux-data-analyst <question>` → conditional quantitative UX analysis via `init-analysis`
- `DDUXT:design-system-author <sources>` → standalone DESIGN.md authoring in the product repository root
- `DDUXT:ux-persona-builder <inputs>` → standalone virtual personas from authorized research files
- `DDUXT:synthesize-insights <inputs>` → research insight synthesis via `init-analysis`
- `DDUXT:security` → accessibility + safety review (usability QA)
- `DDUXT:document` → documentation writer
- `DDUXT:learning` → standalone DDUXT Learning Coach mode
- `DDUXT:learning-quick` → concise quick-win learning loop
- `DDUXT:learning-path` → continue personalized learning path
- `DDUXT:learning-reset` → reset learning session context
- `DDUXT:repair` → maintainer self-repair (`tools/self-repair.ps1`)
- `DDUXT:config-setup` → guided config setup (`tools/setup-configs.ps1 -Interactive`)
- `DDUXT:config-setup quick` → guided setup for missing configs (`tools/setup-configs.ps1 -Interactive -Quick`)
- `DDUXT:config-setup <config-name>` → guided setup for one supported config (`tools/setup-configs.ps1 -Interactive -ConfigName <config-name>`)
- `DDUXT:config-audit` → template-backed config audit (`tools/setup-configs.ps1 -Audit`)
- `DDUXT:licensing` → read-only licensing governance status and help
- `DDUXT:set licensing <0|1|2|3|4|named-mode>` → set and store a named licensing mode
- `DDUXT:set licensing_governance.mode <named-mode>` → set the canonical licensing key
- `DDUXT:approval` → show active approval preset and detailed rules
- `DDUXT:approval-presets` → compare available approval presets
- `DDUXT:approval <preset-name>` → preview an approval preset without activation
- `DDUXT:set approval <preset-name>` → activate an approval preset
- `DDUXT:configure approval` → guided custom approval preset creation or replacement
- `DDUXT:analyze` → UX requirements engineer
- `DDUXT:reconstruct <scope>` → evidence-backed experience reconstruction
- `DDUXT:optimize` → system optimizer
- `DDUXT:learn` → maintainer
- `DDUXT:token` → token usage estimate
- `DDUXT:godmode <desc>` → optional prompts skipped, gates unchanged
- `DDUXT:mode` → show current execution mode + source
- `DDUXT:mode <0|1|2|3>` → set session execution mode override
- `DDUXT:resume` → resume state from `docs/dduxt/state/`
- `DDUXT:status` → show in-progress workflow status
- `DDUXT:help` → command help

---

## State and Persistence

- Session state file: `docs/dduxt/state/<feature-name>.md`
- Audit log file: `docs/dduxt/state/audit-log.md`

If direct file editing is unavailable, output exact file content with target path for manual save.

---

## Tool Fallback Rule

### Reported limitations: Figma MCP in Copilot CLI

As of 2026-11-02, the user reports that Figma MCP cannot be used in their
Microsoft/GitHub Copilot CLI setup. Separately, open
[Copilot CLI issue #5025](https://github.com/github/copilot-cli/issues/5025)
reports empty Code Connect data in versions 1.0.89, 1.0.90, 1.0.90-7 and
1.0.92-2, although other Figma calls reportedly worked. The issue does not
establish a general Figma MCP outage or the cause of the user's blocker; its
root cause and a fixed version are unconfirmed. Do not assign a cause without
evidence.

Check actually listed capabilities and preserve exact errors; an empty search
alone does not establish that a listed tool is unavailable. Do not promise a
Figma/FigJam result until the required operations work. If blocked, always offer
the HTML alternative in `.core/instructions/visual-outputs.md`, wait for the
user's choice and output location, and keep canvas publication pending.

When a tool is unavailable in CLI:

1. Do not silently skip.
2. Provide the equivalent manual command.
3. Mark it as `[CLI: manual step required]`.

---

## References

- VS Code entrypoint: `.github/copilot-instructions.md`
- Claude entrypoint: `CLAUDE.md`
- Activation protocol: `.core/instructions/dduxt-activation.md`
- Workflow gates: `.core/instructions/workflow.md`
- Full catalog: `.core/instructions/reference.md`
