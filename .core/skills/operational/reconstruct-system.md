# Skill: Reconstruct System

## Purpose

Reconstruct an existing software system from implementation evidence into observable behavior, candidate product intent, as-built architecture, implementation-independent detailed design, and cross-layer coverage.

Alias in company usage: reverse engineering (documentation-after-implementation recovery), not bytecode-to-source decompilation.

---

## When to Use

Use for legacy discovery, undocumented behavior recovery, code-to-requirement analysis, architecture archaeology, documentation-drift assessment, or an incremental refresh of a trusted reconstruction.

Do not use this skill to:

- design a target state without an approved UX Requirements Package;
- treat implemented behavior as approved product intent;
- replace `analyze-codebase`, `elicit-ux-requirements`, `design-information-architecture`, or `traceability-matrix`;
- claim runtime guarantees from static evidence;
- inspect sibling repositories without explicit user approval.

---

## Authority and Lifecycle Contract

Keep these dimensions separate:

| Dimension | Allowed values | Meaning |
|---|---|---|
| Evidence state | `Observed`, `Inferred`, `Unknown` | How strongly evidence supports a reconstructed claim |
| Item disposition | `Candidate`, `Refine`, `Rejected`, `Obsolete` | What should happen to an independently reviewable reconstructed item |
| Artifact status | `Draft`, then human-set `Approved` or `Rejected` | TARS-UX file-based approval state |
| Workflow phase | TARS-UX Phases 0-7 | Which authority owns the next action |

- The Product Owner owns outcomes, scope, value, and Feature Brief approval.
- The UX Requirements Engineer owns candidate requirements and UX Requirements Package drafting.
- The UX Architect owns as-built architecture conclusions and target-state design.
- The Figma-GUI Designer and Interaction Designer may explain implemented behavior but never decide product intent.
- Usability QA owns independent coverage findings; reconstruction confidence never becomes a release `PASS`.
- No agent sets `Approved`, `Accepted`, or `Published`.

Map reconstructed work into TARS-UX as follows:

| Reconstructed content | TARS-UX destination |
|---|---|
| Candidate outcome or capability | Draft Feature Brief, then normal Phase 0 gate |
| Candidate functional or non-functional requirement | Draft UX Requirements Package, then normal Phases 1-2 gates |
| As-built architecture | `docs/tars-ux/ux/architecture/<scope>-as-built.md`, distinct from target-state design |
| Target-state change | Normal approved UX Requirements Package, UX Architecture, plan, and ADR flow |
| Release requirement-to-test coverage | Existing `traceability-matrix` skill |

---

## Step 1: Establish the Reconstruction Contract

Record before deep inspection:

1. Repository or subsystem, revision, and repository identity.
2. Requested layers: behavior, product intent, architecture, design, coverage, or a subset.
3. Allowed evidence: source, generated code, build metadata, configuration, tests, logs, traces, databases, interfaces, and existing documents.
4. Exclusions, inaccessible areas, sampling limits, and proprietary boundaries.
5. Whether the request is as-built reconstruction, target-state proposal, or both; keep both separate.
6. Output durability, location, and review authority.

For repository-sensitive writes, invoke `resolve-repository-context`. In centralized docs mode, save a composite report to `docs/tars-ux/review/<scope>-system-reconstruction.md`. In distributed mode, use the selected writable repository's `docs/tars-ux/review/` folder. Stop on ambiguous, read-only, disabled, missing, or unauthorized targets.

---

## Step 2: Build the Evidence Base

1. Read repository instructions and active project intelligence.
2. Invoke `analyze-codebase` at the depth justified by scope and risk.
3. Inventory entrypoints, build targets, modules, interfaces, persistence, configuration, external systems, tests, generated content, deployment, and observability.
4. Trace material control flow, data flow, state, error paths, concurrency, timing, permissions, and configuration variants.
5. Prefer manifests, structured parsers, language-aware references, tests, and runtime traces over text search alone.
6. Record evidence with stable `EV-NNN` identifiers using the reconstruction templates.

Classify every claim:

- `Observed`: directly supported by inspected evidence.
- `Inferred`: best explanation, with confidence and plausible alternatives.
- `Unknown`: absent, conflicting, inaccessible, or insufficient evidence.

Implementation paths, symbols, language types, and line references belong in the evidence ledger. Product-facing prose links through evidence IDs instead of repeating implementation details.

---

## Step 3: Reconstruct Observable Behavior

For each `BH-NNN` behavior, capture:

- trigger and evidenced actor or caller;
- preconditions, permissions, configuration, and persisted-state conditions;
- inputs and validation;
- processing summary without copied code;
- outputs, state changes, and external effects;
- failure detection, propagation, fallback, retry, recovery, and observability;
- platform, build, feature-flag, and configuration variants;
- boundary, contradictory, unreachable, dead, and partial paths;
- evidence IDs, confidence, limits, and alternatives.

Tests are evidence of expected behavior, not proof of product intent. Report conflicts among source, tests, documentation, configuration, and runtime observations.

---

## Step 4: Derive Candidate Product Intent

Run only when product intent is requested.

Implementation evidence never constitutes approval.

1. Derive externally observable capabilities and constraints from behavior without copying mechanisms.
2. Use `Candidate` disposition until the normal TARS-UX product artifact is human-approved.
3. Name an actor or value only when evidence supports it; otherwise write `Unknown`.
4. Keep rationale, priority, and upstream traceability only when supported.
5. Write observable acceptance criteria, including material error and boundary behavior.
6. Route outcomes to the Product Owner and requirements to the UX Requirements Engineer; do not write target architecture.

Each candidate requirement must pass this check:

- Could it have been written before the current implementation existed?
- Could a materially different implementation satisfy it?
- Does it state what must hold rather than how code currently achieves it?
- Are actor, trigger, conditions, units, ranges, thresholds, and normative force unmistakable?
- Is it atomic, testable, consistent, complete, and linked to a verification method?
- Is upstream evidence linked or explicitly unknown?

Record defects and proposed corrections without silently accepting or rewriting the requirement.

---

## Step 5: Reconstruct As-Built Architecture

Run under UX Architect authority.

1. Identify context, actors, external systems, deployable units, logical responsibilities, ownership, and dependency rules.
2. Infer components from cohesive behavior, interfaces, state, and deployment, not folder or file counts.
3. Reconstruct a solution-independent domain model; keep frameworks, tasks, and implementation types out of problem-space concepts.
4. Map runtime flows, persistence, data ownership, concurrency, trust boundaries, failure containment, observability, and topology.
5. State quality characteristics as observed constraints, not invented targets.
6. Record architecture decisions only when evidence supports deliberate choice.
7. Keep as-built facts separate from target-state recommendations and ADRs.

When implementation conflicts with approved architecture, preserve both sides in a deviation record. Never edit the as-built account merely to remove disagreement.

---

## Step 6: Reconstruct Implementation-Independent Design

For each selected component, document enough precision for an implementation in any suitable language:

- responsibilities, invariants, inputs, outputs, dependencies, and interface semantics;
- algorithms as structured prose, pseudocode, or decision tables;
- state transitions, guards, actions, terminal states, timeouts, and recovery;
- interaction order, concurrency, synchronization, and evidenced timing constraints;
- error classification, propagation, retry, fallback, recovery, and observability;
- configuration and platform variants;
- accepted-versus-observed deviations.

Use language-neutral design types: `boolean`, signed or unsigned fixed-width integer, fixed- or floating-point number with width, `character string`, `byte sequence [N]`, structure, enumeration, variant, and overlay. Preserve domain type names and separately define representation, units, scale, range, byte order, alignment, optionality, default, ownership, lifetime, version, and validation when evidenced.

Exclude compilable declarations, access modifiers, constructors, destructors, method bodies, templates, framework DTOs, and platform aliases from normative design. Source spellings remain in the evidence ledger.

---

## Step 7: Validate Cross-Layer Coverage

Inventory only layers that exist or are expected for the active repository, then check both directions among evidence, behavior, candidate or approved requirements, architecture, design, implementation, tests, runtime evidence, and standards.

Use explicit statuses: `covered`, `partial`, `missing`, `conflicting`, `orphaned`, `redundant`, `obsolete`, `dead`, `inaccessible`, `not applicable`, and `unresolved`. Every `not applicable` entry requires a reason. Assign severity from affected behavior, acceptance criterion, risk, and downstream consumer.

Detect implementation without product or internal rationale, requirements without implementation, tests without a behavior target, and architecture or design without an owning concern. Percentages are optional summaries and never hide partial or inaccessible items.

Keep this reconstruction matrix separate from Usability QA's release-oriented `traceability-matrix` decision.

---

## Step 8: Refresh Incrementally

When a trustworthy prior report exists:

1. Verify repository identity, revision, scope, exclusions, evidence IDs, and provenance.
2. Detect changed modules and cross-cutting interfaces, state, schemas, configuration, and deployment surfaces.
3. Re-run evidence and behavior reconstruction for affected areas.
4. Re-run downstream coverage when public behavior or cross-component contracts changed.
5. Preserve unaffected verified conclusions; mark changed relationships rather than deleting traceability silently.
6. Record the refresh boundary and baseline.

Fall back to full reconstruction when provenance is absent or module identity changed broadly.

---

## Stop Conditions

Stop or narrow claims when:

- repository identity, scope, revision, or provenance is unreliable;
- required evidence is inaccessible and materially limits conclusions;
- language-aware or runtime evidence is required but unavailable;
- static inspection cannot establish exact timing, concurrency, security, or recovery behavior;
- a candidate product statement, target architecture, or design change lacks its TARS-UX authority gate;
- requested writes target an ambiguous or unauthorized repository.

---

## Output Acceptance

A durable report uses the System Reconstruction Report template and includes only requested, evidence-supported layers. Before completion verify:

- observations, inferences, unknowns, candidate dispositions, artifact status, and workflow phase are not conflated;
- important claims link to evidence and state evidence limits;
- product prose contains no accidental implementation coupling;
- as-built and target-state content are separate;
- conflicts, deviations, gaps, and uninspected areas remain visible;
- output names and lifecycle follow TARS-UX conventions rather than source-system conventions;
- no approval, implementation, delivery, or sibling access was inferred from reconstruction authority.
