const assert = require("node:assert/strict");
const fs = require("node:fs");
const path = require("node:path");
const test = require("node:test");
const root = path.resolve(__dirname, "..");
const read = (file) => fs.readFileSync(path.join(root, file), "utf8");

test("host agents and wrappers have unique UX names while canonical roles stay local", () => {
  const roles = fs.readdirSync(path.join(root, ".core/agents"))
    .filter((file) => file.endsWith(".agent.yaml")).map((file) => file.replace(".agent.yaml", ""));
  const adapters = fs.readdirSync(path.join(root, ".github/agents"));
  assert.equal(adapters.length, roles.length);
  for (const role of roles) {
    const file = `dduxt-${role}.agent.md`;
    assert.ok(adapters.includes(file), file);
    assert.ok(read(`.github/agents/${file}`).includes(`.core/agents/${role}.agent.md`));
    const metadata = read(`.core/agents/${role}.agent.yaml`);
    assert.match(metadata, new RegExp(`^name: ${role}$`, "m"));
    const description = metadata.match(/^description: (.+)$/m)[1];
    const displayName = metadata.match(/^displayName: "(.+)"$/m)?.[1];
    const adapterName = displayName ? `name: "${displayName}"` : `name: dduxt-${role}`;
    const expected = `---\n${adapterName}\ndescription: ${description}\n---\n\n`
      + `> Read .core/agents/${role}.agent.md before proceeding.\n`;
    assert.equal(read(`.github/agents/${file}`).trim(), expected.trim());
    assert.ok(read(`.core/agents/${role}.agent.md`).includes("DDUXT |"));
  }
  for (const folder of [".claude/commands", ".github/instructions"]) {
    for (const file of fs.readdirSync(path.join(root, folder))) assert.ok(file.startsWith("dduxt-"), file);
  }
  const generator = read("tools/sync-platform-stubs.ps1");
  assert.ok(generator.includes("$displayName = Read-Field $content 'displayName'"));
  assert.ok(generator.includes("$nameLine = \"name: $displayName\""));
  assert.ok(generator.includes("$cmdName = 'dduxt-' + $cmdName"));
  assert.ok(generator.includes("Get-ChildItem '.claude/commands/dduxt-*.md'"));
  assert.doesNotMatch(generator, /Remove-Item '\.github\/prompts' -Recurse/);
});

test("cross-cutting support agents have distinct UX display names with stable internal IDs", () => {
  const expected = {
    orchestration: "DDUXT Workflow Coordinator",
    "prompt-writer": "DDUXT Prompt Specialist",
    learning: "DDUXT Learning Coach",
    maintainer: "DDUXT Knowledge Maintainer",
    "agent-system-optimizer": "DDUXT System Optimizer"
  };
  const registry = read(".core/registry/agents.yaml");
  for (const [id, displayName] of Object.entries(expected)) {
    const metadata = read(`.core/agents/${id}.agent.yaml`);
    assert.match(metadata, new RegExp(`^name: ${id}$`, "m"));
    assert.match(metadata, new RegExp(`^displayName: "${displayName}"$`, "m"));
    const adapter = read(`.github/agents/dduxt-${id}.agent.md`);
    assert.match(adapter, new RegExp(`^name: "${displayName}"$`, "m"));
    const entry = registry.split(`  - name: ${id}\n`)[1]?.split("\n  - name:")[0];
    assert.ok(entry?.includes(`displayName: "${displayName}"`), id);
  }
});

test("UX project identity and approval settings cannot bind to the other Core by default", () => {
  const schema = JSON.parse(read(".core/specs/dduxt-project.schema.json"));
  const template = JSON.parse(read(".core/templates/tpi/project.json.template"));
  const identity = schema.properties.dduxt_project_intelligence;
  assert.equal(identity.properties.root.const, ".dduxt");
  assert.ok(schema.required.includes("dduxt_project_intelligence"));
  assert.equal(schema.additionalProperties, false);
  assert.equal(template.dduxt_project_intelligence.root, ".dduxt");
  assert.equal(template.selected_core.core_id, "dduxt-core");
  assert.equal(schema.properties.selected_core.properties.core_id.const, "dduxt-core");
  const registrySchema = JSON.parse(read(".core/specs/repository-registry.schema.json"));
  assert.equal(registrySchema.properties.selected_core.properties.core_id.const, "dduxt-core");
  assert.equal(template.configuration.approval, ".dduxt/config/approval.config.json");
  assert.ok(template.instructions.required.every((file) => file.startsWith(".dduxt/")));
  assert.match(read(".core/configs/dduxt-config.yaml"), /coreId: dduxt-core/);
  assert.match(read(".core/skills/shared/load-project-intelligence.md"), /Never fall back to/);
});

test("MCP names and runtime defaults are UX-owned without changing provider packages", () => {
  const servers = JSON.parse(read(".mcp.json")).mcpServers;
  assert.deepEqual(Object.keys(servers), ["dduxt-figma"]);
  const config = read(".core/configs/dduxt-config.yaml");
  for (const name of Object.keys(servers)) assert.ok(config.includes(`"${name}"`));
  assert.match(config, /storePath: \.core\/runtime\/dduxt\/memory-store/);
  assert.match(read("tools/context-runtime.ps1"), /\.core\/runtime\/dduxt\/cache/);
});

test("default output placement and migration do not overwrite shared product documents", () => {
  const placement = read(".core/skills/shared/resolve-docs-path.md");
  for (const folder of ["briefs", "ux", "state", "features", "adr"]) {
    assert.ok(placement.includes(`docs/dduxt/${folder}/`), folder);
  }
  assert.doesNotMatch(placement, /<active-repo>\/<feature>\.md|<impl-location>\/README\.md/);
  assert.match(placement, /reject another Core's artifact tree/);
  const rules = read(".core/instructions/repository-rules.md");
  assert.match(rules, /Never load configuration fallbacks from another system/);
  assert.ok(read(".core/skills/shared/verify-authoritative-approval.md")
    .includes("dduxt.gate-policy.yaml"));
  const guide = read("docs/coexistence.md");
  assert.match(guide, /This repository cannot prevent that/);
  assert.match(guide, /Separate windows do not prevent Git conflicts/);
});
