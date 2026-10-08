# Domain Glossary

This folder contains domain-specific knowledge bases used by all TARS-UX agents. Domain knowledge is organized into subfolders — one subfolder per domain. TARS-UX is domain-agnostic by design and can be extended with any number of additional domains.

---

## Currently Included Domains

Domain glossary subfolders are **not committed to this repository** — they are managed privately by each team and placed locally under `.core/instructions/domain-glossary/<domain>/`. Only `README.md` and `index.md` are shared in this directory.

To see which domains are available in your local installation, list the subfolders present under `.core/instructions/domain-glossary/`.

---

## Adding a New Domain

To extend TARS-UX with knowledge for a new domain:

1. **Create a subfolder** — `domain-glossary/<your-domain>/` (use lowercase, hyphenated names, e.g., `erp/`, `quality-management/`)

   > **Naming convention (mandatory):** The subfolder name must exactly match the domain key you will set in `domain-config.md`. Agents derive the glossary path and safety file location from the domain key — a mismatch will cause lookup failures.

2. **Add topic files** — organize knowledge into focused markdown files (e.g., `core-entities.md`, `business-rules.md`, `workflows.md`). Keep each file focused on one topic area.

3. **Add a source header** to each file identifying where the knowledge was extracted from:
   ```markdown
   > **Domain:** Your Domain Name — Knowledge extracted from: <source>
   ```

4. **Create a `safety.md` file** at the root of the domain subfolder — this file must list the domain's safety-critical surfaces. Agents load it automatically at `.core/instructions/domain-glossary/<domain>/safety.md`.

5. **Create or update `index.md`** — add the new domain's files to the knowledge organization table in `domain-glossary/index.md`.

6. **Update `domain-config.md`** — set `domain: <your-domain-key>` in `.core/configs/domain-config.md`. This single change activates the new domain for all agents.

---

## Guidelines for Domain Knowledge Files

- Keep definitions **product-agnostic** where possible — describe domain concepts, not UI elements or vendor-specific menu names.
- Use **consistent terminology** — pick one term per concept and use it everywhere.
- Include **lifecycle states**, **business rules**, and **safety constraints** relevant to the domain.
- Do not include implementation or architecture decisions — those belong in `docs/tars-ux/ux/architecture/`.
