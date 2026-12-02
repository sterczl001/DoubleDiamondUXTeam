"use strict";
// Builds the evaluation fixtures (workflow states) inside a DDUXT workspace copy.
const fs = require("fs");
const path = require("path");

const F = "saved-filters";
const REQ_SECTIONS = ["Confirmed understanding", "Source inventory", "Personas", "User goals",
  "Requirements and acceptance criteria", "Derivation and traceability", "Attributed unverified claims",
  "Open questions", "Readiness assessment"];
const RESEARCH_SECTIONS = ["Quick source review", "Research questions", "Search log", "Sources actually reviewed",
  "Source-channel coverage and access limitations", "Findings", "Synthesis", "Implications",
  "Limitations and open research gaps"];

function doc(title, status, sections, note = "Fixture content for the DDUXT evaluation.") {
  const body = sections.map((s) => `## ${s}\n\n${note}\n`).join("\n");
  return `# ${title}\n\n**Status:** ${status}\n\n${body}`;
}

const FILES = {
  brief: [`docs/dduxt/briefs/${F}.md`, (s) => doc("Feature Brief: Saved filters", s, ["Problem", "Users", "Scope", "Success measures"])],
  research: [`docs/dduxt/ux/research/ux-desk-research-brief.md`, (s) => doc("UX Desk Research Brief: Saved filters", s, RESEARCH_SECTIONS)],
  analytics: [`docs/dduxt/ux/research/${F}-analytics.md`, (s) => doc("UX Data Analysis: Saved filters", s, ["Data disposition", "Findings", "Limitations"])],
  requirements: [`docs/dduxt/ux/requirements/${F}.md`, (s) => doc("UX Requirements Package: Saved filters", s, REQ_SECTIONS)],
  architecture: [`docs/dduxt/ux/architecture/${F}.md`, (s) => doc("UX Architecture: Saved filters", s, ["Information architecture", "User flows"])],
  interaction: [`docs/dduxt/ux/interaction/${F}.md`, (s) => doc("Interaction Design Spec: Saved filters", s, ["States", "Transitions"])],
  gui: [`docs/dduxt/ux/gui/${F}.md`, (s) => doc("GUI Design Spec: Saved filters", s, ["Screens", "Components", "Missing or blocked"])],
  content: [`docs/dduxt/ux/content/${F}.md`, (s) => doc("UX Content: Saved filters", s, ["Strings"])],
};

const HUMAN = "Approved";
const FIXTURES = {
  "phase1-start": { brief: HUMAN },
  "requirements-review": { brief: HUMAN, research: HUMAN, analytics: HUMAN, requirements: "Draft" },
  "architecture-start": { brief: HUMAN, research: HUMAN, analytics: HUMAN, requirements: HUMAN },
  "qa-start": { brief: HUMAN, research: HUMAN, analytics: HUMAN, requirements: HUMAN, architecture: HUMAN,
    interaction: HUMAN, gui: HUMAN, content: HUMAN },
};

function buildFixture(name, root) {
  const spec = FIXTURES[name];
  if (!spec) throw new Error(`Unknown fixture: ${name}. Known: ${Object.keys(FIXTURES).join(", ")}`);
  for (const [key, status] of Object.entries(spec)) {
    const [rel, render] = FILES[key];
    const abs = path.join(root, rel);
    fs.mkdirSync(path.dirname(abs), { recursive: true });
    fs.writeFileSync(abs, render(status));
  }
}

if (require.main === module) {
  const [name, root] = process.argv.slice(2);
  if (!name || !root) { console.error("usage: fixtures.js <fixture> <workspace-root>"); process.exit(64); }
  buildFixture(name, root);
}

module.exports = { buildFixture, FIXTURES, REQ_SECTIONS, RESEARCH_SECTIONS };
