# Skill: Party Mode

## Purpose

Facilitate a structured multi-agent group discussion where multiple TARS-UX agents contribute simultaneously to a question, problem, or artifact. Each agent contributes from their role perspective. The result is a richer, multi-dimensional output than any single agent can produce.

---

## When to Use

- When the user wants multiple perspectives on a decision, design, or document.
- When a problem is stuck and fresh angles are needed.
- When the user explicitly says "party mode" or "what does everyone think?".
- As a follow-up after Advanced Elicitation — bring in all agents to weigh in.

---

## Steps

### Step 1: Identify the Topic

- Identify what is being discussed. Use the most recently produced artifact or the user's explicit question.
- If unclear, ask: "What would you like all agents to weigh in on?"

### Step 2: Announce Party Mode

```
TARS-UX | Party Mode activated.

All agents are joining the discussion. Each will contribute from their role perspective.
Topic: [topic or artifact name]
```

### Step 3: Collect Agent Perspectives

Produce a contribution for each agent that is relevant to the topic. Not all agents need to contribute to every topic — select those whose perspective adds value:

**Contribution format per agent:**

```
TARS-UX | [AgentName] — [1-3 sentences from their role perspective]
```

**Agent perspectives by role:**

| Agent | Focus |
|---|---|
| Product Owner | Business value, user impact, strategic fit, scope risk |
| UX Desk Researcher | Comparative evidence, standards alignment, research gaps |
| UX Requirements Engineer | Requirements completeness, ambiguity, missing acceptance criteria |
| UX Architect | Information architecture consistency, journey coverage, navigation feasibility |
| Interaction Designer | Interaction complexity, state coverage, accessibility behavior, edge cases |
| Figma-GUI Designer | Visual consistency, design-system conformance, responsive feasibility |
| UX Writer | Content clarity, tone consistency, microcopy gaps |
| Usability QA | Testability, coverage gaps, accessibility risk, regression risk |
| Documentation Writer | Clarity of the design for documentation, missing context for future readers |

Select 4–8 agents whose perspective is most relevant. Always include at least: UX Architect, Usability QA, and one of (Product Owner / UX Requirements Engineer).

### Step 4: Synthesize

After all contributions:

```
TARS-UX | Workflow Coordinator — Synthesis:
[2-4 bullet summary of key insights, agreements, and open tensions revealed by the discussion]
```

### Step 5: Next Action

Ask the user:
```
What would you like to do?
[1] Apply a suggested change
[2] Run Advanced Elicitation on one perspective
[3] Continue party mode on a different topic
[x] Close party mode and proceed
```

---

## Output

A structured multi-agent discussion with individual role-based contributions and an Orchestration synthesis. No document is produced unless the user requests one.
