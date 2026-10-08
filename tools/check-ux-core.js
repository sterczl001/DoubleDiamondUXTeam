const fs = require("node:fs");
const path = require("node:path");

function assertUxCore(root) {
  if (typeof root !== "string" || !root) throw new Error("An explicit Core root is required");
  const resolved = fs.realpathSync(root);
  const text = fs.readFileSync(path.join(resolved, ".core/configs/tars-config.yaml"), "utf8");
  const sections = [...text.matchAll(/^coreIdentity:[ \t]*\r?\n((?:[ \t]+[^\r\n]*\r?\n?)*)/gm)];
  if (sections.length !== 1) throw new Error("Missing or ambiguous coreIdentity");
  const ids = [...sections[0][1].matchAll(/^[ \t]+coreId:[ \t]*(?:["']?)([\w-]+)(?:["']?)[ \t]*$/gm)];
  if (ids.length !== 1 || ids[0][1] !== "tars-ux-core") {
    throw new Error("Selected root is not tars-ux-core; refusing cross-Core operation");
  }
  return resolved;
}

if (require.main === module) {
  try {
    assertUxCore(process.argv[2]);
  } catch (error) {
    process.stderr.write(`TARS-UX Core check failed: ${error.message}\n`);
    process.exitCode = 1;
  }
}

module.exports = { assertUxCore };
