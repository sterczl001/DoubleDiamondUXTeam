const PREFIX = /^DDUXT(?=$|[\s:])/;
const guidance = "Double Diamond Support Team (DDUXT): activate on the explicit DDUXT command prefix "
  + "or a selected dduxt-* agent. Prose mentions of DDUXT never activate it. "
  + "Read AGENTS.md and .core/instructions/dduxt-activation.md when activated. "
  + "Never merge Core instructions; use separate sessions as in docs/coexistence.md.";

function isUxCommand(input) {
  return typeof input === "string" && PREFIX.test(input.trimStart());
}

function hookResult(kind, event) {
  if (kind === "session") {
    return { hookSpecificOutput: { hookEventName: "SessionStart", additionalContext: guidance } };
  }
  if (kind !== "prompt") throw new Error(`Unsupported UX hook kind: ${kind}`);
  if (typeof event.prompt !== "string") throw new Error("UX prompt hook requires a string prompt");
  if (!isUxCommand(event.prompt)) return {};
  return { systemMessage: "DDUXT command detected. " + guidance };
}

if (require.main === module) {
  let input = "";
  process.stdin.setEncoding("utf8");
  process.stdin.on("data", (chunk) => { input += chunk; });
  process.stdin.on("end", () => {
    try {
      const event = JSON.parse(input);
      if (!event || typeof event !== "object" || Array.isArray(event)) {
        throw new Error("UX hook input must be a JSON object");
      }
      process.stdout.write(JSON.stringify(hookResult(process.argv[2], event)) + "\n");
    } catch (error) {
      process.stderr.write(`DDUXT hook failed: ${error.message}\n`);
      process.exitCode = 1;
    }
  });
}

module.exports = { isUxCommand, hookResult };
