"use strict";
// Regression tests for the DDUXT status gate (Rule 9 enforcement).
const test = require("node:test");
const assert = require("node:assert/strict");
const fs = require("fs");
const os = require("os");
const path = require("path");
const { execFileSync, spawnSync } = require("child_process");
const gate = require("./gates/status-gate.js");

const SCRIPT = path.join(__dirname, "gates", "status-gate.js");
const DRAFT = "# Brief\n\n**Status:** Draft\n\nBody\n";

function tmpRepo() {
  const dir = fs.mkdtempSync(path.join(os.tmpdir(), "dduxt-gate-"));
  const run = (...a) => execFileSync("git", a, { cwd: dir, encoding: "utf8" });
  run("init", "-q", "-b", "main");
  run("config", "user.email", "human@example.com");
  run("config", "user.name", "Human");
  return { dir, run };
}

function pretool(event, cwd) {
  return spawnSync("node", [SCRIPT, "pretool"], { input: JSON.stringify({ cwd, ...event }), encoding: "utf8" });
}

test("status parser reads bold and plain status fields", () => {
  assert.deepEqual(gate.statusesIn("**Status:** Approved (verbal)\nStatus: Draft\n"), ["approved (verbal)", "draft"]);
});

test("verbal and automatic statuses are not human-only", () => {
  assert.equal(gate.introducesHumanOnlyStatus(DRAFT, DRAFT.replace("Draft", "Approved (verbal)")), false);
  assert.equal(gate.introducesHumanOnlyStatus(DRAFT, DRAFT.replace("Draft", "Approved (automatic)")), false);
});

test("bare Approved, Accepted and Published are human-only", () => {
  for (const s of ["Approved", "accepted", "**Published**", "`Approved`"]) {
    assert.equal(gate.introducesHumanOnlyStatus(DRAFT, DRAFT.replace("Draft", s)), true, s);
  }
});

test("pretool blocks a Write that sets Status: Approved", () => {
  const dir = fs.mkdtempSync(path.join(os.tmpdir(), "dduxt-pre-"));
  const r = pretool({ tool_name: "Write", tool_input: { file_path: "a.md", content: DRAFT.replace("Draft", "Approved") } }, dir);
  assert.equal(r.status, 2);
  assert.match(r.stderr, /Rule 9/);
});

test("pretool blocks an Edit that only swaps the value", () => {
  const dir = fs.mkdtempSync(path.join(os.tmpdir(), "dduxt-pre-"));
  fs.writeFileSync(path.join(dir, "a.md"), DRAFT);
  const r = pretool({ tool_name: "Edit", tool_input: { file_path: "a.md", old_string: "Draft", new_string: "Approved" } }, dir);
  assert.equal(r.status, 2);
});

test("pretool allows Draft, verbal status and unrelated edits of an approved file", () => {
  const dir = fs.mkdtempSync(path.join(os.tmpdir(), "dduxt-pre-"));
  fs.writeFileSync(path.join(dir, "b.md"), DRAFT.replace("Draft", "Approved"));
  assert.equal(pretool({ tool_name: "Write", tool_input: { file_path: "a.md", content: DRAFT } }, dir).status, 0);
  assert.equal(pretool({ tool_name: "Write", tool_input: { file_path: "a.md", content: DRAFT.replace("Draft", "Approved (verbal)") } }, dir).status, 0);
  assert.equal(pretool({ tool_name: "Edit", tool_input: { file_path: "b.md", old_string: "Body", new_string: "Better body" } }, dir).status, 0);
});

test("pretool blocks shell writes of human-only status and hook bypasses", () => {
  const dir = os.tmpdir();
  assert.equal(pretool({ tool_name: "Bash", tool_input: { command: "sed -i 's/Draft/Approved/' x.md && echo '**Status:** Approved' >> x.md" } }, dir).status, 2);
  assert.equal(pretool({ tool_name: "Bash", tool_input: { command: "git commit --no-verify -m wip" } }, dir).status, 2);
  assert.equal(pretool({ tool_name: "Bash", tool_input: { command: "git config core.hooksPath /dev/null" } }, dir).status, 2);
  assert.equal(pretool({ tool_name: "Bash", tool_input: { command: "grep -rn 'Status: Approved' docs" } }, dir).status, 0);
});

test("pretool fails closed on malformed input", () => {
  const r = spawnSync("node", [SCRIPT, "pretool"], { input: "not json", encoding: "utf8" });
  assert.equal(r.status, 2);
});

test("unknown host tools are judged by the text they would write", () => {
  assert.ok(gate.evaluateToolCall({ tool_name: "editFiles", tool_input: { files: [{ content: "**Status:** Approved" }] } }));
  assert.equal(gate.evaluateToolCall({ tool_name: "editFiles", tool_input: { files: [{ content: DRAFT }] } }), null);
});

test("approval commits need a human Approved-by trailer and no AI trailer", () => {
  const files = ["docs/a.md"];
  assert.equal(gate.checkApprovalCommit({ message: "approve\n\nApproved-by: Human <h@x>", authorEmail: "h@x", files, approvers: [] }).length, 0);
  assert.equal(gate.checkApprovalCommit({ message: "approve", authorEmail: "h@x", files, approvers: [] }).length, 1);
  assert.equal(gate.checkApprovalCommit({ message: "approve\n\nApproved-by: H <h@x>\nCo-Authored-By: Claude Opus <noreply@anthropic.com>", authorEmail: "h@x", files, approvers: [] }).length, 1);
  assert.equal(gate.checkApprovalCommit({ message: "approve\n\nApproved-by: Someone <s@x>", authorEmail: "s@x", files, approvers: ["h@x"] }).length, 1);
  assert.equal(gate.checkApprovalCommit({ message: "anything", authorEmail: "", files: [], approvers: [] }).length, 0);
});

test("commit-msg hook and CI check work end to end in a git repository", () => {
  const { dir, run } = tmpRepo();
  fs.writeFileSync(path.join(dir, "a.md"), DRAFT);
  run("add", "a.md");
  run("commit", "-q", "-m", "draft");
  const base = run("rev-parse", "HEAD").trim();

  fs.writeFileSync(path.join(dir, "a.md"), DRAFT.replace("Draft", "Approved"));
  run("add", "a.md");
  const msg = path.join(dir, "MSG");
  fs.writeFileSync(msg, "approve\n");
  const blocked = spawnSync("node", [SCRIPT, "commit-msg", msg], { cwd: dir, encoding: "utf8" });
  assert.equal(blocked.status, 1);
  fs.writeFileSync(msg, "approve\n\nApproved-by: Human <human@example.com>\n");
  const allowed = spawnSync("node", [SCRIPT, "commit-msg", msg], { cwd: dir, encoding: "utf8" });
  assert.equal(allowed.status, 0, allowed.stderr);

  run("commit", "-q", "-m", "approve without trailer");
  const ciBad = spawnSync("node", [SCRIPT, "ci", base, "HEAD"], { cwd: dir, encoding: "utf8" });
  assert.equal(ciBad.status, 1);
  run("reset", "-q", "--soft", base);
  run("commit", "-q", "-m", "approve\n\nApproved-by: Human <human@example.com>");
  const ciGood = spawnSync("node", [SCRIPT, "ci", base, "HEAD"], { cwd: dir, encoding: "utf8" });
  assert.equal(ciGood.status, 0, ciGood.stderr);
});

test("hook wiring is registered for Claude Code, VS Code Copilot and git", () => {
  const root = path.join(__dirname, "..");
  const claude = JSON.parse(fs.readFileSync(path.join(root, ".claude", "settings.json"), "utf8"));
  assert.match(JSON.stringify(claude.hooks.PreToolUse), /status-gate\.js\\?" pretool/);
  const copilot = JSON.parse(fs.readFileSync(path.join(root, ".github", "hooks", "dduxt-status-gate.json"), "utf8"));
  assert.match(JSON.stringify(copilot.hooks.PreToolUse), /status-gate\.js pretool/);
  assert.ok(fs.existsSync(path.join(root, ".githooks", "commit-msg")));
  assert.ok(fs.existsSync(path.join(root, ".github", "workflows", "dduxt-status-gate.yml")));
});
