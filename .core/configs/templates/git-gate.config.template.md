# Git-Authoritative Phase Gate Configuration - Template

> **This is a template.** Copy it to `.core/configs/git-gate.config.md` to configure a workspace override and authoritative repository binding. The active file is local-only and gitignored.

---

## SETUP

1. Copy this file to `.core/configs/git-gate.config.md`.
2. Set `policy.enabled` to `inherit`, `true`, or `false`.
3. When the effective policy is enabled, set an explicit repository root, named remote, and positive timeout.
4. Optionally set `expected-url` to pin repository identity. Never place credentials or tokens in this file.

---

# Git-Authoritative Phase Gates

```yaml
policy:
  enabled: inherit
repository:
  root: .
  remote: origin
  expected-url: ""
  timeout-seconds: 30
```

## Resolution

- A project-owned, git-tracked `tars-ux.gate-policy.yaml` at the repository root (see `project-policy-override.template.md`), if present, sets the effective policy and outranks the TARS-UX-wide default.
- Explicit workspace `true` here only ever adds strictness: it is combined with the result above using OR-true semantics. Explicit workspace `false` here never suppresses a `true` resolved from the project override or the TARS-UX-wide default — it only matters when neither of those is already `true`.
- `inherit` or an omitted workspace value delegates to `phaseGates.gitAuthoritative.defaultEnabled`.
- If no source provides a value, the built-in default is `false`.
- Disabled policy resolution does not validate repository binding or invoke Git.
- Enabled policy requires `root`, `remote`, and an explicit positive integer `timeout-seconds`.
- Removing this local file or restoring `inherit` reveals the next source down (project override, then TARS-UX-wide default).