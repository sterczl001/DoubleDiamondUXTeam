# Domain Configuration — Template

> **This is a template.** To activate domain support locally, copy this file to `domain-config.md` in the same directory, then update the values below.
>
> `domain-config.md` is **gitignored and must never be committed** — each team manages their own local copy privately.

---

## SETUP

1. Copy this file: `.core/configs/templates/domain-config.template.md` → `.core/configs/domain-config.md`
2. Set `domain` to the key matching your team's domain glossary subfolder (e.g., `my-domain`)
3. Set `source` to `local` (default) or `external` — see **Glossary Source** section below
4. If `source: external`, set `glossary-path` to the path or URL of the external glossary
5. Obtain your domain glossary from your team's private channel and place it (or point `glossary-path` at it)
6. Ensure the domain subfolder contains a `safety.md` file

---

# Domain Configuration

This file is the **single source of truth** for the active domain used by all **TARS-UX** agents in this repository.

> **When changing the domain:** Update the `domain` value below, then confirm that a matching subfolder exists under `.core/instructions/domain-glossary/`. See `.core/instructions/domain-glossary/README.md` for instructions on adding a new domain.

---

## Active Domain

```
domain: none
```

**Valid values:**
- `none` — no domain active; agents operate as general-purpose software development assistants without domain vocabulary or safety enforcement
- any key matching a subfolder under `.core/instructions/domain-glossary/` that you have placed locally (e.g., `my-domain`)

---

## Safety-Critical Flag (optional)

Controls the Standards-Backed Reasoning safety-source escalation
(`.core/skills/shared/standards-backed-reasoning.md`). When set, this flag is
authoritative; when unset, escalation is inferred from the presence of
`.core/instructions/domain-glossary/<domain>/safety.md`.

```yaml
# safety_critical: true | false
# true  - force safety-source escalation on (functional-safety domain)
# false - force it off, even if a safety.md is present
# (unset) - inferred from safety.md presence / self-evident safety domain
# safety_critical: true
```

---

## Glossary Source

Controls where TARS-UX loads the domain glossary from. Defaults to `local` when omitted.

```yaml
# source: local | external
# Default: local
source: local

# Required when source: external
# Local path: absolute or workspace-relative (starting with . or ..)
# Remote URL: https://, http://, git@, git://
# glossary-path: ../domain-knowledge-repo/.core/instructions/domain-glossary

# Optional: local cache directory for cloned remote repos (relative to TARS-UX repo root)
# Default: .github/domain-cache  (always gitignored)
# cache-path: .github/domain-cache

# Optional: branch to use when cloning a remote Git URL
# Default: remote's default branch
# branch: main
```

**`source: local`** — Glossary lives in this repository at `.core/instructions/domain-glossary/<domain>/`. Default behavior; no additional fields required.

**`source: external` (local path)** — Glossary lives in a sibling repository checked out alongside this one. Set `glossary-path` to the glossary root (the directory containing the `<domain>/` subfolder). Relative paths are resolved from the TARS-UX repo root.

**`source: external` (remote URL)** — TARS-UX emits a `$ git clone` command on first use. Run it once to populate the cache, then restart your session.

---

## Naming Convention (mandatory)

When `domain` is set to a key other than `none`, agents automatically derive:

- **Glossary path:** `<effective-glossary-root>/<domain>/`
- **Safety file:** `<effective-glossary-root>/<domain>/safety.md`

**The domain subfolder name must exactly match the `domain` key.** The safety file must be named `safety.md` and placed at the root of the domain subfolder. See `.core/instructions/domain-glossary/README.md` for the full convention.

---

## What This Controls

All TARS-UX agents read this file to determine:

- Which domain vocabulary to apply in all outputs (requirements, design, code, documentation)
- Where to find authoritative domain definitions, business rules, and lifecycle states
- Which safety-critical surfaces require mandatory Usability QA accessibility review

If `domain: none`, all of the above are skipped — agents work in general-purpose mode.

---

## How to Change the Active Domain

1. Update the `domain` value above.
2. Set `source` and `glossary-path` if the glossary is in a separate repository.
3. Ensure a matching subfolder exists at the effective glossary root.
4. Ensure that subfolder contains a `safety.md` file listing the domain's safety-critical surfaces.
5. See `.core/instructions/domain-glossary/README.md` for the full guide to adding a new domain.
