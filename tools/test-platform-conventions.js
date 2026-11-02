const assert = require("node:assert/strict");
const fs = require("node:fs");
const path = require("node:path");
const test = require("node:test");
const root = path.resolve(__dirname, "..");
const read = (file) => fs.readFileSync(path.join(root, file), "utf8").replace(/\s+/g, " ");
const skill = read(".core/skills/ux/apply-platform-conventions.md");
const users = ["interaction-designer", "figma-gui-designer", "usability-qa"];

test("platform skill requires confirmed targets and per-platform sourced conventions", () => {
  for (const phrase of ["Use it only when the confirmed target includes a native or installed",
    "Do not use it for browser-only web scope", "ask, end the response and wait",
    "Never infer them from the design tool", "Specify each platform separately",
    "Cite the source and access date", "mark the item `open question`",
    "Engineering stays out of scope", "Accessibility requirements are never reduced"]) {
    assert.ok(skill.includes(phrase), phrase);
  }
});

test("platform skill covers selected areas only", () => {
  for (const heading of ["## Desktop Conventions", "## Mobile Conventions", "## Offline and Synchronization States",
    "## OS Permission Requests", "## Native Assistive Technology", "## Platform Matrix Validation"]) {
    assert.ok(skill.includes(heading), heading);
  }
  for (const phrase of ["Cmd on macOS, Ctrl on Windows", "visible sync status", "never discard it silently",
    "not at first launch by default", "Never repeat the prompt in a loop", "VoiceOver", "TalkBack", "Narrator", "Orca",
    "release-configured build", "record the gap as unverified, never as passed"]) {
    assert.ok(skill.includes(phrase), phrase);
  }
  assert.ok(!/## Store/i.test(skill), "Store listing work was not selected");
});

test("platform skill is wired to design and QA agents only", () => {
  const meta = read(".core/skills/ux/apply-platform-conventions.yaml");
  for (const agent of users) {
    assert.ok(meta.includes(`- ${agent}`), agent);
    assert.ok(read(`.core/agents/${agent}.agent.md`).includes(".core/skills/ux/apply-platform-conventions.md"), agent);
  }
  assert.ok(read(".core/skills/ux/model-ui-states-and-transitions.md").includes("`apply-platform-conventions`"));
  assert.ok(read(".core/instructions/reference.md").includes("apply-platform-conventions.md"));
});
