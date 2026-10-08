# TARS and TARS-UX: coexistence and migration

Status: Draft
Revision: r2
Date: 2026-10-08
Author: TARS-UX System Optimizer
System version: 5.0.0

Previous revision: r1 (snapshot preserved in the Copilot session workspace).
This revision distinguishes TARS-UX support-agent display names from generic
TARS role names; source: approved agent-name-disambiguation brief FB-001.

## Supported architecture

Keep the two Core repositories in separate folders and open separate VS Code
windows / provider sessions. Each session selects one Core and its own root.
Both may register the same authorized product repository, but their instructions,
registries, settings, approval evidence and outputs are never merged.

| Surface | TARS-UX ownership |
|---|---|
| Chat / CLI activation | `TARS-UX`, `TARS-UX <request>`, `TARS-UX:<command>` |
| Responses | `TARS-UX | <Role>` |
| Host agent file identifiers | `tars-ux-<canonical-role>` (files and internal role IDs stay stable) |
| Distinct support-agent display names | `TARS-UX Workflow Coordinator`, `TARS-UX Prompt Specialist`, `TARS-UX Learning Coach`, `TARS-UX Knowledge Maintainer`, `TARS-UX System Optimizer` |
| Claude wrappers | `/tars-ux-feature`, `/tars-ux-analysis`, `/tars-ux-help`, etc. |
| Core identity | `tars-ux-core` |
| Product-local intelligence | `.tars-ux/project.json`, instructions, knowledge and config |
| Product approval settings | `.tars-ux/config/approval.config.json` |
| Product Git gate override | `tars-ux.gate-policy.yaml` |
| Default artifacts | `docs/tars-ux/briefs/`, `ux/`, `features/`, `adr/`, `state/` |
| MCP instances | `tars-ux-figma`, `tars-ux-siemens-ix`, `tars-ux-siemens-element` |
| Runtime stores | `.core/runtime/tars-ux/` inside the selected UX Core |

Canonical role names such as `product-owner`, `orchestration`, `prompt-writer`,
`learning`, `maintainer` and `agent-system-optimizer` remain internal registry
identifiers, not shared host-agent display names. Package names and provider tool IDs are unchanged.
Mutating Core tools run the Node selected-Core check before writes; supplying
another system's root is rejected. Node.js is required alongside PowerShell for
these tools. The root check does not grant authorization to edit product files.
Internal source filenames such as `tars-config.yaml` and `tars-activation.md`
remain under the separate UX Core; they do not identify globally shared settings.

Do not copy both Cores into one root: `.core/`, `AGENTS.md`, `CLAUDE.md`,
`.github/copilot-instructions.md` and provider entrypoints would overlap.
Do not load both sets of always-on instructions in one chat or multi-root agent
session. Register the product from each Core separately with explicit permission.
Do not scan sibling repositories to discover the other Core.

## Activation boundary

Trim leading whitespace, then require the case-sensitive prefix
`^TARS-UX(?=$|[\s:])`. Plain `TARS`, `TARS:help`, lowercase variants,
prose mentioning TARS-UX, and `TARS-UXfoo` do not activate this Core.
Explicitly selecting a `tars-ux-*` agent or Claude command is a separate entry.

The Local VS Code hook configuration uses the Node script in
`tools/hooks/tars-ux-hook.js`; Node must be available in the hook host.
The Kiro matcher uses the same prefix rule. The script tests establish actual
matching and JSON output, not delivery by every installed provider/harness.
Check hook discovery/events/output with the selected session target.
Copilot SDK/CLI and Claude hook schemas differ from Local VS Code; this Local
configuration is not evidence that their runtime hook delivery works.
Their explicit command/bootstrap entrypoints remain required.

**Upstream limitation:** an older TARS trigger matching `\bTARS\b` also matches
`TARS-UX`. This repository cannot prevent another Core or user-global hook from
firing. Keep sessions scoped to the selected Core; inspect global/parent/plugin
customizations and disable or scope the conflicting hook in the UX session.
If the host cannot isolate them, use separate profiles or clients. An upstream
fix would require its owner's approval; no upstream files were inspected here.

## Shared product and collaboration boundaries

The UX schema requires `.tars-ux` and `tars-ux-core`; no `.tars` fallback is
permitted. Do not consume another Core's statuses as UX approval. Shared neutral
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

## Upgrade from 4.3.x

This is a breaking 5.0.0 change. There is no plain `TARS` alias, silent migration
or automatic approval inheritance.

1. Save and preserve the old Core and product revisions. Review local uncommitted
   files and stop on concurrent changes; do not overwrite either system's setup.
2. Update the UX Core only. Open a fresh UX-scoped session and select an available
   model. Refresh the client's agent/command discovery if necessary.
3. Remove only verified **UX-origin** legacy adapters/wrappers from your customized
   install. Never delete generic names simply because they resemble old UX files:
   they may belong to TARS. Fresh 5.0.0 checkout already contains namespaced files.
4. Create or explicitly migrate `.tars-ux/` from reviewed UX settings. Inspect the
   schema: identity key is `tars_ux_project_intelligence`, root is `.tars-ux`,
   selected Core is `tars-ux-core`; review version compatibility and every path.
   Leave the other system's `.tars/` untouched.
5. Review each existing deployment registry, UX Git policy and local approval
   setting. Rebind only the UX-owned project identity; do not import approval
   presets or policy from TARS by default.
6. Move/copy only authorized UX-owned artifacts to `docs/tars-ux/`, with preserved
   history and updated references. Review artifact gates for the new paths and
   revisions; never manufacture approval or modify unrelated product docs.
7. Review client MCP registrations. Use namespaced UX instances, retain unrelated
   ones, and verify authentication/tools per client. Do not put tokens in Git.
8. Test `TARS-UX`, one UX task, agent selection and any required tool. Test that
   `TARS` does not invoke UX. Record unresolved host limitations before rollout.

## Verification and limitations

Run `node --test tools/test-namespace-*.js` and the existing Node suite.
PowerShell adapter generation/system checks must also run in an available approved
environment; Node checks do not substitute for them. A genuine two-system host
trial remains required to validate customization isolation and shared-project work.
No automated test here certifies upstream TARS behavior or product usability.

Sources: repository bootstrap, identity schemas, approval and docs-path contracts;
[VS Code hooks](https://code.visualstudio.com/docs/agent-customization/hooks),
reviewed 2026-10-08.
