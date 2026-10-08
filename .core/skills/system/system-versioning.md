# Skill: System Versioning and Changelog

## Purpose

Ensure that all changes to the AI system are versioned, tracked, and documented in a consistent and traceable way.

This includes changes to:
- agents
- skills
- instructions
- prompts
- system structure
- architecture and workflow

---

## When to Use

Use this skill when:
- New agents or skills are added
- Existing agents or skills are modified
- Instructions or prompts are updated
- System structure or architecture changes
- Any change affects system behavior or capabilities

Do not use this skill when:
- No structural or behavioral change has been made
- Only temporary or experimental changes are performed without integration

---

## Steps

### 1. Determine change type

Classify the change:

| Type | Description |
|---|---|
| Breaking change | Incompatible changes affecting usage or structure |
| Feature addition | New agent, skill, or capability |
| Improvement | Enhancement without changing behavior |
| Fix | Bug fix or correction |
| Documentation | Documentation-only changes |

---

### 2. Determine version increment

Use semantic versioning: MAJOR.MINOR.PATCH

- MAJOR (x.0.0)
  - breaking changes
  - major restructuring
  - incompatible updates

- MINOR (1.x.0)
  - new agents or skills
  - new capabilities

- PATCH (1.0.x)
  - fixes
  - documentation updates
  - minor improvements

If no version exists:
- initialize version as **1.0.0**

---

### 3. Update CHANGELOG.md

Ensure a `CHANGELOG.md` file exists at the **repository root** (create if missing).

Structure:
[version] - YYYY-MM-DD
Added
...
Changed
...
Fixed
...
Removed (optional)
...

- Add a new entry for the current version
- Keep entries concise and meaningful
- Do not duplicate information unnecessarily

---

### 4. Update system version reference

Ensure the current version is visible in:
- README
- `copilot-instructions.md` file header (`> **System version:** \`X.Y.Z\``)
- `copilot-instructions.md` boot code block (`TARS-UX vX.Y.Z — Initializing...`) — this literal must exactly match the file header version
- `CLAUDE.md` header (`> **System version:** \`X.Y.Z\``)
- `CLAUDE.md` boot code block (`TARS-UX  ·  vX.Y.Z  [Claude Code — BETA]`) — must match the header version
- `init-help.md` version string in the command reference code block (`TARS-UX | Command Reference  vX.Y.Z`)
- `TARS-UX-CLI.md` header (`> **System version:** \`X.Y.Z\``) — the CLI bootstrap file has its own version string; it is not updated automatically when `copilot-instructions.md` is updated
- `.core/instructions/tars-activation.md` boot code block (`TARS-UX  ·  vX.Y.Z`) — this is the VS Code welcome message source; it has its own hardcoded version string that is NOT derived from the header version and must be updated explicitly in every version bump
- `user-manual/08-architecture-and-system-reference.md` when architecture or validation behavior changes

**When the skill count changes** (skill added or removed), also update these four locations — they drift silently and are not covered by a version-string search:
1. `.core/registry/skills.yaml` and `.core/registry/knowledge-map.md`
2. `copilot-instructions.md` Skills section: `(N skills)` count for the affected skill group
3. `tars-activation.md` welcome message: `▸ Loading N skills ............................ READY`
4. `CLAUDE.md` welcome message: `▸ Loading N skills ............................ READY`

---

### 5. Validate documentation consistency

Ensure that:
- README reflects current system capabilities
- architecture description is aligned with actual implementation
- references between agents, skills, and instructions are valid

If architecture changed:
- ensure architecture documentation is updated
- ensure diagrams are updated or marked for update

---

### 6. Ensure traceability

- Changes must be understandable from the changelog alone
- Avoid vague entries (e.g., "updated stuff")
- Use clear, domain-relevant descriptions

---

## Rules

1. This skill MUST be used for any system-level change
2. Version must always be updated
3. CHANGELOG must always be updated
4. Documentation must remain consistent with implementation
5. Entries must be concise but meaningful
6. Do not skip versioning

---

## Expected Output

- Updated `CHANGELOG.md` (at repository root)
- Updated version reference (e.g., README)
- Clear, structured changelog entry for the applied changes