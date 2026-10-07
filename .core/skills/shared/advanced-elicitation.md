# Skill: Advanced Elicitation

## Purpose

Push the current output to a deeper level of quality, rigor, and insight using structured critique methods. This skill produces enhanced versions of documents, plans, or designs by applying a selected method rather than just accepting the first draft.

This is not a review skill — it is a refinement skill. The goal is to make the output better, not to judge whether it is correct.

---

## When to Use

- After any major artifact is drafted (Feature Brief, UX requirements package, UX Architecture document, validation plan, documentation).
- When the user says "go deeper", "challenge this", "pre-mortem", "red team", "socratic review", "first principles", or similar.
- When the agent senses the output is superficial or has unexamined assumptions.

---

## Method Menu

Present the following options to the user. Pick the 5 most relevant to the current context and offer them as numbered choices. Always include `[r] Reshuffle` and `[x] Proceed` options.

### Core Methods

| Method | What it does |
|---|---|
| **Socratic Questioning** | Probe every assumption with "Why?", "What if X were false?", "What evidence supports this?" |
| **First Principles** | Strip back to the fundamental truths. Rebuild the argument from scratch. |
| **Pre-Mortem** | Imagine the plan failed. Work backward: what went wrong? |
| **Red Team** | Adopt an adversarial mindset. Find every weakness, exploit, or counter-argument. |
| **Steel-Manning** | Find the strongest possible version of the opposing argument. |
| **Six Thinking Hats** | Apply each perspective in turn: facts, feelings, caution, optimism, creativity, process. |
| **Five Whys** | Ask "Why?" five times to reach root cause instead of surface symptoms. |
| **Inversion** | Instead of asking "how do we succeed?", ask "how do we guarantee failure?" and invert. |
| **SWOT Analysis** | Structured strengths, weaknesses, opportunities, threats assessment. |
| **Assumption Mapping** | List every assumption explicitly. Rate each by certainty and impact. |
| **Devil's Advocate** | Argue the opposite position as forcefully as possible. |
| **Constraint Relaxation** | Pick the tightest constraint and ask "what if this constraint didn't exist?" |
| **Second-Order Thinking** | What are the consequences of the consequences? Look two levels deep. |
| **Outside View** | What do base rates, reference classes, and historical analogues say about this? |
| **Blind Spot Analysis** | What is the team most likely to be overconfident about? What is being ignored? |

---

## Steps

### Step 1: Identify the Target

- Identify what was most recently produced (artifact, section, plan, decision).
- If nothing was recently produced, ask the user: "What would you like to apply elicitation to?"

### Step 2: Present Method Options

Select 5 methods from the Method Menu that best match the content type and context. Consider:
- For decisions and plans: Pre-Mortem, Inversion, Red Team, Second-Order Thinking, Assumption Mapping
- For requirements and designs: First Principles, Socratic Questioning, Constraint Relaxation, Blind Spot Analysis, Steel-Manning
- For narrative or documentation: Six Thinking Hats, Devil's Advocate, Outside View, Steel-Manning, Socratic Questioning

Present as:

```
**Advanced Elicitation — Choose a method:**

1. [Method Name] — [one-line description]
2. [Method Name] — [one-line description]
3. [Method Name] — [one-line description]
4. [Method Name] — [one-line description]
5. [Method Name] — [one-line description]

[r] Reshuffle — show 5 different methods
[a] List all methods
[x] Proceed — accept current output as-is
```

Wait for user response.

### Step 3: Apply Selected Method

- Apply the chosen method to the identified content.
- Show the output clearly — what the method revealed or challenged.
- Ask the user: "Apply these changes? [y] Yes / [n] No / [other] Custom instruction"

### Step 4: Act on Response

- **y**: Apply the changes to the artifact. Confirm update.
- **n**: Discard. Re-present the method menu.
- **Other**: Follow the user's custom instruction.
- After any action, re-present the menu to allow further elicitation rounds.

### Step 5: Proceed

- When the user selects `[x]`, confirm the final state of the artifact and return it.

---

## Output

The enhanced version of the artifact or section, with all accepted changes applied. No explanation of the process unless the user asks for it.
