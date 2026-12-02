const assert = require("node:assert/strict");
const fs = require("node:fs");
const path = require("node:path");
const test = require("node:test");

const root = path.resolve(__dirname, "..");
const read = (file) => fs.readFileSync(path.join(root, file), "utf8").replace(/\s+/g, " ");
const gui = read(".core/agents/figma-gui-designer.agent.md");
const setup = read(".core/configs/mcp-setup.md");

test("Figma-GUI Designer lets the user choose Figma or Open Design", () => {
  assert.match(gui, /## Design Tool Selection/);
  for (const phrase of ["| Figma (default) |", "`dduxt-open-design` MCP",
    "not an editable Figma design"]) {
    assert.ok(gui.includes(phrase), phrase);
  }
});

test("design-system intake asks the user first and acts on the answers", () => {
  assert.match(gui, /## Design-System Rule/);
  for (const phrase of ["Which design system or UI library governs the work",
    "design guide as a Markdown file", "MCP server or Figma file"]) {
    assert.ok(gui.includes(phrase), phrase);
  }
  assert.ok(gui.includes("for example none, a named library, or an in-house system"), "design-system intake does not hard-code a single vendor");
});

test("external design tools require verification, consent and the same quality bar", () => {
  for (const phrase of ["`list_projects` or `get_active_context`",
    "ask for confirmation", "Never call `delete_file` or `delete_project`",
    "`validate-design-system-conformance`",
    "do not switch silently", "Phase gates, Draft status and Usability QA are unchanged"]) {
    assert.ok(gui.includes(phrase), phrase);
  }
});

test("setup keeps machine-specific tools out of the shared MCP config", () => {
  assert.match(setup, /## Optional Design Tools \(user-local\)/);
  assert.match(setup, /do not add it to the shared `\.mcp\.json`/);
  assert.match(setup, /sends telemetry/);
  const servers = JSON.parse(fs.readFileSync(path.join(root, ".mcp.json"), "utf8")).mcpServers;
  assert.ok(!("dduxt-open-design" in servers));
});
