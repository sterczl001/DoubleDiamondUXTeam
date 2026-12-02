const assert = require("node:assert/strict");
const fs = require("node:fs");
const path = require("node:path");
const test = require("node:test");

const root = path.resolve(__dirname, "..");
const read = (file) => fs.readFileSync(path.join(root, file), "utf8");
const agent = read(".core/agents/documentation-writer.agent.md");
const skill = read(".core/skills/workflow/write-documentation.md");
const rules = read(".core/instructions/repository-rules.md");

test("documentation handoff lists missing or blocked items instead of smoothing them over", () => {
  assert.match(agent, /ends with a `Missing or blocked` section/);
  assert.match(agent, /Never drop a section silently/);
  assert.match(agent, /Carry it into the `Missing or blocked` section with its owner/);
});

test("documentation scope is evidence-based and audience-proportionate", () => {
  for (const term of ["designed, implemented, and verified", "approved user-flow",
    "never create, complete, or reconstruct journey maps", "CLI/text, spoken, physical",
    "content IDs", "accepted residual risks", "only justified documents/ADRs"]) {
    assert.ok(agent.includes(term), term);
  }
  assert.match(skill, /Create an ADR only for a consequential decision/);
  assert.match(skill, /method limitations, unverified checks/);
  assert.match(agent, /Report actual gate outcome/);
  assert.doesNotMatch(agent, /state: "Documentation saved/);
  assert.doesNotMatch(skill, /until the user acknowledges/);
});

test("requested FigJam companion requires actual editable output and safe access", () => {
  for (const term of ["one idea per editable sticky", "shapes, connectors and drawings",
    "privacy-safe images/screenshots", "licensing intake", "figma-use-figjam",
    "figma-create-new-file", "figma-generate-diagram", "not design-only",
    "supported asset-upload", "Read back modified nodes"]) {
    assert.ok(skill.includes(term), term);
  }
  assert.match(skill, /stop and wait/);
  assert.match(skill, /Never silently substitute text\/image-only/);
  assert.match(skill, /one implicit page/);
  assert.match(skill, /Canonical Markdown remains the approval-bearing record/);
});

test("all agents can update documents with recoverability and revision-specific gates", () => {
  for (const term of ["Any agent may update existing documentation", "Uncommitted text",
    "Never assume autosave", "never overwrite silently", "approval belongs to the reviewed",
    "sequential `r1`, `r2`", "synchronization pending"]) {
    assert.ok(rules.includes(term), term);
  }
  assert.match(rules, /cannot self-approve/);
  assert.match(skill, /preserved approved sections distinct from the new Draft/);
  assert.match(skill, /not separate invented[\s\S]*gates/);
  assert.match(read(".core/instructions/workflow.md"),
    /All agents may make necessary, authorized versioned updates/);
});

test("template and discovery metadata preserve board revision mapping", () => {
  const template = read(".core/templates/templates.md")
    .split("## Feature Documentation Template")[1].split("## Workflow State Template")[0];
  for (const term of ["Revision and Evidence Scope", "FigJam Companion (when requested)",
    "previous recoverable revision", "synchronization status", "One thought per editable sticky"]) {
    assert.ok(template.includes(term), term);
  }
  const metadata = read(".core/agents/documentation-writer.agent.yaml");
  const description = metadata.match(/^description: "(.+)"$/m)[1];
  assert.ok(read(".github/agents/dduxt-documentation-writer.agent.md").includes(description));
  assert.ok(read(".core/registry/agents.yaml").includes(description));
  const skillDescription = read(".core/skills/workflow/write-documentation.yaml")
    .match(/^description: "(.+)"$/m)[1];
  assert.ok(read(".core/registry/skills.yaml").includes(skillDescription));
});
