const assert = require("node:assert/strict");
const fs = require("node:fs");
const path = require("node:path");
const test = require("node:test");
const root = path.resolve(__dirname, "..");
const read = (file) => fs.readFileSync(path.join(root, file), "utf8");
const agent = read(".core/agents/maintainer.agent.md");
const skill = read(".core/skills/workflow/maintain-knowledge.md");
const metadata = read(".core/agents/maintainer.agent.yaml");
const dependencies = read(".core/registry/dependencies.yaml");

test("Maintainer requires scoped evidence rather than universalizing session outcomes", () => {
  for (const term of ["confidence", "limitations", "counterevidence", "source"]) {
    assert.ok(agent.toLowerCase().includes(term), term);
    assert.ok(skill.toLowerCase().includes(term), term);
  }
  assert.match(agent, /single successful[\s\S]*universal rule/);
  assert.match(agent, /Do not implement product features|do not implement product features/);
  assert.match(agent, /Do not commit, push, import external material or write Figma\/FigJam/);
  assert.match(skill, /Uncertain candidates stay proposals or deferred research/);
});

test("capture can reconcile and retire knowledge only within approved scope", () => {
  assert.match(skill, /Choose add, correct, consolidate, supersede, reject or defer/);
  assert.match(skill, /Preserve source\/revision history/);
  assert.match(skill, /Otherwise stop and ask/);
  assert.match(agent, /New scope requires[\s\S]*new approval/);
  assert.match(agent, /broad system redesign[\s\S]*System Optimizer/);
  assert.match(read(".core/prompts/meta/init-learn-and-update.md"),
    /request to analyze the session alone does not authorize edits/);
});

test("maintenance reports unavailable checks and bounds baseline-failure repairs", () => {
  assert.match(agent, /Node validator and focused tests are partial[\s\S]*not equivalent replacement/);
  assert.match(agent, /explicit[\s\S]*bounded deferral before applying/);
  assert.match(skill, /before mutation/);
  assert.match(agent, /Fix failures caused by or tightly coupled to/);
  assert.match(agent, /unrelated baseline failures and seek a scope decision/);
  assert.match(skill, /Unresolved required validation[\s\S]*partial completion/);
  assert.doesNotMatch(agent, /All 12 version references synchronized|All session learnings have been encoded/);
  assert.match(agent, /Missing optional CI\/catalog\/extension surfaces are not a reason to create them/);
});

test("every declared Maintainer skill has existing source and reciprocal membership", () => {
  const declared = [...metadata.match(/^invokes:\n((?:  - .+\n)+)/m)[1]
    .matchAll(/  - (.+)/g)].map((match) => match[1]);
  const registered = dependencies.match(/    maintainer:\n      invokes: \[([^\]]*)\]/)[1];
  assert.deepEqual(registered.split(/,\s*/), declared);
  for (const name of declared) {
    const group = fs.readdirSync(path.join(root, ".core/skills")).find((entry) =>
      fs.existsSync(path.join(root, ".core/skills", entry, `${name}.yaml`)));
    assert.ok(group, name);
    const source = `.core/skills/${group}/${name}`;
    assert.ok(fs.existsSync(path.join(root, `${source}.md`)), source);
    assert.match(read(`${source}.yaml`),
      /invokedBy:(?:[^\n]*\bmaintainer\b|\n(?:  - [^\n]*\n)*  - maintainer\b)/);
    const invokers = dependencies.match(new RegExp(`    ${name}: \\[([^\\]]*)\\]`))[1];
    assert.ok(invokers.split(/,\s*/).includes("maintainer"), name);
  }
  for (const reference of agent.matchAll(/\.core\/skills\/[\w-]+\/([\w-]+)\.md/g)) {
    assert.ok(declared.includes(reference[1]), reference[0]);
  }
});

test("discovery descriptions and current release references are synchronized", () => {
  const description = metadata.match(/^description: "(.+)"$/m)[1];
  assert.ok(read(".github/agents/tars-ux-maintainer.agent.md").includes(description));
  assert.ok(read(".core/registry/agents.yaml").includes(description));
  const skillDescription = read(".core/skills/workflow/maintain-knowledge.yaml")
    .match(/^description: "(.+)"$/m)[1];
  assert.ok(read(".core/registry/skills.yaml").includes(skillDescription));
  const version = read(".github/copilot-instructions.md").match(/System version:\*\* `([^`]+)`/)[1];
  for (const file of ["README.md", "CHANGELOG.md", "CLAUDE.md", ".claude/CLAUDE.core.md",
    ".github/TARS-UX-CLI.md", ".core/instructions/tars-activation.md", ".core/prompts/meta/init-help.md"]) {
    assert.ok(read(file).includes(version), file);
  }
});
