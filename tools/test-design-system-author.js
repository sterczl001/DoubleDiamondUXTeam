"use strict";
// Contract tests for the Design System Author agent and the Open Design path.
const assert = require("node:assert/strict");
const fs = require("node:fs");
const path = require("node:path");
const test = require("node:test");

const root = path.resolve(__dirname, "..");
const read = (file) => fs.readFileSync(path.join(root, file), "utf8").replace(/\s+/g, " ");

test("Design System Author writes DESIGN.md in the product root, as Draft, from sources only", () => {
  const agent = read(".core/agents/design-system-author.agent.md");
  for (const phrase of ["DESIGN.md", "root of the selected product repository", "do not write into the Core",
    "`**Status:** Draft`", "resolves no phase gate", "Does not invent brand values",
    "WCAG 2.2 AA contrast", "`author-design-md`", "Follow `.core/instructions/visual-outputs.md`"]) {
    assert.ok(agent.includes(phrase), phrase);
  }
});

test("author-design-md follows the DESIGN.md format and checks contrast and lint", () => {
  const skill = read(".core/skills/ux/author-design-md.md");
  for (const phrase of ["`colors`", "`typography`", "`spacing`", "`rounded`", "`motion`", "`components`",
    "`{colors.primary}`", "1. Overview", "10. Do's and Don'ts", "`omitted`",
    "npx @google/design.md lint DESIGN.md", "needs the user's consent", "4.5:1"]) {
    assert.ok(skill.includes(phrase), phrase);
  }
});

test("Open Design is verified, consented and fed with DESIGN.md", () => {
  const gui = read(".core/agents/figma-gui-designer.agent.md");
  const access = read(".core/skills/shared/ensure-open-design-access.md");
  for (const phrase of [".core/skills/shared/ensure-open-design-access.md", "write it into the Open Design project",
    "`write_file`", "Record the project, run ID and artifact path", "offer the Design System Author"]) {
    assert.ok(gui.includes(phrase), phrase);
  }
  for (const phrase of ["`list_projects`", "Never create a test project", "od mcp install <host> --print",
    "Only after this explicit choice", "Never switch tools silently", "Never call `delete_file` or `delete_project`"]) {
    assert.ok(access.includes(phrase), phrase);
  }
  const steps = [...gui.matchAll(/ (\d)\. \*\*(Verify before use|Data and cost consent|Design system into the project|Open Design runs|Same quality bar|Failure)\.\*\*/g)]
    .map((m) => Number(m[1]));
  assert.deepEqual(steps, [1, 2, 3, 4, 5, 6]);
});

test("Usability QA tests Open Design prototypes as prototype runtime", () => {
  const qa = read(".core/agents/usability-qa.agent.md");
  assert.ok(qa.includes("`prototype runtime`"));
  assert.ok(qa.includes(".core/skills/shared/ensure-open-design-access.md"));
});

test("new agent and skills are registered everywhere", () => {
  assert.ok(fs.existsSync(path.join(root, ".github/agents/dduxt-design-system-author.agent.md")));
  for (const [file, phrase] of [
    [".core/registry/agents.yaml", "name: design-system-author"],
    [".core/registry/skills.yaml", "name: author-design-md"],
    [".core/registry/skills.yaml", "name: ensure-open-design-access"],
    [".core/registry/dependencies.yaml", "author-design-md: [design-system-author]"],
    [".core/registry/dependencies.yaml", "ensure-open-design-access: [figma-gui-designer, usability-qa]"],
    [".core/instructions/dduxt-activation.md", "DDUXT design-system-author"],
    [".core/instructions/reference.md", "| Design System Author |"],
    [".core/skills/shared/dduxt-agent-selection-guide.md", "| Design System Author |"],
    ["README.md", "| 17 | Design System Author |"],
    ["CLAUDE.md", "17 agents, 83 skills"],
  ]) {
    assert.ok(read(file).includes(phrase), `${file}: ${phrase}`);
  }
  const agents = fs.readdirSync(path.join(root, ".core/agents")).filter((f) => f.endsWith(".agent.md")).length;
  const skills = fs.readdirSync(path.join(root, ".core/skills"))
    .flatMap((g) => fs.readdirSync(path.join(root, ".core/skills", g))).filter((f) => f.endsWith(".md")).length;
  assert.equal(agents, 17);
  assert.equal(skills, 83);
});
