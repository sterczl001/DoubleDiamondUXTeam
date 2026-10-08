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
    const file = `tars-ux-${role}.agent.md`;
    assert.ok(adapters.includes(file), file);
    assert.ok(read(`.github/agents/${file}`).includes(`.core/agents/${role}.agent.md`));
    const metadata = read(`.core/agents/${role}.agent.yaml`);
    assert.match(metadata, new RegExp(`^name: ${role}$`, "m"));
    const description = metadata.match(/^description: (.+)$/m)[1];
    const displayName = metadata.match(/^displayName: "(.+)"$/m)?.[1];
    const adapterName = displayName ? `name: "${displayName}"` : `name: tars-ux-${role}`;
    const expected = `---\n${adapterName}\ndescription: ${description}\n---\n\n`
      + `> Read .core/agents/${role}.agent.md before proceeding.\n`;
    assert.equal(read(`.github/agents/${file}`).trim(), expected.trim());
    assert.ok(read(`.core/agents/${role}.agent.md`).includes("TARS-UX |"));
  }
  for (const folder of [".claude/commands", ".github/instructions"]) {
    for (const file of fs.readdirSync(path.join(root, folder))) assert.ok(file.startsWith("tars-ux-"), file);
  }
  const generator = read("tools/sync-platform-stubs.ps1");
  assert.ok(generator.includes("$displayName = Read-Field $content 'displayName'"));
  assert.ok(generator.includes("$nameLine = \"name: $displayName\""));
  assert.ok(generator.includes("$cmdName = 'tars-ux-' + $cmdName"));
  assert.ok(generator.includes("Get-ChildItem '.claude/commands/tars-ux-*.md'"));
  assert.doesNotMatch(generator, /Remove-Item '\.github\/prompts' -Recurse/);
});

test("cross-cutting support agents have distinct UX display names with stable internal IDs", () => {
  const expected = {
    orchestration: "TARS-UX Workflow Coordinator",
    "prompt-writer": "TARS-UX Prompt Specialist",
    learning: "TARS-UX Learning Coach",
    maintainer: "TARS-UX Knowledge Maintainer",
    "agent-system-optimizer": "TARS-UX System Optimizer"
  };
  const registry = read(".core/registry/agents.yaml");
  for (const [id, displayName] of Object.entries(expected)) {
    const metadata = read(`.core/agents/${id}.agent.yaml`);
    assert.match(metadata, new RegExp(`^name: ${id}$`, "m"));
    assert.match(metadata, new RegExp(`^displayName: "${displayName}"$`, "m"));
    const adapter = read(`.github/agents/tars-ux-${id}.agent.md`);
    assert.match(adapter, new RegExp(`^name: "${displayName}"$`, "m"));
    const entry = registry.split(`  - name: ${id}\n`)[1]?.split("\n  - name:")[0];
    assert.ok(entry?.includes(`displayName: "${displayName}"`), id);
  }
});

test("UX project identity and approval settings cannot bind to the other Core by default", () => {
  const schema = JSON.parse(read(".core/specs/tars-project.schema.json"));
  const template = JSON.parse(read(".core/templates/tpi/project.json.template"));
  const identity = schema.properties.tars_ux_project_intelligence;
  assert.equal(identity.properties.root.const, ".tars-ux");
  assert.ok(schema.required.includes("tars_ux_project_intelligence"));
  assert.equal(schema.additionalProperties, false);
  assert.equal(template.tars_ux_project_intelligence.root, ".tars-ux");
  assert.equal(template.selected_core.core_id, "tars-ux-core");
  assert.equal(schema.properties.selected_core.properties.core_id.const, "tars-ux-core");
  const registrySchema = JSON.parse(read(".core/specs/repository-registry.schema.json"));
  assert.equal(registrySchema.properties.selected_core.properties.core_id.const, "tars-ux-core");
  assert.equal(template.configuration.approval, ".tars-ux/config/approval.config.json");
  assert.ok(template.instructions.required.every((file) => file.startsWith(".tars-ux/")));
  assert.match(read(".core/configs/tars-config.yaml"), /coreId: tars-ux-core/);
  assert.match(read(".core/skills/shared/load-project-intelligence.md"), /Never fall back to/);
});

test("MCP names and runtime defaults are UX-owned without changing provider packages", () => {
  const servers = JSON.parse(read(".mcp.json")).mcpServers;
  assert.deepEqual(Object.keys(servers), ["tars-ux-figma", "tars-ux-siemens-ix", "tars-ux-siemens-element"]);
  assert.equal(servers["tars-ux-siemens-ix"].args[1], "@siemens/ix-mcp");
  const config = read(".core/configs/tars-config.yaml");
  for (const name of Object.keys(servers)) assert.ok(config.includes(`"${name}"`));
  assert.match(config, /storePath: \.core\/runtime\/tars-ux\/memory-store/);
  assert.match(read("tools/context-runtime.ps1"), /\.core\/runtime\/tars-ux\/cache/);
});

test("default output placement and migration do not overwrite shared product documents", () => {
  const placement = read(".core/skills/shared/resolve-docs-path.md");
  for (const folder of ["briefs", "ux", "state", "features", "adr"]) {
    assert.ok(placement.includes(`docs/tars-ux/${folder}/`), folder);
  }
  assert.doesNotMatch(placement, /<active-repo>\/<feature>\.md|<impl-location>\/README\.md/);
  assert.match(placement, /reject another Core's artifact tree/);
  const rules = read(".core/instructions/repository-rules.md");
  assert.match(rules, /Never load `\.tars\/` as its configuration fallback/);
  assert.ok(read(".core/skills/shared/verify-authoritative-approval.md")
    .includes("tars-ux.gate-policy.yaml"));
  const guide = read("docs/coexistence.md");
  assert.match(guide, /cannot prevent another Core or user-global hook/);
  assert.match(guide, /no plain `TARS` alias, silent migration/);
  assert.match(guide, /Separate windows do not prevent Git conflicts/);
});
