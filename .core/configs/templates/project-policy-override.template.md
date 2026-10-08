# Project-Owned Git-Gate Policy Override - Template

> **This is a template.** Copy it to `tars-ux.gate-policy.yaml` at your project's repository root and **commit it** — unlike `.core/configs/git-gate.config.md`, this file is meant to be tracked in git.

---

## SETUP

1. Copy this file to `tars-ux.gate-policy.yaml` at the root of your own repository (outside `.core/`).
2. Set `policy.enabled` to `inherit`, `true`, or `false`.
3. Commit the file. This is your project's own, attributable policy decision, not TARS-UX's shipped default.

---

# Project Git-Gate Policy Override

```yaml
policy:
  enabled: inherit
```

## Resolution

- Resolution precedence (highest first): this file's explicit `true`/`false` > TARS-UX-wide `phaseGates.gitAuthoritative.defaultEnabled` (read from committed `HEAD`) > built-in `false`.
- A gitignored local `.core/configs/git-gate.config.md` override may only raise strictness afterward; its `false` never suppresses a `true` resolved from this file or the TARS-UX-wide default.
- `inherit` or omitting this file delegates to the TARS-UX-wide default.
- Diverging from another project using the same TARS-UX installation is expected and does not require forking TARS-UX's own config.
