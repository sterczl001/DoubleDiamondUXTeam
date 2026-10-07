# Skill: Assess NFR

## Purpose

Evaluate non-functional requirements (NFRs) — performance, security, reliability, maintainability — with specific, measurable validation criteria and evidence-based pass/fail decision points. Ensures NFRs are not vague aspirations but verifiable properties.

---

## NFR Categories

| Category | What it covers |
|---|---|
| **Performance** | Response time, throughput, resource usage under load |
| **Security** | Authentication, authorization, input validation, data protection |
| **Reliability** | Availability, error recovery, graceful degradation |
| **Maintainability** | Code complexity, test coverage, documentation completeness |
| **Safety** | Safety-critical behavior, fail-safe conditions, audit traceability |

---

## Steps

### Step 1: Identify NFRs in Scope

Read the approved PRD — extract all non-functional requirements. If NFRs are implicit (not stated explicitly), derive them from the feature context:

- Any feature modifying surfaces identified as safety-critical in `.core/instructions/domain-glossary/<domain>/safety.md` → Safety NFR applies automatically. Skip if `domain: none`.
- Any feature with user-facing response → Performance NFR applies.
- Any feature handling authentication, authorization, or data persistence → Security NFR applies.

List each NFR:
```
NFR-1: [category] — [statement]
NFR-2: ...
```

### Step 2: Define Validation Criteria

For each NFR, define specific, measurable validation criteria:

**Performance example:**
```
NFR-1: API response time ≤ 200ms at 95th percentile under 100 concurrent users
Measurement method: Load test with k6 or equivalent
Pass criterion: p95 ≤ 200ms, no error rate > 1%
Test environment: Staging with production-equivalent load profile
```

**Security example:**
```
NFR-2: All API endpoints reject unauthenticated requests with 401
Measurement method: Automated test — call each endpoint without auth token
Pass criterion: 100% of endpoints return 401; no sensitive data in error body
```

**Reliability example:**
```
NFR-3: Service recovers from database connection failure within 30 seconds
Measurement method: Kill DB connection; measure time to healthy state
Pass criterion: Recovery ≤ 30s; no unhandled exceptions thrown to clients
```

**Safety example:**
```
NFR-4: Every state transition on a ToolInstance creates an immutable audit log entry
Measurement method: Integration test covering all 8 lifecycle states
Pass criterion: 100% of transitions produce correct audit entries; no silent failures
```

### Step 3: Evidence Collection

For each NFR, specify what evidence is required to prove compliance:

| NFR | Evidence Type | Source |
|---|---|---|
| Performance | Load test report | k6 / JMeter / Azure Load Testing |
| Security | Penetration test finding + automated scan | OWASP ZAP / manual review |
| Reliability | Chaos test result | Simulated failure test |
| Maintainability | Coverage report | Test runner output |
| Safety | Audit log verification | Integration test results |

### Step 4: NFR Assessment Report

```markdown
# NFR Assessment: [Feature Name]

## Summary
| NFR | Category | Status | Evidence |
|---|---|---|---|
| NFR-1 | Performance | ✅ Pass / ❌ Fail / ⚠️ Not verified | [evidence ref] |

## Detail

### NFR-1: [statement]
**Criterion:** [measurable pass criterion]
**Result:** [Pass / Fail / Not verified]
**Evidence:** [reference to test output or measurement]
**Gap (if any):** [what is missing or failing]

## Open Items
[Any NFR not yet verifiable — reason and path to verification]
```

Flag any failed or unverified Safety NFRs for explicit human review before the feature progresses to review or release.
