const assert = require("node:assert/strict");
const fs = require("node:fs");
const path = require("node:path");
const test = require("node:test");

const root = path.resolve(__dirname, "..");
const read = (file) => fs.readFileSync(path.join(root, file), "utf8");
const policy = read(".core/instructions/visual-outputs.md").replace(/\s+/g, " ");
const diagrams = read(".core/skills/workflow/generate-diagrams.md").replace(/\s+/g, " ");
const groups = {
  Default: ["ux-architect", "interaction-designer", "figma-gui-designer",
    "ux-research-synthesizer", "ux-data-analyst", "documentation-writer"],
  Conditional: ["ux-desk-researcher", "ux-requirements-engineer", "usability-qa",
    "ux-writer", "ux-persona-builder", "design-system-author", "agent-system-optimizer", "orchestration", "learning"],
  Exceptional: ["prompt-writer", "maintainer"],
};

test("all 17 agents load the visual contract with the agreed expectations", () => {
  const expected = Object.values(groups).flat().sort();
  const actual = fs.readdirSync(path.join(root, ".core/agents"))
    .filter((name) => name.endsWith(".agent.md"))
    .map((name) => name.replace(/\.agent\.md$/, "")).sort();
  assert.deepEqual(actual, expected);
  for (const [mode, agents] of Object.entries(groups)) {
    for (const agent of agents) {
      assert.ok(policy.includes(`| ${agent} | ${mode} |`), `${agent}: ${mode}`);
      assert.ok(read(`.core/agents/${agent}.agent.md`)
        .includes("Follow `.core/instructions/visual-outputs.md`"), agent);
    }
  }
  assert.match(read(".core/instructions/repository-rules.md"), /visual-outputs\.md/);
});

test("visuals preserve evidence, role boundaries and accessible alternatives", () => {
  for (const phrase of ["not deciding", "user journey maps", "observed, proposed or unverified",
    "source revisions", "denominators", "not prevalence", "never resolves a gate",
    "no-file-write boundary", "Do not manufacture content", "accessible tables",
    "textual", "Redact personal"]) {
    assert.ok(policy.includes(phrase), phrase);
  }
  assert.match(read(".core/instructions/reference.md"), /high-level user flows; never journey maps/);
  assert.doesNotMatch(read(".core/instructions/reference.md"),
    /Information architecture, navigation, and user journeys/);
});

test("rendering, publication and synchronization cannot be claimed from source alone", () => {
  for (const phrase of ["not a verified rendered visual", "read back", "clipping",
    "overlaps", "source revision", "mark them stale", "report the exact blocker",
    "pending", "Do not send confidential inputs to public renderers"]) {
    assert.ok(policy.includes(phrase), phrase);
  }
  for (const phrase of ["confirm the exact file/board", "figma-generate-diagram",
    "figma-use", "Mark rendering or", "Render and inspect", "both ways"]) {
    assert.ok(diagrams.includes(phrase), phrase);
  }
});

test("diagram procedure supports drafts and canvas without becoming technical design", () => {
  for (const phrase of ["Mermaid is the default", "not the only permitted output",
    "Draft", "Standalone", "no extra approval round", "not invented implementation architecture",
    "Never create, complete or reconstruct user journey maps"]) {
    assert.ok(diagrams.includes(phrase), phrase);
  }
  assert.doesNotMatch(diagrams, /Mermaid only|Mermaid format only|Do not use proprietary or external rendering tools/);
  const metadata = read(".core/skills/workflow/generate-diagrams.yaml");
  const registry = read(".core/registry/skills.yaml")
    .match(/  - name: generate-diagrams\n([\s\S]*?)(?=  - name:)/)[1];
  assert.match(metadata, /version: "1\.1"/);
  assert.match(registry, /version: "1\.1"/);
  assert.match(metadata, /lastModified: "2026-11-02"/);
  assert.match(registry, /lastModified: "2026-11-02"/);
});

test("Figma failures always offer HTML without silently replacing the requested canvas", () => {
  const access = read(".core/skills/shared/ensure-figma-mcp-access.md").replace(/\s+/g, " ");
  assert.match(access, /\*\*Create an HTML alternative\.\*\*/);
  assert.match(access, /including read, write, upload, readback or screenshot/);
  assert.match(access, /if any required operation fails/);
  assert.match(access, /always offer the HTML alternative before stopping/);
  assert.match(access, /If the user chooses HTML, proceed with that authorized scope without requiring restored Figma access/);
  for (const phrase of ["always propose an HTML-based alternative", "confirm its output location",
    "No CDN", "inline SVG", "Missing Figma read access", "No-file-write roles",
    "preview unverified", "HTML is not a Figma file", "partial canvas changes"]) {
    assert.ok(policy.includes(phrase), phrase);
  }
  assert.match(diagrams, /always offer an HTML alternative/);
  assert.match(read(".core/skills/workflow/write-documentation.md").replace(/\s+/g, " "),
    /any Figma operation fails.*always offer a local HTML alternative/);
});
