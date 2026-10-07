# Skill: Trace API Endpoint URL

## Purpose

Prevent 404 errors and wrong-URL debugging sessions. In MetaModel projects, the REST endpoint URL is defined exclusively by the `"Label"` field in the service's `.json` metadata file.

---

## The Rule

```
Endpoint URL = /api/{Label}/Execute
```

The Label is **not**:
- The C# class name (e.g., `GetAllToolInstances`)
- The `.json` filename (e.g., `GetAllTools.json`)
- The folder name

These may differ. The `.json` file is the single source of truth.

---

## Step 1 — Find the `.json` Metadata File

Each service class (`InquiryService`, `ShopfloorService`, `HistorySummary`) has a matching `.json` configuration file. Its name may differ from the class name.

```powershell
# List all metadata JSON files for a module
Get-ChildItem -Recurse "C:\repos\<module>\Code" -Filter "*.json" |
    Where-Object { $_.Name -notlike "*.test*" -and $_.Name -notlike "appsettings*" } |
    Select-Object -ExpandProperty FullName
```

Open promising files and look for the `"Label"` field near the top.

---

## Step 2 — Read the Label

```powershell
$filePath = "C:\repos\<module>\Code\Service\<Area>\<ServiceName>.json"
$content  = Get-Content $filePath -Raw | ConvertFrom-Json
Write-Host "Label:    $($content.Label)"
Write-Host "Endpoint: <api-base-url>/api/$($content.Label)/Execute"
```

**Example:**

| Property | Value |
|---|---|
| File | `GetAllTools.json` |
| `"Label"` field | `"GetAllToolInstances"` |
| Error endpoint URL | `/api/GetAllTools/Execute` (404) |
| Correct endpoint URL | `/api/GetAllToolInstances/Execute` (200) |

---

## Step 3 — Verify the Endpoint

```powershell
try {
    Invoke-RestMethod "<api-base-url>/api/<Label>/Execute" `
        -Method POST -ContentType "application/json" -Body '{"input":{}}'{}}'
    Write-Host "EXISTS — HTTP 200"
} catch {
    $code = $_.Exception.Response.StatusCode.value__
    Write-Host "HTTP $code"
    # 404 = wrong URL or service not deployed / DLL stale
    # 500 = URL correct, problem is in service logic
}
```

| Response | Meaning |
|---|---|
| HTTP 200 | URL is correct |
| HTTP 404 | Label is wrong, or `.json` file is missing, or the DLL is stale |
| HTTP 500 | URL is correct; the problem is inside the service |

---

## Optional GitLab Context (Read-Only)

If the endpoint regression appears branch-specific, invoke `.core/skills/operational/gitlab-tools.md` (read-only) to inspect related merge requests and pipeline status before deeper debugging.

---

## Frontend Usage

When writing event handler code that builds a `SearchSubUrl` or `apiSubPath`:

```javascript
// WRONG — assumes Label matches class name or filename
vm.SearchSubUrl = '/<filename-without-json>/Execute';

// RIGHT — use the value read from the "Label" field in the .json file
vm.SearchSubUrl = '/<Label>/Execute';   // Label from .json metadata file
```

When implementing a new filter endpoint:
1. Create or locate the `.json` metadata file for the `GetAllByName` service.
2. Write down the `"Label"` value.
3. Use that exact string in the frontend event handler URL.
4. Confirm with `Invoke-RestMethod` before wiring the UI.

