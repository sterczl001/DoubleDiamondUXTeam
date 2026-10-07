# Skill: Analyze Codebase

## Purpose

Scan the workspace and produce a comprehensive structural map of the project. This skill scales from small repositories to large codebases by using a multi-pass, parallelizable strategy. Output is written to `docs/STRUCTURE_ANALYSIS.md`.

---

## When to Use

Use this skill when:
- Starting architecture design on an unfamiliar or large codebase.
- The Developer needs a module map before implementing a feature.
- A pull request affects many modules and impact analysis is needed.
- The Orchestration agent needs to plan parallel sub-agent delegation.

---

## Multi-Pass Architecture (L0–L4)

```
L0  Triage         (< 30 seconds)  --> scale class + strategy decision
L1  Skeleton       (seconds)       --> folder tree, build system, entry points
L2  Module Inventory (minutes)     --> per-module summaries, dependencies, tests
L3  Deep Dive      (minutes)       --> detailed per-module internals
L4  Cross-Cutting  (minutes)       --> dependency graphs, integration analysis
```

**Pass dependency:**
- L0 always runs first.
- L1 follows L0.
- L2 follows L1.
- L3 and L4 can run **in parallel** once L2 is complete.
- Within L2, L3, and L4, individual modules are independent work units (use `parallelize-agents` skill for scale M+).

---

## L0 — Triage (Always Runs)

**Goal:** Classify the project's scale and decide the analysis strategy without reading file contents.

### Procedure

1. List the workspace root directory.
2. For each top-level folder, count files recursively.
3. Detect dominant file extensions (`.cs`, `.ts`, `.js`, `.c`, `.cpp`, `.py`).
4. Check for build system markers: `*.sln`, `*.csproj` → .NET; `package.json` → Node/TS; `CMakeLists.txt` → C/C++; `pyproject.toml` → Python.
5. Produce the Triage Report.

### Scale Classes

| Class | Source Files | Estimated LOC | Strategy |
|---|---|---|---|
| **XS** (tiny) | < 20 | < 2K | L0 → L1 → L2 sequential, skip L3/L4 |
| **S** (small) | 20–100 | 2K–20K | L0 → L1 → L2, optional L3, skip L4 |
| **M** (medium) | 100–500 | 20K–100K | All passes; parallelize L2 by folder |
| **L** (large) | 500–5000 | 100K–1M | All passes; sub-agent delegation for L2/L3 per module |
| **XL** (massive) | > 5000 | > 1M | All passes; mandatory delegation; sample-based L3 (top 20% by size); L4 limited to critical paths |

After L0, produce a brief strategy statement embedded in the output file header:
```
Scale: M (medium) — ~350 source files, ~45K LOC estimated
Strategy: Full analysis with L2 parallelized across 6 top-level modules.
Estimated sub-agent tasks: 6 (L2) + 6 (L3) + 1 (L4) = 13 tasks
```

---

## L1 — Skeleton

**Goal:** Map top-level structure, build targets, entry points, and the module decomposition that will drive L2.

### Procedure

1. List every top-level folder with a one-line purpose description.
2. Parse build configuration files (`.sln`, `*.csproj`, `package.json`, `CMakeLists.txt`) to extract:
   - Build targets / projects
   - Dependency declarations
3. Identify **modules** — the top-level units that each become an independent L2 work unit.
4. Identify entry points (`Program.cs`, `main.ts`, `index.ts`, `main.cpp`, etc.).
5. Identify the test structure (framework, location, naming convention).

### Output: Module Map

```markdown
| Module ID | Path | Type | Est. Files | Entry Point | Test Coverage |
|---|---|---|---|---|---|
| M01 | src/ToolManagement/ | Domain | 42 | N/A | tests/ToolManagement.Tests/ |
| M02 | src/NcProgramming/ | Domain | 31 | N/A | tests/NcProgramming.Tests/ |
```

---

## L2 — Module Inventory

**Goal:** For each module identified in L1, produce a detailed inventory of contents, internal architecture, and external dependencies.

**[Primary parallelization point]** — For scale M+, each module is an independent work unit. Use the `parallelize-agents` skill to launch one sub-agent per module simultaneously.

### Sub-Agent Task Template

```
Analyze module at path: <MODULE_PATH>
Module ID: <MODULE_ID>

1. List all source files with line counts.
2. Identify public API (exported classes, interfaces, public methods).
3. Map internal dependencies (which files import/use which).
4. Map external dependencies (NuGet packages, npm packages, etc.).
5. Identify design patterns (repository, CQRS, factory, etc.).
6. Summarize the module's responsibility in 1–3 sentences.
7. Note anomalies (dead code, circular dependencies, empty files).
```

### Module Report Format

```markdown
### Module: <MODULE_ID> — <Module Name>

**Path:** `<path>`
**Files:** N source, N test
**LOC:** N (source) + N (test)
**Responsibility:** <1–3 sentence summary>

#### Public API
| Symbol | Type | Description |
|---|---|---|

#### External Dependencies
| Dependency | Version | Used By |
|---|---|---|

#### Anomalies
- [list any issues found]
```

---

## L3 — Deep Dive

**Goal:** Per-module deep analysis — internal data flow, algorithm complexity, test coverage gaps.

Run only for scale M+. For scale L/XL, prioritize modules that are:
- Largest by LOC
- Most imported by other modules
- Tagged as safety-critical in the domain glossary

---

## L4 — Cross-Cutting

**Goal:** Cross-module dependency graph, integration analysis, circular dependency detection.

Run only for scale L/XL or when specifically requested.

Outputs:
- Dependency adjacency matrix
- Detected circular dependencies
- Integration risk hotspots (modules with highest in-degree)

---

## Output File

Write the complete analysis to: `docs/STRUCTURE_ANALYSIS.md`

### File Structure

```markdown
# Structure Analysis

**Generated:** YYYY-MM-DD
**Scale:** [XS|S|M|L|XL]
**Strategy:** [brief strategy statement from L0]

## Triage Summary (L0)
[triage report table]

## Module Map (L1)
[module map table]

## Module Inventory (L2)
[one section per module using Module Report Format]

## Deep Dive (L3)
[if applicable]

## Cross-Cutting Analysis (L4)
[if applicable]

## Analysis Notes
[anomalies, gaps, or observations for the Architect/Developer]
```

---

## TARS Domain Conventions

When analyzing this repository:
- Read `.core/configs/domain-config.md` to determine the active domain.
- If `domain: none` — skip domain-specific module mapping and safety flagging.
- Otherwise — module boundaries follow domain boundaries defined in `.core/instructions/domain-glossary/<domain>/`. Flag any module that contains logic touching surfaces identified as safety-critical in `.core/instructions/domain-glossary/<domain>/safety.md` as **safety-relevant** in the analysis notes. Identify which modules implement entity lifecycle phases as defined in the active domain glossary.

---

## Guardrails

- L0 must complete before any other pass begins.
- Sub-agents in L2/L3 must not read outside their assigned module path.
- Do not infer intent from naming alone — read file contents when classifying a module's responsibility.
- The output file is a snapshot; re-run this skill when significant structural changes occur.
