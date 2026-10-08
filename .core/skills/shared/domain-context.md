# Shared: Domain Context Loading Protocol

## Steps

0. **Check Session Context Cache** — Before reading any file, scan the visible conversation history for a `<!-- TARS-UX-SESSION-CONTEXT` block emitted by a prior agent this session. If found, extract `domain`, `effective-glossary-root`, and `docs-mode` from it and skip Steps 1–3 entirely — proceed directly to Step 4 using the cached values. This prevents redundant file reads when the same domain context has already been resolved earlier in the workflow.

   > **Emit on first load:** When this skill runs for the first time in a session (no cache block found), output the following block at the start of your response so subsequent agents can skip Steps 1–3:
   > ```
   > <!-- TARS-UX-SESSION-CONTEXT
   > domain: <key or none>
   > effective-glossary-root: <resolved path or n/a>
   > docs-mode: <centralized or distributed>
   > -->
   > ```

1. **Read `domain-config.md`** — Read `.core/configs/domain-config.md`.
   - If the file does not exist locally: default to `domain: none` and proceed without domain vocabulary enforcement.

1B. **Resolve effective glossary root** — On first invocation in session (cache result for subsequent calls):

   1. Read `source:` from `domain-config.md` (same file as Step 1).
      - If field missing, `source: local`, or `source` has an unknown value → `effective-glossary-root = .core/instructions/domain-glossary` *(local convention, fully backward compatible)*. Skip remaining sub-steps. Continue to Step 2.
      - If `source: external` → continue below.

   2. If `source: external`:
      - Validate `glossary-path` is present. If missing → warn: *"`domain-config.md` has `source: external` but no `glossary-path` is set. Falling back to local mode."* → `effective-glossary-root = .core/instructions/domain-glossary`. Continue to Step 2.
      - Detect `glossary-path` type:
        - **Remote Git URL** (starts with `https://`, `http://`, `git@`, `git://`) → see **3A** below.
        - **Local path** (anything else) → see **3B** below.

   **3A — Remote Git URL resolution:**

   1. Read `cache-path` from `domain-config.md` (default: `.github/domain-cache`).
   2. Check if `<cache-path>` exists as a directory **and** contains a `.github/` subfolder (indicating a valid TARS-UX-convention repo clone).
      - **Cache exists and is valid:**
        - Announce: *"Using cached external domain glossary at `<cache-path>` (last updated: run `$ git -C <cache-path> log -1 --format=%ci HEAD` to check — run `$ git -C <cache-path> pull` to refresh)."*
        - `effective-glossary-root = <cache-path>/.core/instructions/domain-glossary`
        - Continue to Step 2.
      - **Cache does not exist (or exists but contains no `.github/` folder — empty or invalid):**
        - Read `branch` from `domain-config.md` (default: not set).
        - Emit the following instruction and fall back:
          ```
          ⚠ External domain glossary not found.
          To set up, run:
            $ git clone --depth 1 <glossary-path> <cache-path>
          (Add --branch <branch-name> if you need a specific branch.)
          Then restart your TARS-UX session. Proceeding in general-purpose mode (domain: none) for this session.
          ```
          If `branch:` is configured, the emitted command is:
          ```
            $ git clone --depth 1 --branch <branch> <glossary-path> <cache-path>
          ```
        - Set `domain = none`. Skip Steps 2–4.

   **3B — Local filesystem path resolution:**

   1. Resolve path:
      - Absolute path → use as-is.
      - Relative path (starts with `..` or `.`) → resolve relative to TARS-UX repo root.
   2. Check if resolved path exists as a directory.
      - **Exists:** `effective-glossary-root = <resolved-path>`. Announce: *"External domain glossary source: `<resolved-path>`."* Continue to Step 2.
      - **Does not exist:** Warn: *"External glossary path `<resolved-path>` not found. Verify `glossary-path` in `domain-config.md`. Proceeding in general-purpose mode."* → Set `domain = none`. Skip Steps 2–4.

2. **Check the glossary folder** — If `domain: <key>` is set (any value other than `none`):
   - Verify that `<effective-glossary-root>/<key>/` exists locally.
   - If the folder does not exist: warn the user — *"Domain `<key>` is active in `domain-config.md` but no local glossary folder was found at `<effective-glossary-root>/<key>/`. Obtain the glossary from your team's private channel and place it there. Proceeding in general-purpose mode until the glossary is available."* Then treat as `domain: none`.

3. **Load domain knowledge** — If domain is active and glossary folder exists:
   - Apply domain vocabulary from `<effective-glossary-root>/<key>/`
   - Load safety-critical surfaces from `<effective-glossary-root>/<key>/safety.md`

3A. **Apply selected project enrichment** — If a prior `repository-context` and `project-intelligence` packet exists for a selected registered project:
   - Treat `.tars-ux/instructions/domain.md` as project-local terminology enrichment only.
   - Treat `.tars-ux/instructions/safety.md` as additional project-local safety constraints only.
   - Do not let project-local domain or safety notes override `.core/configs/domain-config.md`, platform safety, TARS-UX Core safety, or active domain safety rules.
   - Preserve project ID/source path provenance when using project-local terminology or safety notes.

4. **Apply agent-specific behavior** — Follow the agent-specific domain rules defined in the calling agent's `## Domain Context` section.

---

## CLI Mode Considerations

When operating in CLI mode (detected per `copilot-instructions.md` § CLI Mode):

- **File reading may be limited.** If the agent cannot read `domain-config.md` (tool unavailable), ask the user: *"What domain is active? (or 'none')"*. Use the response to determine behavior.
- **Glossary loading may exceed context budget.** In CLI mode, load only the top-level glossary index (`domain-glossary/<key>/index.md`) and `safety.md`. Do not load every sub-file unless the task specifically requires detailed domain knowledge.
- **Vocabulary enforcement still applies.** Even with reduced glossary loading, domain-correct naming in outputs remains mandatory when a domain is active.
