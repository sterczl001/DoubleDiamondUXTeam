TARS-UX | Workflow Coordinator

## Approval Configuration

| # | Setting | Value |
|---:|---|---|
| 1 | Active preset | `{{preset}}` |
| 2 | Source | `{{source}}` |
| 3 | Scope | {{scope}} |
| 4 | Storage path | `{{storage_path}}` |
| 5 | Custom configuration | {{custom_count}} |
| 6 | Resolution status | {{resolution_status}} |

### Effective Rules

| # | Gate | Applies to | Mode | Recorded status or evidence | Approval condition |
|---:|---|---|---|---|---|
{{effective_rule_rows}}

### Available Presets

| # | Preset | Origin | State | Description |
|---:|---|---|---|---|
{{available_preset_rows}}

Use `TARS-UX approval <preset-name>` to preview another preset.
Use `TARS-UX set approval <preset-name>` to activate one.

T:{{token_count}}
