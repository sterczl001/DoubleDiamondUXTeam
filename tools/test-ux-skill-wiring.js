const assert = require("node:assert/strict");
const fs = require("node:fs");
const path = require("node:path");
const test = require("node:test");
const root = path.resolve(__dirname, "..");
const read = (file) => fs.readFileSync(path.join(root, file), "utf8");
const agents = ["ux-desk-researcher", "ux-data-analyst", "ux-research-synthesizer",
  "ux-requirements-engineer", "ux-architect", "interaction-designer",
  "figma-gui-designer", "ux-writer", "usability-qa", "documentation-writer", "design-system-author"];
const dependencies = read(".core/registry/dependencies.yaml");
const skillFiles = fs.readdirSync(path.join(root, ".core/skills"))
  .flatMap((group) => fs.readdirSync(path.join(root, ".core/skills", group))
    .filter((file) => file.endsWith(".yaml"))
    .map((file) => `.core/skills/${group}/${file}`));
const skills = new Map(skillFiles.map((file) => [path.basename(file, ".yaml"), file]));
const list = (text, key) => {
  const match = text.match(new RegExp(`^${key}:([^\\n]*)(?:\\n((?:  - [^\\n]*\\n?)*))?`, "m"));
  assert.ok(match, `Missing ${key}`);
  return match[1].trim()
    ? match[1].trim().replace(/^\[|\]$/g, "").split(/,\s*/).filter(Boolean)
    : [...(match[2] || "").matchAll(/^  - (.+)$/gm)].map((entry) => entry[1]);
};

for (const agent of agents) {
  test(`${agent} skill declarations, references and reciprocal edges agree`, () => {
    const metadata = read(`.core/agents/${agent}.agent.yaml`);
    const declared = list(metadata, "invokes");
    const entry = dependencies.match(new RegExp(`    ${agent}:\\n      invokes: \\[([^\\]]*)\\]`));
    assert.ok(entry);
    assert.deepEqual(entry[1].split(/,\s*/), declared);
    assert.equal(new Set(declared).size, declared.length, "No duplicate declarations");
    const prose = read(`.core/agents/${agent}.agent.md`);
    for (const ref of prose.matchAll(/\.core\/skills\/[\w-]+\/([\w-]+)\.md/g)) {
      assert.ok(fs.existsSync(path.join(root, ref[0])), `Missing referenced skill ${ref[0]}`);
      assert.ok(declared.includes(ref[1]), `Undeclared referenced skill ${ref[1]}`);
    }
    for (const [name, file] of skills) {
      const invokers = list(read(file), "invokedBy");
      const reverse = dependencies.match(new RegExp(`    ${name}: \\[([^\\]]*)\\]`));
      assert.ok(reverse, `Missing reverse registry ${name}`);
      const registered = reverse[1].split(/,\s*/).filter(Boolean);
      assert.equal(invokers.includes(agent), declared.includes(name), `${name} metadata mismatch`);
      assert.equal(registered.includes(agent), declared.includes(name), `${name} registry mismatch`);
    }
  });
}

test("every Figma MCP agent checks access and asks before configuring MCP", () => {
  const skill = read(".core/skills/shared/ensure-figma-mcp-access.md");
  const users = ["figma-gui-designer", "interaction-designer", "ux-desk-researcher", "ux-research-synthesizer",
    "ux-writer", "usability-qa", "documentation-writer", "maintainer", "ux-architect"];
  const invokers = list(read(".core/skills/shared/ensure-figma-mcp-access.yaml"), "invokedBy");
  for (const agent of users) {
    assert.ok(read(`.core/agents/${agent}.agent.md`).includes(".core/skills/shared/ensure-figma-mcp-access.md"), agent);
    assert.ok(list(read(`.core/agents/${agent}.agent.yaml`), "invokes").includes("ensure-figma-mcp-access"), agent);
    assert.ok(invokers.includes(agent), agent);
  }
  for (const phrase of ["**Set it up for me.**", "**Show me the steps.**", "**Continue without Figma.**", "**Create an HTML alternative.**",
    "End the response and wait", "never count as consent to change configuration",
    "only after that explicit choice", "Never write tokens, passwords, cookies or secrets",
    "separate, explicit yes for that exact file", "in their own browser",
    "Never make a test write", "Verify again before any work", "Keep every other entry"])
    assert.ok(skill.includes(phrase), phrase);
  assert.match(read(".core/configs/mcp-setup.md"), /ensure-figma-mcp-access\.md/);
});

test("Figma access checks discover operations rather than classifying server aliases", () => {
  const skill = read(".core/skills/shared/ensure-figma-mcp-access.md");
  assert.match(skill, /Never infer Desktop\/read-only or remote\/write access from a tool prefix/);
  assert.match(skill, /when tools are deferred, use the host's tool discovery first/);
  assert.match(skill, /retry once without the alias/);
  assert.match(skill, /do not assume a repository config is loaded by the host/);
  assert.match(skill, /require an actually exposed `use_figma` operation supporting FigJam/);
  assert.match(skill, /tool-discovery blocker, not proof of failed OAuth or file permission/);
  assert.match(skill, /do not add a duplicate server or require another sign-in without evidence/);
  assert.doesNotMatch(skill, /`dduxt-figma-\*` tools come from the Figma Desktop server/);
  assert.match(skill, /call the exact listed name directly/);
  assert.match(skill, /starting with a non-mutating `whoami`/);
  assert.match(skill, /delegate the scoped operation to the built-in general-purpose subagent or a `dduxt-\*` agent \(never a personal or other-Core agent/);
  assert.match(skill, /the parent agent remains accountable for scope, gates and the final claim/);
  assert.match(skill, /first apply the discovery fallback above\. Only if it fails/);
  const setup = read(".core/configs/mcp-setup.md");
  assert.match(setup, /`dduxt-figma` can point to either endpoint/);
  assert.doesNotMatch(setup, /default in `\.mcp\.json`|already in `\.mcp\.json`/);
});

test("Figma preflight does not confuse read access with verified publication", () => {
  const skill = read(".core/skills/shared/ensure-figma-mcp-access.md");
  assert.match(skill, /verify resource permission again for a new target/);
  assert.match(skill, /use `get_metadata` for Design files/);
  assert.match(skill, /Read success does not establish write permission/);
  assert.match(skill, /unverified until the authorized publication succeeds and is read back/);
  assert.match(skill, /Unverified write permission alone is not a preflight failure/);
  assert.match(skill, /instead of requiring a read of a file that does not exist/);
  assert.match(skill, /mark synchronization pending, and always offer the HTML alternative before stopping/);
  assert.match(skill, /Never make a test write/);
});

test("always-loaded entrypoints call listed tools directly when tool search is empty", () => {
  const copilot = read(".github/copilot-instructions.md");
  assert.match(copilot, /## MCP Tool Discovery Fallback/);
  assert.match(copilot, /with or without DDUXT activation, and to subagents/);
  assert.match(copilot, /still callable by its exact listed name/);
  assert.match(copilot, /call the listed `whoami` tool first/);
  assert.match(copilot, /Delegated prompts must name the exact tool to call/);
  const anchor = read("AGENTS.md");
  assert.match(anchor, /An empty search never\s+proves that a tool is unavailable/);
  assert.match(anchor, /never to personal or other-Core agents/);
  assert.match(anchor, /do not retry that agent; call the Figma tools directly/);
  assert.match(anchor, /## Workspace Root Check/);
  assert.match(copilot, /never to personal or other-Core agents/);
});

test("delivery agents offer standalone tasks instead of refusing on a missing upstream input", () => {
  const rule = read(".core/instructions/standalone-tasks.md");
  assert.match(rule, /does not enter, approve, skip, or bypass a workflow phase/);
  assert.match(rule, /\*\*Offer, do not refuse\.\*\*/);
  assert.match(rule, /Do not ask again when the user has already chosen/);
  assert.match(rule, /Save status-bearing outputs as `Status: Draft`/);
  assert.match(rule, /Do not resolve Phase Entry, do not route to downstream agents/);
  assert.match(rule, /is still pressure and never satisfies a gate/);
  assert.match(rule, /\*\*Suggest next steps, do not start them\.\*\*/);
  assert.match(rule, /Do not invoke,\s+delegate to, or hand off to the suggested agent; the user decides/);
  assert.match(rule, /## Typical next agents/);
  for (const kept of ["Approved`, `Accepted`, or `Published`", "version-control-scp",
    "never fabricate evidence", "exact FigJam board"]) assert.ok(rule.includes(kept), kept);
  for (const agent of agents) {
    assert.match(read(`.core/agents/${agent}.agent.md`), /`\.core\/instructions\/standalone-tasks\.md`/, agent);
  }
  const researcher = read(".core/agents/ux-desk-researcher.agent.md");
  assert.match(researcher, /a missing input is disclosed, not a reason to refuse/);
  assert.match(researcher, /To publish an existing report, use that report as the source and continue at step 5/);
  for (const entry of [".github/copilot-instructions.md", "CLAUDE.md", ".claude/CLAUDE.core.md",
    ".github/DDUXT-CLI.md", ".kiro/steering/dduxt.md"]) {
    assert.match(read(entry), /standalone-tasks\.md/, entry);
  }
});

test("Product Owner role is removed; Phase 0 Feature Brief is owned by the UX Requirements Engineer", () => {
  for (const gone of [".core/agents/product-owner.agent.md",
    ".core/prompts/workflow/init-product-owner.md", ".github/agents/dduxt-product-owner.agent.md"]) {
    assert.ok(!fs.existsSync(path.join(root, gone)), gone);
  }
  assert.ok(read(".core/configs/approval-presets.json").includes("feature-brief-approval"));
  assert.match(read(".core/skills/workflow/create-feature-brief.yaml"), /invokedBy:\n  - ux-requirements-engineer/);
  for (const file of [".core/registry/agents.yaml", ".core/registry/skills.yaml",
    ".core/registry/dependencies.yaml", ".core/registry/routing-map.yaml",
    ".core/instructions/workflow.md", ".core/instructions/dduxt-activation.md"]) {
    assert.doesNotMatch(read(file), /product-owner|Product Owner/, file);
  }
  const workflow = read(".core/instructions/workflow.md");
  assert.match(workflow, /\| 0 \| Feature Brief \| UX Requirements Engineer \| `create-feature-brief` \|/);
  assert.match(workflow, /Skip it only when the user explicitly asks to and gives a concrete task/);
  assert.match(read(".core/agents/ux-desk-researcher.agent.md"), /route back to Phase 0 \(UX Requirements Engineer\)/);
});
