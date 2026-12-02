# TARS-UX Help

When this prompt is loaded, display the following command reference exactly as formatted below. Do not add commentary before or after it.

```
DDUX | Command Reference                                      v6.4.0
──────────────────────────────────────────────────────────────────

IDEATION & PLANNING
  DDUX <description>          Full UX workflow           → init-feature.md
  DDUX brainstorm             Ideation session
  DDUX feature brief          Phase 0 Feature Brief      → create-feature-brief.md
  —                        Full Brief → Doc chain     → init-full-workflow.md
  DDUX <agent> <task>         Standalone single-agent task → standalone-tasks.md

LEARNING (STANDALONE)
  DDUX learning               Start TARS-UX Learning Coach mode           → .core/registry/learning-curriculum.md
  DDUX learning quick         10-minute quick-win learning loop          → learning-curriculum.md
  DDUX learning path          Continue personalized learning path        → learning-curriculum.md
  DDUX learning reset         Reset learning session context             → learning-curriculum.md

VALIDATION & REVIEW
  DDUX ux-data-analyst <question>              Analyze available quantitative UX evidence
  DDUX synthesize insights <inputs>            Synthesize collected research insights
  DDUX reverse engineer <scope>                Evidence-backed behavior and product reconstruction
  DDUX reverse engineering <scope>             Alias of reverse engineer command (company usage)
  DDUX reverse engineer architecture <scope>  As-built architecture and design reconstruction
  DDUX reverse engineering architecture <scope> Alias of architecture reverse engineer command
  DDUX test plan              Risk-based usability test plan
  DDUX adversarial review     Completeness critique
  DDUX security review        Accessibility + safety review (Usability QA)
  DDUX readiness check        Pre-handoff gate check (UX Architect)
  —                        Usability QA validation    → init-validation.md

CLOSURE & MAINTENANCE
  DDUX document               Write documentation        → init-documentation-writer.md
  DDUX learn                  Encode session learnings   → init-learn-and-update.md
  DDUX optimize               AI system review           → init-system-optimizer.md
  DDUX self repair            Integrity check + auto-repair  (Knowledge Maintainer)
  DDUX import external        Analyze external systems   (Knowledge Maintainer)
  DDUX config setup           Guided config setup (chat-native · CLI: setup-configs.ps1 -Interactive)
  DDUX config setup quick     Missing configs only       (chat-native · CLI: setup-configs.ps1 -Interactive -Quick)
  DDUX config setup <name>    Single config setup        (chat-native · CLI: setup-configs.ps1 -Interactive -ConfigName <name>)
  DDUX config audit           Audit template configs     → tools/setup-configs.ps1 -Audit (both contexts)
  DDUX token usage            Estimate session cost      (token breakdown)

LICENSING GOVERNANCE
  DDUX licensing                              Read-only licensing governance status and help
  DDUX licensing help                         Levels, examples, obligations, and restrictions
  DDUX set licensing <0|1|2|3|4>              Set mode by command alias
  DDUX set licensing <named-mode>              Store one named mode
  DDUX set licensing_governance.mode <mode>    Set the canonical capability key

APPROVAL GOVERNANCE
  DDUX approval                    Show active preset and detailed rules
  DDUX approval presets            Compare all available presets
  DDUX approval <preset-name>      Preview one preset without activation
  DDUX set approval <preset-name>  Activate a preset
  DDUX configure approval          Create or replace a custom preset

MODIFIERS
  DDUX god mode <request>     Skip optional prompts only  (all gates remain active)

  DDUX humor                  Show current humor level (0%|30%|60%|90%)
  DDUX humor <n>              Set session humor level (0|30|60|90)
  DDUX prompt lint            Show prompt linting mode (off|auto|on)
  DDUX prompt lint <mode>     Set prompt linting mode (off|auto|on)
  DDUX execution mode         Show current execution mode + source
  DDUX execution mode <n>     Set session mode (0|1|2|3)

──────────────────────────────────────────────────────────────────
Init prompts: .core/prompts/   ·   Docs: docs/
When in doubt: DDUX <describe your task>

CLI MODE (gh copilot / non-VS Code)
──────────────────────────────────────────────────────────────────
  DDUX:feature <desc>      New UX workflow
  DDUX:validation          Usability QA validation
  DDUX:ux-data-analyst <question> Quantitative UX evidence analysis
  DDUX:synthesize-insights <inputs> Research insight synthesis
  DDUX:security            Accessibility + safety review (Usability QA)
  DDUX:document            Write docs
  DDUX:reconstruct <scope> Evidence-backed experience reconstruction
  DDUX:learning            Start TARS-UX Learning Coach mode
  DDUX:learning-quick      10-minute quick-win learning loop
  DDUX:learning-path       Continue personalized learning path
  DDUX:learning-reset      Reset learning session context
  DDUX:repair              Self-repair integrity check
  DDUX:config-setup        Guided config setup
  DDUX:config-setup quick  Guided setup for missing configs
  DDUX:config-setup <name> Guided setup for one config
  DDUX:config-audit        Audit template-backed configs
  DDUX:licensing           Read-only licensing governance status and help
  DDUX:set licensing <mode-or-rank>             Set licensing mode
  DDUX:set licensing_governance.mode <mode>     Set canonical licensing key
  DDUX:approval                    Show active preset and detailed rules
  DDUX:approval-presets            Compare all available presets
  DDUX:approval <preset-name>      Preview one preset
  DDUX:set approval <preset-name>  Activate a preset
  DDUX:configure approval          Create or replace a custom preset
  DDUX:godmode <desc>      Skip optional within-phase prompts only  (all gates remain active)
  DDUX:mode                Show current execution mode + source
  DDUX:mode <0|1|2|3>      Set session execution mode
  DDUX:resume              Resume in-progress work
  DDUX:status              Show workflow state
  DDUX:help                This reference

  Bootstrap: .github/TARS-UX-CLI.md
──────────────────────────────────────────────────────────────────
```
