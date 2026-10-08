# Documentation Location Configuration — Template

Copy to `.core/configs/docs-location.config.md` in the selected UX Core.
The local instance is ignored by Git; never include absolute private paths or
credentials in versioned configuration.

## Placement

```yaml
mode: centralized
repository-resolution: none
fallback: tars
```

- `centralized`: UX-owned artifacts under the authorized UX Core's `docs/tars-ux/`.
- `distributed`: UX-owned artifacts under the selected product's `docs/tars-ux/`.
- `repository-resolution: registry`: use explicitly selected repository context.
  `none` and legacy `heuristic` do not grant write authorization or allow sibling scans.
- `fallback: tars` is a legacy internal placement value meaning this UX Core;
  it is not a command alias or permission to switch Core. `current-path` and `error`
  are supported placement values; read-only/blocked/ambiguous contexts always stop.

Every branch, including cached and centralized placement, resolves current write
authorization and final path containment through `resolve-docs-path`.
An invalid custom path stops instead of silently choosing another target.

## Default Folders

| Document type | Relative folder |
|---|---|
| `brief` | `docs/tars-ux/briefs/` |
| `research` | `docs/tars-ux/ux/research/` |
| `requirements` | `docs/tars-ux/ux/requirements/` |
| `architecture` | `docs/tars-ux/ux/architecture/` |
| `interaction` | `docs/tars-ux/ux/interaction/` |
| `gui` | `docs/tars-ux/ux/gui/` |
| `content` | `docs/tars-ux/ux/content/` |
| `validation` | `docs/tars-ux/ux/validation/` |
| `feature` | `docs/tars-ux/features/` |
| `adr` | `docs/tars-ux/adr/` |
| `state` | `docs/tars-ux/state/` |

State stays in the authorized UX Core even in distributed mode. Single-layer
architecture and ADRs use the same namespaced folders; feature documentation
references implementation READMEs without automatically replacing them.

## Custom Paths

Use singular document-type keys matching the resolver:

```yaml
mode: distributed
repository-resolution: registry
fallback: error
custom-paths:
  research: ./docs/tars-ux/ux/research/
  requirements: ./docs/tars-ux/ux/requirements/
```

Custom paths apply only in distributed mode. Relative paths resolve from the
authorized root; absolute paths must remain within the independently authorized
root. The directory must be explicitly UX-owned. Another Core's artifact tree or
a shared root document is not a valid implicit override.
State placement remains centralized; do not configure a state override.

With God Mode, placement may be selected autonomously only inside existing
authorization. Without it, the agent offers UX Core, selected product or an
authorized custom destination; this selection does not approve the document.

## Session Override

An init prompt may contain `> **Docs mode:** distributed` or
`> **Docs mode:** centralized`. It changes placement only for this session, never
Core identity, target permissions or approval evidence.

## Migration

5.0.0 defaults are not path-compatible with older UX artifacts. Missing config
uses centralized `docs/tars-ux/`, not legacy `docs/ux/` or another Core's output.
Review old paths and approval evidence explicitly; see `docs/coexistence.md`.
