# TARS CLI Bootstrap

> **System version:** `4.3.0`

Single entrypoint for Copilot CLI / non-VS Code environments.
Canonical behavior is defined in `.core/instructions/tars-activation.md`, `.core/instructions/workflow.md`, and `.core/instructions/outcome-integrity.md`.
For low-token repo orientation, prefer `.core/registry/knowledge-map.md` before `.core/instructions/reference.md`, but treat the map as navigational only: mandatory instruction loads, gates, and status checks still resolve from canonical sources.

---

## Quick Start

Use `TARS:<command>` format.

Bootstrap contract: in GitHub Copilot CLI and other non-editor CLI surfaces, user input that is exactly `TARS` or starts with `TARS:` must load this file before any non-bootstrap reply.

No clarification question may precede the bootstrap sequence. If input is exactly `TARS` or starts with `TARS:`, dispatch is immediate and unconditional — the bootstrap flow must execute before any other content is returned to the user.

Trigger matching is case-sensitive: `TARS` (all caps) is the only valid trigger. Lowercase `tars` or mixed-case variants do not activate the bootstrap sequence.

If bare `TARS` does not trigger anything in Copilot CLI, retry with `TARS:help` or a direct command such as `TARS:feature <desc>`. Some CLI sessions do not reliably auto-load the bootstrap context for the bare trigger.

Examples:

- `TARS:feature Add CSV export`
- `TARS:validate`
- `TARS:document`
- `TARS:help`

Bare `TARS` is still an activation trigger and must never be treated as generic conversation.

---

## Activation Rules

On first invocation:

1. Show TARS Welcome Message.
2. Optionally run `tools/validate-system-health.ps1 -UpdateNotice` once and, when non-empty, append output inline on the top Welcome line after the current version.
3. Apply Humor + Execution Mode startup gate behavior.
4. Read the local licensing mode and show `Licensing: <effective-mode>`.
5. Run `tools/manage-approval-config.ps1 -Action status` and show
	`Approval gates: <active-preset>` without mutation or internal source labels.
6. Read domain config.
7. Route command.

For canonical wording and routing table, use `.core/instructions/tars-activation.md`.

---

## CLI Non-Negotiables

- One response = one phase.
- Draft Gate always before Phase Entry Gate.
- After a gate message/question: stop and wait for user reply.
- Never complete phase N and start N+1 in same response.
- God Mode skips optional prompts only; gates stay fully active.
- Default user communication: minimal, terse, 1-5 short lines unless detail is requested.
- End each TARS user-facing message with compact footer `T:<n>`.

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

- `TARS:feature <desc>` → full UX workflow
- `TARS:validate` → usability QA validation
- `TARS:ux-data-analyst <question>` → conditional quantitative UX analysis via `init-analysis`
- `TARS:security` → accessibility + safety review (usability QA)
- `TARS:document` → documentation writer
- `TARS:learning` → standalone Learning Agent coaching mode
- `TARS:learning-quick` → concise quick-win learning loop
- `TARS:learning-path` → continue personalized learning path
- `TARS:learning-reset` → reset learning session context
- `TARS:repair` → maintainer self-repair (`tools/self-repair.ps1`)
- `TARS:config-setup` → guided config setup (`tools/setup-configs.ps1 -Interactive`)
- `TARS:config-setup quick` → guided setup for missing configs (`tools/setup-configs.ps1 -Interactive -Quick`)
- `TARS:config-setup <config-name>` → guided setup for one supported config (`tools/setup-configs.ps1 -Interactive -ConfigName <config-name>`)
- `TARS:config-audit` → template-backed config audit (`tools/setup-configs.ps1 -Audit`)
- `TARS:licensing` → read-only licensing governance status and help
- `TARS:set licensing <0|1|2|3|4|named-mode>` → set and store a named licensing mode
- `TARS:set licensing_governance.mode <named-mode>` → set the canonical licensing key
- `TARS:approval` → show active approval preset and detailed rules
- `TARS:approval-presets` → compare available approval presets
- `TARS:approval <preset-name>` → preview an approval preset without activation
- `TARS:set approval <preset-name>` → activate an approval preset
- `TARS:configure approval` → guided custom approval preset creation or replacement
- `TARS:analyze` → UX requirements engineer
- `TARS:reconstruct <scope>` → evidence-backed experience reconstruction
- `TARS:optimize` → system optimizer
- `TARS:learn` → maintainer
- `TARS:token` → token usage estimate
- `TARS:godmode <desc>` → optional prompts skipped, gates unchanged
- `TARS:mode` → show current execution mode + source
- `TARS:mode <0|1|2|3>` → set session execution mode override
- `TARS:resume` → resume state from `docs/state/`
- `TARS:status` → show in-progress workflow status
- `TARS:help` → command help

---

## State and Persistence

- Session state file: `docs/state/<feature-name>.md`
- Audit log file: `docs/state/audit-log.md`

If direct file editing is unavailable, output exact file content with target path for manual save.

---

## Tool Fallback Rule

When a tool is unavailable in CLI:

1. Do not silently skip.
2. Provide the equivalent manual command.
3. Mark it as `[CLI: manual step required]`.

---

## References

- VS Code entrypoint: `.github/copilot-instructions.md`
- Claude entrypoint: `CLAUDE.md`
- Activation protocol: `.core/instructions/tars-activation.md`
- Workflow gates: `.core/instructions/workflow.md`
- Full catalog: `.core/instructions/reference.md`
