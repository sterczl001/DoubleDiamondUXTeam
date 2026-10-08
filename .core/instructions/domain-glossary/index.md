# Domain Glossary

> **Authoritative domain knowledge base for software development**

This glossary contains domain knowledge used by all TARS-UX agents. Knowledge is organized by domain — each domain lives in its own subfolder. TARS-UX is domain-agnostic and can be extended with additional domains at any time. See [README.md](README.md) for instructions on adding a new domain.

---

## Locally Installed Domains

Domain glossary subfolders are **not committed to this repository** and are managed privately by each team. To see which domains are available in your local installation, list the subfolders present under `.core/instructions/domain-glossary/`.

When a domain subfolder exists locally, add its entry to this index following the template below. This index is shared across teams — only the structure belongs here, not domain content.

---

## Index Template

For each locally installed domain, add a section using this format:

```
### <Domain Name> (`<domain-key>/`)

<One-sentence description of the domain context.>

| Topic | File | Content |
|---|---|---|
| **Core Entities** | `<domain-key>/core-entities.md` | Fundamental business objects and relationships |
| **Business Rules** | `<domain-key>/business-rules.md` | Validation rules, constraints, state transition dependencies |
| **Safety** | `<domain-key>/safety.md` | Safety-critical surfaces, required approval workflows |
| ... | ... | ... |
```

The `safety.md` file is mandatory — agents load it automatically at `.core/instructions/domain-glossary/<domain>/safety.md`.
