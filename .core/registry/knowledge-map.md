# DDUXT Knowledge Map

Generated artifact. Navigational only.
Do not use this file to satisfy mandatory instruction loads, Draft Gates, Phase Entry Gates, or canonical status checks.

Generated: 2026-10-08

## What This Is For
- First-stop index for repo exploration with minimal token cost
- Pointer layer over canonical sources in `.core/` and platform entrypoints
- Safe discovery aid for multi-domain and multi-platform sessions

## Read This First
- Bootstrap: `AGENTS.md` for vendor-neutral dispatch
- Active platform entrypoint: `.github/copilot-instructions.md`, `.github/DDUXT-CLI.md`, or `CLAUDE.md`
- Mandatory core rules: `.core/instructions/workflow.md`, `.core/instructions/repository-rules.md`, `.core/instructions/dduxt-activation.md`
- Repo catalog: `.core/instructions/reference.md` only after this map if more detail is needed

## Canonical Sources
- Agents: `.core/agents/`
- Skills: `.core/skills/`
- Prompts: `.core/prompts/`
- Instructions: `.core/instructions/`
- Generated metadata: `.core/registry/`
- User and architecture documentation: `README.md`, `docs/ux-practitioner-guide.md`, `.core/instructions/reference.md`
- Release history and token ledger: `CHANGELOG.md`, `.core/registry/token-optimization-ledger.md`

## Fast Navigation
- Repo structure or agent system overview: `AGENTS.md` -> platform entrypoint -> this file -> `.core/instructions/reference.md`
- Routing or token policy: this file -> `.core/registry/routing-map.yaml` -> `.core/configs/dduxt-config.yaml` -> `.core/registry/token-optimization-ledger.md`
- Agent or skill change: this file -> owning `.agent.md`/`.agent.yaml` or skill pair -> `tools/build-registry.ps1` -> validators
- Domain-aware work: this file -> `.core/configs/domain-config.md` -> active domain glossary if domain is not `none`
- Single-agent task outside the workflow: `.core/instructions/standalone-tasks.md` -> owning `.agent.md`

## Current Snapshot
- Agents: 15
- Skills: 80
- Prompts: 11
- Routed intents: 9
  - feature, ux-data-analysis, ux-research-synthesis, analysis, reconstruction, validation, learning, docs-only, metadata-only

## Agent Index
- agent-system-optimizer, design-system-author, documentation-writer, figma-gui-designer, interaction-designer, learning, maintainer, orchestration, prompt-writer, usability-qa, ux-architect, ux-data-analyst, ux-desk-researcher, ux-persona-builder, ux-requirements-engineer, ux-research-synthesizer, ux-writer

## Guardrails
- This file is an index, not a control surface
- Gates always resolve from workflow and agent instructions, never from this file
- Canonical status-bearing files must still be read from disk for approval checks
- Keep this generated from source metadata; do not hand-maintain it
