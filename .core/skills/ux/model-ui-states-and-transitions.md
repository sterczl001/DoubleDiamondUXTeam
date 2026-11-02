# Skill: Model UI States and Transitions

## Purpose

Specify how an interface behaves across normal, asynchronous, invalid, failed, completed, and interrupted states.

## Inputs

- Approved user flows, UX requirements, and acceptance criteria
- System constraints and applicable design-system patterns

## Steps

1. Identify each relevant state: default, loading, empty, disabled, validation error, system error, success, warning, interrupted, and offline where applicable. For native or installed apps, also model sync status (synced, syncing, pending, failed, conflict) and OS permission states (not yet asked, granted, limited, denied, revoked) through `apply-platform-conventions`.
2. For each state, specify trigger, user-perceivable feedback in applicable modalities, allowed actions, data preservation, and exit condition.
3. Define transitions, timing assumptions, cancellation, retry, undo, confirmation, and recovery.
4. Specify focus and announcement needs for meaningful changes, including announcement conditions/content and the implementation behavior that must be verified; coordinate full accessibility review separately. Mark unspecified or unverified announcements as open decisions, not completed requirements.
5. Identify destructive actions and require safe confirmation or recovery proportionate to harm.
6. Do not let a visual mockup substitute for behavior specification.
7. Justify applicable graphical, text/CLI, voice/conversational, physical, gesture/spatial, audio, haptic, or combined modes using task, context, accessibility, and verified capabilities. Do not require all modes or default to GUI.
8. Define interaction contracts: inputs, preconditions, initiating actor, system response, feedback, success/error signals, and next action. Specify user/system/AI initiative, autonomy limits, permissions, intervention, and stopping.
9. Cover CLI help/prompts/output and relevant AI misunderstanding, missing context, uncertainty, incorrect answers, tool failure, and partial execution. Distinguish proposal, attempted execution, and evidence-backed completion.
10. Specify context preservation, accessible alternatives, and privacy during mode switching, including sensitive spoken output.
11. State when cognitive effort should be reduced versus intentional reflection supported. Use clear, proportionate safeguards rather than confusion. Apply MAYA to balance useful novelty and evidenced familiarity, with acceptance uncertainties marked for validation.
12. Cite reused patterns and their applicability; do not claim that visual appeal, familiarity, or novelty establishes usability.
13. Hand UX Writer the approved or explicitly provisional state/trigger/outcome/recovery contract, announcement needs, and terminology dependencies for each affected message. Name the owner and next action for missing inputs; do not imply that a list of unresolved states completes the handoff.

## Output

```markdown
## UI State Model
| State | Trigger | User feedback | Actions | Transition/recovery | Accessibility notes |
| --- | --- | --- | --- | --- | --- |
```

## Handoff

Hand off graphical presentation to Figma-GUI Designer, text/spoken content needs to UX Writer, modality-specific test cases to Usability QA, and contracts to relevant specialist/engineering owners. Follow workflow gates for non-graphical scope; flag destructive actions for extra review.
