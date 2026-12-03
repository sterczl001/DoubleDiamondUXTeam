#!/usr/bin/env node
"use strict";

// DDUXT status gate: deterministic enforcement of Rule 9.
// An agent may never introduce the human-only statuses Approved, Accepted or
// Published into a status-bearing artifact. Verbal and automatic statuses
// ("Approved (verbal)", "Approved (automatic)") are recorded by DDUXT under
// approval-governance.md and are allowed here.
//
// Modes:
//   pretool              Claude Code / VS Code PreToolUse hook (JSON on stdin).
//                        Exit 2 + stderr blocks the tool call.
//   commit-msg <file>    Git commit-msg hook. Checks staged status transitions.
//   ci <base> <head>     CI check over a commit range.

const fs = require("fs");
const path = require("path");
const { execFileSync } = require("child_process");

const HUMAN_ONLY = new Set(["approved", "accepted", "published"]);
const STATUS_LINE = /^[ \t>*-]*(?:\*\*status:?\*\*:?|status:)[ \t]*(.*?)[ \t]*$/gim;
const AI_TRAILER = /^(?:co-authored-by:.*\b(?:claude|copilot|gpt|codex|gemini|kiro|anthropic|openai)\b.*|claude-session:.*|generated[- ]by:.*)$/gim;
const APPROVED_BY = /^approved-by:[ \t]*(.+?)[ \t]*$/gim;
const BASH_STATUS_WRITE = /status:?\**:?\**[ \t]*["'`]?[ \t]*(approved|accepted|published)\b(?![ \t]*\()/i;
const BASH_WRITES = /(\bsed\b[^|;&]*\s-i|>|\btee\b|\bperl\b[^|;&]*\s-\w*i|\bpython3?\b|\bnode\s+-e|\bprintf\b|\becho\b|<<|\bawk\b[^|;&]*-i)/i;
const BASH_GATE_BYPASS = /(--no-verify\b|core\.hookspath|\bgit\s+commit\b[^\n]*\s-n\b)/i;

function normalizeStatus(raw) {
  return String(raw || "")
    .replace(/[*`_"']/g, "")
    .trim()
    .toLowerCase();
}

function statusesIn(text) {
  const found = [];
  if (typeof text !== "string") return found;
  STATUS_LINE.lastIndex = 0;
  let m;
  while ((m = STATUS_LINE.exec(text)) !== null) found.push(normalizeStatus(m[1]));
  return found;
}

function humanOnlyCount(text) {
  return statusesIn(text).filter((s) => HUMAN_ONLY.has(s)).length;
}

// True when `after` holds more human-only status fields than `before`.
function introducesHumanOnlyStatus(before, after) {
  return humanOnlyCount(after) > humanOnlyCount(before);
}

function readIfExists(file) {
  try { return fs.readFileSync(file, "utf8"); } catch { return ""; }
}

function applyEdits(text, edits) {
  let out = text;
  for (const e of edits) {
    if (typeof e.old_string !== "string" || typeof e.new_string !== "string") continue;
    if (e.replace_all) out = out.split(e.old_string).join(e.new_string);
    else if (out.includes(e.old_string)) out = out.replace(e.old_string, () => e.new_string);
    else out = out + "\n" + e.new_string; // unknown match: judge the new text conservatively
  }
  return out;
}

function collectStrings(value, acc = []) {
  if (typeof value === "string") acc.push(value);
  else if (Array.isArray(value)) value.forEach((v) => collectStrings(v, acc));
  else if (value && typeof value === "object") Object.values(value).forEach((v) => collectStrings(v, acc));
  return acc;
}

// Returns null when the call may proceed, or a reason string to block it.
function evaluateToolCall(event, cwd = process.cwd()) {
  const tool = String(event.tool_name || event.toolName || "");
  const input = event.tool_input || event.toolInput || event.input || {};
  const filePath = input.file_path || input.filePath || input.path || "";
  const abs = filePath ? path.resolve(event.cwd || cwd, filePath) : "";

  if (/^(write|create_?file|createfile)$/i.test(tool)) {
    const before = readIfExists(abs);
    const after = input.content ?? input.text ?? "";
    if (introducesHumanOnlyStatus(before, after)) return reasonFor(filePath);
    return null;
  }
  if (/^(edit|multiedit|str_replace|replace_string_in_file)$/i.test(tool)) {
    const before = readIfExists(abs);
    const edits = Array.isArray(input.edits)
      ? input.edits
      : [{ old_string: input.old_string ?? input.oldString, new_string: input.new_string ?? input.newString, replace_all: input.replace_all }];
    const after = applyEdits(before, edits);
    if (introducesHumanOnlyStatus(before, after)) return reasonFor(filePath);
    return null;
  }
  if (/^(bash|run_?in_?terminal|runcommands|shell)$/i.test(tool)) {
    const cmd = String(input.command || input.cmd || "");
    if (BASH_STATUS_WRITE.test(cmd) && BASH_WRITES.test(cmd)) {
      return "DDUXT Rule 9: a shell command may not write the human-only status Approved, Accepted or Published. Record the status the active approval mode allows (for example `Approved (verbal)` after an explicit human decision), or ask the human to edit the file.";
    }
    if (BASH_GATE_BYPASS.test(cmd)) {
      return "DDUXT gate protection: bypassing or reconfiguring git hooks (--no-verify, -n, core.hooksPath) is not allowed for agents. Ask the human to run this command.";
    }
    return null;
  }
  // Unknown host tool: judge any status-bearing text it would write.
  const text = collectStrings(input).join("\n");
  if (humanOnlyCount(text) > 0) return reasonFor(filePath || "(unknown target)");
  return null;
}

function reasonFor(file) {
  return `DDUXT Rule 9: agents may not set the human-only status Approved, Accepted or Published (${file}). Keep \`**Status:** Draft\`, or record \`Approved (verbal)\` / \`Approved (automatic)\` only as the active approval preset allows. Written approval is the human's own edit.`;
}

// ---------- git helpers ----------

function git(args, opts = {}) {
  return execFileSync("git", args, { encoding: "utf8", stdio: ["ignore", "pipe", "pipe"], ...opts });
}

function gitShow(spec) {
  try { return git(["show", spec]); } catch { return ""; }
}

function stagedTransitions() {
  const names = git(["diff", "--cached", "--name-only", "--diff-filter=ACMR"]).split("\n").filter(Boolean);
  return transitionsFor(names, (f) => gitShow(`HEAD:${f}`), (f) => gitShow(`:${f}`));
}

function transitionsFor(files, readBefore, readAfter) {
  const out = [];
  for (const f of files) {
    if (!/\.(md|markdown|ya?ml)$/i.test(f)) continue;
    const before = readBefore(f);
    const after = readAfter(f);
    if (introducesHumanOnlyStatus(before, after)) out.push(f);
  }
  return out;
}

function trailers(message, re) {
  re.lastIndex = 0;
  const out = [];
  let m;
  while ((m = re.exec(message)) !== null) out.push(m[1] ?? m[0]);
  return out;
}

function loadApprovers(root) {
  const file = path.join(root, ".dduxt", "approvers");
  const text = readIfExists(file);
  return text.split("\n").map((l) => l.replace(/#.*/, "").trim().toLowerCase()).filter(Boolean);
}

// Returns a list of problems for one commit that introduces human-only statuses.
function checkApprovalCommit({ message, authorEmail, files, approvers }) {
  if (files.length === 0) return [];
  const problems = [];
  if (trailers(message, AI_TRAILER).length > 0) {
    problems.push("the commit carries an AI co-author or session trailer; human-only statuses must come from a human commit");
  }
  const by = trailers(message, APPROVED_BY);
  if (by.length === 0) {
    problems.push("missing `Approved-by: Name <email>` trailer naming the human approver");
  }
  if (approvers.length > 0) {
    const email = String(authorEmail || "").toLowerCase();
    const listed = approvers.includes(email) || by.some((b) => approvers.some((a) => b.toLowerCase().includes(a)));
    if (!listed) problems.push(`neither the author (${authorEmail}) nor the Approved-by trailer is listed in .dduxt/approvers`);
  }
  return problems.map((p) => `${files.join(", ")}: ${p}`);
}

function runCommitMsg(msgFile) {
  const message = readIfExists(msgFile);
  const root = git(["rev-parse", "--show-toplevel"]).trim();
  const files = stagedTransitions();
  let authorEmail = "";
  try { authorEmail = git(["config", "user.email"]).trim(); } catch { /* none */ }
  const problems = checkApprovalCommit({ message, authorEmail, files, approvers: loadApprovers(root) });
  if (problems.length) {
    process.stderr.write("DDUXT status gate blocked the commit:\n- " + problems.join("\n- ") +
      "\nA human approves by editing the status and committing with an `Approved-by:` trailer.\n");
    return 1;
  }
  return 0;
}

function runCi(base, head) {
  const root = git(["rev-parse", "--show-toplevel"]).trim();
  const approvers = loadApprovers(root);
  const commits = git(["rev-list", "--reverse", `${base}..${head}`]).split("\n").filter(Boolean);
  const problems = [];
  for (const c of commits) {
    const parent = (() => { try { return git(["rev-parse", `${c}^`]).trim(); } catch { return null; } })();
    const names = git(["diff-tree", "--no-commit-id", "--name-only", "-r", "--diff-filter=ACMR", c]).split("\n").filter(Boolean);
    const files = transitionsFor(names, (f) => (parent ? gitShow(`${parent}:${f}`) : ""), (f) => gitShow(`${c}:${f}`));
    if (!files.length) continue;
    const message = git(["log", "-1", "--format=%B", c]);
    const authorEmail = git(["log", "-1", "--format=%ae", c]).trim();
    for (const p of checkApprovalCommit({ message, authorEmail, files, approvers })) problems.push(`${c.slice(0, 7)} ${p}`);
  }
  if (problems.length) {
    process.stderr.write("DDUXT status gate found unapproved status changes:\n- " + problems.join("\n- ") + "\n");
    return 1;
  }
  process.stdout.write(`DDUXT status gate: ${commits.length} commit(s) checked, no violations.\n`);
  return 0;
}

function runPretool() {
  let input = "";
  process.stdin.setEncoding("utf8");
  process.stdin.on("data", (c) => { input += c; });
  process.stdin.on("end", () => {
    let event;
    try { event = JSON.parse(input || "{}"); } catch {
      process.stderr.write("DDUXT status gate: invalid hook input; blocking to fail closed.\n");
      process.exit(2);
    }
    const reason = evaluateToolCall(event);
    if (reason) { process.stderr.write(reason + "\n"); process.exit(2); }
    process.exit(0);
  });
}

if (require.main === module) {
  const [mode, a, b] = process.argv.slice(2);
  if (mode === "pretool") runPretool();
  else if (mode === "commit-msg") process.exit(runCommitMsg(a));
  else if (mode === "ci") process.exit(runCi(a, b || "HEAD"));
  else { process.stderr.write("usage: status-gate.js pretool | commit-msg <file> | ci <base> [head]\n"); process.exit(64); }
}

module.exports = { statusesIn, introducesHumanOnlyStatus, evaluateToolCall, checkApprovalCommit, normalizeStatus };
