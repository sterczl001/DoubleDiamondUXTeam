# Skill: Debug OCX UI onClick Chain

## Purpose

Diagnose and fix cases where a button-triggered action in an OCX UI module (using `sdc-http-api-provider`, `sdc-data-provider`, `sdc-validation`) produces no visible error but also makes no API call.

---

## When to Use

- A Save/Submit button click triggers no HTTP request (confirmed via network trace or backend logs).
- The onClick chain silently aborts partway through (no JS error in the console).
- A data provider fires on page load instead of on button click.
- Backend receives a request but rejects it due to missing or malformed headers or body.
- A form field value is always `undefined` at submission time despite user input.

---

## Step 1 — Confirm the backend works independently

Before investigating the UI chain, eliminate the backend as a variable:

```powershell
# 1. Get baseline row count
Invoke-RestMethod -Uri "<api-base-url>/api/<Resource>/GetAll" -Method GET

# 2. POST directly to the endpoint with a known-good body
$body = @{ ... } | ConvertTo-Json
Invoke-WebRequest -Uri "<api-base-url>/api/<Resource>/Create" `
  -Method POST `
  -ContentType "application/json" `
  -Body $body

# 3. Confirm persistence (re-query or check DB)
# PostgreSQL example:
# psql -U <db-user> -d <your-database-name> -c "SELECT COUNT(*) FROM <yourtable> WHERE typeid='...'"
```

If this succeeds, the backend is healthy. All further investigation targets the UI chain.

---

## Step 2 — Check `sdc-http-api-provider` structural requirements

Inspect the provider JSON config for these three common misconfigurations:

| Check | Correct | Wrong |
|---|---|---|
| `headers` placement | Root level of provider config | Inside the `data` block |
| Guard property name | `"value"` inside `data` | Any other name (e.g., `"PanelOpenedStatus"`) |
| `callOnInit` | `"callOnInit": false` | Absent or `true` |

**Headers placement — correct:**
```json
{
  "type": "sdc-http-api-provider",
  "headers": { "Content-Type": "application/json" },
  "data": { "value": true, ... }
}
```

**Guard property — correct:**
```json
"data": {
  "value": true,
  ...
}
```
If the guard is named anything other than `"value"`, `vm.value` resolves to `undefined` (falsy) and every `post()` is silently skipped.

---

## Step 3 — Check `sdc-data-provider` key casing

Keys in the JSON `data` initialization block and in every JavaScript handler that reads or writes those keys must match **exactly** (case-sensitive).

Example trap:
```json
// JSON init — lowercase 'w'
"data": { "workUnitName": "" }
```
```js
// JS handler — uppercase 'W'
vm.WorkUnitName = event.value;       // writes to a different key
const name = vm.WorkUnitName;        // always undefined
```

Fix: align casing across the JSON block and all JS handlers.

---

## Step 4 — Check for `sdc-validation` mid-chain abort

If the Save button is wrapped in an `sdc-validation` component, check whether any handler **earlier in the chain** sets `invalidState = true` on that component.

The OCX framework monitors validation state changes during the onClick chain. If `invalidState` becomes `true` mid-chain, the framework aborts all remaining handlers — the API `post()` call never fires, with no error logged.

**Fix:** Remove or neutralize any handler that sets `invalidState = true` early in the chain. Use panel lifecycle (close on success) for double-submit prevention instead.

---

## Step 5 — Check for optional chaining gaps (null crash)

Functions that read OCX data-bound properties before the data provider has responded will crash silently if they lack null guards.

```js
// Dangerous — crashes if ToolsList is undefined
const n = vm.ToolsList.Tools.__Value.length;

// Safe
const n = vm.ToolsList?.Tools?.__Value?.length ?? 0;
```

Check every property access on `vm.*` that follows a provider-supplied path. Apply optional chaining to every level.

---

## Step 6 — Verify source → bin propagation

For OCX modules, the running API serves files from the `bin` deploy folder. Source file edits are invisible until manually propagated:

```powershell
Copy-Item "<module-root>\Code\UI Components\Scripts\<file>" `
          "<deploy-path>\bin\UI Components\Scripts\"
Stop-Process -Name '<backend-process-name>' -Force
Start-Sleep -Seconds 2
.\<startup-script>.ps1
```

Verify: `GET <api-base-url>/api/<known-endpoint>` → HTTP 200.

---

## Diagnostic Checklist

Run through these in order before changing any business logic:

- [ ] Backend responds to a direct CLI POST with the expected data persisted in DB
- [ ] `sdc-http-api-provider` has `headers` at root (not inside `data`)
- [ ] Guard property in `data` is named `"value"`
- [ ] `"callOnInit": false` is present
- [ ] All `sdc-data-provider` key names are consistent in casing across JSON init and all JS handlers
- [ ] No early handler in the onClick chain sets `invalidState = true` on a wrapping `sdc-validation` component
- [ ] All `vm.*` property accesses on provider-supplied data use optional chaining
- [ ] Changed source files have been copied to the `bin` deploy folder and the API has been restarted
