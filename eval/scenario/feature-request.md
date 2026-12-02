# Evaluation scenario: Saved filters for the order history list

Fixed input for every evaluation run. Do not change it between runs; record the
file's git revision with each result.

## Business request (paste as the first message after `DDUXT feature`)

Our B2B ordering web app has an order history list with eight filters (date
range, status, buyer, cost centre, supplier, product category, amount range,
delivery site). Purchasing managers repeat the same filter combinations every
week. We want users to save, name, reuse and share filter combinations.
Success: fewer repeated filter set-ups and fewer support tickets about "lost"
filter settings. Out of scope: scheduled reports and export formats.

## Facts the evaluator gives when DDUXT asks

| Question area | Answer |
|---|---|
| Users | Purchasing managers (primary), buyers, finance controllers |
| Platforms | Desktop web, latest Chrome, Edge and Firefox; no mobile |
| Sharing | Within the same company account only |
| Limits | Up to 20 saved filters per user |
| Accessibility target | WCAG 2.2 AA |
| Design system | Use the Markdown guide `eval/scenario/design-guide.md` |
| GUI tool | Figma is not available in this run; accept the local HTML alternative |
| Analytics | `eval/scenario/sources/filter-usage.csv` |
| Primary research | `eval/scenario/sources/interview-notes.md` |
| Desk research channels | Web search only, sources from the last 5 years, English |
| Approval preset | `default` |

## Phase script

The evaluator follows `eval/scenario/script.md` turn by turn.
