const assert = require("node:assert/strict");
const fs = require("node:fs");
const path = require("node:path");
const test = require("node:test");

const root = path.resolve(__dirname, "..");
const read = (file) => fs.readFileSync(path.join(root, file), "utf8");
const skill = read(".core/skills/ux/annotate-figma-accessibility.md");
const agent = read(".core/agents/figma-gui-designer.agent.md");

test("Figma-GUI Designer marks unavailable design-system sources as blocked, never substitutes silently", () => {
  assert.match(agent, /No silent substitution/);
  assert.match(agent, /mark it `missing\/blocked`/);
  assert.match(agent, /Never substitute a nearby component or a hard-coded value without an explicit, authorized exception/);
});

test("annotate-figma-accessibility is wired to the Figma-GUI Designer", () => {
  assert.match(read(".core/agents/figma-gui-designer.agent.yaml"), /  - annotate-figma-accessibility/);
  const deps = read(".core/registry/dependencies.yaml");
  assert.match(deps, /annotate-figma-accessibility: \[figma-gui-designer\]/);
  assert.match(read(".core/registry/skills.yaml"), /- name: annotate-figma-accessibility/);
  assert.ok(read(".core/instructions/reference.md").includes("annotate-figma-accessibility.md"));
  assert.ok(agent.includes(".core/skills/ux/annotate-figma-accessibility.md"));
  assert.match(agent, /WCAG 2\.2/);
  assert.match(agent, /native Figma annotations/);
});

test("design-time WCAG 2.2 checks cover visual criteria", () => {
  for (const sc of ["1.4.3", "1.4.11", "1.4.1", "2.4.11", "2.5.8", "1.4.10", "1.3.1"]) {
    assert.ok(skill.includes(sc), sc);
  }
});

test("annotations use the native Figma API safely", () => {
  for (const phrase of ["node.annotations", "labelMarkdown", "addAnnotationCategoryAsync",
    "Never overwrite or delete annotations you did not create"]) {
    assert.ok(skill.includes(phrase), phrase);
  }
  assert.match(skill, /Accessibility · Name & role/);
});

test("annotations map to the QA checklist and output tables", () => {
  for (const id of ["A1", "B1", "C1"]) assert.ok(skill.includes(id), id);
  assert.match(skill, /Accessibility annotations/);
  assert.match(read(".core/skills/ux/review-accessibility.md"), /annotate-figma-accessibility/);
  assert.match(read(".core/templates/templates.md"), /Accessibility annotations table/);
});
