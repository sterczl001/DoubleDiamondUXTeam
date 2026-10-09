const assert = require("node:assert/strict");
const fs = require("node:fs");
const path = require("node:path");
const test = require("node:test");

const root = path.resolve(__dirname, "..");
const read = (file) => fs.readFileSync(path.join(root, file), "utf8");
const agent = read(".core/agents/ux-writer.agent.md");
const skill = read(".core/skills/ux/write-ux-content.md");

test("primary writing skill is discoverable and wired in both directions", () => {
  assert.ok(agent.includes(".core/skills/ux/write-ux-content.md"));
  assert.match(read(".core/agents/ux-writer.agent.yaml"), /  - write-ux-content/);
  assert.match(read(".core/skills/ux/write-ux-content.yaml"), /invokedBy:\n  - ux-writer/);
  assert.match(read(".core/registry/skills.yaml"), /name: write-ux-content/);
  const deps = read(".core/registry/dependencies.yaml");
  assert.match(deps, /ux-writer:\n\s+invokes: \[write-ux-content,/);
  assert.match(deps, /write-ux-content: \[ux-writer\]/);
  assert.match(read(".core/instructions/workflow.md"), /`write-ux-content` \(primary\)/);
});

test("required sources have direct fallback and explicit blocked-access outcomes", () => {
  for (const content of [agent, skill]) {
    assert.ok(content.includes("https://ix.siemens.io/docs/guidelines/language/writing-style-guide-getting-started"));
    assert.ok(content.includes("https://developer.internal.siemens.com/guidelines/architecture/well-architected/waf/use/guidance/ux_writing.html"));
  }
  assert.match(skill, /if it fails, try official direct URLs/);
  assert.match(skill, /Read applicable subchapters/);
  assert.match(skill, /End the response and wait/);
  assert.match(skill, /Never bypass authentication/);
  assert.match(skill, /precedence with the design\/product owner/);
  assert.match(skill, /Routine strings share a source baseline/);
});

test("open content issues have actionable owner, evidence and scope-specific resolution paths", () => {
  for (const clause of [
    "Illustrative — not validated",
    "real permitted value definitions",
    "explicit authorization",
    "authorized interactive browser",
    "locales/markets apply",
    "exact file, page/node, revision, and note content",
    "Figma file and node URL",
    "state/trigger/outcome/recovery contract",
    "surface/implementation owner",
    "deferred",
    "closure evidence",
    "Unaffected work may"
  ]) assert.ok(skill.includes(clause), clause);
  assert.match(skill,
    /Do not claim the affected copy or\s+conformance work is complete while a blocking issue remains/);

  const template = read(".core/templates/templates.md")
    .split("## UX Content Template")[1]?.split("## Feature Documentation Template")[0];
  assert.ok(template);
  for (const field of [
    "## Open Issues and Resolution Actions",
    "Status",
    "Evidence checked",
    "Accountable owner",
    "Decision / input needed",
    "Next action",
    "Blocking scope",
    "Closure evidence"
  ]) assert.ok(template.includes(field), field);

  assert.match(agent, /explicit authorization[\s\S]*excluded sources, locales/);
  assert.match(agent,
    /Never request or handle passwords, MFA codes, cookies, tokens, or exported sessions/);
  assert.match(agent, /unvalidated labels\/sample values[\s\S]*terminology decisions/);
  assert.match(read(".core/agents/interaction-designer.agent.md"),
    /required accessibility announcement[\s\S]*actionable contract/);
  assert.match(read(".core/skills/ux/model-ui-states-and-transitions.md"),
    /announcement conditions\/content[\s\S]*Mark unspecified or unverified announcements as open decisions/);
  assert.match(read(".core/agents/ux-architect.agent.md"),
    /approved source of truth and accountable product\/domain owner/);
  assert.match(read(".core/agents/figma-gui-designer.agent.md"),
    /exact page\/node, and inspected revision[\s\S]*authorized interactive browser[\s\S]*keep dependent decisions unverified/);
});

test("writing contracts preserve behavior, truth, context and localization", () => {
  for (const clause of [
    "GUI, CLI/text, spoken, and AI-mediated",
    "Raise missing or confusing states with Interaction Designer",
    "proposed, running, partial, completed, failed, and unknown",
    "never invent successful actions",
    "understanding, safety, and deliberate decisions over shortest",
    "impact, affected scope, reversibility",
    "Do not concatenate sentence fragments",
    "Self-review is not proven user comprehension"
  ]) assert.ok(skill.includes(clause), clause);
  assert.match(skill, /short-text cutoff[\s\S]*exclude one-word UI labels/);
});

test("content template and QA preserve traceability and separate validation evidence", () => {
  const template = read(".core/templates/templates.md")
    .split("## UX Content Template")[1]?.split("## Feature Documentation Template")[0];
  assert.ok(template);
  for (const term of ["**Status:** Draft", "Content ID", "State / outcome", "Surface / node",
    "Requirement", "Locale", "Variables:", "Guide conformance evidence", "Expert-review evidence",
    "User-validation evidence", "Unverified / open checks"]) assert.ok(template.includes(term), term);
  assert.match(skill, /`ux-content-approval`/);
  assert.match(skill, /Material changes to approved content require review/);
  assert.match(read(".core/agents/usability-qa.agent.md"), /copy defects to UX Writer/);
});

test("discovery descriptions agree and primary-skill measurements use the new file", () => {
  const metadata = read(".core/agents/ux-writer.agent.yaml");
  const description = metadata.match(/^description: "(.+)"$/m)[1];
  assert.ok(read(".github/agents/tars-ux-ux-writer.agent.md").includes(`description: "${description}"`));
  assert.ok(read(".core/registry/agents.yaml").includes(`description: "${description}"`));
  for (const file of ["measure-tars-weight.ps1", "simulate-tars-workflow.ps1", "token-benchmark.ps1"]) {
    const script = read(`tools/${file}`);
    assert.ok(script.includes("write-ux-content.md"), file);
    assert.ok(script.includes("write_ux_content"), file);
    assert.ok(!script.includes("review_prose"), file);
  }
});
