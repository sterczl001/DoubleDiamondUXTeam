const assert = require("node:assert/strict");
const fs = require("node:fs");
const path = require("node:path");
const test = require("node:test");
const root = path.resolve(__dirname, "..");
const read = (file) => fs.readFileSync(path.join(root, file), "utf8");
const agents = ["product-owner", "ux-desk-researcher", "ux-data-analyst",
  "ux-requirements-engineer", "ux-architect", "interaction-designer",
  "figma-gui-designer", "ux-writer", "usability-qa", "documentation-writer"];
const dependencies = read(".core/registry/dependencies.yaml");
const skillFiles = fs.readdirSync(path.join(root, ".core/skills"))
  .flatMap((group) => fs.readdirSync(path.join(root, ".core/skills", group))
    .filter((file) => file.endsWith(".yaml"))
    .map((file) => `.core/skills/${group}/${file}`));
const skills = new Map(skillFiles.map((file) => [path.basename(file, ".yaml"), file]));
const list = (text, key) => {
  const match = text.match(new RegExp(`^${key}:([^\\n]*)(?:\\n((?:  - [^\\n]*\\n?)*))?`, "m"));
  assert.ok(match, `Missing ${key}`);
  return match[1].trim()
    ? match[1].trim().replace(/^\[|\]$/g, "").split(/,\s*/).filter(Boolean)
    : [...(match[2] || "").matchAll(/^  - (.+)$/gm)].map((entry) => entry[1]);
};

for (const agent of agents) {
  test(`${agent} skill declarations, references and reciprocal edges agree`, () => {
    const metadata = read(`.core/agents/${agent}.agent.yaml`);
    const declared = list(metadata, "invokes");
    const entry = dependencies.match(new RegExp(`    ${agent}:\\n      invokes: \\[([^\\]]*)\\]`));
    assert.ok(entry);
    assert.deepEqual(entry[1].split(/,\s*/), declared);
    assert.equal(new Set(declared).size, declared.length, "No duplicate declarations");
    const prose = read(`.core/agents/${agent}.agent.md`);
    for (const ref of prose.matchAll(/\.core\/skills\/[\w-]+\/([\w-]+)\.md/g)) {
      assert.ok(fs.existsSync(path.join(root, ref[0])), `Missing referenced skill ${ref[0]}`);
      assert.ok(declared.includes(ref[1]), `Undeclared referenced skill ${ref[1]}`);
    }
    for (const [name, file] of skills) {
      const invokers = list(read(file), "invokedBy");
      const reverse = dependencies.match(new RegExp(`    ${name}: \\[([^\\]]*)\\]`));
      assert.ok(reverse, `Missing reverse registry ${name}`);
      const registered = reverse[1].split(/,\s*/).filter(Boolean);
      assert.equal(invokers.includes(agent), declared.includes(name), `${name} metadata mismatch`);
      assert.equal(registered.includes(agent), declared.includes(name), `${name} registry mismatch`);
    }
  });
}
