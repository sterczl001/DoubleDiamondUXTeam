# Skill: Deploy and Verify

## Purpose

Deploy compiled backend and UI artifacts to the MetaModel runtime and confirm the correct version is running before testing.

---

## When to Use

- After building a backend change (DLL must be redeployed).
- After modifying UI files (`.js`, `.json` under `Code/UI Components`).
- Before running any integration or QA test — always verify deployment coherence first.

---

## Why This Matters

`Copy-Item -Force` exits with code 0 **even when the file is locked by a running process**. The destination file retains its old content and old timestamp while appearing to succeed. This trap causes "I deployed it but the fix isn't there" failures with no error message.

---

## Step 1 — Deploy the Backend DLL

The `<backend-process-name>` process holds an exclusive lock on all loaded DLLs. **Stop it first.**

```powershell
# 1. Stop the backend
Get-Process -Name '<backend-process-name>' -ErrorAction SilentlyContinue | Stop-Process -Force
Start-Sleep -Seconds 2

# 2. Copy the DLL
$src = "C:\repos\<module>\bin\Debug\<YourModule>.dll"
$dst = "<deploy-path>\bin\"
Copy-Item $src $dst -Force

# 3. Verify timestamp matches build output
$srcTime = (Get-Item $src).LastWriteTime
$dstTime = (Get-Item "$dst\<YourModule>.dll").LastWriteTime
if ($srcTime -eq $dstTime) {
    Write-Host "DLL deployed OK: $dstTime"
} else {
    Write-Host "MISMATCH — src=$srcTime dst=$dstTime — process may still be running"
}
```

If the timestamps do not match, check for remaining processes:
```powershell
Get-Process | Where-Object { $_.Name -match 'Platform|dotnet' } | Select-Object Id, Name
```
Kill any remaining process and retry the copy.

---

## Step 2 — Deploy UI Files

UI files (`.js`, `.json` under `Code/UI Components/`) do **not** require stopping the backend. Copy them while the backend is stopped or running.

```powershell
$src = "C:\repos\<module>\Code\UI Components"
$dst = "<deploy-path>\bin\UI Components"

# Individual file
Copy-Item "$src\Scripts\<YourScript>.js" "$dst\Scripts\<YourScript>.js" -Force

# Batch copy of JSON config files
$files = @("<YourPage>.ui.sdc.json", ...)
foreach ($f in $files) { Copy-Item "$src\$f" "$dst\$f" -Force; Write-Host "Deployed: $f" }
```

---

## Step 3 — Restart the Backend

```powershell
Set-Location "C:\repos\<module>"
.\<startup-script>.ps1
```

Wait for the backend to initialize (typically 3–8 seconds). The startup script sets all required environment variables and launches the process in the background.

---

## Step 4 — Smoke Test

Confirm the backend is serving requests with the freshly deployed artifact:

```powershell
Start-Sleep -Seconds 5

try {
    $r = Invoke-RestMethod "<api-base-url>/api/<KnownEndpointLabel>/Execute" `
        -Method POST -ContentType "application/json" -Body '{"input":{}}'
    Write-Host "SMOKE PASS — HTTP 200"
} catch {
    Write-Host "SMOKE FAIL — $($_.Exception.Response.StatusCode)"
}
```

Replace the endpoint with any known-good endpoint for the module under test.

---

## Checklist

- [ ] Backend stopped before copying DLL
- [ ] DLL destination timestamp matches source timestamp
- [ ] UI files copied (no restart needed)
- [ ] Backend restarted via startup script
- [ ] Smoke test returns HTTP 200

Optional GitLab read-only context check:
- [ ] If GitLab is used for this project, invoke `.core/skills/operational/gitlab-tools.md` to verify latest MR and pipeline state (read-only)

---

## Reference Paths (example — adapt to the active platform and module)

> Module naming follows the platform-specific naming convention. Read `.core/configs/<platform>.config.md` directly using its full path (do not search for it) to identify the correct naming for backend and frontend modules.

| Artifact | Source | Deploy target |
|---|---|---|
| DLL | `C:\repos\<module-name>\bin\Debug\<YourModule>.dll` | `<deploy-path>\bin\` |
| UI Scripts | `C:\repos\<module-name>\Code\UI Components\Scripts\` | `<deploy-path>\bin\UI Components\Scripts\` |
| UI Config | `C:\repos\<module-name>\Code\UI Components\*.ui.sdc.json` | `<deploy-path>\bin\UI Components\` |
| Backend start | `C:\repos\<module-name>\<startup-script>.ps1` | `<api-port>` |

---
