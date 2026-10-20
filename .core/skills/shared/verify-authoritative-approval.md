# Skill: Verify Authoritative Approval

## Purpose

Evaluate one approval-dependent artifact against `GateVerificationResultV1` (IC-01@1). When Git-authoritative policy is enabled, bind the decision to the configured repository identity, remote default branch, full commit ID, and authoritative artifact bytes. Fail closed on uncertainty.

This skill verifies and reports. It never approves, edits, commits, pushes, changes repository configuration, or replaces the gate owner's phase-routing authority.

## Input Contract V1

```yaml
schemaVersion: 1
artifactPath: docs/tars-ux/ux/requirements/example.md
artifactType: brief | research | requirements | architecture | interaction | gui | content | validation | feature | adr
localObservation:
  exists: true | false
  status: <string-or-null>
  contentDigest: <optional-exact-byte-digest>
gateOwner: <non-empty-agent-or-skill-name>
correlationId: <unique-non-secret-id>
```

- Required fields: `artifactPath`, `artifactType`, `localObservation`, `gateOwner`, and `correlationId`.
- `schemaVersion` defaults to `1`; any value other than `1` blocks with `INPUT_INVALID`.
- Ignore unknown fields for forward compatibility.
- Invalid or missing required values return `block`, `authoritative-source-unavailable`, and `INPUT_INVALID`. Do not invoke Git.
- Treat `localObservation` as diagnostic input only when enabled. Never use local status to authorize an enabled gate.

## Output Contract: `GateVerificationResultV1`

```yaml
schemaVersion: 1
decision: pass | block | warn-pass | route
condition: policy-disabled | authoritative-approved | missing-everywhere | local-only | local-authoritative-mismatch | authoritative-not-approved | authoritative-source-unavailable
policy:
  enabled: true | false
  source: project-override | workspace-override | tars-wide-default | built-in-default
repository:
  identity: <redacted-identity-or-null>
  remoteName: <name-or-null>
  defaultBranchRef: <refs/heads/name-or-null>
  revision: <full-object-id-or-null>
artifact:
  path: <canonical-repository-relative-path>
  localExists: true | false
  localStatus: <value-or-null>
  authoritativeExists: true | false | unknown
  authoritativeStatus: <value-or-null>
  contentHandle: <opaque-invocation-scoped-handle-or-null>
owningAgent: <agent-name-or-null>
diagnosticCode: <stable-code-or-null>
nextAction: <required-action>
correlationId: <input-correlation-id>
```

Unknown decision, condition, status-reader result, or internal state blocks as `authoritative-source-unavailable` with `RESULT_INVALID`. Never fall back to local evaluation.

## Step 1: Validate Without Git

1. Validate the V1 input before policy or repository work.
2. Accept artifact types only from the declared enum.
3. Require correlation ID to match `^[A-Za-z0-9][A-Za-z0-9._-]{0,63}$`.
4. Canonicalize separators in `artifactPath` to `/` and reject:
   - empty or absolute paths;
   - `.` or `..` segments;
   - NUL, CR, LF, control characters, or backslash;
   - leading `-`, any `:`, or a path outside the configured repository root.
5. Require the canonical path prefix to agree with `artifactType`:

| Type | Required prefix | Missing owner |
|---|---|---|
| `brief` | `docs/tars-ux/briefs/` | `TARS-UX \| UX Requirements Engineer` |
| `research` | `docs/tars-ux/ux/research/` | `TARS-UX \| UX Desk Researcher` |
| `requirements` | `docs/tars-ux/ux/requirements/` | `TARS-UX \| UX Requirements Engineer` |
| `architecture` | `docs/tars-ux/ux/architecture/` | `TARS-UX \| UX Architect` |
| `interaction` | `docs/tars-ux/ux/interaction/` | `TARS-UX \| Interaction Designer` |
| `gui` | `docs/tars-ux/ux/gui/` | `TARS-UX \| Figma-GUI Designer` |
| `content` | `docs/tars-ux/ux/content/` | `TARS-UX \| UX Writer` |
| `validation` | `docs/tars-ux/ux/validation/` | `TARS-UX \| Usability QA` |
| `feature` | `docs/tars-ux/features/` | `TARS-UX \| Documentation Writer` |
| `adr` | `docs/tars-ux/adr/` | `TARS-UX \| UX Architect` |

Unknown or mismatched prefixes block with `ARTIFACT_TYPE_UNKNOWN`; never guess an owner.

## Step 2: Resolve Policy Before Repository State

Consume IC-02@1 from `.core/configs/tars-config.yaml`, an optional project-owned `tars-ux.gate-policy.yaml` at `repository.root`, and `.core/configs/git-gate.config.md` (ADR-003).

1. Read the TARS-UX-wide default via `git -C <tars-root> show HEAD:.core/configs/tars-config.yaml`, not a plain filesystem read, so an uncommitted local edit cannot change the decision. If `<tars-root>` is not a Git working tree (`rev-parse` reports "not a git repository", nothing else), fall back once to a plain-file read of the same path; this fallback is a usability accommodation for non-Git vendoring, not a security boundary.
2. If `<repository.root>/tars-ux.gate-policy.yaml` exists per `ls-tree HEAD -- tars-ux.gate-policy.yaml` in the same repository as the artifacts being gated, read and parse it the same way (`ls-tree`/`cat-file` at `HEAD`). Its explicit `true`/`false` is the **project override** and outranks the TARS-UX-wide default resolved in step 1. `inherit` or absence delegates to step 1's result.
3. Resolve the local, gitignored `git-gate.config.md` value last. Apply it only as a ratchet: `effective_enabled = <result of steps 1-2> OR (workspace value == true)`. A workspace `false` never suppresses a `true` already resolved in steps 1-2. Malformed workspace or TARS-UX-wide values still block with `CONFIG_INVALID`.
4. When `<tars-root>` is a submodule (`git -C <tars-root> rev-parse --show-superproject-working-tree` returns non-empty), compare `git -C <tars-root> rev-parse HEAD` against the gitlink SHA recorded by the superproject (`git -C <superproject-root> ls-tree HEAD -- <path-to-tars-root>`). A mismatch blocks with `SUBMODULE_POINTER_MISMATCH` before any policy value from steps 1-3 is used. Not a submodule: skip this step unchanged.
5. Use built-in `false` only when no source in steps 1-3 specifies a value.
6. When effective policy is disabled, return before repository binding parsing, repository discovery, audit append, or process launch. Steps 1-4 are local Git object reads only; the disabled common case still performs no network call.
7. Disabled mode defers status acceptance entirely to the gate owner's resolved approval mode, per `.core/instructions/approval-governance.md`'s canonical mode table. This verifier performs no status-acceptance check of its own in this condition. Return `policy-disabled` with all repository fields null and no content handle in every case. Gate owner retains existing local block/message behavior for statuses it does not accept under its configured mode.
8. When enabled, require explicit root, remote, and positive integer timeout. Missing or invalid binding blocks with `CONFIG_INVALID`.

All Step 2 Git invocations (`show`, `ls-tree`, `rev-parse`, including `--show-superproject-working-tree`) follow the same process API constraints as Step 3: argument arrays only, `UseShellExecute=false`, no command strings, interpolation, `Invoke-Expression`, `sh -c`, `bash -c`, or `cmd /c`. They are local, read-only object lookups against `<tars-root>` and `<repository.root>`; none contact a remote. `<tars-root>`, `<repository.root>`, and any superproject path resolve only from configuration or prior Git output, never from artifact content.

## Step 3: Execute Git With Argument Arrays Only

Use a process API configured with executable `git` and a discrete argument list. Set `UseShellExecute=false`, redirect output, use deterministic locale, set `GIT_TERMINAL_PROMPT=0`, and apply the configured timeout and bounded stdout/stderr capture.

- Never use command strings, interpolation into a shell, `Invoke-Expression`, `sh -c`, `bash -c`, `cmd /c`, or PowerShell expression evaluation.
- Never include raw argv, raw stderr, environment values, stack traces, or credential-bearing URLs in results, messages, or audit evidence.
- Map timeout, missing executable, authentication, output overflow, nonzero exit, and malformed output to stable diagnostics and block.

Run only this sequence, passing each placeholder as one argument:

```text
git -C <root> rev-parse --show-toplevel
git -C <root> remote get-url --all <remote>
git -C <root> ls-remote --symref <remote> HEAD
git -C <root> fetch --no-write-fetch-head --no-tags --depth=1 <remote> +<defaultBranchRef>:<privateRef>
git -C <root> rev-parse --verify <privateRef>^{commit}
git -C <root> ls-tree -z <revision> -- <artifactPath>
git -C <root> cat-file blob <blobObjectId>
git -C <root> update-ref -d <privateRef>
```

Never read or write `FETCH_HEAD`, change `HEAD`, touch index/worktree, or alter remotes. Never use `<revision>:<path>` syntax.

## Step 4: Establish Repository Identity and Revision

1. Normalize configured root and require exact equality with normalized `rev-parse --show-toplevel` output. Otherwise block `REPOSITORY_AMBIGUOUS`.
2. Use only the configured remote. Require one or more fetch URLs whose normalized identities are materially identical. Reject absent, differing, malformed, or credential-bearing URLs.
3. If `expected-url` is set, normalize it by the same rules and require equality. Otherwise block `REMOTE_IDENTITY_MISMATCH`.
4. Redact user-info, password/token material, and query/fragment secrets before storing repository identity.
5. Parse `ls-remote --symref <remote> HEAD`. Require exactly one symbolic target matching `refs/heads/<name>` and exactly one full advertised object ID for `HEAD`; otherwise block `DEFAULT_BRANCH_UNRESOLVED`.
6. Build private ref `refs/tars/gates/<correlationId>`. Reject if correlation ID cannot produce exactly that namespace.
7. Fetch the exact full branch ref with a forced explicit refspec to the private ref. Require `--no-write-fetch-head`, `--no-tags`, and `--depth=1`.
8. Resolve `<privateRef>^{commit}` and require a full object ID equal to the advertised ID. Branch movement or mismatch blocks with `REVISION_MISMATCH` and requires retry.

## Step 5: Read and Parse the Artifact

1. Run `ls-tree -z <revision> -- <artifactPath>` and parse NUL-delimited output.
2. Zero entries means authoritatively absent. More than one entry, malformed output, or any type other than `blob` blocks with `ARTIFACT_LOOKUP_FAILED`.
3. Read the blob only by object ID using `cat-file blob` with bounded output.
4. Parse local and authoritative status with one parser. Match the established bold metadata field `**Status:**` case-insensitively by key. Missing or duplicate fields block with `STATUS_PARSE_FAILED` for an existing authoritative artifact.
5. Enabled policy accepts only authoritative `Approved`, case-insensitively. `Accepted` and `Published` do not pass enabled verification.
6. Compare local and authoritative bytes exactly. A digest may optimize comparison only when computed over exact bytes with the same algorithm.
7. Store authoritative bytes behind an opaque, invocation-scoped `contentHandle`. Never persist, log, or render handle contents. Invalidate the handle when the invocation ends or any later step blocks.

## Step 6: Decide

| State | Decision | Condition | Diagnostic / action |
|---|---|---|---|
| Disabled | `pass` | `policy-disabled` | No status judged here; gate owner applies its own configured-mode status rule (`.core/instructions/approval-governance.md`) |
| Enabled verification uncertainty | `block` | `authoritative-source-unavailable` | Stable diagnostic; correct and retry |
| Absent locally and authoritatively | `route` | `missing-everywhere` | Route to mapped owner with normal gates |
| Local exists; authoritative absent | `block` | `local-only` | Commit and push approved artifact, retry |
| Authoritative status not `Approved` | `block` | `authoritative-not-approved` | Record human approval on default branch, retry |
| Authoritative `Approved`; local absent/different | `warn-pass` | `local-authoritative-mismatch` | Use authoritative handle; reconcile local copy |
| Authoritative `Approved`; exact byte match | `pass` | `authoritative-approved` | Use authoritative handle and continue |

`route` is valid only for `missing-everywhere` with a known owner. Recovery reruns existing-document scan, Phase Entry Gate, Draft save, human status update, and downstream Draft Gate. It never creates or approves an artifact.

## Step 7: Cleanup and Audit Before Progression

1. Delete only this invocation's private ref in a guaranteed cleanup path.
2. Verify the private ref no longer resolves. Cleanup failure replaces any result with `block`, `authoritative-source-unavailable`, and `REF_CLEANUP_FAILED`.
3. For every enabled decision, invoke IC-03@1 durable audit append before returning `pass`, `warn-pass`, or `route`. Include only decision, condition, artifact path, redacted repository identity, branch ref, full revision when available, policy source, gate owner, correlation ID, next action, and stable diagnostic.
4. Exclude raw content, content handles, diffs, stderr, argv, tokens, credentials, user data, and unredacted URLs.
5. Audit append failure replaces any result with `block`, `authoritative-source-unavailable`, and `AUDIT_WRITE_FAILED`. Never emit progression before durable append succeeds.

## Step 8: Format Message and Delegate

For enabled policy, emit exactly one compact message:

```text
Gate: <pass|blocked|warning|route> | Condition: <condition> | Policy: <source> | Repository: <redacted identity> | Branch: <short branch or unavailable> | Revision: <full revision or unavailable> | Artifact: <path> | Next: <required action>
```

Add `Owner: <TARS-UX agent>` only for `missing-everywhere`. Gate owners consume IC-04@1: stop on `block`; warn and use authoritative content on `warn-pass`; route only on `missing-everywhere`; preserve local behavior on `policy-disabled`; treat unknown output as blocking.

## Stable Diagnostics

`INPUT_INVALID`, `CONFIG_INVALID`, `ARTIFACT_PATH_INVALID`, `ARTIFACT_TYPE_UNKNOWN`, `REPOSITORY_AMBIGUOUS`, `REMOTE_NOT_FOUND`, `REMOTE_IDENTITY_MISMATCH`, `DEFAULT_BRANCH_UNRESOLVED`, `GIT_UNAVAILABLE`, `GIT_TIMEOUT`, `GIT_AUTH_FAILED`, `GIT_OUTPUT_LIMIT`, `GIT_COMMAND_FAILED`, `GIT_OUTPUT_INVALID`, `REVISION_MISMATCH`, `ARTIFACT_LOOKUP_FAILED`, `STATUS_PARSE_FAILED`, `AUDIT_WRITE_FAILED`, `REF_CLEANUP_FAILED`, `RESULT_INVALID`, `SUBMODULE_POINTER_MISMATCH`.

## Security and Failure Rules

- No network mechanism other than the configured Git remote operation is permitted; tests use local bare remotes only.
- Treat all config, paths, remote output, and artifact bytes as untrusted.
- A failure never weakens authority, retries through another remote, or falls back to local status.
- Cancellation and exceptions still execute private-ref cleanup and invalidate content handles.
- Concurrent invocations use different correlation IDs and private refs; they never delete another invocation's ref.