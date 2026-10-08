# TARS Help

When this prompt is loaded, display the following command reference exactly as formatted below. Do not add commentary before or after it.

```
TARS | Command Reference                                  v4.3.1
──────────────────────────────────────────────────────────────────

IDEATION & PLANNING
  TARS <description>       Full UX workflow           → init-feature.md
  TARS brainstorm          Ideation session
  —                        Business case & brief      → init-product-owner.md
  —                        Full PO → Doc chain        → init-full-workflow.md

LEARNING (STANDALONE)
  TARS learning            Start Learning Agent coaching mode         → .core/registry/learning-curriculum.md
  TARS learning quick      10-minute quick-win learning loop          → learning-curriculum.md
  TARS learning path       Continue personalized learning path        → learning-curriculum.md
  TARS learning reset      Reset learning session context             → learning-curriculum.md

VALIDATION & REVIEW
  TARS ux-data-analyst <question>            Analyze available quantitative UX evidence
  TARS reverse engineer <scope>             Evidence-backed behavior and product reconstruction
  TARS reverse engineering <scope>          Alias of reverse engineer command (company usage)
  TARS reverse engineer architecture <scope> As-built architecture and design reconstruction
  TARS reverse engineering architecture <scope> Alias of architecture reverse engineer command
  TARS test plan           Risk-based usability test plan
  TARS adversarial review  Completeness critique
  TARS security review     Accessibility + safety review (Usability QA)
  TARS readiness check     Pre-handoff gate check (UX Architect)
  —                        Usability QA validation    → init-validation.md

CLOSURE & MAINTENANCE
  TARS document            Write documentation        → init-documentation-writer.md
  TARS learn               Encode session learnings   → init-learn-and-update.md
  TARS optimize            AI system review           → init-system-optimizer.md
  TARS self repair         Integrity check + auto-repair  (Maintainer)
  TARS import external     Analyze external systems   (Maintainer)
  TARS config setup        Guided config setup (chat-native · CLI: setup-configs.ps1 -Interactive)
  TARS config setup quick  Missing configs only       (chat-native · CLI: setup-configs.ps1 -Interactive -Quick)
  TARS config setup <name> Single config setup        (chat-native · CLI: setup-configs.ps1 -Interactive -ConfigName <name>)
  TARS config audit        Audit template configs     → tools/setup-configs.ps1 -Audit (both contexts)
  TARS token usage         Estimate session cost      (token breakdown)

LICENSING GOVERNANCE
  TARS licensing                              Read-only licensing governance status and help
  TARS licensing help                         Levels, examples, obligations, and restrictions
  TARS set licensing <0|1|2|3|4>              Set mode by command alias
  TARS set licensing <named-mode>              Store one named mode
  TARS set licensing_governance.mode <mode>    Set the canonical capability key

APPROVAL GOVERNANCE
  TARS approval                    Show active preset and detailed rules
  TARS approval presets            Compare all available presets
  TARS approval <preset-name>      Preview one preset without activation
  TARS set approval <preset-name>  Activate a preset
  TARS configure approval          Create or replace a custom preset

MODIFIERS
  TARS god mode <request>  Skip optional prompts only  (all gates remain active)         
  TARS humor               Show current humor level (0%|30%|60%|90%)
  TARS humor <n>           Set session humor level (0|30|60|90)
  TARS prompt lint         Show prompt linting mode (off|auto|on)
  TARS prompt lint <mode>  Set prompt linting mode (off|auto|on)
  TARS execution mode      Show current execution mode + source
  TARS execution mode <n>  Set session mode (0|1|2|3)

──────────────────────────────────────────────────────────────────
Init prompts: .core/prompts/   ·   Docs: docs/
When in doubt: TARS <describe your task>

CLI MODE (gh copilot / non-VS Code)
──────────────────────────────────────────────────────────────────
  TARS:feature <desc>      New UX workflow
  TARS:validation          Usability QA validation
  TARS:ux-data-analyst <question> Quantitative UX evidence analysis
  TARS:security            Accessibility + safety review (Usability QA)
  TARS:document            Write docs
  TARS:reconstruct <scope> Evidence-backed experience reconstruction
  TARS:learning            Start Learning Agent coaching mode
  TARS:learning-quick      10-minute quick-win learning loop
  TARS:learning-path       Continue personalized learning path
  TARS:learning-reset      Reset learning session context
  TARS:repair              Self-repair integrity check
  TARS:config-setup        Guided config setup
  TARS:config-setup quick  Guided setup for missing configs
  TARS:config-setup <name> Guided setup for one config
  TARS:config-audit        Audit template-backed configs
  TARS:licensing           Read-only licensing governance status and help
  TARS:set licensing <mode-or-rank>             Set licensing mode
  TARS:set licensing_governance.mode <mode>     Set canonical licensing key
  TARS:approval                    Show active preset and detailed rules
  TARS:approval-presets            Compare all available presets
  TARS:approval <preset-name>      Preview one preset
  TARS:set approval <preset-name>  Activate a preset
  TARS:configure approval          Create or replace a custom preset
  TARS:godmode <desc>      Skip optional within-phase prompts only  (all gates remain active)
  TARS:mode                Show current execution mode + source
  TARS:mode <0|1|2|3>      Set session execution mode
  TARS:resume              Resume in-progress work
  TARS:status              Show workflow state
  TARS:help                This reference

  Bootstrap: .github/TARS-CLI.md
──────────────────────────────────────────────────────────────────
```
