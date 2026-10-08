const assert = require("node:assert/strict");
const fs = require("node:fs");
const path = require("node:path");
const test = require("node:test");
const { execFileSync } = require("node:child_process");

const root = path.resolve(__dirname, "..");
const coreAgents = path.join(root, ".core", "agents");
const adapterAgents = path.join(root, ".github", "agents");
const agentFiles = fs.readdirSync(coreAgents)
  .filter((name) => name.endsWith(".agent.yaml"))
  .sort();

assert.ok(agentFiles.length > 0, "Canonical agents must exist");

for (const file of agentFiles) {
  const mdFile = file.replace(/\.yaml$/, ".md");
  test(`${mdFile} inherits the selected model and preserves routing`, () => {
    const metadata = fs.readFileSync(path.join(coreAgents, file), "utf8");
    const adapter = fs.readFileSync(path.join(adapterAgents, `tars-ux-${mdFile}`), "utf8");
    const frontmatter = adapter.match(/^---\r?\n([\s\S]*?)\r?\n---/);
    assert.ok(frontmatter, "Adapter must have YAML frontmatter");
    assert.doesNotMatch(frontmatter[1], /^\s*model\s*:/m);
    const name = metadata.match(/^name:\s*(.+)$/m);
    assert.ok(name, "Canonical agent must have a name");
    const displayName = metadata.match(/^displayName:\s*"(.+)"$/m)?.[1];
    const expectedName = displayName ? `name: "${displayName}"` : `name: tars-ux-${name[1]}`;
    assert.ok(frontmatter[1].split(/\r?\n/).includes(expectedName));
    assert.match(frontmatter[1], /^description:\s*\S/m);
    assert.ok(adapter.includes(`> Read .core/agents/${mdFile} before proceeding.`));
  });
}

test("adapter generator does not reintroduce a model override", () => {
  const script = fs.readFileSync(path.join(root, "tools", "sync-platform-stubs.ps1"), "utf8");
  const agentSection = script.split("# Agent stubs")[1]?.split("# Instruction stubs")[0];
  assert.ok(agentSection, "Agent generator section must exist");
  const template = agentSection.match(/\$stub = @"\r?\n([\s\S]*?)\r?\n"@/);
  assert.ok(template, "Agent template must exist");
  assert.doesNotMatch(template[1], /^\s*model\s*:/m);
  assert.ok(agentSection.includes("$nameLine = \"name: $displayName\""));
  assert.ok(template[1].includes("$nameLine"));
  assert.ok(template[1].includes("description: $description"));
  assert.ok(template[1].includes("> Read $corePath before proceeding."));
});

test("Figma-GUI Designer has one canonical identity and matching discovery metadata", () => {
  const name = "figma-gui-designer";
  const metadata = fs.readFileSync(path.join(coreAgents, `${name}.agent.yaml`), "utf8");
  const adapter = fs.readFileSync(path.join(adapterAgents, `tars-ux-${name}.agent.md`), "utf8");
  const agent = fs.readFileSync(path.join(coreAgents, `${name}.agent.md`), "utf8");
  const registry = fs.readFileSync(path.join(root, ".core/registry/agents.yaml"), "utf8");
  const description = metadata.match(/^description: "(.+)"$/m)?.[1];
  assert.ok(description);
  assert.ok(adapter.includes(`description: "${description}"`));
  const entry = registry.split(`  - name: ${name}\n`)[1]?.split("\n  - name:")[0];
  assert.ok(entry?.includes(`description: "${description}"`));
  assert.ok(entry.includes(metadata.match(/^lastModified: .+$/m)[0]));
  assert.ok(agent.includes("Prefix all responses with `TARS-UX | Figma-GUI Designer`"));
  assert.ok(agent.includes("gui-design-approval"), "Existing approval gate is preserved");
  assert.ok(agent.includes("docs/tars-ux/ux/gui/<feature-name>.md"), "Artifact path is preserved");
});

test("repository references and filenames use the renamed designer consistently", () => {
  const files = execFileSync("git", ["ls-files", "-z", "--cached", "--others", "--exclude-standard"],
    { cwd: root, encoding: "utf8" }).split("\0").filter(Boolean);
  const legacyName = ["gui", "designer"].join("-");
  const legacyDisplay = ["GUI", "Designer"].join(" ");
  const legacyKey = ["gui", "designer"].join("_");
  const legacyReference = new RegExp(
    `(?<![\\w-])${legacyName}|(?<![\\w-])${legacyDisplay}|(?<!figma_)${legacyKey}`, "i");
  for (const file of new Set(files)) {
    const absolute = path.join(root, file);
    if (!fs.existsSync(absolute) || !/\.(md|ya?ml|json|js|ps1)$/.test(file)) continue;
    assert.doesNotMatch(file, legacyReference, `Legacy filename: ${file}`);
    assert.doesNotMatch(fs.readFileSync(absolute, "utf8"), legacyReference,
      `Legacy agent reference: ${file}`);
  }
});
