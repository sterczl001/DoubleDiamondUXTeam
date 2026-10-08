const assert = require("node:assert/strict");
const fs = require("node:fs");
const path = require("node:path");
const test = require("node:test");

const root = path.resolve(__dirname, "..");
const read = (file) => fs.readFileSync(path.join(root, file), "utf8");
const agent = read(".core/agents/ux-desk-researcher.agent.md");
const plan = read(".core/skills/ux/plan-ux-desk-research.md");
const synthesis = read(".core/skills/ux/synthesize-ux-research.md");

test("Desk Research distinguishes inspected sources from channel coverage and leads", () => {
  assert.match(agent, /distinct `Sources actually reviewed` table/);
  assert.match(agent, /one row per source opened and inspected/);
  assert.match(agent, /search-result snippets alone do not count as reviewed sources/);
  assert.match(synthesis, /## Sources actually reviewed/);
  assert.match(synthesis, /## Source-channel coverage and access limitations/);
  assert.match(synthesis, /including sources that[\s\S]*provided no relevant evidence/);
  assert.match(plan, /separate `Sources actually reviewed` inventory/);
});

test("relevant visual examples require verified local images or explicit gaps", () => {
  assert.match(agent, /save an authorized image or screenshot/);
  assert.match(agent, /Verify image files and links before saving/);
  assert.match(agent, /never create a placeholder link/);
  assert.match(plan, /a permitted local image for each relevant example/);
  assert.match(synthesis, /link or embed the actual file using a relative path/);
  assert.match(synthesis, /Follow third-party licensing intake/);
  assert.match(synthesis, /specific reason and resulting gap/);
});
