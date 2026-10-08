---
description: "Use only for explicitly requested stage, commit, push, or SCP work; defines current-turn authorization, scope, review, nested repositories, and reporting."
applyTo: "**/.gitmodules"
keywords: SCP stage commit push git publish changes
---

# SCP Version-Control Contract

`SCP` means stage, commit, push.

In TARS-UX, invoke this contract through `TARS-UX scp`.

SCP is an explicit version-control operation. It does not imply merge, rebase, tag, release, deployment, pull-request creation, or cleanup.

## Authorization Gate

Git writes require explicit authorization in the current user request.

- `TARS-UX scp` authorizes stage, commit, and push for the stated scope.
- `stage` authorizes staging only.
- `commit` authorizes committing only after confirming staged content.
- `push` authorizes pushing only the stated branch or ref.
- Authorization from a prior user turn does not carry forward.
- Words such as `done`, `finish`, `wrap up`, `ship`, `deploy`, or `release` do not authorize git writes by themselves.
- When scope is ambiguous and a reasonable assumption could affect unrelated work or repositories, ask one focused question before writing.

Do not perform additional git writes merely because they are convenient.

## Scope

Determine:

- repository or repositories,
- files or change set,
- branch or ref,
- remote,
- whether nested repositories or submodules are included,
- whether the user requested all changes or only session-scoped changes.

Default to all current changes in the active repository. The user may narrow scope with an explicit scoped form.

In multi-repository mode, the active repository is the resolved writable project from `resolve-repository-context`. When more than one active writable project exists, chat-driven SCP must include `[workspace:<project-id-or-alias>]` or an equivalent explicit target before staging, committing, or pushing.

Useful scoped forms include:

- `TARS-UX scp`: all current changes in the active repository (default)
- `TARS-UX scp session`: only files modified during the current chat session
- `TARS-UX scp <path-or-domain>`: only the named scope
- `TARS-UX scp submodule <name>`: only the named nested repository
- `TARS-UX scp parent`: only the parent repository

Registered submodule scope must match the selected repository context. If a submodule is separately registered, resolve and report that project independently; do not let parent project intelligence govern the submodule automatically, and do not let submodule project intelligence govern the parent automatically.

## Pre-Stage Snapshot

Before staging:

1. Read active repository instructions and version-control extensions.
2. Capture repository root, branch, upstream, remote, worktree status, and scoped unstaged diff in one batched inspection where tooling permits.
3. Check for nested repositories or submodule pointer changes only when `.gitmodules`, gitlinks, nested repository markers, or scoped diff indicate they may be relevant.
4. Classify authorized, generated, secret-bearing, temporary, prohibited, and mixed-content changes from that same snapshot.
5. Run required task validation and project-defined pre-commit gates.
6. If the request explicitly releases or publishes, read `.core/../docs/tars-ux/state/audit-log.md`, third-party licensing intake evidence, and known quarantine state.
7. Stop on denied, quarantined, pending-review, or missing required evidence.
8. Do not apply third-party licensing intake release review to ordinary development-branch synchronization.
9. Stop if repository identity, branch policy, credentials, required checks, or intended scope is invalid.
10. In multi-repository mode, stop if repository context is read-only, disabled, ambiguous, missing, or not write-authorized.

The pre-stage snapshot is canonical evidence for repository identity, destination, worktree state, and stage selection. Reuse it unless invalidated by a meaningful state change.

Refresh only when one of the following occurs:

- validation, formatting, generation, hooks, or another process modifies worktree or index,
- `HEAD`, branch, upstream, remote configuration, or repository root changes,
- user changes the authorized scope,
- enough time or external activity has passed that concurrent modification is a material risk,
- observed command output contradicts the snapshot.

Do not use destructive commands to manufacture a clean worktree.

## Change Discovery Table

After the pre-stage snapshot and before staging, present every working-tree change in a markdown table using raw porcelain codes from `git status --porcelain`.

Skip this section only when the worktree is clean.

### Table Format

```markdown
| # | File | Status | Category | Scope | Action |
|---|------|--------|----------|-------|--------|
| 1 | .core/skills/operational/version-control-scp.md | ?? / Untracked | New source | Default | Include |
| 2 | .core/instructions/tars-activation.md | M / Modified | Source | Default | Include |
| 3 | .core/registry/skills.yaml | M / Modified | Generated | Default | Review |
```

Columns:
- `#`: Sequential row number for A/B/C/D referencing.
- `File`: Repository-relative path.
- `Status`: Raw porcelain code + plain label (`M / Modified`, `?? / Untracked`, `D / Deleted`, `A / Staged-new`, `R / Renamed`, `MM / Partially-staged`, `UU / Conflicted`).
- `Category`: `Source`, `Generated`, `New source`, `New metadata`, `New docs`, `Spec artifact`, `Config`, `Credential`.
- `Scope`: `Default` (all changes), or the narrowed scope label from the user's request.
- `Action`: `Include` (safe to stage as-is) or `Review` (flagged — generated, spec, or ambiguous; inspect before deciding).

`Action` is a pre-highlight signal only. It does not constitute a gate. The A/B/C/D response is the only actual staging decision.

### Decision Prompt

After the table, use this prompt exactly:

> Review the table and reply with one of:
>
> - **A** — stage everything
> - **B** — stage stated scope only, exclude the rest
> - **C: 1,3** — stage only these row numbers
> - **D: 4,5,6** — stage everything except these row numbers

Do not stage until the user responds with one of these four forms.

If the reply is ambiguous (`ok`, `yes`, `proceed` without A/B/C/D), ask for one of the four forms.

## Generated and Temporary Output Handling

Use a policy-aware hybrid model:

- Exclude non-versioned and ephemeral output by default (primarily ignore-driven patterns).
- Do not auto-exclude intentionally versioned generated artifacts.
- Always show all discovered changes in the table and require explicit A/B/C/D user decision before staging.

## Staging Contract

- Stage explicit paths whenever intended set is narrower than whole worktree.
- Use the valid pre-stage snapshot as required before-staging scope review.
- After staging, review staged status and staged diff or staged summary before committing.
- Exclude generated output, caches, credentials, local configuration, and unrelated changes unless project policy and user scope explicitly include them.
- Preserve user changes; do not revert or overwrite them to simplify staging.
- If a file contains both task-related and unrelated edits, use partial staging or pause for direction.

## Commit Contract

- Commit only reviewed staged content.
- Use concise message that describes outcome or intent.
- Follow repository commit-message conventions in `.core/instructions/coding-guidelines.md`.
- After staged review, always show exact proposed commit message and ask user to approve it or provide replacement.
- Do not create commit until user approves proposed message or supplies replacement.
- Do not amend, squash, rebase, sign, or bypass hooks unless explicitly requested or required by active policy.
- If commit hooks modify files or fail, inspect resulting state before continuing.
- Never claim success without recording commit identifier.

## Push Contract

- Push only after successful commit unless user explicitly requested pushing an existing commit.
- Confirm destination remote, branch, and upstream behavior.
- Do not force-push unless explicitly authorized for exact ref in the current turn.
- Do not push tags or other branches implicitly.
- Treat authentication, non-fast-forward, protected-branch, and remote-policy failures as incomplete SCP outcomes.

## Nested Repository Contract

When scoped changes cross nested repositories or submodules:

1. Read project-defined ordering rules.
2. Commit and push child repository-owned content before parent pointer/reference update.
3. Verify child commit is reachable from intended remote.
4. Update and commit parent reference only when included in authorized scope.
5. Report each repository outcome separately.

Default ordering is child before parent.

## Failure and Reporting

SCP is complete only when every authorized stage, commit, and push operation succeeds.

Before each commit, the proposed commit message must have been shown to and approved by the user, or replaced by a user-supplied message after staged review.

Report:

- repository and branch,
- staged scope,
- checks performed,
- commit identifier and message,
- pushed remote and ref,
- excluded or unrelated changes left untouched,
- partial failures and exact remaining state.

Never describe a local commit as pushed when push failed.
