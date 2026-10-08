# Skill: Model User Journeys

## Purpose

Describe end-to-end user journeys so structural and behavioral design decisions cover the main path, alternatives, interruptions, and recovery.

## Inputs

- Approved UX requirements and acceptance criteria
- Information architecture and available research

## UX Architect Mode: High-Level User Flows Only

The legacy skill identifier remains for compatibility. When invoked by UX
Architect, this section replaces the journey Steps and Output below:

1. Do not create, complete, or reconstruct a user journey map.
2. Model a proposed in-product task flow from confirmed requirements and context,
   not observed behavior or invented motivations/emotions.
3. Identify role, trigger, outcome, entry/exit points, surfaces, decisions,
   dependencies, and cross-screen or cross-role handoffs.
4. Include supported permissions, approvals, interruptions, and recovery
   boundaries; leave detailed actions, states, and feedback to Interaction Designer.
5. Provide a high-level flow diagram and requirement/HMW/JTBD/hypothesis links
   where applicable. State open questions and distinguish design proposals from facts.

Output: `High-Level User Flow` with role, trigger, outcome, a diagram,
surface/decision relationships, evidence links, and open questions. The journey
output format below must not be used by UX Architect.

## Steps

For Interaction Designer, the following steps model detailed **user flows** only,
refining approved architectural flows across applicable modalities. Do not create
or complete user journeys; do not invent observed behavior or emotions. Replace
the output heading below with `Detailed User Flow`, linking each step to the
approved high-level flow, requirements, and criteria.

1. Define persona, trigger, desired outcome, preconditions, and end condition.
2. Map each step as user goal, user action, system response, surface, and decision point.
3. Include entry points, exits, alternate paths, dependencies, dead ends, and recovery paths.
4. Identify handoffs between screens, services, and roles.
5. Link each material step to UX requirements and acceptance criteria.
6. Keep interaction-detail decisions with Interaction Designer and visual decisions with Figma-GUI Designer.

## Output

```markdown
# User Journey: <name>
## Persona, trigger, and outcome
| Step | User goal/action | System response | Surface | Risks/recovery | Links |
| --- | --- | --- | --- | --- | --- |
## Assumptions and open questions
```

## Handoff

Hand off to Interaction Designer, Figma-GUI Designer, Usability QA, and the engineering team.
