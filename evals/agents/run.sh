#!/bin/bash
# usage: [PLUGIN=<dir>] [MODEL=opus] run.sh <leak-scan|shell-diagnose|diff-review> [runs=3] [workroot]
# per run: fresh fixture -> claude -p -> check.sh. cwd of claude = fixture dir.
# PLUGIN unset: prompt.txt names the agent, the subagent transcript is graded (check.sh).
# PLUGIN=<dir> (output of evals/diet-build.sh): diet mode. Installed plugins and ~/.claude/rules are not loaded,
#   neutral prompt-diet.txt, the coordinator's final answer is graded (check-diet.sh). See docs/DIET.md.
set -u
A=$1; N=${2:-3}; ROOT=${3:-/tmp/agent-evals}; H=$(cd "$(dirname "$0")" && pwd)
TOOLS=(); while IFS= read -r l; do [ -n "$l" ] && TOOLS+=("$l"); done < "$H/$A/tools.txt"
ADD=""; [ -f "$H/$A/adddir.txt" ] && ADD="--add-dir $(eval echo "$(cat "$H/$A/adddir.txt")")"
if [ -n "${PLUGIN:-}" ]; then
  PLUGIN=$(cd "$PLUGIN" && pwd) || exit 1; export PLUGIN
  MODE=(--setting-sources project,local --plugin-dir "$PLUGIN" --model "${MODEL:-opus}" --output-format stream-json --verbose)
  PF=prompt-diet.txt; CK=check-diet.sh; EXT=jsonl
else
  MODE=(--plugin-dir "$H/../.." --output-format json ${MODEL:+--model "$MODEL"}); PF=prompt.txt; CK=check.sh; EXT=json
fi
for i in $(seq 1 "$N"); do
  D="$ROOT/$A/run$i"; rm -rf "$D"; mkdir -p "$D"
  bash "$H/$A/build.sh" "$D" >/dev/null || { echo "build failed"; exit 1; }
  . "$H/lib.sh"; snapshot "$D" > "$D/../snap$i.before"
  P=$(sed "s#{DIR}#$D#g" "$H/$A/$PF")
  ( cd "$D" && PYTHONDONTWRITEBYTECODE=1 claude -p --strict-mcp-config --permission-mode dontAsk \
      --max-budget-usd 1.5 $ADD --allowedTools "${TOOLS[@]}" "${MODE[@]}" "$P" > "$D/../out$i.$EXT" 2> "$D/../err$i.txt" )
  [ -z "${PLUGIN:-}" ] && echo "== $A run$i cost=$(jq -r .total_cost_usd "$D/../out$i.json")"
  bash "$H/$A/$CK" "$D" "$D/../out$i.$EXT" "$D/../snap$i.before" | tee "$D/../check$i.txt"
done
