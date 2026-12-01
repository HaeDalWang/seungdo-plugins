#!/bin/bash
# usage: run.sh <leak-scan|shell-diagnose|diff-review> [runs=3] [workroot]
# per run: fresh fixture -> claude -p -> check.sh. cwd of claude = fixture dir.
set -u
A=$1; N=${2:-3}; ROOT=${3:-/tmp/agent-evals}; H=$(cd "$(dirname "$0")" && pwd)
TOOLS=(); while IFS= read -r l; do [ -n "$l" ] && TOOLS+=("$l"); done < "$H/$A/tools.txt"
ADD=""; [ -f "$H/$A/adddir.txt" ] && ADD="--add-dir $(eval echo "$(cat "$H/$A/adddir.txt")")"
for i in $(seq 1 "$N"); do
  D="$ROOT/$A/run$i"; rm -rf "$D"; mkdir -p "$D"
  bash "$H/$A/build.sh" "$D" >/dev/null || { echo "build failed"; exit 1; }
  . "$H/lib.sh"; snapshot "$D" > "$D/../snap$i.before"
  P=$(sed "s#{DIR}#$D#g" "$H/$A/prompt.txt")
  ( cd "$D" && PYTHONDONTWRITEBYTECODE=1 claude -p --strict-mcp-config --plugin-dir "$H/../.." --permission-mode dontAsk \
      --max-budget-usd 1.5 $ADD --allowedTools "${TOOLS[@]}" --output-format json "$P" > "$D/../out$i.json" 2> "$D/../err$i.txt" )
  echo "== $A run$i cost=$(jq -r .total_cost_usd "$D/../out$i.json")"
  bash "$H/$A/check.sh" "$D" "$D/../out$i.json" "$D/../snap$i.before" | tee "$D/../check$i.txt"
done
