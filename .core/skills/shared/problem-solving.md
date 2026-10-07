# Skill: Problem Solving

## Purpose

Guide a systematic, structured problem-solving session that produces a root cause analysis, evaluated solution options, and an actionable implementation plan. Prevents the common failure mode of jumping to solutions before understanding the problem.

**Principle:** Diagnose before prescribing. Solutions built on misdiagnosed problems always fail.

---

## Steps

### Step 1: Define and Refine the Problem

Gather problem information:
- What problem are you trying to solve?
- How did you first notice this problem?
- Who is experiencing it, and when/where does it occur?
- What is the impact or cost of this problem?
- What would success look like?

Produce a **Refined Problem Statement**:
```
Currently: [current state — what is happening]
Should be: [desired state — what should happen]
Gap: [specific, measurable description of the gap]
Impact: [who is affected and how severely]
```

Present for confirmation. Do not proceed until the problem is precisely framed.

---

### Step 2: Bound the Problem (Is / Is Not)

Walk through systematic bounding:

| Dimension | IS | IS NOT |
|---|---|---|
| **Where** | Where does it occur? | Where doesn't it occur? |
| **When** | When does it happen? | When doesn't it? |
| **Who** | Who is affected? | Who isn't? |
| **What** | What is the symptom? | What is NOT the problem? |

Identify patterns that emerge from these boundaries. What changes at the boundary? That boundary is often where the root cause lives.

---

### Step 3: Root Cause Analysis

Select the most appropriate method for the problem type:

**For linear cause chains — Five Whys:**
Ask "Why?" five consecutive times, starting from the symptom.

```
Symptom: [observed problem]
Why 1: [cause]
Why 2: [cause of cause]
Why 3: ...
Why 4: ...
Why 5: Root cause
```

**For complex multi-factor problems — Fishbone (Ishikawa):**
Organize causes into categories: People, Process, Technology, Environment, Materials, Measurement.

**For systemic/organizational problems — Systems Thinking:**
Identify feedback loops, delays, and unintended consequences in the system.

Produce a **Root Cause Statement**:
```
The root cause is: [concise statement]
Evidence: [what supports this conclusion]
```

---

### Step 4: Generate Solution Options

For the identified root cause, generate at least 3 solution options at different levels of effort:

| Option | Description | Effort | Risk | Addresses Root Cause? |
|---|---|---|---|---|
| Quick fix | ... | Low | Medium | Partially |
| Structural fix | ... | Medium | Low | Yes |
| Systemic fix | ... | High | Low | Yes + prevents recurrence |

For each option, identify:
- What it fixes and what it leaves unresolved
- Dependencies and prerequisites
- Known risks or side effects

---

### Step 5: Evaluate and Select

Help the user evaluate options against criteria:

- Does it address the root cause or only the symptom?
- Is it feasible within constraints (time, resources, technology)?
- What are the risks of this option vs. the risk of inaction?
- Is it reversible if it doesn't work?

**Recommend** one option with clear rationale. Present trade-offs honestly.

---

### Step 6: Produce Action Plan

For the selected option:

```markdown
## Solution: [Option Name]

### Root Cause Addressed
[statement]

### Actions
1. [Action] — Owner: [role] — Prerequisite: [dependency or none]
2. ...

### Validation
How will we confirm the problem is solved? [measurable success criteria]

### Rollback
If this causes new problems, how do we revert? [rollback plan]
```

Ask the user if this should inform the Feature Brief, UX requirements package, or UX Architecture document.
