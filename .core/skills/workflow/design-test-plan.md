# Skill: Design Test Plan

## Purpose

Create a risk-based, feature-level usability validation plan that defines what to validate, at what depth, using which methods, and in what order. Prioritizes validation effort proportional to risk — high-risk areas get deep coverage, low-risk areas get lighter coverage.

---

## Inputs

Read before starting:
- Approved UX Requirements Package (acceptance criteria, NFRs)
- Approved UX Architecture (information architecture, navigation, journeys)
- Interaction Design and GUI Design artifacts (states, transitions, components, tokens)

---

## Steps

### Step 1: Scope Identification

Identify all validatable units from the design:
- Journey and navigation behaviors
- Screen / surface states and transitions
- Components (interactions, states, error states)
- Content and microcopy
- Cross-cutting concerns (accessibility, authentication-affecting flows, input validation, error handling)
- Safety-critical paths (if an active domain is configured, load `.core/instructions/domain-glossary/<domain>/safety.md` to identify applicable surfaces — flag explicitly; skip if `domain: none`)

### Step 2: Risk Classification

Classify each unit by risk:

| Risk Level | Criteria | Validation Depth |
|---|---|---|
| **P1 — Critical** | Safety-relevant, data loss, accessibility blocker, core journey | Exhaustive — all states, all edge cases |
| **P2 — High** | Core feature behavior, acceptance criteria coverage | Primary flow + error states |
| **P3 — Medium** | Supporting features, secondary flows | Primary flow + critical error cases |
| **P4 — Low** | Visual polish, non-critical utilities | Spot check only |

Flag all P1 units explicitly — these require explicit human review of validation coverage.

### Step 3: Validation Type Assignment

For each unit, assign validation types:

| Validation Type | What it covers |
|---|---|
| **Accessibility audit** | Keyboard, focus order, ARIA, contrast, reflow |
| **Design-system conformance check** | Component and token usage against the design system |
| **Heuristic / usability review** | Interaction clarity, error recovery, consistency |
| **Edge-case review** | Boundary, empty, error, and loading states |
| **Manual verification** | Non-automatable paths (hardware, physical state, assistive technology) |

### Step 4: Coverage Targets

State coverage targets per risk level:
- P1: all states reviewed + accessibility audit passed
- P2: primary flow + error states reviewed
- P3: primary flow + critical error cases reviewed
- P4: spot check — at least one pass

Document non-coverable boundaries explicitly:
```
[NON-COVERABLE] <unit> — Reason: <hardware/external/safety> — Manual verification: <procedure>
```

### Step 5: Validation Execution Order

Prioritize validation execution order:
1. P1 units first — fail fast on critical paths
2. P2 acceptance criteria validation
3. P3 supporting behavior
4. P4 spot checks

### Step 6: Produce Test Plan Document

```markdown
# Usability Validation Plan: [Feature Name]

## Scope
[List of screens / components in scope]

## Risk Matrix
| Unit | Risk Level | Validation Types | Coverage Target |
|---|---|---|---|
| ... | P1 | Accessibility audit + Edge-case review | All states reviewed |

## Non-Coverable Boundaries
[List with manual verification procedures]

## Validation Execution Order
1. [Unit] — [validation type] — P1
2. ...

## Entry Criteria
- GUI Design complete and design-system conformance checked (Phase 5-exit)

## Exit Criteria
- All P1 and P2 validation activities passing
- All non-coverable boundaries documented with manual verification procedures
- Coverage targets met (see Risk Matrix)
```

Save to `docs/ux/validation/test-plan-[feature-name].md` unless specified otherwise.
