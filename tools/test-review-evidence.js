const assert = require("node:assert/strict");
const fs = require("node:fs");
const path = require("node:path");
const test = require("node:test");

const root = path.resolve(__dirname, "..");
const read = (file) => fs.readFileSync(path.join(root, file), "utf8").replace(/\s+/g, " ");
const policy = read(".core/instructions/visual-outputs.md");
const a11y = read(".core/skills/ux/review-accessibility.md");
const ref = "`.core/instructions/visual-outputs.md` § Finding Screenshots";

test("review work screenshots every visual finding from the actual target", () => {
  for (const phrase of ["## Finding Screenshots", "Every visual finding gets a screenshot",
    "before and after", "Never recreate, mock up or edit a screenshot into evidence",
    "keep the unmarked original", "<finding-id>-<before|after>-<environment-id>.png",
    "verify the file exists", "Screenshot: not captured — <reason>",
    "does not replace accessibility-tree"]) {
    assert.ok(policy.includes(phrase), phrase);
  }
  for (const file of [".core/skills/ux/review-accessibility.md",
    ".core/skills/ux/validate-design-system-conformance.md",
    ".core/skills/workflow/design-test-plan.md", ".core/agents/usability-qa.agent.md",
    ".core/templates/templates.md"]) {
    assert.ok(read(file).includes(ref), file);
  }
  assert.match(read(".core/agents/usability-qa.agent.md"), /Rule 16 still governs storage/);
});

test("representation review is advisory, evidence-bound and separate from WCAG", () => {
  assert.match(a11y, /## Representation Review \(advisory, not WCAG\)/);
  for (const id of ["R1", "R2", "R3", "R4", "R5", "R6", "R7"]) {
    assert.ok(a11y.includes(`| ${id} |`), id);
  }
  for (const phrase of ["never changes a WCAG status", "Do not score or percentage",
    "Unverified` until real feedback", "1.4.5, 1.1.1", "inferred identity attributes"]) {
    assert.ok(a11y.includes(phrase), phrase);
  }
});

test("Figma-GUI Designer constrains and reviews generated imagery of people", () => {
  const gui = read(".core/agents/figma-gui-designer.agent.md");
  for (const phrase of ["**Images of people.**", "confirm cost and use",
    "never infer or substitute a stock demographic", "distinct faces",
    "Representation Review (R1–R7)", "generation record",
    "Community acceptance stays unverified"]) {
    assert.ok(gui.includes(phrase), phrase);
  }
});

test("changed skills are versioned consistently", () => {
  const registry = fs.readFileSync(path.join(root, ".core/registry/skills.yaml"), "utf8");
  for (const name of ["review-accessibility", "validate-design-system-conformance"]) {
    const meta = fs.readFileSync(path.join(root, `.core/skills/ux/${name}.yaml`), "utf8");
    const entry = registry.match(new RegExp(`  - name: ${name}\\n([\\s\\S]*?)(?=  - name:|$)`))[1];
    for (const text of [meta, entry]) {
      assert.match(text, /version: "1\.1"/, name);
      assert.match(text, /lastModified: "2026-11-02"/, name);
    }
    const desc = (t) => t.match(/description: (".*")/)[1];
    assert.equal(desc(meta), desc(entry), name);
  }
});
