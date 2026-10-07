# Skill: TypeScript / JavaScript Coding Guidelines

## Purpose

Provide detailed, procedure-oriented TypeScript and JavaScript coding patterns for use during implementation and review phases. Naming conventions and high-level principles are defined in `.core/instructions/coding-guidelines.md` (auto-loaded). This skill adds the procedural depth needed during active coding.

**Trigger:** Load this skill when generating, reviewing, or improving TypeScript or JavaScript frontend code.

---

## TypeScript Strictness

- Enable and maintain strict mode. Never disable TypeScript strict checks.
- Avoid `any`. Use explicit types, generics, or `unknown` with type narrowing.
- Define explicit types for all API request and response shapes.
- Use `interface` for object shapes and contracts; use `type` for unions, intersections, and computed types.
- Mark properties as `readonly` wherever mutation is not intended.
- Use `as const` for fixed enumerations and configuration objects.

---

## Module Design

- Use barrel exports (`index.ts`) to define the public API of each module.
- Keep modules cohesive. Each module should represent a single feature area.
- Avoid circular dependencies between modules.
- Abstract all API calls in dedicated service files. Do not call `fetch`, `axios`, or any HTTP client directly from components or hooks.

---

## State Management

- Follow the state management pattern already established in the project.
- Do not duplicate state that can be derived from existing state.
- Keep server state and local UI state clearly separated.
- Do not store server data that is always freshly fetched in persistent client state.

---

## Error Handling

- Handle all async errors explicitly. Do not leave unhandled promise rejections.
- Display user-friendly error messages. Never expose raw error messages, stack traces, or internal details to end users.
- Use error boundaries to isolate component-level failures.
- Provide meaningful fallback UI for loading and error states.

---

## API Communication

- Centralize all API calls in dedicated service files.
- Always handle loading, success, and error states in the UI for every async operation.
- Do not make API calls directly from component render logic or presentation components.
- Validate API response shapes before consuming them — do not trust raw responses implicitly.

---

## Component Design

- Keep components focused. A component should do one thing and do it clearly.
- Separate data-fetching logic from presentation. Use a container/presenter pattern or custom hooks.
- Define all props with explicit TypeScript types. No implicit `any` props.
- Avoid deeply nested component hierarchies — prefer composition.
- Keep component files short. Extract sub-components when a component grows too large.

---

## Testing

- Write unit tests for all service functions, utilities, and non-trivial business logic.
- Write component tests for user interactions, conditional rendering, and state changes.
- Mock all API calls in unit and component tests. Do not call real endpoints.
- Use test IDs (`data-testid`) for reliable element selection in integration and E2E tests.

---

## OCX / Provider Cache Event Handlers

When working with OCX component event handler scripts (e.g., files under `Code/UI Components/Scripts/`):

- `vm.providerCache.getProvider()` returns `null` when a component fires lifecycle callbacks (`onLoaded`, `panelClosed`, `handleRowClicked`, etc.) before the data providers register.
- **Never** chain `.getProvider(...).data` directly — this throws `TypeError: Cannot read properties of undefined (reading 'data')`.
- Always guard provider access with a null check before accessing `.data`:
  ```js
  const provider = vm.providerCache.getProvider(PROVIDER_NAME, { id: ROOT_ID });
  if (!provider) return;
  const data = provider.data;
  ```
- Apply this pattern consistently to **every** provider access in the file — not just the one that currently crashes. Other methods in the same file will likely have the same vulnerability.

---

## OCX `sdc-data-provider` — Key Name Case-Sensitivity

- Key names in the JSON `data` block initialization and in all JavaScript event handlers must match **exactly** (case-sensitive). A mismatch (e.g., initializing `"workUnitName"` but reading `WorkUnitName`) silently stores input under the wrong key — the correctly-cased key always reads as `undefined`.
- When a form field value is consistently `undefined` at submission despite the user filling it in: check key casing in the JSON init block and JS handlers.

---

## OCX `sdc-http-api-provider` — Required Structure

- Place the `headers` object at the **root** of the provider config object, not nested inside `data`. If misplaced, requests go out without those headers (e.g., missing `Content-Type: application/json`); the backend silently rejects the body.
- Name the guard property exactly `"value"` inside the `data` block. Any other name (e.g., `"PanelOpenedStatus"`) makes `vm.value` always `undefined` (falsy), silently skipping every `post()` call.
- Always set `"callOnInit": false` for on-demand (button-triggered) providers. Without it the provider may fire on page load before the form data is ready.

---

## OCX `sdc-validation` — onClick Chain Abort Rule

- Never set an `sdc-validation` component's `invalidState` to `true` from within the same onClick chain. The OCX framework detects the state change mid-chain and aborts all remaining handlers. Subsequent `post()` calls will not run.
- To prevent double-submit, implement panel lifecycle (e.g., close the panel on success) rather than toggling `invalidState`.

---

## OCX Data-Bound Properties — Optional Chaining

- Always use optional chaining when accessing nested OCX data-bound properties. A data provider may return `undefined` before the first API response arrives. Accessing a nested path without guards throws a silent `TypeError` that kills the entire handler:
  ```js
  // Correct
  const count = vm.ToolsList?.Tools?.__Value?.length ?? 0;
  const name = vm.ToolsList?.Tools?.__Value[0]?.userDefinedName?.__Value;
  ```
- Apply optional chaining to every level of nesting — not just the outermost property.

---

## OCX `sdc-search-box` — Binding Configuration

- Bind only the `value` property of an `sdc-search-box` component. Adding extra bindings such as `RorList` or `searchList` changes the component from a plain text input into an autocomplete combobox, breaking the text-filter-on-keypress pattern.
- When configuring a search box in an SDC JSON config file, use the StateManagementList search box as the reference pattern for minimal binding.
