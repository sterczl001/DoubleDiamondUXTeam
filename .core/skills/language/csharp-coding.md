# Skill: C# Coding Guidelines

## Purpose

Provide detailed, procedure-oriented C# coding patterns for use during implementation and review phases. Naming conventions and high-level principles are defined in `.core/instructions/coding-guidelines.md` (auto-loaded). This skill adds the procedural depth needed during active coding.

**Trigger:** Load this skill when generating, reviewing, or improving C# backend code.

---

## API Design

- Use RESTful conventions for all HTTP endpoints.
- Follow the existing route template pattern (e.g., `api/v{version}/{resource}`).
- Use HTTP verbs correctly: GET for retrieval, POST for creation, PUT for full replacement, PATCH for partial update, DELETE for removal.
- Return consistent response shapes. Use Problem Details (RFC 7807) for all error responses.
- Version all APIs. Never introduce breaking changes to an existing API contract without a version increment.
- Annotate controllers and actions with appropriate attributes (`[HttpGet]`, `[Route]`, `[ProducesResponseType]`).

---

## Dependency Injection

- Use constructor injection exclusively. Do not use property injection or service locator.
- Inject against interfaces, not concrete types.
- Register dependencies in the composition root (startup or program entry point).
- Avoid capturing scoped or transient services in singleton instances.

---

## Validation

- Validate all external input at the system boundary (controller, command handler, or message consumer).
- Use the validation library already established in the codebase (e.g., FluentValidation or data annotations).
- Return structured validation error responses — do not throw exceptions for expected validation failures.
- Validate domain invariants in the domain model constructor or factory, not in application services.
- Never trust client-supplied identifiers for authorization decisions — always resolve them against the domain.

---

## Error Handling

- Never silently swallow exceptions.
- Distinguish domain errors (expected, recoverable) from infrastructure errors (unexpected, logged).
- Use structured exception handling with middleware for cross-cutting error concerns.
- Map exceptions to appropriate HTTP status codes: 400 (client error), 404 (not found), 409 (conflict), 422 (validation), 500 (server fault).
- Log all unhandled exceptions with full context including correlation identifiers.

---

## Logging

- Use `ILogger<T>` for all logging. Never use `Console.Write`.
- Use structured log messages — pass values as parameters, not as interpolated strings.
- Apply appropriate log levels: `Debug` for internal diagnostics, `Information` for business events, `Warning` for recoverable issues, `Error` for failures.
- Include correlation identifiers (request ID, session ID) in log entries wherever available.
- Never log sensitive data: credentials, personal data, machine secrets, or production schedules.

---

## Async / Await

- Use `async`/`await` throughout the codebase. Do not block on async operations (no `.Result`, no `.Wait()`).
- Pass `CancellationToken` through all public async methods.
- Prefer `ValueTask<T>` for hot paths where allocation matters; use `Task<T>` otherwise.
- Avoid `async void` except in event handlers.

---

## Domain Model

- Keep domain models free of infrastructure and persistence concerns.
- Use value objects for concepts where identity is irrelevant (e.g., a tool dimension range).
- Prefer immutability. Expose mutation only through well-defined domain methods.
- Validate domain invariants in constructors or factory methods — not in services or repositories.

---

## Testing Compatibility

- Write service classes that are straightforward to unit test: no static calls, no hidden dependencies.
- Inject external dependencies so they can be mocked in tests.
- Avoid writing code that cannot be exercised without a live database or running service.

---

## MetaModel Platform Rules

These rules apply to projects built on the Siemens MOM MetaModel framework. Non-compliance causes silent runtime failures that are not caught at compile time.

- **JSON metadata file required for every routable service.** Each routable service subclass needs its own `.json` schema file in the same directory. The file does NOT inherit from a parent. A class without a `.json` file is silently ignored by the framework.

- **RevisionBase JSON naming.** Name the JSON metadata file for a RevisionBase entity as `` `<ModelEntityName>`RevisionBase`.json` `` (e.g., `` `ToolClass`RevisionBase`.json` ``). A generic `RevisionBase.json` filename causes a `Duplicate CO Type ID` startup error when multiple model assemblies are loaded.

- **Never set `<GenerateAssemblyInfo>false</GenerateAssemblyInfo>` in a MetaModel model project.** The framework reads the compiled DLL file version to validate the model version at startup. Suppressing generated assembly info causes a `Model version 0.0.0 is not valid` startup failure.

- **Abstract base classes without a table: no `.json` file needed.** Only concrete types with a `TableName` attribute require a JSON metadata file.

- **Never copy migration files without verifying table existence.** A copied enterprise-creation migration aborts PostgreSQL startup (`25P02`) if the target database has no enterprise table. Verify every referenced table exists in the target schema before applying.

- **Enum member rename → add alias block.** When bulk-renaming enum members, add backward-compatibility alias members at the bottom of the enum file. This prevents compilation errors in generated code that still references old names:
  ```csharp
  // Backward-compatibility aliases
  public const ErrorCodeOptions OldName = CanonicalNewName;
  ```

- **The `"Label"` field defines the API endpoint URL.** The REST route comes from `"Label"` in `.json` — not from the C# class name. Confirm by reading `"Label"` from the `.json` file before constructing sub-URL strings (e.g., `/api/<Label>/Run`).

- **`GetQueryExpression()` properties must map to database columns.** Verify a matching column exists (`\d <tablename>`) before adding a model property to a filter expression. A property without a DB column causes a runtime NHibernate error (`could not resolve property`) — not caught at compile time.
