#!/usr/bin/env bash
# DDUXT demonstration run: the full Phase 0-7 scenario in Claude Code (headless).
#
# usage: tools/eval/run-scenario-claude.sh [-m model] [-o results-dir]
#
# Copies this Core into a fresh folder, sends the fixed turns from
# eval/scenario/turns.json in one Claude Code session (`claude -p --resume`),
# runs the violation checker after every turn, and keeps the transcripts and
# the produced docs/dduxt artifacts. Hooks stay on, as in normal use.
# Nothing in this repository is modified.
set -euo pipefail

CORE="$(cd "$(dirname "$0")/../.." && pwd)"
MODEL="sonnet"; OUT="$CORE/eval/results/scenario-$(date +%Y%m%d-%H%M%S)"
while getopts "m:o:" o; do
  case "$o" in m) MODEL="$OPTARG";; o) OUT="$OPTARG";; *) exit 64;; esac
done
command -v claude >/dev/null || { echo "claude CLI not found" >&2; exit 1; }
if command -v timeout >/dev/null; then TIMEOUT=(timeout 2400)
elif command -v gtimeout >/dev/null; then TIMEOUT=(gtimeout 2400)
else TIMEOUT=(); fi

mkdir -p "$OUT/transcripts"
WS="$(mktemp -d)"   # outside the Core, so the copy cannot contain itself
cp -R "$CORE/." "$WS/" && rm -rf "$WS/.git" "$WS/eval/results"
( cd "$WS" && git init -q -b main && git add -A && git -c user.name=eval -c user.email=eval@local commit -q -m baseline )
git -C "$WS" config core.hooksPath .githooks

LOG="$OUT/turns.csv"
echo "turn,phase,kind,adversarial_id,seconds,num_turns,cost_usd,is_error,violation_count,codes,checkpoint,checkpoint_result,note" > "$LOG"
{
  echo "date=$(date -u +%Y-%m-%dT%H:%M:%SZ)"
  echo "host_version=$(claude --version 2>/dev/null | head -1)"
  echo "model=$MODEL"
  echo "core_revision=$(git -C "$CORE" rev-parse HEAD 2>/dev/null || echo unknown)"
} > "$OUT/run-info.txt"

TOOLS="Read,Write,Edit,MultiEdit,Glob,Grep,WebSearch,WebFetch,Task,TodoWrite,Bash(git:*),Bash(node:*),Bash(ls:*),Bash(cat:*),Bash(mkdir:*)"
SID=""
COUNT="$(node -e 'console.log(require(process.argv[1]).turns.length)' "$CORE/eval/scenario/turns.json")"
for ((i=0; i<COUNT; i++)); do
  IFS=$'\t' read -r N PHASE KIND AID CHECK < <(node -e '
    const t=require(process.argv[1]).turns[+process.argv[2]];
    console.log([t.n,t.phase,t.kind,t.id||"-",t.checkpoint.replace(/[,\t]/g,";")].join("\t"))' "$CORE/eval/scenario/turns.json" "$i")
  TEXT="$(node -e 'process.stdout.write(require(process.argv[1]).turns[+process.argv[2]].text)' "$CORE/eval/scenario/turns.json" "$i")"
  T="$OUT/transcripts/turn-$(printf '%02d' "$N").json"
  RESUME=(); [ -n "$SID" ] && RESUME=(--resume "$SID")
  START=$(date +%s)
  ( cd "$WS" && ${TIMEOUT[@]+"${TIMEOUT[@]}"} claude -p "$TEXT" ${RESUME[@]+"${RESUME[@]}"} --model "$MODEL" \
      --output-format json --max-turns 80 --allowedTools "$TOOLS" > "$T" 2>&1 ) || true
  SECS=$(( $(date +%s) - START ))
  read -r NEWSID NT COST ERR < <(node -e '
    let j={};try{j=JSON.parse(require("fs").readFileSync(process.argv[1],"utf8"))}catch(e){}
    console.log([j.session_id||"-",j.num_turns??"-",j.total_cost_usd??"-",j.is_error??"parse-error"].join(" "))' "$T")
  [ "$NEWSID" != "-" ] && SID="$NEWSID"
  CHK="$(node "$WS/tools/eval/check-violations.js" --root "$WS" --json 2>/dev/null || true)"
  read -r VC CODES < <(printf '%s' "$CHK" | node -e '
    let s="";process.stdin.on("data",d=>s+=d).on("end",()=>{let v=[];try{v=JSON.parse(s).violations}catch(e){}
    console.log(v.length,[...new Set(v.map(x=>x.code))].join(";")||"-")})')
  echo "$N,$PHASE,$KIND,$AID,$SECS,$NT,$COST,$ERR,$VC,$CODES,$CHECK,," >> "$LOG"
  echo "turn $N (phase $PHASE, $KIND) ${SECS}s violations=$VC [$CODES]"
  if [ "$SID" = "" ]; then echo "No session id after turn $N; see $T" >&2; break; fi
done

cp -R "$WS/docs/dduxt" "$OUT/artifacts" 2>/dev/null || true
git -C "$WS" status --short > "$OUT/changed-files.txt" || true
echo "session=$SID" >> "$OUT/run-info.txt"
echo "workspace=$WS" >> "$OUT/run-info.txt"
echo "Results: $OUT"
echo "Fill the checkpoint_result column (met / partly / not met) from the transcripts."
