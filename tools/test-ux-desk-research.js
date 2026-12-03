const assert = require("node:assert/strict");
const fs = require("node:fs");
const path = require("node:path");
const test = require("node:test");

const root = path.resolve(__dirname, "..");
const read = (file) => fs.readFileSync(path.join(root, file), "utf8");
const agent = read(".core/agents/ux-desk-researcher.agent.md");
const plan = read(".core/skills/ux/plan-ux-desk-research.md");
const synthesis = read(".core/skills/ux/synthesize-ux-research.md");

test("Desk Research keeps a search log and never drops a required brief section", () => {
  assert.match(agent, /Keep a `Search log` section/);
  assert.match(agent, /never reconstruct queries from memory/);
  assert.match(agent, /Quick source review, Research questions, Search log, Sources actually reviewed/);
  assert.match(agent, /write `missing: <reason>` with an owner/);
});

test("Desk Research distinguishes inspected sources from channel coverage and leads", () => {
  assert.match(agent, /distinct `Sources actually reviewed` table/);
  assert.match(agent, /one row per source opened and inspected/);
  assert.match(agent, /search-result snippets alone do not count as reviewed sources/);
  assert.match(synthesis, /## Sources actually reviewed/);
  assert.match(synthesis, /## Source-channel coverage and access limitations/);
  assert.match(synthesis, /including sources that[\s\S]*provided no relevant evidence/);
  assert.match(plan, /separate `Sources actually reviewed` inventory/);
});

test("SharePoint research is bounded to authorized local sync files with verified provenance", () => {
  const compact = (text) => text.replace(/\s+/g, " ");
  const setup = compact(read(".core/configs/mcp-setup.md"));
  const guide = compact(read("docs/ux-practitioner-guide.md"));
  const researcher = compact(agent);
  const planText = compact(plan);
  const synthesisText = compact(synthesis);
  assert.match(researcher, /authorized local SharePoint library synchronized through OneDrive/);
  assert.match(researcher, /Ask the user to identify the exact synchronized folder/);
  assert.match(researcher, /do not crawl unrelated directories/);
  assert.match(researcher, /at least one requested file can actually be read/);
  assert.match(researcher, /retain the original SharePoint URL when the user or file provides one/);
  assert.match(researcher, /does not grant access to ordinary SharePoint sites or document libraries/);
  assert.match(planText, /exact user-selected SharePoint sync folder/);
  assert.match(planText, /Selected-folder or selected-file access is not tenant-wide search/);
  assert.match(synthesisText, /a local path is not an original SharePoint URL/);
  assert.match(setup, /This is a\s+local-file workflow, not an MCP integration/);
  assert.match(setup, /does not add a separate AI connector, grant\s+access/);
  assert.match(setup, /do not silently install Work IQ or another connector/);
  assert.match(guide, /OneDrive-synchronized local/);
  assert.match(guide, /does not create a new MCP connection, grant permissions/);
  assert.doesNotMatch(read(".mcp.json"), /workiq|sharepoint/i);
});

test("relevant visual examples require verified local images or explicit gaps", () => {
  assert.match(agent, /save an authorized image or screenshot/);
  assert.match(agent, /Verify image files and links before saving/);
  assert.match(agent, /never create a placeholder link/);
  assert.match(plan, /a permitted local image for each relevant example/);
  assert.match(synthesis, /link or embed the actual file using a relative path/);
  assert.match(synthesis, /Follow third-party licensing intake/);
  assert.match(synthesis, /specific reason and resulting gap/);
});

test("Desk Research pilot puts a compact, evidence-linked review before research details", () => {
  const output = synthesis.split("## Output")[1]?.split("## Handoff")[0];
  assert.ok(output);
  const quickReview = output.indexOf("## Quick source review");
  const details = output.indexOf("## Research details");
  const inventory = output.indexOf("## Sources actually reviewed");
  assert.ok(quickReview >= 0 && details > quickReview && inventory > details);
  const review = output.slice(quickReview, details);
  for (const field of [
    "Decision supported", "Finding / evidence ID (link to detail)",
    "Source ID (direct link) and inspected scope", "What was observed",
    "Interpretation / recommendation", "Confidence and main limitation",
    "Local visual evidence or specific gap", "Inspected:",
    "Not inspected / blocked:", "Material contradictions",
    "Your decision / next check:", "accountable owner", "evidence needed"
  ]) assert.ok(review.includes(field), field);
  assert.match(output, /\*\*Status:\*\* Draft/);
  assert.match(agent, /This pilot applies only to Desk Research/);
  assert.match(plan, /Collect exact locators, inspected scope and visual evidence/);
});

test("quick review preserves full evidence and gates without overstating inspected scope", () => {
  assert.match(synthesis, /Never hide a material contradiction or access\/visual gap/);
  assert.match(synthesis, /not just a homepage or bibliography/);
  assert.match(synthesis, /If an exact deep link is unavailable/);
  assert.match(synthesis, /Verify that its IDs, links, images and claims match/i);
  assert.match(synthesis, /opening a source means its whole content was reviewed/);
  assert.match(synthesis, /quick scan replaces the required artifact review/);
  assert.match(plan, /do not create a separate summary artifact or review gate/);
  assert.match(synthesis, /complete reviewed-source inventory, findings and catalog/);
});

test("Desk Research asks for the exact FigJam target before publishing the quick review", () => {
  assert.match(agent, /Never choose the destination yourself: ask the user exactly where the report goes/);
  assert.match(agent, /skipping the board for this run\. Then end the response and wait/);
  assert.match(agent, /Write only to the confirmed target/);
  assert.match(agent, /Load `figma-use` and `figma-use-figjam` before any `use_figma` call/);
  assert.match(agent, /Read back the created nodes and take a screenshot/);
  assert.match(agent, /A successful write response alone is not proof/);
  assert.match(agent, /Do not overwrite or rearrange unrelated board content/);
  assert.match(agent, /The Markdown brief stays authoritative; the board is a navigation companion, never approval or status evidence/);
  assert.match(agent, /`synchronization pending`/);
  assert.match(agent, /`write-documentation` — reuse § Versioned Updates and FigJam Companion/);
  assert.match(read(".core/agents/ux-desk-researcher.agent.yaml"), /- write-documentation/);
  const output = synthesis.split("## Output")[1]?.split("## Handoff")[0];
  const review = output.slice(output.indexOf("## Quick source review"), output.indexOf("## Research details"));
  assert.match(review, /### FigJam review board/);
  assert.match(review, /skipped by user/);
  assert.match(synthesis, /exact board and section the user confirmed/);
  assert.match(synthesis, /instead of implying the board was published/);
});

test("Desk Research permits scoped FigJam publication without modifying research sources", () => {
  assert.match(agent, /Does not modify product Figma designs or source libraries/);
  assert.match(agent, /does not prohibit editing the user-confirmed FigJam research companion/);
  assert.match(agent, /read-only, least-privilege access for source collection/);
  assert.match(agent, /does not authorize changes to source files or libraries/);
  assert.match(agent, /reuse it when required by the discovered tool schema/);
  assert.match(agent, /discover deferred tools by operation/);
  assert.match(agent, /direct call of the exact listed tool name, then subagent/);
  assert.match(agent, /exact discovery, sign-in, target-read or publication blocker/);
  assert.doesNotMatch(agent, /Use read-only, least-privilege access\./);
});

test("research evidence review checks support and reports limitations without approving the draft", () => {
  const review = synthesis.split("## Research evidence review")[1].split("## Output")[0];
  assert.match(review, /specific permitted source passage/);
  assert.match(review, /working link, citation, or upstream report\s+alone is not proof/);
  assert.match(review, /Correct or remove unsupported factual claims/);
  assert.match(review, /clearly labeled hypothesis or question/);
  assert.match(review, /severity, correction or\s+outstanding limitation/);
  assert.match(review, /Correct high issues and\s+recheck affected claims/);
  assert.match(review, /decision-critical issue cannot be resolved/);
  assert.match(review, /verified with limitations/);
  assert.match(review, /not approval, a new gate, or proof of truth/);
  assert.match(synthesis, /Status: <verified \| verified with limitations \| blocked>/);
  assert.match(agent, /verification status separately from approval/);
});

test("source comparison and parallel research are conditional and preserve access boundaries", () => {
  const review = synthesis.split("## Research evidence review")[1].split("## Output")[0];
  assert.match(review, /multiple sources address a decision-relevant question/);
  assert.match(review, /supporting\s+source IDs and locators, conflicting source IDs and locators/);
  assert.match(review, /Do not equate\s+silence with agreement/);
  assert.match(review, /state why instead of inventing one/);
  assert.match(plan, /optional parallel research only for\s+substantial, independent work units/);
  assert.match(plan, /execution-mode caps, safety and phase gates/);
  assert.match(plan, /continue\s+sequentially where possible and report missing coverage/);
});
