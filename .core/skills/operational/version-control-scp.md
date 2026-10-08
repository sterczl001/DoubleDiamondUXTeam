# Skill: Version-Control SCP

## Purpose

Safely execute stage, commit, and push only when explicitly authorized by the current user request.

---

## Trigger

Use whenever the current request explicitly authorizes at least one git write. This includes:

- `TARS-UX scp` (any scope form: bare, `session`, `<path>`, `submodule <name>`, `parent`)
- Any direct git write instruction: `git add`, `git stage`, `git commit`, `git push`
- Shorthand equivalents: `stage`, `commit`, `push`, `ship it`, `put it on the branch`

This skill applies regardless of whether the request arrives via the `TARS-UX scp` command or as a plain instruction to run a git operation. There is no git write path that bypasses this skill.

Do not invoke this skill merely because implementation is complete. Completion is not authorization.

---

## Required Contract

Read `.core/instructions/version-control/scp-workflow.instructions.md` before executing this skill.

In multi-repository mode, invoke `.core/skills/shared/resolve-repository-context.md` with `operation-type: git-write` before any staging, commit, or push operation. Use the returned repository context as the active git root. Stop before writes if the selected project is read-only, disabled, missing, ambiguous, or not write-authorized.

---

## Procedure

1. Parse authorized operations and scope.
2. Resolve repository context when a deployment registry exists or when the scope references a workspace, nested repository, or submodule.
3. Read repository-specific version-control instructions.
4. Capture one batched pre-stage snapshot containing repository root, branch, upstream, remote, worktree status, scoped diff, and classification context.
5. Inspect nested repositories only when `.gitmodules`, gitlinks, registered submodule scope, or scoped changes make them relevant.
6. Run required validation gates. Reuse snapshot evidence when read-only; refresh only invalidated evidence.
   - If the request explicitly releases or publishes, read `.core/../docs/tars-ux/state/audit-log.md`, third-party licensing intake evidence, and known quarantine state before staging.
   - Stop on denied, quarantined, pending-review, or missing required evidence.
   - Do not apply third-party licensing intake release review to ordinary development-branch synchronization.
7. Present the change discovery table from the snapshot. Format every row with six columns as defined in the SCP contract: `#`, `File`, `Status` (raw code + plain label), `Category`, `Scope`, `Action` (`Include` or `Review`).
8. If the table is empty (clean worktree), skip table decision and proceed to staging.
9. If not empty, present the condensed A/B/C/D decision prompt exactly as defined in the SCP contract and wait for response.
10. Map user response to exact set of paths to stage:
   - `A`: all rows
   - `B`: only originally stated scope
   - `C: N`: only numbered rows
   - `D: N`: all except numbered rows
11. If response lacks clear A/B/C/D form, ask for one of the four forms before continuing.
12. Stage only resolved set of paths directly from valid snapshot context.
13. Review staged status and staged diff in one post-stage evidence batch.
14. Derive exact concise commit message from reviewed staged content and repository convention.
15. Show proposed commit message and ask user to approve it or provide replacement.
16. Wait for explicit approval or replacement. Do not commit before it.
17. Commit reviewed staged content with approved message.
18. Record commit identifier from commit result or one immediate local query.
19. Push only authorized branch/ref and destination from valid snapshot unless invalidated.
20. Default non-fast-forward behavior is stop and report. Force-push requires explicit current-turn authorization for exact ref.
21. Report exact results and untouched changes.

---

## Stop Conditions

Stop before relevant write when:

- authorization or scope is ambiguous,
- multi-repository context is ambiguous or not write-authorized,
- selected registered project is read-only or disabled,
- change discovery table was shown but user has not provided A/B/C/D decision,
- response is ambiguous (for example `ok`, `yes`, `proceed` without A/B/C/D),
- repository instructions prohibit operation,
- branch or identity gates fail,
- staged content includes unintended changes,
- proposed commit message has not been shown to and approved by user,
- required validation fails,
- an explicit release or publish request has unresolved third-party licensing intake blockers,
- credentials or destination are uncertain,
- submodule scope does not match the selected registered project or authorized nested repository,
- non-fast-forward or protected-branch condition needs unrequested history operation.

Do not bypass conditions with force, hook skipping, destructive cleanup, or alternate repository.

---

## Acceptance

- Authorized scope is exact.
- Staged content was reviewed.
- Commit message was approved after staged review.
- Required checks passed.
- Commit identifier is known.
- Push destination and result are known.
- Partial failures are reported without overstating completion.
