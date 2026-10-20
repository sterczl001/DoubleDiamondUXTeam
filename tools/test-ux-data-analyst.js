const assert = require("node:assert/strict");
const fs = require("node:fs");
const path = require("node:path");
const test = require("node:test");

const root = path.resolve(__dirname, "..");
const read = (file) => fs.readFileSync(path.join(root, file), "utf8");
const agent = "ux-data-analyst";
const skills = ["assess-ux-data-quality", "analyze-ux-data", "report-ux-data-findings"];
const workflow = read(".core/instructions/workflow.md");
const routing = read(".core/registry/routing-map.yaml");
const metadata = read(`.core/agents/${agent}.agent.yaml`);

test("analyst is discoverable and inherits host model/tools", () => {
  const stub = read(`.github/agents/tars-ux-${agent}.agent.md`);
  assert.match(stub, /^name: tars-ux-ux-data-analyst$/m);
  assert.doesNotMatch(stub, /^(model|tools):/m);
  assert.ok(stub.includes(`.core/agents/${agent}.agent.md`));
  assert.match(read(".core/registry/agents.yaml"), /name: ux-data-analyst\b/);
  assert.ok(read(".core/registry/knowledge-map.md").includes(agent));
});

for (const skill of skills) {
  test(`${skill} has canonical metadata and reciprocal registry wiring`, () => {
    const yaml = read(`.core/skills/ux/${skill}.yaml`);
    assert.ok(yaml.includes(`name: ${skill}`));
    assert.match(yaml, /invokedBy:\s*\n\s*- ux-data-analyst/);
    assert.ok(read(`.core/skills/ux/${skill}.md`).includes("## Handoff"));
    assert.ok(metadata.includes(`  - ${skill}`));
    assert.ok(read(".core/registry/skills.yaml").includes(`name: ${skill}`));
    assert.ok(read(".core/registry/dependencies.yaml").includes(`${skill}: [${agent}]`));
  });
}

test("feature and standalone routes reach the analyst with explicit dispatch", () => {
  const feature = routing.split("- intent: feature")[1].split("- intent:")[0];
  assert.ok(feature.indexOf('"ux-requirements-engineer"') < feature.indexOf('"ux-desk-researcher"'));
  assert.ok(feature.indexOf('"ux-data-analyst"') < feature.lastIndexOf('"ux-requirements-engineer"'));
  assert.ok(feature.includes('"ux-data-analyst"'));
  const direct = routing.split("- intent: ux-data-analysis")[1].split("- intent:")[0];
  assert.match(direct, /prompt: init-analysis/);
  assert.match(direct, /chain: \["ux-data-analyst"\]/);
  assert.match(read(".core/prompts/workflow/init-analysis.md"), /For explicit UX data\/quantitative analytics/);
  for (const prompt of ["init-feature", "init-full-workflow"]) {
    assert.ok(read(`.core/prompts/workflow/${prompt}.md`).includes("conditional ux-data-analyst"));
  }
});

const scenarios = [
  ["ready", /resolve its research gate/, /Wait for the analytics report's approval/],
  ["unavailable", /Confirm absence/, /absence alone does not block/],
  ["not-relevant", /Record why/, /No analytics report required/],
  ["blocked-access", /request restoration or explicit exclusion/, /Wait for the user's scope decision/],
  ["blocked-quality", /request correction/, /approve any produced partial report normally/],
  ["pending", /unresolved\/running/, /Wait/]
];
for (const [state, action, join] of scenarios) {
  test(`documented ${state} scenario has an explicit action and join rule`, () => {
    const row = workflow.split("\n").find((line) => line.startsWith(`| \`${state}\` |`));
    assert.ok(row, `Missing disposition: ${state}`);
    assert.match(row, action);
    assert.match(row, join);
  });
}

test("research approval is per artifact without adding a gate", () => {
  const config = JSON.parse(read(".core/configs/approval-presets.json"));
  assert.equal(config.gate_order.length, 18);
  for (const preset of config.presets) {
    const gate = preset.gates.find((entry) => entry.id === "ux-desk-research-approval");
    assert.ok(gate, preset.name);
    assert.match(gate.applies_to, /UX Data Analysis/);
  }
  assert.match(workflow, /Include\s+all completed Phase 1 reports in one `phase-review` decision/);
  assert.match(read(`.core/agents/${agent}.agent.md`), /Status: Draft/);
  assert.match(read(".core/agents/ux-requirements-engineer.agent.md"), /Phase 1 analytics coverage record/);
});

test("downstream partners explicitly consume conditional analytics evidence", () => {
  for (const name of ["ux-desk-researcher", "ux-requirements-engineer",
    "ux-architect", "interaction-designer", "figma-gui-designer", "ux-writer",
    "usability-qa", "documentation-writer", "orchestration"]) {
    assert.ok(read(`.core/agents/${name}.agent.md`).includes("UX Data Analyst"), name);
  }
});

test("analysis guards preserve denominators, uncertainty and private sources", () => {
  const analysis = read(".core/skills/ux/analyze-ux-data.md");
  assert.match(analysis, /Undefined rates remain undefined/);
  assert.match(analysis, /raw counts alongside rates/);
  assert.match(analysis, /Do not infer causality/);
  assert.match(analysis, /Surface execution errors/);
  const report = read(".core/skills/ux/report-ux-data-findings.md");
  assert.match(report, /exact source\/calculation links/);
  assert.match(report, /Omit raw personal data/);
});
