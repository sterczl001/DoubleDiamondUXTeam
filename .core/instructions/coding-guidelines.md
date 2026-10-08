---
applyTo: "**/*.cs,**/*.ts,**/*.tsx,**/*.js,**/*.jsx"
---

# Coding Guidelines

Define coding standards for C# backend and TypeScript/JavaScript frontend code. All agents must follow these when reading, generating, or reviewing code.

**Detailed procedural patterns:**
- C#: `.core/skills/language/csharp-coding.md`
- TypeScript/JS: `.core/skills/language/typescript-coding.md`

---

## C# Backend Guidelines

### Naming Conventions

| Element | Convention | Example |
|---|---|---|
| Class | PascalCase | `ToolInstanceService` |
| Interface | `I` prefix + PascalCase | `IToolInstanceRepository` |
| Method | PascalCase | `GetToolInstanceByIdAsync` |
| Property | PascalCase | `ToolTypeName` |
| Private field | `_` prefix + camelCase | `_toolRepository` |
| Local variable | camelCase | `toolInstance` |
| Constant | PascalCase | `DefaultTimeoutMilliseconds` |
| Enum type | PascalCase | `ToolStatus` |
| Enum member | PascalCase | `ToolStatus.Active` |
| Generic type parameter | `T` prefix + PascalCase | `TEntity` |

### Project Structure

- Respect the project's existing layered folder structure (e.g., service, repository, model, configuration, resource layers) rather than assuming a fixed set of folder names.
- Keep domain models in their own files. Do not mix model definitions with service logic.
- Separate interfaces from implementations. Place interfaces alongside implementations.
- Group related files by feature area when project structure follows that pattern.
- Do not create new top-level folders without user approval.

---

## TypeScript / JavaScript Frontend Guidelines

### Naming Conventions

| Element | Convention | Example |
|---|---|---|
| Variable | camelCase | `toolInstance` |
| Function | camelCase | `getToolInstanceById` |
| Class | PascalCase | `ToolInstanceManager` |
| React Component | PascalCase | `ToolInstanceList` |
| Interface / Type | PascalCase | `ToolInstance`, `ToolStatus` |
| Enum | PascalCase | `ToolStatus` |
| File (component) | PascalCase | `ToolInstanceList.tsx` |
| File (service/util) | camelCase | `toolInstanceService.ts` |
| CSS class | kebab-case | `tool-instance-list` |

### Liveness / Activity Detection

When deriving an "active" or "in-progress" state from a last-event timestamp plus a TTL, an open-ended operation (a call that has started but has no completion event yet) is itself evidence of activity — do not age it out using only the time since the last discrete event. Treat "has an open in-flight operation" as a bypass of the short inactivity TTL, guarded by a separate, much longer hard cap to recover from a lost/orphaned completion event.

---

## Source File Size

Keep first-party source files understandable and cohesive. Thresholds trigger inspection and action. Responsibility boundaries determine splits.

### Measurement

- Measure the complete file after the edit, including blanks and comments.
- Check all files created or modified, including files already above a threshold.
- Apply stricter rules sooner when they exist. Never wait for line thresholds when a file mixes responsibilities.

### Thresholds

**Below 100 lines:** No size warning required. Split sooner if cohesion, testability, or safety justify it.

**At 100 lines:** Warn the user once per file per task. State line count and assess if the file owns one responsibility. When modularity is in scope: Consider a split. Do not repeat the warning unless count, responsibilities, or risk changes.

**At 300 lines:** This is a completion gate. Do not declare implementation complete if any modified file remains at or above 300 lines without explicit user approval. Split along coherent boundaries. Do not create arbitrary fragments or circular dependencies. If splitting would expand scope or demand architecture changes: Pause and present the file with proposed boundaries before proceeding.

### Exclusions

Do not refactor these to satisfy line count: generated code; vendored source; machine-maintained schema; files constrained by external tools. When you modify such a file: Identify the generator or constraint. Large declarative tables are not automatically exempt. Assess whether a different data format would improve ownership.

---

## Security Guidelines

Apply these rules in both C# and TypeScript/JavaScript code.

### Input Validation and Injection Prevention

- Validate and sanitize all data from external sources: HTTP requests, file uploads, query parameters, message consumers.
- Never construct SQL queries through string concatenation. Use parameterized queries or ORM query builders.
- Sanitize user-supplied content before rendering as HTML. Prevent XSS.
- Never pass unsanitized input to OS commands, process launchers, or shell executors.

### Secrets and Sensitive Data

- Never hardcode credentials, API keys, connection strings, or secrets in source code.
- Read secrets from environment variables, managed secret stores, or secrets providers at runtime.
- Never log sensitive data: credentials, personal data, machine secrets, tokens.
- Never return sensitive data in API responses unless required. Mask or redact where possible.

### Authentication and Authorization

- Never trust client-supplied identifiers for authorization. Validate identity server-side.
- Enforce role-based or attribute-based access controls on all API endpoints that mutate state or return sensitive data.
- Use short-lived tokens with appropriate expiry. Invalidate on logout or privilege change.
- Apply least privilege: services have access only to what they require.

### Transport Security

- Enforce HTTPS/TLS for all external communication. Do not allow HTTP fallback in production.
- Validate TLS certificates on outbound HTTP calls. Do not disable validation.

### Dependency Safety

- Do not add new third-party dependencies without verifying they are maintained and free from known critical vulnerabilities.
- Keep dependencies up to date. Track CVEs for packages used.

### Error Handling and Information Disclosure

- Never expose stack traces, internal messages, or system details in API responses.
- Return generic messages to callers. Log full diagnostic details server-side with a correlation ID.

---

## Agent Role Design

When designing a specialized agent (especially standalone, non-delivery agents): Preserve system boundaries and prevent unintended interactions.

### Standalone Agent Isolation

- Define a clear "Non-Responsibilities" section that lists what the agent must NOT do.
- Prevent: implementing delivery features, modifying repository files, auto-invoking other agents, or bypassing gates.
- Use rerouting as primary enforcement: explain which delivery agent should handle the request and provide a template.
- Teach and reroute. Do not block with error messages.
- Preserve global TARS-UX safety rules. Do not invent local exceptions.

### Boundary Preservation

- Keep token usage minimal for the agent's domain (teaching agents use short loops).
- Design interaction models that reinforce boundaries (e.g., the TARS-UX Learning Coach uses 5-step coaching, not multi-phase workflows).
- Explicitly state "Do not participate in [workflow aspect]".
- Make boundary enforcement visible in code.

### Lightweight Variants

When you add teaching, coaching, or demo skills for non-delivery use:
- Use "-lite" suffix (e.g., `exercise-generator-lite` vs full generator).
- Store in `.core/skills/shared/`. Available to any agent.
- One responsibility per skill: coach, exercise, feedback, learning-path, or agent-selection.
- Include both `.md` and `.yaml` files. Both required for registry inclusion.

---

## Commit Message Conventions

All commits must follow the **Conventional Commits** format. This enables automatic changelog generation from CHANGELOG.md and makes the project history navigable.

### Format

```
<type>(<scope>): <short description>

[optional body]

[optional footer(s)]
```

### Types

| Type | When to use |
|---|---|
| `feat` | A new feature visible to users or API consumers |
| `fix` | A bug fix |
| `refactor` | Code restructuring with no behavior change |
| `test` | Adding or updating tests |
| `docs` | Documentation changes only |
| `chore` | Build scripts, CI config, dependency updates, tooling |
| `perf` | Performance improvement |
| `style` | Formatting, whitespace (no logic change) |
| `ci` | CI/CD pipeline changes |
| `revert` | Reverts a previous commit |

### Scope

Use the domain concept or project area affected. Use the exact domain term from the active domain glossary.

**Examples:** `user-account`, `notification`, `api`, `persistence`, `auth`, `ui`, `report`

When you configure an active domain, use its established terminology — see `.core/instructions/domain-glossary/<domain>/` for authoritative concept names.

### Rules

- Use the **imperative mood** in the description: "add", "fix", "remove" — not "added", "fixes", "removed".
- Keep the first line under **72 characters**.
- Use the body to explain **why**, not what — the diff already shows what changed.
- For **breaking changes**, add `BREAKING CHANGE:` in the footer with a description of what changed and what consumers must do.
- For **safety-relevant changes** (any surface identified as safety-critical in the active domain's `.core/instructions/domain-glossary/<domain>/safety.md`), add `SAFETY:` in the footer. Skip if `domain: none`.

### Examples

```
feat(user-account): add email verification on registration

Users must verify their email before accessing protected routes.
Prevents account creation with unowned addresses.

Closes: #87
```

```
fix(auth): prevent session token replay after password change

Session tokens were not invalidated on password change, allowing
stale tokens to authenticate. Tokens are now revoked on change.

SAFETY: affects authentication surface; regression-tested.
```

```
feat(api)!: rename /v1/items endpoint to /v2/items

BREAKING CHANGE: We removed /api/v1/items.
Use /api/v2/items. See docs/tars-ux/adr/003-api-v2-migration.md.
```
