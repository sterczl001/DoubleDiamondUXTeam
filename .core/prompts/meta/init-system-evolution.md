## Context
Use .core/ as the canonical source of truth and follow active platform/domain config.

## Goal
Execute the user request through the correct TARS-UX workflow with minimum ambiguity.

## Constraints
- Do not invent requirements.
- Keep gates fully enforced.
- Use only repository-defined agents, skills, and instructions.

## Gate
Resolve gates using the active preset. Stop only when the configured mode requires a human action; automatic phase entry may continue after prerequisites resolve.

## Output
Platform: <platform>
(optional — if omitted, no platform config will be loaded)

> **Mode:** standard  ← change to `god mode` to skip optional within-phase prompts (all Phase Entry Gates and Draft Gates remain fully active)

---

Load and follow all relevant agents, skills, instructions, and prompts from the .core directory.
Use them as the primary source of truth and do not invent new patterns if existing ones are defined.

Before doing anything:
- Ensure the .github configuration is fully loaded and applied
- If Platform is specified, read the file at `.core/configs/<platform>.config.md` directly using its full path (do not search for it). If the file cannot be read, warn: "No platform config found for '<platform>' — proceeding without platform-specific naming conventions."
- If Platform is omitted, proceed without platform config.
- Never assume naming conventions — only apply what is defined in the loaded config.
- Identify all relevant files (agents, skills, instructions, prompts, README, documentation)

You are responsible for evolving, organizing, and improving the repository AI system in a controlled, consistent, and production-ready way.

Use the agent-system-optimizer to:
- analyze the current .github structure (agents, skills, instructions, prompts)
- identify gaps, inconsistencies, redundancies, and improvement opportunities

Then perform a structured evaluation:

1. Propose new agents:
   - Identify missing roles in the workflow
   - Align with a modern software development lifecycle
   - Avoid overlap and unnecessary complexity

2. Propose new skills:
   - Analyze existing skills and identify gaps
   - Cover real-world development needs (analysis, design, implementation, testing, review, documentation)
   - Ensure modularity, reusability, and clarity
   - Avoid duplication

3. Evaluate system consistency:
   - Check alignment between agents, skills, instructions, and prompts
   - Identify broken or missing references
   - Detect fragmentation or unclear responsibilities
   - Suggest simplifications where possible

4. Assess impact of changes:
   - Identify potential breaking changes
   - Highlight risks and required updates
   - Ensure reasonable backward compatibility

IMPORTANT:
- Do NOT implement anything yet
- First present a structured proposal:
  - new agents
  - new skills
  - structural improvements
  - required updates
  - impact assessment
  - rationale for each decision

Wait for explicit approval before making any changes.

After approval:

1. Implement changes:
   - create and integrate new agents and skills
   - update existing agents, skills, instructions, and prompts as needed

2. Enforce full system consistency:
   - ensure all agents reference correct skills
   - ensure instructions are aligned with actual capabilities
   - ensure prompts align with available agents and skills
   - remove outdated or unused elements

3. Organize and restructure the system (MANDATORY):
   - organize agents into a clear folder structure
   - organize skills into logical groups (e.g. analysis, design, implementation, testing, review, documentation)
   - organize instructions into structured domains
   - organize prompts (including init prompts) into a clear and maintainable structure
   - avoid flat or ambiguous structures
   - ensure naming consistency across all elements
   - ensure discoverability and clarity

4. Map responsibilities:
   - map each agent to its responsibilities
   - map each skill to its purpose
   - ensure clear relationships between agents, skills, instructions, and prompts

5. Update ALL documentation:
   - update README files
   - create or update CHANGELOG.md at the **repository root** (initialize with version 1.0.0 if missing)
   - ensure system version is visible
   - update architecture documentation
   - update or create architecture diagrams if needed
   - document agent responsibilities and skill mappings
   - ensure all references are valid and consistent

6. Ensure versioning:
   - use the system-versioning skill for all applied changes

7. Validate system integrity:
   - verify no broken references remain
   - ensure discoverability and clarity of the system
   - confirm alignment between implementation and documentation

Finally:
- run the agent-system-optimizer again to validate and refine the updated system
- ensure the system is consistent, minimal, and production-ready
