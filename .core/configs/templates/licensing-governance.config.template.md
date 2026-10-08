# Licensing Governance Configuration - Template

> **This is a template.** Copy it to `licensing-governance.config.md` in the same directory to configure licensing governance locally.
>
> The active file is gitignored. Each project manages its own licensing mode.

---

## SETUP

1. Copy `.core/configs/templates/licensing-governance.config.template.md` to `.core/configs/licensing-governance.config.md`.
2. Set one named mode below.
3. Run `TARS-UX licensing` to check the effective value and source.

---

## Settings

```yaml
schema_version: 1
capabilities:
  licensing_governance:
    mode: permissive-only
```

Valid modes:

- `first-party-only`
- `permissive-only` (default)
- `limited-copyleft`
- `strong-copyleft`
- `network-copyleft`

Store only named values. Numeric values `0` through `4` are command aliases and are invalid in this file.

If the value is missing or invalid, TARS-UX warns and uses `permissive-only`.

This setting guides third-party licensing intake. It does not provide legal advice or certify legal compliance.