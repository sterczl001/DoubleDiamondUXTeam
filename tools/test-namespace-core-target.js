const assert = require("node:assert/strict");
const fs = require("node:fs");
const os = require("node:os");
const path = require("node:path");
const { spawnSync } = require("node:child_process");
const test = require("node:test");
const { assertUxCore } = require("./check-ux-core");
const root = path.resolve(__dirname, "..");

test("Core root check accepts UX and rejects other, missing or ambiguous identities", () => {
  assert.equal(assertUxCore(root), fs.realpathSync(root));
  const fixture = fs.mkdtempSync(path.join(os.tmpdir(), "tars-ux-identity-"));
  try {
    const configs = path.join(fixture, ".core/configs");
    fs.mkdirSync(configs, { recursive: true });
    const config = path.join(configs, "tars-config.yaml");
    for (const input of [
      "coreIdentity:\n  coreId: tars-core\n",
      "version: 1\n",
      "coreIdentity:\n  coreId: tars-ux-core\n  coreId: tars-core\n",
      "coreIdentity:\n  coreId: tars-ux-core\ncoreIdentity:\n  coreId: tars-ux-core\n"
    ]) {
      fs.writeFileSync(config, input);
      assert.throws(() => assertUxCore(fixture));
      const result = spawnSync(process.execPath, [path.join(__dirname, "check-ux-core.js"), fixture],
        { encoding: "utf8" });
      assert.equal(result.status, 1);
      assert.match(result.stderr, /TARS-UX Core check failed/);
    }
    fs.writeFileSync(config, "coreIdentity:\n  coreId: \"tars-ux-core\"\n");
    assert.equal(assertUxCore(fixture), fs.realpathSync(fixture));
  } finally {
    fs.rmSync(path.join(fixture, ".core/configs/tars-config.yaml"));
    fs.rmdirSync(path.join(fixture, ".core/configs"));
    fs.rmdirSync(path.join(fixture, ".core"));
    fs.rmdirSync(fixture);
  }
});

test("mutating Core scripts check the selected identity before writes", () => {
  for (const file of ["sync-platform-stubs", "setup-configs", "manage-approval-config",
    "context-runtime", "self-repair", "build-registry"]) {
    const text = fs.readFileSync(path.join(__dirname, `${file}.ps1`), "utf8");
    assert.ok(text.includes("'check-ux-core.js'"), file);
    assert.ok(text.includes("if ($LASTEXITCODE -ne 0)"), file);
  }
});
