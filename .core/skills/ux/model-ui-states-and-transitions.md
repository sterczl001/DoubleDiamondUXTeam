# Skill: Model UI States and Transitions

## Purpose

Specify how an interface behaves across normal, asynchronous, invalid, failed, completed, and interrupted states.

## Inputs

- Journeys, UX requirements, and acceptance criteria
- System constraints and applicable design-system patterns

## Steps

1. Identify each relevant state: default, loading, empty, disabled, validation error, system error, success, warning, interrupted, and offline where applicable.
2. For each state, specify trigger, user-visible feedback, allowed actions, data preservation, and exit condition.
3. Define transitions, timing assumptions, cancellation, retry, undo, confirmation, and recovery.
4. Specify focus and announcement needs for meaningful changes; coordinate full accessibility review separately.
5. Identify destructive actions and require safe confirmation or recovery proportionate to harm.
6. Do not let a visual mockup substitute for behavior specification.

## Output

```markdown
## UI State Model
| State | Trigger | User feedback | Actions | Transition/recovery | Accessibility notes |
| --- | --- | --- | --- | --- | --- |
```

## Handoff

Hand off to GUI Designer for presentation, Usability QA for test cases, and the engineering team for implementation; flag for extra review when destructive actions are involved.
