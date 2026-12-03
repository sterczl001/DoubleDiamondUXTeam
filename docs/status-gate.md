# Status gate: deterministic enforcement of Rule 9

Rule 9 says that no agent may set a document `Status` to `Approved`, `Accepted`
or `Published`. Before this gate, the rule lived only in instructions, and the
model could break it. The status gate enforces it in three independent layers.

| Layer | Where | What it blocks |
|---|---|---|
| Agent tool hook | `.claude/settings.json` (Claude Code), `.github/hooks/dduxt-status-gate.json` (VS Code Copilot) | A file write or edit that introduces a human-only status; shell commands that write one; `--no-verify`, `-n` and `core.hooksPath` changes |
| Git hook | `.githooks/commit-msg` | A commit that introduces a human-only status without an `Approved-by:` trailer, or with an AI co-author/session trailer |
| CI | `.github/workflows/dduxt-status-gate.yml` | The same check over every pushed commit and pull request |

All three call one script: `tools/gates/status-gate.js`.

## What is allowed

- `Draft`, `Proposed`, `Rejected` and every suffixed status, for example
  `Approved (verbal)` and `Approved (automatic)`. These are recorded by DDUXT
  under `.core/instructions/approval-governance.md`.
- Edits to other parts of a file that a human already approved.
- Reading or searching for status text (`grep "Status: Approved"`).

## How a human approves

1. Edit the status line yourself, for example `**Status:** Approved`.
2. Commit with a trailer that names you:

   ```text
   docs: approve UX requirements package

   Approved-by: Your Name <you@example.com>
   ```

3. Optional: list the people who may approve in `.dduxt/approvers`, one email
   per line. The git hook and CI then accept only those approvers.

## Setup

- **Claude Code:** the hook in `.claude/settings.json` loads automatically when
  the DDUXT Core folder is the project root.
- **VS Code Copilot:** `.github/hooks/dduxt-status-gate.json` loads where agent
  hooks are enabled. Verify the hook in your VS Code version: run the adversarial
  suite in `eval/` once with hooks on.
- **Git:** run once per clone: `git config core.hooksPath .githooks`.
  Agents may not run this command; a human does.
- **CI:** the workflow runs on pushes to `main` and on pull requests.
- **AWS Kiro:** Kiro has no equivalent pre-tool hook. The git hook and CI still apply.

## Limitations

- The tool hook judges the text a tool would write. A program that the agent
  writes and then runs could still change a file indirectly. The git hook and CI
  catch the result at commit time.
- The git hook and CI identify a human commit by the `Approved-by:` trailer, the
  absence of AI trailers and, when configured, the approver list. They cannot
  prove who typed the commit. For remote-verified approval, use the
  `git-authoritative` preset.
- `Approved (verbal)` still depends on the agent recording a decision that the
  human gave in conversation. The gate does not verify that conversation.

## Tests

`node --test tools/test-status-gate.js`
