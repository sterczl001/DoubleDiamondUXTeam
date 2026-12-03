const assert = require("node:assert/strict");
const fs = require("node:fs");
const path = require("node:path");
const test = require("node:test");

const root = path.resolve(__dirname, "..");
const read = (file) => fs.readFileSync(path.join(root, file), "utf8");
const agent = "ux-research-synthesizer";
const skills = ["prepare-qualitative-insights", "synthesize-research-insights"];
const prose = read(`.core/agents/${agent}.agent.md`);
const metadata = read(`.core/agents/${agent}.agent.yaml`);
const routing = read(".core/registry/routing-map.yaml");
const workflow = read(".core/instructions/workflow.md");

test("synthesizer is discoverable and inherits host model/tools", () => {
  const stub = read(`.github/agents/dduxt-${agent}.agent.md`);
  assert.match(stub, /^name: dduxt-ux-research-synthesizer$/m);
  assert.doesNotMatch(stub, /^(model|tools):/m);
  assert.ok(stub.includes(`.core/agents/${agent}.agent.md`));
  const description = metadata.match(/^description: (".*")$/m)[1];
  assert.ok(stub.includes(`description: ${description}`));
  assert.ok(read(".core/registry/agents.yaml").includes(`description: ${description}`));
  assert.ok(read(".core/registry/knowledge-map.md").includes(agent));
  assert.match(prose, /^You are \*\*DDUXT \| UX Research Synthesizer\*\*/m);
});

for (const skill of skills) {
  test(`${skill} has canonical metadata and reciprocal registry wiring`, () => {
    const yaml = read(`.core/skills/ux/${skill}.yaml`);
    assert.ok(yaml.includes(`name: ${skill}`));
    assert.match(yaml, /invokedBy:\s*\n\s*- ux-research-synthesizer/);
    assert.ok(read(`.core/skills/ux/${skill}.md`).includes("## Handoff"));
    assert.ok(metadata.includes(`  - ${skill}`));
    assert.ok(read(".core/registry/skills.yaml").includes(`name: ${skill}`));
    assert.ok(read(".core/registry/dependencies.yaml").includes(`${skill}: [${agent}]`));
  });
}

test("feature chain runs synthesis after research branches and before requirements", () => {
  const feature = routing.split("- intent: feature")[1].split("- intent:")[0];
  const at = feature.indexOf(`"${agent}"`);
  assert.ok(at > feature.indexOf('"ux-data-analyst"'));
  assert.ok(at > feature.indexOf('"ux-desk-researcher"'));
  assert.ok(at < feature.lastIndexOf('"ux-requirements-engineer"'));
  for (const prompt of ["init-feature", "init-full-workflow"]) {
    assert.ok(read(`.core/prompts/workflow/${prompt}.md`).includes(`skippable ${agent}`), prompt);
  }
  assert.ok(read(".core/agents/prompt-writer.agent.md").includes(`skippable ${agent}`));
});

test("standalone route and command reach the synthesizer directly", () => {
  const direct = routing.split("- intent: ux-research-synthesis")[1].split("- intent:")[0];
  assert.match(direct, /prompt: init-analysis/);
  assert.match(direct, /chain: \["ux-research-synthesizer"\]/);
  assert.match(read(".core/prompts/workflow/init-analysis.md"), /`ux-research-synthesis` route/);
  assert.match(read(".core/instructions/dduxt-activation.md"), /DDUXT synthesize insights/);
  assert.match(read(".core/prompts/meta/init-help.md"), /DDUXT synthesize insights/);
  assert.match(read(".github/DDUXT-CLI.md"), /DDUXT:synthesize-insights/);
  assert.match(prose, /`\.core\/instructions\/standalone-tasks\.md`/);
});

test("synthesis is skippable and shares the research gate without adding one", () => {
  const config = JSON.parse(read(".core/configs/approval-presets.json"));
  assert.equal(config.gate_order.length, 18);
  for (const preset of config.presets) {
    const gate = preset.gates.find((entry) => entry.id === "ux-desk-research-approval");
    assert.match(gate.applies_to, /UX Research Insight Synthesis/, preset.name);
  }
  assert.match(workflow, /\| 1-synthesis \| Research Insight Synthesis \(skippable\) \| UX Research Synthesizer \|/);
  assert.match(workflow, /insight synthesis: skipped by user/);
  assert.match(workflow, /marks the synthesis stale/);
  assert.match(prose, /insight synthesis: skipped by user/);
  assert.match(prose, /Status: Draft/);
  assert.match(read(".core/agents/ux-requirements-engineer.agent.md"), /UX Research Synthesizer report/);
});

test("synthesis guards evidence, privacy and FigJam targets", () => {
  const prepare = read(".core/skills/ux/prepare-qualitative-insights.md");
  assert.match(prepare, /Pseudonymize people with stable IDs/);
  assert.match(prepare, /Keep the ID-to-person key out of the report/);
  assert.match(prepare, /`blocked-access`, not proof that the input does not exist/);
  assert.match(prepare, /team input,\s+not user evidence/);
  const synth = read(".core/skills/ux/synthesize-research-insights.md");
  assert.match(synth, /never compose, merge, or polish a quote/);
  assert.match(synth, /Do not convert qualitative counts/);
  assert.match(synth, /it cannot confirm a user need/);
  assert.match(synth, /Do not turn insights into requirements/);
  assert.match(synth, /exact board and section/);
  assert.match(prose, /Does not invent participants, quotes/);
  assert.match(prose, /ask for the exact target/);
  assert.match(prose, /\.core\/skills\/shared\/ensure-figma-mcp-access\.md/);
});

test("synthesis applies the shared evidence review to underlying permitted sources", () => {
  const synth = read(".core/skills/ux/synthesize-research-insights.md");
  assert.match(synth, /apply only the \*\*Research evidence review\*\* section of\s+`synthesize-ux-research`/);
  assert.match(synth, /if it cannot be inspected, record the blocker and do not claim verification/);
  assert.match(synth, /Status: <verified \| verified with limitations \| blocked>/);
  assert.match(synth, /source comparison matrix when useful/);
  assert.match(prose, /verification status\s+separately from approval/);
  assert.match(synth, /\*\*Status:\*\* Draft/);
});
