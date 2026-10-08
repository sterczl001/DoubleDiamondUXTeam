# Skill: Estimate Session Tokens

## Purpose

Give the user a structured, per-component estimate of how many tokens this session has consumed so far. The LLM cannot read its own billing counter directly, but it can compute a close estimate from known file weights and observable session facts.

---

## Steps

1. **Count conversation turns.** Scroll back through the visible conversation history and count the number of user+assistant exchange pairs (each user message + its reply = 1 turn). This is `T`.

2. **Identify active session facts.** Ask (or infer from context):
   - Is a `domain:` value active this session? (`yes` → domain-context loads apply; `no` → skip)
   - Is docs mode `centralized` (default) or `distributed`?
   - Which TARS-UX workflow phases have been **started** this session? (Check conversation history for `TARS-UX | Product Owner`, `TARS-UX | UX Requirements Engineer`, `TARS-UX | UX Architect`, etc. headers.)
   - Were any sub-agents parallelized via `parallelize-agents`? If so, how many sub-agents × which phases?

3. **Compute always-loaded cost.**

   Always-loaded files are injected into **every** conversation turn (Wave 3 corrected baseline):
   ```
   copilot-instructions.md  ≈  2,912T
   CLAUDE.md                ≈  1,453T
   workflow.md              ≈  6,372T   ← applyTo:"**" (Wave 6: CLI Gate Adaptations removed)
   repository-rules.md      ≈  3,706T   ← applyTo:"**"
   tars-activation.md       ≈  2,458T   ← applyTo:"**"
   ──────────────────────────────
   Per-turn base cost       ≈ 16,901T
   ```
   `Always-loaded total = T × 16,901T`

   > Note: pre-Wave-3 estimates used 4,365T/turn. Wave 3 corrected to 17,156T (added applyTo files). Wave 6 corrected to 16,901T (workflow.md −255T after CLI Gate Adaptations removal).

4. **Compute per-phase costs.** For each phase that has been **started** this session, add the phase token cost. Use the domain-active column if a domain is configured, else use the domain:none column.

   | Phase | Agent | domain:none | domain:active | incl. resolve-docs |
   |---|---|---|---|---|
   | 0 | TARS-UX Prompt Specialist + Product Owner | ~4,901T | ~5,479T | +1,431T if first Brief |
   | 1 | UX Desk Researcher | ~4,172T | ~4,750T | +1,431T |
   | 2 | UX Requirements Engineer | ~5,887T | ~6,465T | +1,431T |
   | 3 | UX Architect | ~1,533T | ~2,111T | — |
   | 4 | Interaction Designer (+ UX Writer, parallel) | ~4,822T | ~5,400T | — |
   | 5 | Figma-GUI Designer | ~7,178T | ~7,756T | — |
   | 6 | Usability QA | ~4,276T | ~4,854T | — |
   | 7 | Documentation Writer | ~3,588T | ~4,166T | +1,431T |

   > **Note:** these per-phase figures are inherited from the pre-migration software-delivery workflow and have not been re-measured for the UX roster's actual file weights. Treat them as rough order-of-magnitude placeholders until `tools/measure-tars-weight.ps1` (or an equivalent) is re-run against this repository.

   Add `+578T` for each `domain-context.md` load if domain is active (one per phase above, plus ×2 for Phase 0).

   For skills loaded on demand (e.g., `review-adversarial`, `design-test-plan`, `traceability-matrix`), add ~400T–800T per skill invocation (estimate from conversation context — if a skill was explicitly loaded, it counts once).

5. **Sum the estimate.**

   ```
   Session total ≈ Always-loaded total + Sum of phase costs + On-demand skill loads
   ```

6. **Present the breakdown.** Format as a table plus a summary line. Include the Wave 2 baseline for context so the user can relate their per-feature cost to the full-lifecycle cost.

---

## Expected Output

```
## Session Token Estimate

| Component | Cost |
|---|---|
| Conversation turns: T | T × 16,901T = X,XXXT |
| Phase 0 — TARS-UX Prompt Specialist + PO | ~X,XXXT |
| Phase 1 — UX Desk Researcher | ~X,XXXT |
| Phase 2 — UX Requirements Engineer | ~X,XXXT |
| ... | ... |
| On-demand skills (list) | ~XXXT |
| **TOTAL ESTIMATE** | **~XX,XXXT** |

**Reference costs:**
- Full 8-phase workflow (domain:none, centralized): figure inherited from pre-migration measurement, pending re-measurement for the UX roster
- Always-loaded cost per conversation turn: ~16,901T (incl. applyTo:"**" instruction files — Wave 3 corrected, Wave 6 updated)
- This estimate covers context injections — it does not include the tokens consumed by model output (assistant responses).

**Note:** This is an estimate (±10–15%). Actual billing may differ due to conversation memory, tool call overhead, and model-specific tokenization.
```

---

## Accuracy Notes

- **Always-loaded cost is exact** for the file weights known at this version — re-run `tools/measure-tars-weight.ps1` after any `.github/` changes to refresh.
- **Turn count may undercount** if the UI truncated early conversation history from view.
- **Output tokens are NOT included** — this skill estimates input/context tokens only (the dominant cost driver for TARS-UX workflows). Output is typically 5–20% of input for structured agent responses.
- **Sub-agent parallelization multiplies phase cost** — if 3 sub-agents each ran Phase 5, that is `3 × 7,178T` for the GUI Design phase alone.

---

## Guardrails

- Do not attempt to read actual billing data — the LLM has no access to the API billing endpoint. This skill produces an estimate from known file weights, not a precise meter reading.
- If the conversation history is completely unavailable (context window exceeded prior history), state clearly: *"Conversation history is truncated — turn count and phase detection are unreliable. Only the always-loaded cost for visible turns can be estimated."*
- Update the per-phase cost table whenever `tools/measure-tars-weight.ps1` reports a significant change (>500T per phase) — the table above reflects the Wave 6 optimized state (v1.27.0+). Always-loaded baseline is ~16,901T/turn (Wave 6 corrected).
