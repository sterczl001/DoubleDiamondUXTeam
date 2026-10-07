# Skill: Setup CI Quality Gate

## Purpose

Define and scaffold a CI/CD pipeline configuration that runs automated tests, enforces quality gates, and prevents broken code from progressing through the pipeline.

---

## When to Use

- A new feature or project needs automated quality verification.
- The user wants to prevent manual gate-checking in review cycles.
- The user says "setup CI", "quality gate", or "automate this in the pipeline."

---

## Inputs

Before starting, determine:
- CI/CD platform in use (GitHub Actions, Azure DevOps, GitLab CI, Jenkins — infer from `.github/`, `.azure-pipelines.yml`, etc.)
- Test framework in use (xUnit, NUnit, Jest, Vitest, pytest — infer from project files)
- Quality gate thresholds required (coverage %, test pass rate, build success)

---

## Steps

### Step 1: Inventory Existing Pipeline

Check for existing pipeline files:
- `.github/workflows/*.yml` (GitHub Actions)
- `azure-pipelines.yml` (Azure DevOps)
- `.gitlab-ci.yml` (GitLab CI)
- `Jenkinsfile` (Jenkins)

If an existing pipeline is found, read it fully before making any additions. Extend the existing pipeline — do not replace it.

### Step 2: Define Quality Gates

Propose quality gates appropriate to the project. Standard gates:

| Gate | Threshold | Blocks Pipeline? |
|---|---|---|
| Build compiles | 0 errors | Yes |
| All tests pass | 100% | Yes |
| P1 / safety-critical tests pass | 100% | Yes |
| Code coverage — P1 units | 100% branch | Yes |
| Code coverage — overall | ≥80% | Warning (configurable) |
| Static analysis / lint | 0 errors | Yes (warnings configurable) |

For safety-critical projects (active domain has surfaces listed in `.core/instructions/domain-glossary/<domain>/safety.md`): P1 coverage gate must be hard-blocking and non-negotiable.

Ask the user to confirm or adjust gate thresholds before generating the pipeline config.

### Step 3: Generate Pipeline Configuration

Based on the detected or specified platform, generate the pipeline file:

**GitHub Actions (example structure):**

```yaml
name: Quality Gate

on:
  push:
    branches: [main, develop]
  pull_request:
    branches: [main]

jobs:
  build-and-test:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4

      - name: Setup .NET
        uses: actions/setup-dotnet@v4
        with:
          dotnet-version: '8.x'

      - name: Restore dependencies
        run: dotnet restore

      - name: Build
        run: dotnet build --no-restore --configuration Release

      - name: Run tests with coverage
        run: dotnet test --no-build --configuration Release
          --collect:"XPlat Code Coverage"
          --results-directory ./coverage

      - name: Coverage gate
        run: |
          # Fail if overall coverage < 80%
          # Implement with reportgenerator or coverage threshold tool
```

Adapt to the actual stack. Include only what is needed — do not over-engineer.

### Step 4: Document Gates and Thresholds

Produce a gate specification that can be referenced in code review:

```markdown
## CI Quality Gates — [Feature / Project Name]

| Gate | Threshold | Enforcement |
|---|---|---|
| Build | 0 errors | Hard block |
| All tests pass | 100% | Hard block |
| P1 coverage | 100% branch | Hard block |
| Overall coverage | ≥80% | Warning |
```

### Step 5: First-Run Guidance

Instruct the user:
1. Where to place the generated pipeline file.
2. How to verify it triggers on the next push.
3. What to check if the first run fails (common causes: missing secrets, wrong dotnet version, test discovery issues).
