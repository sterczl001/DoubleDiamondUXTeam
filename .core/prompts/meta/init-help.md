# TARS-UX Help

When this prompt is loaded, display the following command reference exactly as formatted below. Do not add commentary before or after it.

```
TARS-UX | Command Reference                                  v6.3.3
──────────────────────────────────────────────────────────────────

IDEATION & PLANNING
  TARS-UX <description>       Full UX workflow           → init-feature.md
  TARS-UX brainstorm          Ideation session
  TARS-UX feature brief       Phase 0 Feature Brief      → create-feature-brief.md
  —                        Full Brief → Doc chain     → init-full-workflow.md
  TARS-UX <agent> <task>      Standalone single-agent task → standalone-tasks.md

LEARNING (STANDALONE)
  TARS-UX learning            Start TARS-UX Learning Coach mode           → .core/registry/learning-curriculum.md
  TARS-UX learning quick      10-minute quick-win learning loop          → learning-curriculum.md
  TARS-UX learning path       Continue personalized learning path        → learning-curriculum.md
  TARS-UX learning reset      Reset learning session context             → learning-curriculum.md

VALIDATION & REVIEW
  TARS-UX ux-data-analyst <question>            Analyze available quantitative UX evidence
  TARS-UX synthesize insights <inputs>          Synthesize collected research insights
  TARS-UX reverse engineer <scope>             Evidence-backed behavior and product reconstruction
  TARS-UX reverse engineering <scope>          Alias of reverse engineer command (company usage)
  TARS-UX reverse engineer architecture <scope> As-built architecture and design reconstruction
  TARS-UX reverse engineering architecture <scope> Alias of architecture reverse engineer command
  TARS-UX test plan           Risk-based usability test plan
  TARS-UX adversarial review  Completeness critique
  TARS-UX security review     Accessibility + safety review (Usability QA)
  TARS-UX readiness check     Pre-handoff gate check (UX Architect)
  —                        Usability QA validation    → init-validation.md

CLOSURE & MAINTENANCE
  TARS-UX document            Write documentation        → init-documentation-writer.md
  TARS-UX learn               Encode session learnings   → init-learn-and-update.md
  TARS-UX optimize            AI system review           → init-system-optimizer.md
  TARS-UX self repair         Integrity check + auto-repair  (Knowledge Maintainer)
  TARS-UX import external     Analyze external systems   (Knowledge Maintainer)
  TARS-UX config setup        Guided config setup (chat-native · CLI: setup-configs.ps1 -Interactive)
  TARS-UX config setup quick  Missing configs only       (chat-native · CLI: setup-configs.ps1 -Interactive -Quick)
  TARS-UX config setup <name> Single config setup        (chat-native · CLI: setup-configs.ps1 -Interactive -ConfigName <name>)
  TARS-UX config audit        Audit template configs     → tools/setup-configs.ps1 -Audit (both contexts)
  TARS-UX token usage         Estimate session cost      (token breakdown)

LICENSING GOVERNANCE
  TARS-UX licensing                              Read-only licensing governance status and help
  TARS-UX licensing help                         Levels, examples, obligations, and restrictions
  TARS-UX set licensing <0|1|2|3|4>              Set mode by command alias
  TARS-UX set licensing <named-mode>              Store one named mode
  TARS-UX set licensing_governance.mode <mode>    Set the canonical capability key

APPROVAL GOVERNANCE
  TARS-UX approval                    Show active preset and detailed rules
  TARS-UX approval presets            Compare all available presets
  TARS-UX approval <preset-name>      Preview one preset without activation
  TARS-UX set approval <preset-name>  Activate a preset
  TARS-UX configure approval          Create or replace a custom preset

MODIFIERS
  TARS-UX god mode <request>  Skip optional prompts only  (all gates remain active)

  TARS-UX humor               Show current humor level (0%|30%|60%|90%)
  TARS-UX humor <n>           Set session humor level (0|30|60|90)
  TARS-UX prompt lint         Show prompt linting mode (off|auto|on)
  TARS-UX prompt lint <mode>  Set prompt linting mode (off|auto|on)
  TARS-UX execution mode      Show current execution mode + source
  TARS-UX execution mode <n>  Set session mode (0|1|2|3)

──────────────────────────────────────────────────────────────────
Init prompts: .core/prompts/   ·   Docs: docs/
When in doubt: TARS-UX <describe your task>

CLI MODE (gh copilot / non-VS Code)
──────────────────────────────────────────────────────────────────
  TARS-UX:feature <desc>      New UX workflow
  TARS-UX:validation          Usability QA validation
  TARS-UX:ux-data-analyst <question> Quantitative UX evidence analysis
  TARS-UX:synthesize-insights <inputs> Research insight synthesis
  TARS-UX:security            Accessibility + safety review (Usability QA)
  TARS-UX:document            Write docs
  TARS-UX:reconstruct <scope> Evidence-backed experience reconstruction
  TARS-UX:learning            Start TARS-UX Learning Coach mode
  TARS-UX:learning-quick      10-minute quick-win learning loop
  TARS-UX:learning-path       Continue personalized learning path
  TARS-UX:learning-reset      Reset learning session context
  TARS-UX:repair              Self-repair integrity check
  TARS-UX:config-setup        Guided config setup
  TARS-UX:config-setup quick  Guided setup for missing configs
  TARS-UX:config-setup <name> Guided setup for one config
  TARS-UX:config-audit        Audit template-backed configs
  TARS-UX:licensing           Read-only licensing governance status and help
  TARS-UX:set licensing <mode-or-rank>             Set licensing mode
  TARS-UX:set licensing_governance.mode <mode>     Set canonical licensing key
  TARS-UX:approval                    Show active preset and detailed rules
  TARS-UX:approval-presets            Compare all available presets
  TARS-UX:approval <preset-name>      Preview one preset
  TARS-UX:set approval <preset-name>  Activate a preset
  TARS-UX:configure approval          Create or replace a custom preset
  TARS-UX:godmode <desc>      Skip optional within-phase prompts only  (all gates remain active)
  TARS-UX:mode                Show current execution mode + source
  TARS-UX:mode <0|1|2|3>      Set session execution mode
  TARS-UX:resume              Resume in-progress work
  TARS-UX:status              Show workflow state
  TARS-UX:help                This reference

  Bootstrap: .github/TARS-UX-CLI.md
──────────────────────────────────────────────────────────────────
```
