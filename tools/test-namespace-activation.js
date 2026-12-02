const assert = require("node:assert/strict");
const { execFileSync, spawnSync } = require("node:child_process");
const fs = require("node:fs");
const path = require("node:path");
const test = require("node:test");
const { isUxCommand, hookResult } = require("./hooks/tars-ux-hook");
const root = path.resolve(__dirname, "..");
const hook = path.join(__dirname, "hooks/tars-ux-hook.js");
const kiro = JSON.parse(fs.readFileSync(path.join(root,
  ".kiro/hooks/tars-ux-cli-trigger.json"), "utf8"));

for (const [input, expected] of [
  ["DDUXT", true], [" DDUXT:help", true], ["\nDDUXT feature example", true],
  ["DDUXT\tapproval", true], ["TARS", false], ["TARS:help", false],
  ["TARS-UX", false], ["TARS-UX:help", false], ["TARS feature", false],
  ["dduxt", false], ["DDUXTfoo", false], ["DDUXT-other", false],
  ["Review DDUXT", false], ["`DDUXT`", false], ["DDUXT/feature", false], ["", false]
]) {
  test(`only exact UX command prefix activates: ${JSON.stringify(input)}`, () => {
    assert.equal(isUxCommand(input), expected);
    assert.equal(new RegExp(kiro.hooks[0].matcher).test(input), expected);
    const result = JSON.parse(execFileSync(process.execPath, [hook, "prompt"], {
      cwd: root, input: JSON.stringify({ prompt: input }), encoding: "utf8"
    }));
    assert.equal(Boolean(result.systemMessage), expected);
    if (!expected) assert.deepEqual(result, {});
  });
}

test("session hook establishes exclusive ownership without activating another Core", () => {
  const result = hookResult("session", {});
  assert.equal(result.hookSpecificOutput.hookEventName, "SessionStart");
  assert.match(result.hookSpecificOutput.additionalContext, /Plain TARS belongs to another system/);
  assert.match(result.hookSpecificOutput.additionalContext, /Never merge Core instructions/);
});

test("malformed or unsupported hook input is an explicit diagnostic, not success", () => {
  for (const input of ["not-json", "[]", "null", '{"prompt":7}', "{}"]) {
    const result = spawnSync(process.execPath, [hook, "prompt"], { input, encoding: "utf8" });
    assert.equal(result.status, 1);
    assert.match(result.stderr, /TARS-UX hook failed/);
    assert.equal(result.stdout, "");
  }
  assert.throws(() => hookResult("unknown", {}), /Unsupported UX hook kind/);
});

test("all configured Local hook commands resolve to the executable UX script", () => {
  const config = JSON.parse(fs.readFileSync(path.join(root,
    ".github/hooks/tars-ux-trigger.json"), "utf8"));
  for (const [event, commands] of Object.entries(config.hooks)) {
    assert.equal(commands.length, 1);
    const [, script, kind] = commands[0].command.split(" ");
    assert.equal(script, "tools/hooks/tars-ux-hook.js");
    assert.ok(fs.existsSync(path.join(root, script)));
    assert.equal(kind, event === "SessionStart" ? "session" : "prompt");
  }
});

test("platform bootstrap sources share the same exclusive command boundary", () => {
  for (const file of ["AGENTS.md", ".github/copilot-instructions.md", ".github/TARS-UX-CLI.md",
    ".claude/CLAUDE.core.md", ".kiro/steering/tars-ux.md", ".kiro/steering/tars-ux-trigger.md",
    ".core/instructions/tars-activation.md"]) {
    const text = fs.readFileSync(path.join(root, file), "utf8");
    assert.ok(text.includes("^DDUXT(?=$|[\\s:])"), file);
    assert.doesNotMatch(text, /\^TARS-UX\(\?=/, file);
    assert.doesNotMatch(text, /contains `TARS-UX` as a trigger|contains `TARS-UX` anywhere/);
  }
});
