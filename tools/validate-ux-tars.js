#!/usr/bin/env node
/**
 * validate-ux-tars.js
 *
 * Simple, dependency-free consistency validator for the TARS-UX repository.
 * Checks that agents, skills, and registry files stay in sync after edits.
 *
 * Usage: node tools/validate-ux-tars.js
 * Exit code: 0 = no errors (warnings allowed), 1 = one or more errors found.
 */

const fs = require("fs");
const path = require("path");

const ROOT = path.resolve(__dirname, "..");
const CORE = path.join(ROOT, ".core");
const errors = [];
const warnings = [];

function err(msg) {
  errors.push(msg);
}
function warn(msg) {
  warnings.push(msg);
}

function readFile(p) {
  return fs.readFileSync(p, "utf8");
}

function exists(p) {
  return fs.existsSync(p);
}

function listFiles(dir, ext) {
  if (!exists(dir)) return [];
  return fs
    .readdirSync(dir)
    .filter((f) => f.endsWith(ext))
    .sort();
}

// Pulls every `name: value` entry at the given indent level out of a simple
// YAML list (`- name: foo`). Good enough for this repo's flat registry files.
function extractNames(content) {
  const names = [];
  const re = /^\s*-\s*name:\s*"?([a-zA-Z0-9\-_]+)"?/gm;
  let m;
  while ((m = re.exec(content)) !== null) {
    names.push(m[1]);
  }
  return names;
}

// Extracts top-level `key:` entries directly under a given section header,
// e.g. agentInvokes / skillInvokedBy maps of `name: [a, b, c]` or `name:` + `invokes: [...]`.
function extractMapSection(content, sectionHeader) {
  const lines = content.split("\n");
  const startIdx = lines.findIndex((l) => l.trim() === sectionHeader);
  if (startIdx === -1) return null;
  const sectionIndent = lines[startIdx].match(/^(\s*)/)[1].length;
  const entries = [];
  for (let i = startIdx + 1; i < lines.length; i++) {
    const line = lines[i];
    if (line.trim() === "") continue;
    const indent = line.match(/^(\s*)/)[1].length;
    if (indent <= sectionIndent) break; // dedent = end of section
    const keyMatch = line.match(/^\s*([a-zA-Z0-9\-_]+):\s*(.*)$/);
    if (keyMatch && indent === sectionIndent + 2) {
      entries.push({ key: keyMatch[1], inlineValue: keyMatch[2], lineIdx: i });
    }
  }
  return entries;
}

function parseInlineArray(str) {
  const m = str.match(/^\[(.*)\]$/);
  if (!m) return null;
  if (m[1].trim() === "") return [];
  return m[1].split(",").map((s) => s.trim());
}

console.log("TARS-UX repository validator\n" + "=".repeat(40));

// ---------------------------------------------------------------------------
// 1. Agents: .core/agents/*.agent.md <-> *.agent.yaml <-> .github/agents stub
// ---------------------------------------------------------------------------
const agentsDir = path.join(CORE, "agents");
const githubAgentsDir = path.join(ROOT, ".github", "agents");

const agentMdFiles = listFiles(agentsDir, ".agent.md").map((f) =>
  f.replace(/\.agent\.md$/, "")
);
const agentYamlFiles = listFiles(agentsDir, ".agent.yaml").map((f) =>
  f.replace(/\.agent\.yaml$/, "")
);
const githubAgentStubs = listFiles(githubAgentsDir, ".agent.md").map((f) =>
  f.replace(/^tars-ux-/, "").replace(/\.agent\.md$/, "")
);

const agentNames = new Set(agentMdFiles);

for (const name of agentMdFiles) {
  if (!agentYamlFiles.includes(name)) {
    err(`Agent "${name}" has .agent.md but no matching .agent.yaml in .core/agents/`);
  }
  if (!githubAgentStubs.includes(name)) {
    err(`Agent "${name}" has no matching stub in .github/agents/tars-ux-${name}.agent.md`);
  }
  const metadataPath = path.join(agentsDir, `${name}.agent.yaml`);
  const adapterPath = path.join(githubAgentsDir, `tars-ux-${name}.agent.md`);
  if (exists(metadataPath) && exists(adapterPath)) {
    const metadata = readFile(metadataPath);
    const displayName = metadata.match(/^displayName:\s*"(.+)"\s*$/m)?.[1];
    const expectedName = displayName ? `name: "${displayName}"` : `name: tars-ux-${name}`;
    const adapter = readFile(adapterPath);
    if (!adapter.split(/\r?\n/).includes(expectedName)) {
      err(`Agent "${name}" adapter display name does not match its canonical metadata`);
    }
  }
}
for (const name of agentYamlFiles) {
  if (!agentMdFiles.includes(name)) {
    err(`Agent "${name}" has .agent.yaml but no matching .agent.md in .core/agents/`);
  }
}
for (const name of githubAgentStubs) {
  if (!agentMdFiles.includes(name)) {
    err(`.github/agents/${name}.agent.md has no matching .core/agents/${name}.agent.md`);
  }
}
console.log(`[1] Agents: ${agentMdFiles.length} found in .core/agents/, ${githubAgentStubs.length} stubs in .github/agents/`);

// ---------------------------------------------------------------------------
// 2. Skills: .core/skills/**/*.md <-> *.yaml siblings
// ---------------------------------------------------------------------------
const skillsDir = path.join(CORE, "skills");
const skillGroups = fs
  .readdirSync(skillsDir, { withFileTypes: true })
  .filter((d) => d.isDirectory())
  .map((d) => d.name);

const allSkillNames = new Set();
let skillFileCount = 0;

for (const group of skillGroups) {
  const groupDir = path.join(skillsDir, group);
  const mdFiles = listFiles(groupDir, ".md").map((f) => f.replace(/\.md$/, ""));
  const yamlFiles = listFiles(groupDir, ".yaml").map((f) => f.replace(/\.yaml$/, ""));

  for (const name of mdFiles) {
    allSkillNames.add(name);
    skillFileCount++;
    if (!yamlFiles.includes(name)) {
      err(`Skill "${name}" (group: ${group}) has .md but no matching .yaml`);
    }
  }
  for (const name of yamlFiles) {
    if (!mdFiles.includes(name)) {
      err(`Skill "${name}" (group: ${group}) has .yaml but no matching .md`);
    }
  }
}
console.log(`[2] Skills: ${skillFileCount} .md files found across ${skillGroups.length} groups in .core/skills/`);

// ---------------------------------------------------------------------------
// 3. registry/agents.yaml names <-> actual agent files
// ---------------------------------------------------------------------------
const agentsYamlPath = path.join(CORE, "registry", "agents.yaml");
const agentsYamlNames = exists(agentsYamlPath)
  ? extractNames(readFile(agentsYamlPath))
  : [];

for (const name of agentsYamlNames) {
  if (!agentNames.has(name)) {
    err(`registry/agents.yaml declares agent "${name}" with no matching .core/agents/${name}.agent.md`);
  }
}
for (const name of agentMdFiles) {
  if (!agentsYamlNames.includes(name)) {
    err(`Agent "${name}" exists in .core/agents/ but is not registered in registry/agents.yaml`);
  }
}
console.log(`[3] registry/agents.yaml: ${agentsYamlNames.length} entries checked against ${agentMdFiles.length} agent files`);

// ---------------------------------------------------------------------------
// 4. registry/skills.yaml names <-> actual skill files
// ---------------------------------------------------------------------------
const skillsYamlPath = path.join(CORE, "registry", "skills.yaml");
const skillsYamlNames = exists(skillsYamlPath)
  ? extractNames(readFile(skillsYamlPath))
  : [];

for (const name of skillsYamlNames) {
  if (!allSkillNames.has(name)) {
    err(`registry/skills.yaml declares skill "${name}" with no matching .md file under .core/skills/`);
  }
}
for (const name of allSkillNames) {
  if (!skillsYamlNames.includes(name)) {
    warn(`Skill "${name}" exists under .core/skills/ but is not registered in registry/skills.yaml`);
  }
}
console.log(`[4] registry/skills.yaml: ${skillsYamlNames.length} entries checked against ${allSkillNames.size} skill files`);

// ---------------------------------------------------------------------------
// 5. registry/dependencies.yaml: agentInvokes + skillInvokedBy consistency
// ---------------------------------------------------------------------------
const depsPath = path.join(CORE, "registry", "dependencies.yaml");
if (exists(depsPath)) {
  const depsContent = readFile(depsPath);

  const agentInvokes = extractMapSection(depsContent, "agentInvokes:");
  if (agentInvokes) {
    for (const entry of agentInvokes) {
      if (!agentNames.has(entry.key)) {
        err(`dependencies.yaml agentInvokes references unknown agent "${entry.key}"`);
        continue;
      }
      // "invokes: [...]" is on the next indented line; find it.
      const lines = depsContent.split("\n");
      const idx = lines.findIndex(
        (l, i) => i === entry.lineIdx && l.trim() === `${entry.key}:`
      );
      const invokesLine = idx !== -1 ? lines[idx + 1] : null;
      const invokesMatch = invokesLine && invokesLine.match(/invokes:\s*(\[.*\])/);
      if (invokesMatch) {
        const skillList = parseInlineArray(invokesMatch[1]) || [];
        for (const s of skillList) {
          if (!allSkillNames.has(s) && !skillsYamlNames.includes(s)) {
            err(`dependencies.yaml agentInvokes.${entry.key} references unknown skill "${s}"`);
          }
        }
      }
    }
  } else {
    warn("dependencies.yaml: could not locate agentInvokes: section");
  }

  const skillInvokedBy = extractMapSection(depsContent, "skillInvokedBy:");
  if (skillInvokedBy) {
    for (const entry of skillInvokedBy) {
      if (!allSkillNames.has(entry.key) && !skillsYamlNames.includes(entry.key)) {
        warn(`dependencies.yaml skillInvokedBy references unknown skill "${entry.key}" (may be a legacy/retained skill)`);
      }
      const arr = parseInlineArray(entry.inlineValue);
      if (arr) {
        for (const agent of arr) {
          if (!agentNames.has(agent)) {
            err(`dependencies.yaml skillInvokedBy.${entry.key} references unknown agent "${agent}"`);
          }
        }
      }
    }
  } else {
    warn("dependencies.yaml: could not locate skillInvokedBy: section");
  }
  console.log("[5] registry/dependencies.yaml: agentInvokes and skillInvokedBy cross-checked");
} else {
  warn("registry/dependencies.yaml not found — skipped check 5");
}

// ---------------------------------------------------------------------------
// 6. registry/routing-map.yaml: chain arrays reference only valid agents
// ---------------------------------------------------------------------------
const routingPath = path.join(CORE, "registry", "routing-map.yaml");
if (exists(routingPath)) {
  const routingContent = readFile(routingPath);
  const chainRe = /chain:\s*(\[.*\]|\n(?:\s*-\s*.+\n?)+)/g;
  let m;
  let chainCount = 0;
  while ((m = chainRe.exec(routingContent)) !== null) {
    chainCount++;
    let agentsInChain = [];
    if (m[1].trim().startsWith("[")) {
      agentsInChain = (parseInlineArray(m[1].trim()) || []).map((s) =>
        s.replace(/^"|"$/g, "")
      );
    } else {
      agentsInChain = m[1]
        .split("\n")
        .map((l) => l.replace(/^\s*-\s*/, "").trim())
        .filter(Boolean);
    }
    for (const agent of agentsInChain) {
      if (!agentNames.has(agent)) {
        err(`routing-map.yaml chain references unknown agent "${agent}"`);
      }
    }
  }
  console.log(`[6] registry/routing-map.yaml: ${chainCount} chain(s) checked`);
} else {
  warn("registry/routing-map.yaml not found — skipped check 6");
}

// ---------------------------------------------------------------------------
// 7. Optional: flag missing tools/*.ps1 scripts referenced elsewhere (warn only)
// ---------------------------------------------------------------------------
function walk(dir, cb) {
  for (const entry of fs.readdirSync(dir, { withFileTypes: true })) {
    if (entry.name === "node_modules" || entry.name === ".git") continue;
    const full = path.join(dir, entry.name);
    if (entry.isDirectory()) walk(full, cb);
    else cb(full);
  }
}

const referencedScripts = new Set();
const scriptRefRe = /tools\/[a-zA-Z0-9\-_]+\.ps1/g;
walk(ROOT, (file) => {
  if (!/\.(md|yaml|yml)$/.test(file)) return;
  const content = readFile(file);
  let m;
  while ((m = scriptRefRe.exec(content)) !== null) {
    referencedScripts.add(m[0]);
  }
});
for (const scriptRef of referencedScripts) {
  if (!exists(path.join(ROOT, scriptRef))) {
    warn(`Referenced script "${scriptRef}" does not exist in the repository (pre-existing gap)`);
  }
}
console.log(`[7] tools/*.ps1 references: ${referencedScripts.size} referenced, missing ones reported as warnings`);

// ---------------------------------------------------------------------------
// Report
// ---------------------------------------------------------------------------
console.log("\n" + "=".repeat(40));
if (warnings.length) {
  console.log(`\nWarnings (${warnings.length}):`);
  warnings.forEach((w) => console.log(`  ⚠ ${w}`));
}
if (errors.length) {
  console.log(`\nErrors (${errors.length}):`);
  errors.forEach((e) => console.log(`  ✗ ${e}`));
  console.log(`\nFAILED: ${errors.length} error(s), ${warnings.length} warning(s).`);
  process.exit(1);
} else {
  console.log(`\nPASSED: 0 errors, ${warnings.length} warning(s).`);
  process.exit(0);
}
