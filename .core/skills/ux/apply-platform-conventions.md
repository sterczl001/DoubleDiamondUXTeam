# Skill: Apply Platform Conventions

## Purpose

Design, present and validate native desktop and mobile behavior so it follows
each target platform's conventions, keeps working offline, asks for OS
permissions respectfully and works with each platform's assistive technology.
Use it only when the confirmed target includes a native or installed desktop or
mobile application. Do not use it for browser-only web scope; responsive web
remains covered by the existing state, accessibility and design-system skills.

## Inputs

- Confirmed target platforms and versions (for example macOS, Windows, Linux,
  iOS, iPadOS, Android), device families, input methods and source of that
  decision
- Approved requirements, user flows and verified technology constraints
- Confirmed design system and its platform guidance, if any
- Current official platform guidance: Apple Human Interface Guidelines,
  Material Design and Android developer guidance, Microsoft Fluent/Windows
  design guidance, or the confirmed Linux desktop environment guidance

## Rules

1. **Platforms come from the user or approved requirements.** If target
   platforms, versions or device families are missing, ask, end the response
   and wait. Never infer them from the design tool, the team or the analyst's
   own device.
2. **Specify each platform separately.** Do not merge platforms into one
   "native" behavior. Where behavior intentionally differs, record the
   per-platform rule; where it is intentionally identical, record why.
3. **Ground platform claims in current official guidance.** Cite the source and
   access date for each convention that drives a decision. If guidance cannot be
   checked, mark the item `open question`; never present remembered conventions
   as verified.
4. **The design system wins only where it defines the behavior.** Platform
   conventions fill gaps; conflicts go to the design authority as a recorded
   decision, not a silent choice.
5. **Engineering stays out of scope.** Code signing, packaging, IPC, update
   delivery mechanics, store submission and release pipelines belong to
   engineering. Record UX dependencies on them as handoff items.
6. **Accessibility requirements are never reduced** by a platform convention.

## Desktop Conventions

Specify only what the scope uses, per operating system:

- Menu placement (application menu bar versus in-window menus), standard menu
  items and their order
- Window controls, placement and behavior; multi-window, resize, minimum size,
  full-screen and restoring window state
- Keyboard shortcuts with the platform modifier (Cmd on macOS, Ctrl on Windows
  and Linux), reserved system shortcuts that must not be overridden, and
  discoverability of shortcuts
- Tray or menu bar presence, close-versus-quit behavior and background running
  that the user can see and control
- System notifications: when they are justified, their content, the action they
  open and how the user turns them off
- Deep links, file associations, drag and drop with the OS, native open/save
  dialogs and the user's choice of file location
- System appearance: light/dark mode, high-contrast themes, scaling and text size

## Mobile Conventions

Specify only what the scope uses, per platform:

- Navigation model and back behavior (Android system back and predictive back,
  iOS edge-swipe and navigation bars), and what back does in every modal state
- Gestures with a visible, single-pointer alternative for each one
- Safe areas, notches, system bars, orientation and foldable or tablet layouts
- System text size and display settings (Dynamic Type, Android font scale, bold
  text, reduced motion) without truncating essential content
- Touch target size from the confirmed accessibility level and platform guidance
- App lifecycle: interruption, backgrounding, returning and process restart
  without losing user input

## Offline and Synchronization States

Treat offline as a first-class state, not an error screen.

- Define what works offline, what is read-only and what is unavailable, and show
  this before the user starts a task that will fail.
- Show visible sync status: synced, syncing, pending changes, failed and conflict,
  with time of last successful sync where it matters.
- Keep user input locally when the connection drops; never discard it silently.
- Define conflict resolution the user can understand and control, and a
  recovery path for failed sync.
- Model these states and transitions through `model-ui-states-and-transitions`.

## OS Permission Requests

- Ask only for permissions the approved requirements need, at the moment the
  user starts the related task, not at first launch by default.
- Explain the purpose in-app before the OS prompt when the platform allows it;
  route rationale text to UX Writer. Never use deceptive or pressuring copy.
- Design the denied, limited and later-revoked states: what still works, how to
  continue without the permission and how to change it later in settings.
- Never repeat the prompt in a loop or block unrelated features after denial.

## Native Assistive Technology

Specify and plan validation for the platform's own assistive technologies
instead of assuming web screen-reader behavior:

- macOS and iOS: VoiceOver, Switch Control, Voice Control, Full Keyboard Access
- Windows: Narrator, and NVDA or JAWS where the audience uses them
- Android: TalkBack, Switch Access, Voice Access
- Linux: Orca on the confirmed desktop environment

Record accessible names, roles, states, focus or reading order and announcements
in the platform's terms. In Figma, record them through
`annotate-figma-accessibility` and name the target platform in the annotation.

## Platform Matrix Validation

Usability QA plans checks through `design-test-plan` for each confirmed
platform, version, device family and input method that carries risk:

- Test the installed, release-configured build provided by engineering, not only
  a development build or a browser preview. Record exact build and environment.
- Include a fresh install and an upgrade from the previous version where the
  scope changes stored data or settings.
- Include at least one low-capability device or machine when performance or
  layout risk applies, if one is actually available.
- Run the native assistive technologies above where available; otherwise
  record the gap as unverified, never as passed.
- Cover offline, sync conflict and permission-denied paths.

## Output

A platform section in the interaction specification, GUI handoff or validation
report listing, per platform: applied conventions with sources, intentional
differences, offline and sync states, permission flows, native assistive
technology semantics, matrix coverage, open questions and engineering
dependencies. Keep the artifact in Draft status.
