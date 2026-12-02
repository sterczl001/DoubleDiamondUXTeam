# Running DDUXT alongside other Cores

Status: Draft
Revision: r3
Date: 2026-10-08
Author: DDUXT System Optimizer
System version: 6.4.0

Previous revision: r2 (snapshot preserved in the Copilot session workspace).

## Supported architecture

Keep DDUXT in its own folder and open it in its own VS Code window or provider
session. Each session selects one Core and its own root. A product repository may
be registered from more than one Core only with explicit permission, but each
Core's instructions, registries, settings, approval evidence and outputs are never
merged.

| Surface | DDUXT ownership |
|---|---|
| Chat / CLI activation | `DDUXT`, `DDUXT <request>`, `DDUXT:<command>` |
| Responses | `DDUXT | <Role>` |
| Host agent file identifiers | `dduxt-<canonical-role>` (files and internal role IDs stay stable) |
| Distinct support-agent display names | `DDUXT Workflow Coordinator`, `DDUXT Prompt Specialist`, `DDUXT Learning Coach`, `DDUXT Knowledge Maintainer`, `DDUXT System Optimizer` |
| Claude wrappers | `/dduxt-feature`, `/dduxt-analysis`, `/dduxt-help`, etc. |
| Core identity | `dduxt-core` |
| Product-local intelligence | `.dduxt/project.json`, instructions, knowledge and config |
| Product approval settings | `.dduxt/config/approval.config.json` |
| Product Git gate override | `dduxt.gate-policy.yaml` |
| Default artifacts | `docs/dduxt/briefs/`, `ux/`, `features/`, `adr/`, `state/` |
| MCP instances | `dduxt-figma` |
| Runtime stores | `.core/runtime/dduxt/` inside the selected DDUXT Core |

Canonical role names such as `orchestration`, `prompt-writer`,
`learning`, `maintainer` and `agent-system-optimizer` remain internal registry
identifiers, not shared host-agent display names. Package names and provider tool IDs are unchanged.
Mutating Core tools run the Node selected-Core check before writes; supplying
another system's root is rejected. Node.js is required alongside PowerShell for
these tools. The root check does not grant authorization to edit product files.
Internal source filenames such as `dduxt-config.yaml` and `dduxt-activation.md`
remain under the DDUXT Core; they do not identify globally shared settings.

Do not copy two Cores into one root: `.core/`, `AGENTS.md`, `CLAUDE.md`,
`.github/copilot-instructions.md` and provider entrypoints would overlap.
Do not load two sets of always-on instructions in one chat or multi-root agent
session. Register the product from each Core separately with explicit permission.
Do not scan sibling repositories to discover another Core.

## Activation boundary

Trim leading whitespace, then require the case-sensitive prefix
`^DDUXT(?=$|[\s:])`. Lowercase variants, prose mentions, and `DDUXTfoo` do not
activate this project.
Explicitly selecting a `dduxt-*` agent or Claude command is a separate entry.

The Local VS Code hook configuration uses the Node script in
`tools/hooks/dduxt-hook.js`; Node must be available in the hook host.
The Kiro matcher uses the same prefix rule. The script tests establish actual
matching and JSON output, not delivery by every installed provider/harness.
Check hook discovery/events/output with the selected session target.
Copilot SDK/CLI and Claude hook schemas differ from Local VS Code; this Local
configuration is not evidence that their runtime hook delivery works.
Their explicit command/bootstrap entrypoints remain required.

**Host limitation:** another Core's or a user-global hook matching the same prefix
can still fire in a DDUXT session. This repository cannot prevent that. Keep
sessions scoped to the selected Core; inspect global/parent/plugin customizations
and disable or scope the conflicting hook in the DDUXT session. If the host cannot
isolate them, use separate profiles or clients.

## Shared product and collaboration boundaries

The UX schema requires `.dduxt` and `dduxt-core`. Do not consume another Core's
statuses as UX approval. Shared neutral
project facts require an explicit authorized source; other Core bootstrap/routing
entrypoints must not be auto-loaded as project instructions.

Artifacts default to the UX-owned tree even for single-layer designs. References
to implementation READMEs do not authorize replacing them. A custom path must
be explicitly UX-owned and validated; a coordinated update of a shared document
or board is a separate task with owner, edit scope and recoverable revision.

Namespacing is not a write lock. Before simultaneous product work, partition edit
scopes, read current revisions, preserve prior versions and stop on conflicts.
Do not concurrently commit/push or edit the same Figma nodes without coordination.
Separate windows do not prevent Git conflicts in a shared working directory;
agree on serialized writes or separately authorized working copies.

## Verification and limitations

Run `node --test tools/test-namespace-*.js` and the existing Node suite.
PowerShell adapter generation/system checks must also run in an available approved
environment; Node checks do not substitute for them. A genuine two-Core host
trial remains required to validate customization isolation and shared-project work.
No automated test here certifies product usability.

Sources: repository bootstrap, identity schemas, approval and docs-path contracts;
[VS Code hooks](https://code.visualstudio.com/docs/agent-customization/hooks),
reviewed 2026-10-08.
