# Skill: Debug Backend Filter

## Purpose

Isolate why a `GetAllByName`-style `InquiryService` returns HTTP 500, returns an empty result when results are expected, or returns unfiltered instead of filtered data.

---

## The Most Common Root Causes

| Symptom | Root cause |
|---|---|
| HTTP 404 | Wrong endpoint URL (Label mismatch) |
| HTTP 500 on filtered call | Filter property has no DB column |
| HTTP 200 but empty result on valid input | Comparison logic inverted or wrong field |
| HTTP 200 but unfiltered full list returned | Search text not connected to `SearchSubUrl` change |

---

## Step 1 — Confirm the Endpoint URL

The URL is determined by the `"Label"` field in the `.json` metadata file, **not** the C# class name or filename. See `trace-api-endpoint-url.md` for the full resolution procedure.

```powershell
# Empty-body test — if this returns 200, the endpoint exists
try {
    Invoke-RestMethod "http://localhost:5010/api/<Label>/Execute" `
        -Method POST -ContentType "application/json" -Body '{"input":{}}'
    Write-Host "Endpoint OK"
} catch {
    Write-Host "HTTP $($_.Exception.Response.StatusCode.value__)"
}
```

- **HTTP 404**: Wrong URL — resolve the correct Label from the `.json` file.
- **HTTP 200**: Endpoint exists; proceed to Step 2.
- **HTTP 500 on empty body**: Service-level error unrelated to the filter; check backend logs.

---

## Step 2 — Test the Filter

```powershell
$body = '{"input":{"Name":"test"}}'

try {
    Invoke-RestMethod "http://localhost:5010/api/<Label>/Execute" `
        -Method POST -ContentType "application/json" -Body $body
} catch {
    $stream = $_.Exception.Response.GetResponseStream()
    $msg = [System.IO.StreamReader]::new($stream).ReadToEnd()
    Write-Host "Error body: $msg"
}
```

A `could not resolve property: <PropertyName>` error means the property used in `GetQueryExpression()` has no corresponding database column. There is no compile-time check — this fails only at runtime.

---

## Step 3 — Verify Properties Map to DB Columns

```powershell
$env:PGPASSWORD = "<your-db-password>"
& "<path-to-psql>" -U <db-user> -h localhost -d <your-database-name> `
    -c "\d workunit"  # replace 'workunit' with the relevant table name
```

Compare the column list against every property name used in the `GetQueryExpression()` lambda. Each property path `x.PropertyName` must appear as a column (or mapped join).

**Common mismatches:**
- Property exists in C# but column was never added to the DB schema.
- Property renamed in C# but column kept the old name (NHibernate mapping mismatch).
- Property belongs to a related entity loaded with `LoadChildren` — the join path must be correctly configured.
- Property is a computed/transient field (marked `[Transient]`) — cannot be filtered at the DB level.

---

## Step 4 — Fix Options

| Finding | Fix |
|---|---|
| Property has no DB column | Remove it from the filter expression; filter in memory if needed |
| Column exists under different name | Update the NHibernate column mapping or rename in C# to match |
| Filter too broad or wrong field | Use `UserDefinedName` or `Name` (whichever is DB-backed) as the filter target |
| Frontend not sending the field | Inspect request body in browser DevTools → Network tab |

---

## Isolation Pattern

When in doubt, test the backend independently from the frontend:

```powershell
# Test 1 — empty body (should return all records)
Invoke-RestMethod "http://localhost:5010/api/<Label>/Execute" -Method POST `
    -ContentType "application/json" -Body '{"input":{}}'

# Test 2 — filter term that should match something
Invoke-RestMethod "http://localhost:5010/api/<Label>/Execute" -Method POST `
    -ContentType "application/json" -Body '{"input":{"Name":"KNOWN_TOOL_NAME"}}'

# Test 3 — filter term that should match nothing
Invoke-RestMethod "http://localhost:5010/api/<Label>/Execute" -Method POST `
    -ContentType "application/json" -Body '{"input":{"Name":"XYZZY_NOTHING"}}'
```

If Test 1 passes and Test 2 fails with HTTP 500, the problem is in the filter expression. If Test 2 returns empty, the problem is in the filter logic. If the frontend fails but Test 2 passes, the problem is in how the frontend constructs the request body.
