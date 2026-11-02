const assert = require("node:assert/strict");
const fs = require("node:fs");
const path = require("node:path");
const test = require("node:test");
const root = path.resolve(__dirname, "..");
const read = (file) => fs.readFileSync(path.join(root, file), "utf8");
const compact = (text) => text.replace(/\s+/g, " ");
const plan = read(".core/skills/workflow/design-test-plan.md");
const walkthrough = compact(plan.split("## Optional Persona-Based AI Walkthrough")[1]
  .split("## Authorized Browser and Playwright Execution")[0]);
const agent = compact(read(".core/agents/usability-qa.agent.md"));
const template = compact(read(".core/templates/templates.md")
  .split("## Usability Validation Template")[1].split("## UX Content Template")[0]);

test("walkthrough requires explicit user decisions before execution without changing gates", () => {
  for (const field of ["Persona and task", "Urgency / time pressure",
    "Five-second check", "Cultural / nationality relevance"]) {
    assert.ok(walkthrough.includes(field), field);
  }
  for (const clause of ["one focused user form/question", "Reuse explicit task-specific answers",
    "ask only for missing details", "Never infer answers", "silently default missing choices",
    "end the response and wait", "God Mode and automatic approval presets",
    "Record answers, scope, decision source/date", "Reconfirm changed inputs",
    "do not waive required runtime, accessibility or participant checks",
    "not a new agent, phase, journey map, or approval gate"]) {
    assert.ok(walkthrough.includes(clause), clause);
  }
  assert.match(agent, /Walkthrough choices belong to the user/);
  assert.match(agent, /before execution, obtain the user's persona\/task inputs/i);
});

test("urgency and cultural analysis are bounded by task evidence, not stereotypes", () => {
  for (const clause of ["Explicitly none", "actual task deadline/pressure",
    "legitimate purpose and limits", "Explicitly no or yes",
    "supporting sources and evidence gaps", "Do not invent deadlines, scarcity or pressure",
    "Nationality, age, gender or attachment labels do not establish psychology or behavior",
    "without dropping independently required localization/accessibility checks"]) {
    assert.ok(walkthrough.includes(clause), clause);
  }
});

test("five-second opt-out, AI heuristic and real participant methods stay distinct", () => {
  for (const clause of ["If the five-second option is no, do not run or report that check",
    "untimed first-impression heuristic", "not a measured five-second test",
    "actual participants, timed exposure and recorded responses",
    "mark it unverified and request a scope decision; never silently simulate it",
    "never an automatic Blocker"]) assert.ok(walkthrough.includes(clause), clause);
});

test("walkthrough preserves step evidence, persona limits, comparison and re-verification", () => {
  for (const clause of ["persona/task card", "analyst-only specification knowledge",
    "Observed interface / evidence", "Simulated persona interpretation (hypothesis)",
    "not fabricated participant quotes", "not a fixed scroll distance",
    "differing environments and conflicting needs", "the QA agent does not redesign",
    "proposed real validation method", "comparable persona/task/start-state conditions",
    "old/new target revisions", "analyst familiarity as a limitation",
    "A simulated success is not a usability pass"]) {
    assert.ok(walkthrough.includes(clause), clause);
  }
});

test("QA report, discovery and skill metadata expose the procedure consistently", () => {
  for (const clause of ["Optional Persona Walkthrough", "User decisions, source/date",
    "urgency/time pressure", "five-second check", "cultural/nationality relevance",
    "Observed interface / evidence", "Simulated persona interpretation (hypothesis)",
    "Before/after", "owning agent and proposed real validation"]) {
    assert.ok(template.includes(clause), clause);
  }
  const metadata = read(".core/skills/workflow/design-test-plan.yaml");
  assert.match(metadata, /version: "1.1"/);
  const description = metadata.match(/^description: "(.+)"$/m)[1];
  assert.ok(read(".core/registry/skills.yaml").includes(`description: "${description}"`));
  assert.match(agent, /use only for authorized test-script code/i);
  assert.match(plan, /Save status-bearing test plans as `Status: Draft`/);
  assert.match(read("docs/ux-practitioner-guide.md"), /Optional persona-based AI walkthrough/);
});
