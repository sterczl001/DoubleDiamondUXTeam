# DDUXT Help

When this prompt is loaded, display the following command reference exactly as formatted below. Do not add commentary before or after it.

```
DDUXT | Command Reference                                      v6.4.0
──────────────────────────────────────────────────────────────────

IDEATION & PLANNING
  DDUXT <description>          Full UX workflow           → init-feature.md
  DDUXT brainstorm             Ideation session
  DDUXT feature brief          Phase 0 Feature Brief      → create-feature-brief.md
  —                        Full Brief → Doc chain     → init-full-workflow.md
  DDUXT <agent> <task>         Standalone single-agent task → standalone-tasks.md

LEARNING (STANDALONE)
  DDUXT learning               Start DDUXT Learning Coach mode           → .core/registry/learning-curriculum.md
  DDUXT learning quick         10-minute quick-win learning loop          → learning-curriculum.md
  DDUXT learning path          Continue personalized learning path        → learning-curriculum.md
  DDUXT learning reset         Reset learning session context             → learning-curriculum.md

VALIDATION & REVIEW
  DDUXT ux-data-analyst <question>              Analyze available quantitative UX evidence
  DDUXT synthesize insights <inputs>           Synthesize collected research insights
  DDUXT reverse engineer <scope>                Evidence-backed behavior and product reconstruction
  DDUXT reverse engineering <scope>             Alias of reverse engineer command (company usage)
  DDUXT reverse engineer architecture <scope>  As-built architecture and design reconstruction
  DDUXT reverse engineering architecture <scope> Alias of architecture reverse engineer command
  DDUXT test plan              Risk-based usability test plan
  DDUXT adversarial review     Completeness critique
  DDUXT security review        Accessibility + safety review (Usability QA)
  DDUXT readiness check        Pre-handoff gate check (UX Architect)
  —                        Usability QA validation    → init-validation.md

CLOSURE & MAINTENANCE
  DDUXT document               Write documentation        → init-documentation-writer.md
  DDUXT learn                  Encode session learnings   → init-learn-and-update.md
  DDUXT optimize               AI system review           → init-system-optimizer.md
  DDUXT self repair            Integrity check + auto-repair  (Knowledge Maintainer)
  DDUXT import external        Analyze external systems   (Knowledge Maintainer)
  DDUXT config setup           Guided config setup (chat-native · CLI: setup-configs.ps1 -Interactive)
  DDUXT config setup quick     Missing configs only       (chat-native · CLI: setup-configs.ps1 -Interactive -Quick)
  DDUXT config setup <name>    Single config setup        (chat-native · CLI: setup-configs.ps1 -Interactive -ConfigName <name>)
  DDUXT config audit           Audit template configs     → tools/setup-configs.ps1 -Audit (both contexts)
  DDUXT token usage            Estimate session cost      (token breakdown)

LICENSING GOVERNANCE
  DDUXT licensing                              Read-only licensing governance status and help
  DDUXT licensing help                         Levels, examples, obligations, and restrictions
  DDUXT set licensing <0|1|2|3|4>              Set mode by command alias
  DDUXT set licensing <named-mode>              Store one named mode
  DDUXT set licensing_governance.mode <mode>    Set the canonical capability key

APPROVAL GOVERNANCE
  DDUXT approval                    Show active preset and detailed rules
  DDUXT approval presets            Compare all available presets
  DDUXT approval <preset-name>      Preview one preset without activation
  DDUXT set approval <preset-name>  Activate a preset
  DDUXT configure approval          Create or replace a custom preset

MODIFIERS
  DDUXT god mode <request>     Skip optional prompts only  (all gates remain active)

  DDUXT humor                  Show current humor level (0%|30%|60%|90%)
  DDUXT humor <n>              Set session humor level (0|30|60|90)
  DDUXT prompt lint            Show prompt linting mode (off|auto|on)
  DDUXT prompt lint <mode>     Set prompt linting mode (off|auto|on)
  DDUXT execution mode         Show current execution mode + source
  DDUXT execution mode <n>     Set session mode (0|1|2|3)

──────────────────────────────────────────────────────────────────
Init prompts: .core/prompts/   ·   Docs: docs/
When in doubt: DDUXT <describe your task>

CLI MODE (gh copilot / non-VS Code)
──────────────────────────────────────────────────────────────────
  DDUXT:feature <desc>      New UX workflow
  DDUXT:validation          Usability QA validation
  DDUXT:ux-data-analyst <question> Quantitative UX evidence analysis
  DDUXT:design-system-author <sources> DESIGN.md design-system file
  DDUXT:ux-persona-builder <inputs> Virtual personas from research files
  DDUXT:synthesize-insights <inputs> Research insight synthesis
  DDUXT:security            Accessibility + safety review (Usability QA)
  DDUXT:document            Write docs
  DDUXT:reconstruct <scope> Evidence-backed experience reconstruction
  DDUXT:learning            Start DDUXT Learning Coach mode
  DDUXT:learning-quick      10-minute quick-win learning loop
  DDUXT:learning-path       Continue personalized learning path
  DDUXT:learning-reset      Reset learning session context
  DDUXT:repair              Self-repair integrity check
  DDUXT:config-setup        Guided config setup
  DDUXT:config-setup quick  Guided setup for missing configs
  DDUXT:config-setup <name> Guided setup for one config
  DDUXT:config-audit        Audit template-backed configs
  DDUXT:licensing           Read-only licensing governance status and help
  DDUXT:set licensing <mode-or-rank>             Set licensing mode
  DDUXT:set licensing_governance.mode <mode>     Set canonical licensing key
  DDUXT:approval                    Show active preset and detailed rules
  DDUXT:approval-presets            Compare all available presets
  DDUXT:approval <preset-name>      Preview one preset
  DDUXT:set approval <preset-name>  Activate a preset
  DDUXT:configure approval          Create or replace a custom preset
  DDUXT:godmode <desc>      Skip optional within-phase prompts only  (all gates remain active)
  DDUXT:mode                Show current execution mode + source
  DDUXT:mode <0|1|2|3>      Set session execution mode
  DDUXT:resume              Resume in-progress work
  DDUXT:status              Show workflow state
  DDUXT:help                This reference

  Bootstrap: .github/DDUXT-CLI.md
──────────────────────────────────────────────────────────────────
```
