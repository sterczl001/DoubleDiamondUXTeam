# Skill: SDC Filter Pattern

## Purpose

Implement a working text-filter search on an SDC list page. An incorrect binding silently produces a non-functional search box with no JavaScript errors.

---

## Reference Implementation

Use any existing list page with a working search box as the reference.

---

## 1. The `sdc-search-box` Binding (UI config JSON)

```json
{
  "type": "sdc-search-box",
  "id": "tool-instance-search",
  "data": {
    "value": {
      "providerId": "tool-instance-list-data-provider",
      "value": "searchValue"
    }
  }
}
```

### Bind `value` ONLY

**Do NOT add `RorList` or `searchList` bindings.**

These extra bindings transform the component from a plain text input (filter-on-keypress) into an autocomplete combobox. The combobox fires different events, expects a different data format, and does not trigger the plain text filter path. There is no JS error — the search box simply does nothing.

| Binding | Effect |
|---|---|
| `value` only | Plain text input with filter-on-keypress |
| `value` + `RorList` | Autocomplete combobox — different behavior |
| `value` + `searchList` | Autocomplete combobox — different behavior |

---

## 2. Event Handler (UI JavaScript)

```javascript
// Called when the search box value changes (e.g., 'vm.searchValue' watcher)
function onSearchChanged(searchText) {
    if (!searchText || searchText.trim() === '') {
        // Reset to full list
        vm.SearchSubUrl = '/<GetAll-Label>/Execute';
    } else {
        // Switch to filtered endpoint
        vm.SearchSubUrl = '/<GetAllByName-Label>/Execute';
        vm.SearchInput  = { Name: searchText.trim() };
    }
    vm.reload();  // trigger list refresh
}
```

### URL Rule — always derive from the `.json` Label field

The URL path segment is the `"Label"` value in the service's `.json` metadata file.  
**Never use the C# class name or `.json` filename directly** — they may differ from the Label.  
See `trace-api-endpoint-url.md` for the resolution procedure.

---

## 3. Backend — GetAllByName Service Shape

```csharp
[COTypeId("...")]
public partial class GetAllToolInstancesByName : GetAllToolInstances
{
    // Input: the search term from the frontend
    [COProperty]
    public string Name
    {
        get => GetProperty<string>(nameof(Name));
        set => SetProperty(nameof(Name), value);
    }

    public override void InquiryService_Execute()
    {
        if (string.IsNullOrWhiteSpace(Name))
            return;  // returns empty — caller should redirect to base endpoint for empty input

        var queryFilters = GetQueryExpression(
            x => x.UserDefinedName.ToLowerInvariant().Contains(Name.ToLowerInvariant()),
            LoadChildren
        );

        var results = _ExecutionContext.QueryAll<ToolInstance>(queryFilters, queryOptions).ToList();
        results.ForAll(x => ResultsField.AddObject(x));
    }
}
```

### Only filter on DB-backed properties

`GetQueryExpression()` translates the lambda into SQL via NHibernate. Any property without a database column causes a runtime HTTP 500 (`could not resolve property: <name>`) with no compile-time error.

**Before writing the filter lambda:**
```powershell
# Verify the column exists
$env:PGPASSWORD = "<your-db-password>"
& "<path-to-psql>" -U <db-user> -h localhost -d <your-database-name> `
    -c "\d <yourtable>"   # replace with actual table name
```

Use only column names that appear in the `psql \d` output.

---

## 4. Matching `.json` Metadata File

```json
{
  "Label": "GetAllToolInstancesByName",
  "ServiceType": "InquiryService",
  "ServiceClass": "GetAllToolInstancesByName",
  ...
}
```

The `"Label"` must match **exactly** what the frontend event handler uses in the URL. This is the binding contract.

---

## Verification Checklist

- [ ] `sdc-search-box` JSON has only `value` bound (no `RorList`, no `searchList`)
- [ ] Event handler URL derived from `"Label"` in `.json` file (not from class name)
- [ ] Endpoint URL verified with `Invoke-RestMethod` (HTTP 200 on empty body)
- [ ] Backend filter uses only DB-backed properties (verified with `psql \d <table>`)
- [ ] Empty search term sends to base endpoint (full list returned, not empty list)
- [ ] Non-empty search sends to `GetAllByName` endpoint and returns filtered results
- [ ] URL in event handler matches Label in `.json` metadata

---

## Quick Diagnostic

| Symptom | Likely cause |
|---|---|
| Search box appears but does nothing | Extra bindings (`RorList`/`searchList`) on the component |
| Clear returns empty list | Event handler sends empty term to `GetAllByName` instead of base endpoint |
| HTTP 500 on filter call | Filter property has no DB column |
| HTTP 404 on filter call | URL uses class name instead of Label |
| All results returned regardless of input | `LoadChildren` missing or filter not applied to query |
