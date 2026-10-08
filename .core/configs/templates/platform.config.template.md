# Platform Configuration: <Your Platform Name>

> **Template.** Copy this file, rename it to `<platform>.config.md`, and fill in your project's values.
> This file is version-controlled in TARS-UX as a starting point — project-specific instances are not.

This file defines the platform-specific naming conventions for the **<Your Platform>** platform.
All agents, skills, and instructions must load and apply this configuration when `Platform: <your-platform>` is selected.

---

## Backend Naming Convention

Describe the naming pattern used for backend projects on this platform.

- **Pattern:** `<describe the pattern — e.g., prefix, suffix, or full convention>`
- **Examples:**
  - `<example-project-1>` — `<description>`
  - `<example-project-2>` — `<description>`

---

## Frontend Naming Convention

Describe the naming pattern used for frontend projects on this platform.

- **Pattern:** `<describe the pattern>`
- **Examples:**
  - `<example-project-1>` — `<description>`
  - `<example-project-2>` — `<description>`

---

## Reference Test Projects

When writing tests, use the following reference projects for patterns:

- `<backend-reference-project>` — backend patterns
- `<frontend-reference-project>` — frontend patterns

---

## Deployment Risks

List platform-specific implementation risks that Usability QA or Figma-GUI Designer must check before sign-off. If no platform-specific risks apply, write `none`.

- **`<risk name>`** — `<describe the risk and the failure mode>`

  _Mitigation: `<describe how to avoid or detect it>`_
- **`<risk name>`** — `<describe the risk>`

  _Mitigation: `<describe how to avoid or detect it>`_

---

## Notes

- When identifying sibling backend folders, look for `<pattern>`.
- When identifying sibling frontend folders, look for `<pattern>`.
- Never use these naming conventions as assumptions — always read this config and confirm the platform.
- Domain vocabulary is managed separately — see `.core/configs/domain-config.md`. If this platform is always associated with a specific domain, note the domain key here as a reference.
