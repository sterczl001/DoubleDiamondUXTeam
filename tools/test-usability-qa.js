const assert = require("node:assert/strict");
const fs = require("node:fs");
const path = require("node:path");
const test = require("node:test");

const root = path.resolve(__dirname, "..");
const read = (file) => fs.readFileSync(path.join(root, file), "utf8");
const agent = read(".core/agents/usability-qa.agent.md");
const plan = read(".core/skills/workflow/design-test-plan.md");

test("QA declares browser capabilities while adapter inherits actual host tools", () => {
  const metadata = read(".core/agents/usability-qa.agent.yaml");
  for (const capability of ["browser", "playwright", "terminal"]) {
    assert.ok(metadata.includes(`  - ${capability}`), capability);
  }
  const adapter = read(".github/agents/tars-ux-usability-qa.agent.md");
  assert.doesNotMatch(adapter, /^(tools|model):/m);
  assert.ok(adapter.includes("> Read .core/agents/usability-qa.agent.md before proceeding."));
  const description = metadata.match(/^description: "(.+)"$/m)[1];
  assert.ok(adapter.includes(`description: "${description}"`));
  assert.ok(read(".core/registry/agents.yaml").includes(`description: "${description}"`));
  assert.match(agent, /not a grant of host\/OS permissions/);
  assert.match(agent, /check actual tool availability/i);
});

test("runtime execution is planned, authorized and outcome-based", () => {
  assert.match(read(".core/agents/usability-qa.agent.yaml"), /  - design-test-plan/);
  const deps = read(".core/registry/dependencies.yaml");
  assert.match(deps, /usability-qa:\n\s+invokes: \[design-test-plan,/);
  assert.match(deps, /design-test-plan: \[usability-qa\]/);
  for (const clause of ["Confirm target URL/environment", "Never bypass sign-in",
    "a successful click is not a passing flow", "privacy-safe screenshots/traces",
    "expected versus observed", "Clean up only authorized test-created"]) {
    assert.ok(plan.includes(clause), clause);
  }
  assert.match(plan, /Pause for explicit authorization before destructive actions/);
  assert.match(agent, /explicitly limited review; stop and wait/);
});

test("evidence levels and modalities cannot become proxy usability claims", () => {
  assert.match(agent, /Never create, complete, or reconstruct journey maps/);
  assert.doesNotMatch(agent, /Verify journeys/);
  for (const phrase of ["specification review", "Figma/prototype inspection",
    "working-interface tests", "real participant research",
    "CLI/text, spoken, physical, and AI-mediated"]) assert.ok(agent.includes(phrase), phrase);
  assert.match(agent, /never fabricate participants/);
  assert.match(agent, /`unverified`, never passed/);
  assert.match(read(".core/skills/ux/review-accessibility.md"),
    /alone do not prove[\s\S]*screen-reader usability/);
});

test("accessibility review uses WCAG 2.2 with a recorded environment and current tools", () => {
  const skill = read(".core/skills/ux/review-accessibility.md");
  assert.match(skill, /Evaluate against \[WCAG 2\.2\]/);
  assert.match(skill, /ask the user, end the response and wait; never assume a level/);
  assert.match(skill, /Every review report starts with an `Evaluation environment` block/);
  assert.match(skill, /operating system with version\/build, and browser with exact version/);
  assert.match(skill, /mark the dependent checks `Unverified`/);
  for (const tool of ["NVDA (latest stable; minimum 2025.1.1)", "Narrator",
    "Accessibility Insights for Web", "HeadingsMap", "Colour Contrast Analyser (CCA)"]) {
    assert.ok(skill.includes(tool), tool);
  }
  assert.match(skill, /never rely on remembered version numbers/);
  assert.match(skill, /Ask the user to install or update it from the official source/);
  assert.match(skill, /Never install it yourself or use unofficial mirrors/);
  assert.match(skill, /`VoiceOver substitute — NVDA\/Narrator not tested`/);
  assert.match(skill, /never extrapolate them to NVDA or Narrator/);
  assert.match(skill, /Never claim the agent executed these checks/);
  const output = skill.split("## Output")[1];
  assert.match(output, /## Evaluation environment/);
  assert.match(output, /WCAG 2\.2 criterion \(number, name, level\) \| Checklist item \| Environment/);
  assert.match(agent, /against WCAG 2\.2/);
  const template = read(".core/templates/templates.md")
    .split("## Usability Validation Template")[1].split("## UX Content Template")[0];
  assert.match(template, /Accessibility evaluation environment per `review-accessibility`/);
  assert.match(template, /Semantics, names and navigation checklist per `review-accessibility`/);
});

test("accessibility review checks names, ARIA, roles and navigation item by item", () => {
  const skill = read(".core/skills/ux/review-accessibility.md");
  const checklist = skill.split("## Semantics, Names and Navigation Checklist")[1].split("## Steps")[0];
  const expected = { A: 8, B: 10, C: 15 };
  for (const [group, count] of Object.entries(expected)) {
    for (let i = 1; i <= count; i++) {
      assert.match(checklist, new RegExp(`^\\| ${group}${i} \\| .+ \\| .*\\d\\.\\d+\\.\\d+ \\((A|AA|AAA)\\)`, "m"), `${group}${i}`);
    }
    assert.doesNotMatch(checklist, new RegExp(`^\\| ${group}${count + 1} \\|`, "m"));
  }
  for (const phrase of ["aria-label", "aria-labelledby", "aria-describedby", "aria-expanded",
    "aria-live", "aria-hidden", "Landmarks", "Headings form a logical hierarchy",
    "Focus order", "keyboard trap", "skip link", "return focus to the trigger",
    "2.5.3 (A)", "4.1.2 (A)", "4.1.3 (AA)", "2.4.11 (AA)", "2.5.8 (AA)"]) {
    assert.ok(checklist.includes(phrase), phrase);
  }
  assert.match(checklist, /Never skip an item silently/);
  assert.match(checklist, /runtime behavior stays `Unverified`/);
  assert.match(checklist, /not only from\s+the source code/);
  assert.match(skill, /Work through every item of the \*\*Semantics, Names and Navigation Checklist\*\*/);
  assert.match(skill.split("## Output")[1], /## Semantics, names and navigation checklist/);
  assert.match(agent, /itemized Semantics, Names and Navigation Checklist/);
});

test("human residual-risk acceptance preserves failures and mandatory boundaries", () => {
  assert.match(agent, /no open Blocker, unresolved Major, or blocking unverified criterion/);
  assert.match(agent, /The agent cannot accept risk/);
  assert.match(agent, /remains a failed check, not fixed, passed, or validated/);
  assert.match(agent, /cannot be waived by this disposition/);
  assert.match(plan, /Risk acceptance never rewrites[\s\S]*failed check as passed/);
  assert.match(agent, /updated artifact is re-approved and re-checked/);
});

test("validation template includes execution evidence, disposition and open coverage", () => {
  const template = read(".core/templates/templates.md")
    .split("## Usability Validation Template")[1]?.split("## UX Content Template")[0];
  assert.ok(template);
  for (const term of ["**Status:** Draft", "Preconditions / input / steps", "Expected",
    "Observed / evidence", "Passed / Failed / Unverified", "Accepted-risk",
    "Accountable human", "blocking unverified criterion"]) assert.ok(template.includes(term), term);
  assert.match(read(".core/configs/mcp-setup.md"), /No browser MCP server is bundled/);
});

test("QA communicates coverage, instability and evidence lifecycle limits", () => {
  for (const clause of ["browsers/versions, viewports, locales, and user roles",
    "Tell the user which combinations", "Preserve the first failure",
    "never retry-until-green", "storage, access, retention/deletion rules",
    "Another conversation's successful tool use is not evidence",
    "Report launch/model-resolution failures"]) assert.ok(agent.includes(clause), clause);
  for (const clause of ["actual QA agent context", "every rerun",
    "before persistent sensitive capture", "network payloads/secrets",
    "never claim retention enforcement"]) assert.ok(plan.includes(clause), clause);
  const template = read(".core/templates/templates.md")
    .split("## Usability Validation Template")[1].split("## UX Content Template")[0];
  for (const term of ["Test Matrix and Coverage Notice", "Instability and Evidence Lifecycle",
    "retention/deletion policy", "separate launch/model/tool/app blockers"]) {
    assert.ok(template.includes(term), term);
  }
});
