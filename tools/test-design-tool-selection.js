const assert = require("node:assert/strict");
const fs = require("node:fs");
const path = require("node:path");
const test = require("node:test");

const root = path.resolve(__dirname, "..");
const read = (file) => fs.readFileSync(path.join(root, file), "utf8").replace(/\s+/g, " ");
const gui = read(".core/agents/figma-gui-designer.agent.md");
const setup = read(".core/configs/mcp-setup.md");

test("Figma-GUI Designer lets the user choose Figma, Open Design or iX Agent", () => {
  assert.match(gui, /## Design Tool Selection/);
  for (const phrase of ["| Figma (default) |", "`tars-ux-open-design` MCP",
    "`simpl-agent-backend` CLI, user-approved run",
    "not an editable Figma design", "not production code"]) {
    assert.ok(gui.includes(phrase), phrase);
  }
});

test("external design tools require verification, consent and the same quality bar", () => {
  for (const phrase of ["`list_projects` or `get_active_context`", "`--version` only",
    "ask for confirmation", "Never call `delete_file` or `delete_project`",
    "show the exact command, and run it only after approval",
    "Never ask for, echo or store keys", "`validate-design-system-conformance`",
    "do not switch silently", "Phase gates, Draft status and Usability QA are unchanged"]) {
    assert.ok(gui.includes(phrase), phrase);
  }
});

test("setup keeps machine-specific tools out of the shared MCP config", () => {
  assert.match(setup, /## Optional Design Tools \(user-local\)/);
  assert.match(setup, /do not add them to the shared `\.mcp\.json`/);
  assert.match(setup, /no MCP or HTTP API/);
  assert.match(setup, /sends telemetry/);
  const servers = JSON.parse(fs.readFileSync(path.join(root, ".mcp.json"), "utf8")).mcpServers;
  assert.ok(!("tars-ux-open-design" in servers));
});
