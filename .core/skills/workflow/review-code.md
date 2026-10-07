# Skill: Review Code

## Purpose

Systematically review all code changes associated with a feature to ensure they meet architecture, quality, testing, and documentation standards before the feature is marked complete.

---

## When to Use

Use this skill when:
- Implementation of a feature is complete.
- Tests have been written and are passing.
- The user requests a quality check before completing the feature workflow.

---

## Steps

0. **Phase Entry Gate.** Before code review, invoke
`.core/skills/shared/resolve-approval.md` for `phase-entry`.

1. **Gather review material.** Collect the following before starting:
   - The approved PRD.
   - The approved architecture design.
   - The implementation plan.
   - All modified or created source files.
   - All test files.

2. **Review architecture consistency.**
   - Compare the implementation to the approved architecture design.
   - Verify all required components (domain model, service, API, frontend) are present and correctly structured.
   - Verify no unapproved structural changes were introduced.
   - Verify no new patterns or dependencies were added without approval.

3. **Review coding guidelines compliance.**
   - Check naming conventions for the relevant language (C# or TypeScript/JavaScript).
   - Check that dependency injection is used correctly (constructor injection, interface-based).
   - Check that validation is present at all system boundaries.
   - Check that error handling is complete and uses structured patterns.
   - Check that logging is present and uses structured log messages.
   - Check that no `any` types appear in TypeScript code.
   - Check that no blocking async calls (`.Result`, `.Wait()`) appear in C# code.

4. **Review test coverage.**
   - Verify that every acceptance criterion from the PRD has at least one corresponding test.
   - For executable artifacts (desktop app, web API, background service, CLI tool): verify that a smoke test (`TC-SMOKE`) exists and is passing. If absent, flag as a **blocking issue** — a passing unit suite without a smoke test is incomplete test coverage.
   - Verify that error conditions and edge cases are tested.
   - Verify that tests are isolated and do not call real external dependencies.
   - Verify that test names follow the established naming convention.

5. **Review documentation.**
   - Verify that public APIs are documented.
   - Verify that significant architecture decisions are recorded.
   - Verify that feature documentation has been written or updated.

6. **Review safety and security.**
   - Check that sensitive data (credentials, secrets, personal data) is not logged.
   - Check that all user input and API input is validated at entry points.
   - If an active domain is configured, flag any change affecting surfaces identified as safety-critical in `.core/instructions/domain-glossary/<domain>/safety.md`. Skip if `domain: none`.
   - Check for potential injection vulnerabilities at all data entry points.

7. **Produce the review report.** Structure the report as shown below. Use three severity levels:

   | Level | Meaning |
   |---|---|
   | **Blocking** | Must be fixed before the feature can proceed. Causes review failure. |
   | **Warning** | Should be fixed before release; acceptable to defer with documented justification. Does not block progression but must be tracked. |
   | **Recommendation** | Non-blocking suggestion for improved clarity, maintainability, or robustness. |

---

## Expected Output

```markdown
# Code Review Report: [Feature Name]

## Review Summary
[Pass / Fail / Pass with Recommendations]

## Files Reviewed
- [file path]: [brief description of what was reviewed]

## Architecture Consistency
- [ ] Implementation matches approved design
- [ ] No unapproved structural changes
- [ ] No unapproved dependencies

Findings:
[List findings or "None"]

## Coding Guidelines
- [ ] Naming conventions correct
- [ ] Dependency injection used correctly
- [ ] Validation at all boundaries
- [ ] Error handling complete and structured
- [ ] Logging present and structured
- [ ] No TypeScript `any` / No C# blocking async

Findings:
[List findings or "None"]

## Test Coverage
- [ ] All acceptance criteria covered
- [ ] For executable artifacts: `TC-SMOKE` present and passing (blocking if absent)
- [ ] Error conditions and edge cases tested
- [ ] Tests isolated from external dependencies

Findings:
[List findings or "None"]

## Documentation
- [ ] Public APIs documented
- [ ] Architecture decisions recorded
- [ ] Feature documentation written or updated

Findings:
[List findings or "None"]

## Safety and Security
- [ ] No sensitive data logged
- [ ] Input validation complete at all entry points
- [ ] Safety-relevant changes explicitly flagged

Findings:
[List findings or "None"]

## Blocking Issues
[Numbered list of issues that must be resolved before the feature can proceed.
If none: "None identified."]

## Warnings
[Numbered list of issues that should be fixed before release but do not block progression.
Each warning must include a brief justification for why it is a warning and not a blocker.
If none: "None."]

## Recommendations
[Numbered list of non-blocking, optional improvements.
If none: "None."]
```

---

## Guardrails

- Do not mark a review as passed if any blocking issue is present.
- Warnings must be documented even if they do not block progression — they must not silently disappear.
- Do not skip the safety and security section — even for features that appear unrelated to machine operation.
- If test coverage cannot be verified because tests do not exist, treat this as a blocking issue.
- If the implementation deviates significantly from the approved design, treat this as a blocking issue requiring the Architect to review.
- Do not mix blocking issues and recommendations — keep them in separate sections.

---
