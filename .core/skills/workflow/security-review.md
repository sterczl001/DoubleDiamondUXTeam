# Skill: Security Review

## Purpose

Systematically check an implemented or specified experience for security vulnerabilities and safety-critical issues. This skill runs as part of Usability QA for features that touch input handling, safety-critical domain surfaces (see `.core/instructions/domain-glossary/<domain>/safety.md`), or data with integrity requirements.

---

## When to Use

Run a security review when the implemented feature:
- Accepts input from users, external APIs, or message consumers.
- Modifies surfaces identified as safety-critical in the active domain's `safety.md` (skip this criterion if `domain: none`).
- Manages access control or authorization decisions.
- Persists or retrieves sensitive domain data.

This skill may be skipped for features that involve only internal domain model logic with no external input surfaces.

---

## Steps

### Step 0 — Prerequisite Approval and Phase Entry Gates

Before any review work, read these prerequisite status-bearing files from disk when they exist and record each local existence and `Status`:
- `docs/tars-ux/ux/requirements/<feature-name>.md`
- `docs/tars-ux/ux/gui/<feature-name>.md`

Invoke `.core/skills/shared/verify-authoritative-approval.md` once per artifact with its repository-relative path, matching `artifactType` (`prd` or `design`), local observation, `gateOwner: TARS-UX | Usability QA`, and a unique correlation ID per evaluation.

Treat the UX Requirements Package and GUI design as one prerequisite set and consume every `GateVerificationResultV1` before continuing:
- On `policy-disabled`, preserve the local Draft Gate for that artifact: accept `Approved`, `Accepted`, or `Published` case-insensitively; if it is missing or has any other status, stop the entire security review and instruct the user to create it or update its status to `Approved`.
- If either result is `block`, or unknown/invalid, emit the verifier's compact gate message and stop the entire security review before the Phase Entry Gate.
- On `warn-pass`, emit the warning and use only that artifact's authoritative content from `contentHandle` for every downstream read in this invocation.
- On enabled `pass`, use that artifact's authoritative content from `contentHandle` for every downstream read in this invocation.
- On `route` with `missing-everywhere`, route to the returned owning agent for normal drafting, Draft Gate, and Phase Entry Gate behavior, then stop the entire security review. Treat any other route result as blocking.

Before security review, invoke `.core/skills/shared/resolve-approval.md` for
`phase-entry`.

### Step 1 — Identify the attack surface

List all points where the implementation receives external input:
- HTTP request parameters, body fields, and headers.
- Message consumer payloads.
- File uploads or content ingestion.
- Query string filters and identifiers.

Mark any input that feeds into: database queries, file system operations, safety-critical domain writes (see `.core/instructions/domain-glossary/<domain>/safety.md` if active), or workflow state transitions.

### Step 2 — OWASP Top 10 check

For each attack surface identified in Step 1, evaluate the following:

| # | Category | Check |
|---|---|---|
| A01 | Broken Access Control | Is every endpoint and resource access guarded by authorization? Are authorization decisions based on server-side identity, not client-supplied claims? |
| A02 | Cryptographic Failures | Is sensitive data (credentials, secrets, configuration values) never transmitted or logged in plaintext? |
| A03 | Injection | Is all external input validated and parameterized before reaching SQL, ORM queries, or shell commands? Is there no string concatenation in query construction? |
| A04 | Insecure Design | Were security requirements captured in the UX Requirements Package? Is there a threat model for this feature's attack surface? |
| A05 | Security Misconfiguration | Are default credentials, debug modes, or open CORS policies absent from production paths? Are error messages sanitized before returning to the client? |
| A06 | Vulnerable Components | Were any new NuGet or npm packages added? If so, confirm they are from a known-safe registry and have no recent critical CVEs. |
| A07 | Auth Failures | Are session tokens, JWT claims, or authentication cookies handled securely? Is there brute-force protection on authentication endpoints? |
| A08 | Integrity Failures | Is deserialized data validated before use? Is there protection against tampering with domain-critical configuration or state data? |
| A09 | Logging Failures | Are security-relevant events (failed auth, access denials, config changes) logged with sufficient context and without sensitive data? |
| A10 | SSRF | If the implementation makes outbound HTTP calls, are call targets restricted to an allowlist? |

### Step 3 — Domain safety-critical checks

If an active domain is configured, load `.core/instructions/domain-glossary/<domain>/safety.md` and enumerate the safety-critical surfaces it defines. For each surface touched by this feature:

- Is every write to a safety-critical surface gated by explicit authorization and user confirmation?
- Are writes validated to prevent dangerous or out-of-range values?
- Is the change audit-logged with: user identity, timestamp, before-value, after-value?
- Are state transitions on safety-critical entities restricted to authorized roles?
- Is there a replay-attack risk on any state transition endpoint?

If `domain: none`, skip this step entirely.

### Step 4 — Input validation completeness

For each input field identified in Step 1:
- Is there a maximum length constraint?
- Are invalid characters rejected at the boundary (controller/validator level) — not silently truncated?
- Are numeric fields validated for range, not just type?
- Are string fields sanitized to prevent stored XSS if they are reflected in UI output?

### Step 5 — Logging audit

Verify:
- No passwords, tokens, or tool configuration secrets appear in any log statement.
- No personal data (user names, email addresses) is logged beyond what is required for traceability.
- Failed authorization attempts are logged at `Warning` level with the request context.

### Step 6 — Produce the security review section

Append findings to the Usability QA validation report as a dedicated **Security Review** section. Use the same severity levels:

| Level | Meaning |
|---|---|
| **Blocking** | Exploitable vulnerability or safety-critical exposure. Must be fixed before the feature proceeds. |
| **Warning** | Significant weakness that should be remediated before release. |
| **Recommendation** | Defense-in-depth improvement that reduces attack surface without blocking progression. |

---

## Expected Output

```markdown
## Security Review

### OWASP Top 10 Assessment
| Category | Status | Notes |
|---|---|---|
| A01 Broken Access Control | Pass / Blocking / Warning | [Details] |
| A02 Cryptographic Failures | Pass / Blocking / Warning | [Details] |
| A03 Injection | Pass / Blocking / Warning | [Details] |
| A04 Insecure Design | Pass / Warning | [Details] |
| A05 Security Misconfiguration | Pass / Warning | [Details] |
| A06 Vulnerable Components | Pass / Warning | [Details] |
| A07 Auth Failures | Pass / Blocking / Warning | [Details] |
| A08 Integrity Failures | Pass / Warning | [Details] |
| A09 Logging Failures | Pass / Warning | [Details] |
| A10 SSRF | Pass / N/A | [Details] |

### Domain Safety Assessment *(skip if `domain: none`)*
- Safety-critical surface 1 (from `safety.md`): [Pass / Findings]
- Safety-critical surface 2: [Pass / Findings]
- *(add one row per surface identified in `safety.md`)*

### Input Validation Assessment
[Summary of validation completeness per input surface]

### Findings
| Severity | Location | Description | Remediation |
|---|---|---|---|
| [Level] | [File:line] | [Description] | [Required action] |
```

---
