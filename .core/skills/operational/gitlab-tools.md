# Skill: GitLab Tools (Read-Only)

## Purpose

Provide a safe, repeatable, read-only way to gather GitLab state needed for deployment verification and test/review context.

This first version is intentionally read-only to avoid accidental repository mutation.

---

## When to Use

- When DevOps needs MR/pipeline visibility during deployment checks.
- When QA needs issue/MR context before testing and review.
- When Security Engineer needs read-only issue/MR/pipeline status context.

---

## Prerequisites

1. `glab` is installed and available on PATH.
2. User is authenticated (`glab auth status` returns authenticated).
3. Target project is known (`<host>/<group>/<project>`).

If any prerequisite fails, stop and report the exact missing prerequisite.

---

## Guardrails

- Allowed operations are read-only only.
- Do not execute create/edit/merge/close/delete operations in this skill version.
- If asked to mutate GitLab state, stop and request an approved write-capable design.

---

## Steps

### Step 1 - Verify Tooling and Auth

Run:

```powershell
glab --version
glab auth status
```

If auth fails, report and stop.

### Step 2 - Resolve Project Scope

Obtain the target project path (for example: `gitlab.example.com/team/repo`) and use `--repo` consistently.

### Step 3 - Allowed Read-Only Queries

Use only these command families:

```powershell
glab issue list --repo <host/group/project>
glab issue view <id> --repo <host/group/project>

glab mr list --repo <host/group/project>
glab mr view <id> --repo <host/group/project>

glab pipeline list --repo <host/group/project>

glab repo view --repo <host/group/project>
```

Use JSON output when supported to improve reliability of parsing.

### Step 4 - Normalize Findings

Summarize the result into:
1. What was checked.
2. Current status.
3. Any blocker or uncertainty.

### Step 5 - Return Context to Calling Skill

Provide a concise, decision-ready summary the caller can embed in its own output.

---

## Output

A read-only GitLab context summary for deployment/testing/review decisions.
