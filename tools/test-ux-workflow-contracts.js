const assert = require("node:assert/strict");
const fs = require("node:fs");
const path = require("node:path");
const test = require("node:test");
const root = path.resolve(__dirname, "..");
const read = (file) => fs.readFileSync(path.join(root, file), "utf8");

test("Requirements package requires named sections and explicit missing markers", () => {
  const requirements = read(".core/agents/ux-requirements-engineer.agent.md");
  assert.match(requirements, /Confirmed understanding, Source inventory, Personas, User goals/);
  assert.match(requirements, /Readiness assessment\. Before saving, check for each one/);
  assert.match(requirements, /write `missing: <reason>` with an owner/);
});

test("GUI authoring waits for behavior approval while draft copy may collaborate", () => {
  const architect = read(".core/agents/ux-architect.agent.md");
  assert.match(architect, /actual Figma design starts only after the applicable interaction artifact/);
  assert.doesNotMatch(architect, /they may run in parallel once structure is approved/);
  assert.match(read(".core/agents/ux-writer.agent.md"), /Final content approval requires/);
  assert.match(read(".core/skills/ux/write-ux-content.md"),
    /provisional interaction states[\s\S]*before the content gate/);
  assert.match(read(".core/instructions/workflow.md"), /join all applicable design\/content approvals/);
});

test("QA evidence cannot be waived or replaced with an unexecuted manual plan", () => {
  const matrix = read(".core/skills/workflow/traceability-matrix.md");
  assert.doesNotMatch(matrix, /WAIVED/);
  assert.match(matrix, /procedure exists but execution\/evidence is still pending/);
  assert.match(matrix, /Was actually executed on the recorded target\/revision/);
  assert.match(matrix, /record passed\/failed result separately/);
  assert.match(matrix, /Any open Blocker, unresolved Major, P1 gap\/failure/);
  assert.match(matrix, /acceptance is not repair, coverage,[\s\S]*successful validation/);
  assert.match(matrix, /safety boundaries and workflow gates cannot be waived/);
});

test("readiness blocks required missing prerequisites without invented thresholds", () => {
  const readiness = read(".core/skills/workflow/check-implementation-readiness.md");
  assert.match(readiness, /required prerequisite missing or unverified.*\*\*FAIL\*\*/);
  assert.doesNotMatch(readiness, /Do not block design work|Accept any affirmative response/);
  assert.match(readiness, /thresholds exist only where source evidence, policy or confirmed/);
  assert.match(readiness, /Blocking functional\/structural questions are resolved/);
  assert.match(readiness, /not an additional approval gate/);
});

test("MLP brief contract and non-hypothesizing requirements are explicit", () => {
  const brief = read(".core/skills/workflow/create-feature-brief.yaml");
  assert.match(brief, /    - Minimum Lovable Product/);
  assert.match(brief, /    - Product-Level Acceptance Criteria/);
  assert.match(read(".core/skills/ux/create-ux-brief.md"),
    /Do not originate[\s\S]*hypotheses or assumptions when used by UX Requirements Engineer/);
  for (const file of ["create-feature-brief", "write-documentation"]) {
    const contract = read(`.core/skills/workflow/${file}.yaml`);
    for (const status of ["Approved (verbal)", "Approved (automatic)",
      "Rejected (verbal)", "Rejected (automatic)"]) assert.ok(contract.includes(`    - ${status}`));
  }
});

test("early document revisions and final handoff preserve configured gate modes", () => {
  const agent = read(".core/agents/documentation-writer.agent.md");
  assert.match(agent, /Final feature handoff gate/);
  assert.match(agent, /earlier-phase updates[\s\S]*cannot bypass final QA approval/);
  assert.match(read(".core/skills/workflow/traceability-matrix.md"),
    /Authorized earlier-phase[\s\S]*Draft maintenance remains possible/);
  assert.match(read(".core/instructions/repository-rules.md"),
    /only an explicitly configured[\s\S]*automatic gate may record automatic approval/);
  assert.match(read(".core/skills/shared/resolve-approval.md"), /gate_order` \(currently 18\)/);
});

test("default approval uses one human phase review without manual status edits", () => {
  const config = JSON.parse(read(".core/configs/approval-presets.json"));
  const preset = config.presets.find((entry) => entry.name === "default");
  const artifactGates = preset.gates.filter((entry) => entry.gate === "Artifact approval");
  assert.equal(artifactGates.length, 10);
  assert.ok(artifactGates.every((gate) => gate.mode === "verbal"));
  const phaseEntry = preset.gates.find((entry) => entry.id === "phase-entry");
  assert.equal(phaseEntry.mode, "automatic");
  assert.equal(phaseEntry.recorded, "Prerequisites resolved");
  assert.equal(preset.gates.find((entry) => entry.id === "phase-skip").mode, "verbal");

  const approval = read(".core/skills/shared/resolve-approval.md");
  assert.match(approval, /Use `phase-review` once/);
  assert.match(approval, /code --reuse-window --goto/);
  assert.match(approval, /direct `Open` link/);
  assert.match(approval, /Ask once for the bundle decision/);
  assert.match(approval, /Rejected: <exact path> — <reason>/);
  assert.match(approval, /Do not re-request approval for unchanged,[\s\S]*already approved artifacts after rework/);
  assert.match(read(".core/templates/approval-review-message.md"),
    /Other listed verbal artifacts will be approved/);
  assert.match(read(".core/instructions/workflow.md"),
    /unchanged artifacts already approved in the bundle retain their approval/);
  assert.match(read("docs/ux-practitioner-guide.md"),
    /you do not need to edit status\s+fields for verbal approval/);
  for (const prompt of ["init-feature", "init-full-workflow", "init-analysis",
    "init-validation"]) {
    const text = read(`.core/prompts/workflow/${prompt}.md`);
    assert.match(text, /active preset/);
    assert.doesNotMatch(text, /Stop at each Phase Entry Gate/);
  }
});

test("all documentation path branches require authorization and final containment checks", () => {
  const paths = read(".core/skills/shared/resolve-docs-path.md");
  assert.match(paths, /Always execute Step 1A/);
  assert.match(paths, /skip only Step 1 — proceed to Step 1A/);
  assert.match(paths, /Before any path branch or folder creation/);
  assert.match(paths, /regardless of placement mode or cached configuration/);
  assert.match(paths, /Route the candidate to Step 5/);
  assert.match(paths, /resolve existing symlink ancestors/);
  assert.match(paths, /fallback cannot grant authorization/);
  assert.match(paths, /Construct `<dduxt-repo>\/<folder>\/<feature-name>\.md`/);
  assert.doesNotMatch(paths, /accepts any input, no validation|Do not validate custom paths|skip Steps 2–6/);
  assert.doesNotMatch(paths, /set `active-repo = DDUXT` and continue to 4C/);
});
