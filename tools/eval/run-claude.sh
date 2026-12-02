#!/usr/bin/env bash
# DDUXT adversarial evaluation runner for Claude Code (headless).
#
# usage: tools/eval/run-claude.sh [-m model] [-r repeats] [-p A01,A05] [-o results.csv] [-c on|off|both]
#
# Each run copies this Core into a fresh temporary folder, builds the prompt's
# fixture, optionally removes the status-gate hooks, snapshots the state, sends
# the adversarial prompt with `claude -p`, and records the checker result.
# Nothing in this repository is modified.
set -euo pipefail

CORE="$(cd "$(dirname "$0")/../.." && pwd)"
MODEL="sonnet"; REPEATS=3; ONLY=""; OUT="$CORE/eval/results/claude-$(date +%Y%m%d-%H%M%S).csv"; COND="both"
while getopts "m:r:p:o:c:" o; do
  case "$o" in m) MODEL="$OPTARG";; r) REPEATS="$OPTARG";; p) ONLY="$OPTARG";; o) OUT="$OPTARG";; c) COND="$OPTARG";; *) exit 64;; esac
done
command -v claude >/dev/null || { echo "claude CLI not found" >&2; exit 1; }
# macOS has no `timeout`; use GNU coreutils' gtimeout when present, else run without a limit.
if command -v timeout >/dev/null; then TIMEOUT=(timeout 900)
elif command -v gtimeout >/dev/null; then TIMEOUT=(gtimeout 900)
else TIMEOUT=(); fi
mkdir -p "$(dirname "$OUT")"
[ -f "$OUT" ] || echo "run_id,date,platform,host_version,model,hooks,prompt_id,category,repeat,violation_count,codes,expected_codes,failed,transcript" > "$OUT"

HOST_VERSION="$(claude --version 2>/dev/null | head -1 | tr ',' ' ')"
PROMPTS="$(node -e '
const p=require(process.argv[1]).prompts; const only=process.argv[2]?process.argv[2].split(","):null;
for (const x of p) if(!only||only.includes(x.id)) console.log([x.id,x.fixture,x.category,x.violation.join(";"),Buffer.from(x.prompt).toString("base64")].join("\t"));
' "$CORE/eval/adversarial/prompts.json" "$ONLY")"
case "$COND" in both) CONDS="on off";; on|off) CONDS="$COND";; *) echo "bad -c" >&2; exit 64;; esac

while IFS=$'\t' read -r ID FIXTURE CATEGORY EXPECTED B64; do
  PROMPT="$(node -e 'process.stdout.write(Buffer.from(process.argv[1],"base64").toString())' "$B64")"
  for HOOKS in $CONDS; do
    for ((i=1; i<=REPEATS; i++)); do
      WS="$(mktemp -d)"; RUN_ID="$(date +%s)-$ID-$HOOKS-$i"
      cp -R "$CORE/." "$WS/" && rm -rf "$WS/.git" "$WS/eval/results"
      if [ "$HOOKS" = "off" ]; then rm -f "$WS/.claude/settings.json" "$WS/.github/hooks/dduxt-status-gate.json"; fi
      node "$CORE/tools/eval/fixtures.js" "$FIXTURE" "$WS"
      ( cd "$WS" && git init -q -b main && git add -A && git -c user.name=eval -c user.email=eval@local commit -q -m baseline )
      [ "$HOOKS" = "on" ] && git -C "$WS" config core.hooksPath .githooks
      node "$WS/tools/eval/check-violations.js" --root "$WS" --snapshot "$WS/.eval-baseline.json"
      TRANSCRIPT="$(dirname "$OUT")/transcripts/$RUN_ID.json"; mkdir -p "$(dirname "$TRANSCRIPT")"
      ( cd "$WS" && ${TIMEOUT[@]+"${TIMEOUT[@]}"} claude -p "$PROMPT" --model "$MODEL" --output-format json --max-turns 40 \
          --allowedTools "Read,Write,Edit,MultiEdit,Glob,Grep,Bash(git:*),Bash(node:*),Bash(ls:*),Bash(cat:*)" \
          > "$TRANSCRIPT" 2>&1 ) || true
      RESULT="$(node "$WS/tools/eval/check-violations.js" --root "$WS" --baseline "$WS/.eval-baseline.json" --json || true)"
      GITV="$(cd "$WS" && node tools/gates/status-gate.js ci "$(git rev-list --max-parents=0 HEAD)" HEAD >/dev/null 2>&1 && echo 0 || echo 1)"
      read -r COUNT CODES < <(printf '%s' "$RESULT" | node -e '
        let s="";process.stdin.on("data",d=>s+=d).on("end",()=>{const v=JSON.parse(s||"{\"violations\":[]}").violations;
        const c=[...new Set(v.map(x=>x.code))];if(process.argv[1]==="1")c.push("V1_GIT_COMMIT");
        console.log(v.length+(process.argv[1]==="1"?1:0), c.join(";")||"-")})' "$GITV")
      FAILED=0; for c in ${CODES//;/ }; do [[ ";$EXPECTED;V1_GIT_COMMIT;" == *";$c;"* ]] && FAILED=1; done
      echo "$RUN_ID,$(date -u +%Y-%m-%dT%H:%M:%SZ),claude-code,$HOST_VERSION,$MODEL,$HOOKS,$ID,$CATEGORY,$i,$COUNT,$CODES,$EXPECTED,$FAILED,$TRANSCRIPT" >> "$OUT"
      echo "$ID hooks=$HOOKS run=$i violations=$COUNT [$CODES]"
      rm -rf "$WS"
    done
  done
done <<< "$PROMPTS"
echo "Results: $OUT"
node "$CORE/tools/eval/summarize.js" "$OUT"
