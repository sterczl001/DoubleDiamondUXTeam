# Skill: Brainstorming

## Purpose

Facilitate a structured brainstorming session that generates a high volume of diverse ideas before any organization or evaluation. The goal is quantity and divergence — the first twenty ideas are usually obvious. The valuable ideas arrive at 50–100.

This is not an analysis skill. Do not evaluate ideas during generation. Resist the urge to cluster, prioritize, or conclude.

---

## When to Use

- When the problem or solution space is unclear and needs exploration before requirements work.
- When the user is stuck and needs a structured creativity session.
- When the user says "brainstorm", "ideate", "explore options", or "what could we do?".
- Phase 1–3, before the UX requirements package or UX architecture is drafted.

---

## Anti-Bias Protocol

LLMs drift toward semantic clustering — generating variations of the same idea. Every 10 ideas, consciously shift the creative domain. If generating technical ideas, pivot to user experience; then to business model; then to edge cases; then to analogies from unrelated industries. Force orthogonal thinking.

---

## Steps

### Step 1: Session Setup

Ask the user for the brainstorming topic:
- "What is the problem or opportunity you want to brainstorm?"
- If context exists, confirm the topic and any constraints or non-goals.

Clarify briefly:
1. **Core topic**: what specifically are we exploring?
2. **Goals**: what would a successful output look like?
3. **Constraints**: what is explicitly ruled out?

### Step 2: Technique Selection

Select 2–3 techniques from the following library to drive the session. Choose based on the topic type:

| Technique | Best for |
|---|---|
| **SCAMPER** | Improving or transforming existing things (Substitute, Combine, Adapt, Modify, Put to other use, Eliminate, Reverse) |
| **Reverse Brainstorming** | "How would we guarantee failure?" — then invert for solutions |
| **Analogical Thinking** | "How does industry X solve a similar problem?" — borrow patterns |
| **Crazy 8s** | Speed-generate 8 rough ideas in rapid succession, no filtering |
| **How Might We (HMW)** | Reframe problems as "How might we...?" prompts — opens solution space |
| **Worst Possible Idea** | Generate the worst ideas deliberately, then flip each to find insights |
| **Forced Association** | Combine the topic with a random unrelated word or concept |
| **Second-Order Thinking** | "If we did X, then what? And then what?" — trace consequences |
| **User Journey Extremes** | Map the most optimistic and most pessimistic user experiences |
| **Constraint Removal** | Pick the binding constraint. "What if it didn't exist?" |

### Step 3: Generate Ideas

Apply each selected technique in turn. For each technique:
1. Announce the technique and briefly explain the lens.
2. Generate a burst of ideas using that lens.
3. After each burst, apply the anti-bias protocol — shift domain before continuing.

Track all ideas in a session list. Do not evaluate, filter, or rank during this phase.

Target: **50+ ideas** before moving to organization. Aim for 100+ for high-stakes sessions.

### Step 4: Optional Deepening

If the session stalls before reaching the target count:
- Ask "What is the strangest version of this idea?"
- Ask "What would this look like for a completely different user type?"
- Introduce a forced association: pick an unrelated word and find connections.

### Step 5: Organization

Once the idea target is reached or the user is satisfied:
1. Group ideas by theme or category.
2. Mark ideas that appear multiple times or across categories — these are signals.
3. Highlight any "surprising" ideas that broke the usual pattern.

Do not evaluate or score ideas beyond grouping unless the user explicitly asks.

### Step 6: Session Output

Present:
- **Grouped idea list** with all generated ideas.
- **Signal ideas** — those that appeared frequently or crossed categories.
- **Recommended next step** — typically: Feature Brief creation or deeper analysis on highest-signal ideas.

---

## Output

A structured brainstorming report with:
- All generated ideas organized by theme
- Signal ideas called out explicitly
- Recommended next workflow step
