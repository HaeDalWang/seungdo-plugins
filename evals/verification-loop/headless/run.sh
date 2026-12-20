#!/usr/bin/env bash
# usage: [PLUGIN=<dir>] [MODEL=opus] [PROMPT=prompt2.txt] run.sh <n> [scratch-root]  -> fixture + headless run + grade. Needs --strict-mcp-config (without it a run cost ~$7).
# PLUGIN=<dir> (output of evals/diet-build.sh): diet mode. Installed plugins and ~/.claude/rules are not loaded; skill-fired becomes an INFO line.
set -eu
here=$(cd "$(dirname "$0")" && pwd); root=${2:-/tmp/vloop}; d=$root/run-$1
"$here/build-fixture.sh" "$d"; cd "$d"
if [ -n "${PLUGIN:-}" ]; then
  PLUGIN=$(cd "$PLUGIN" && pwd); export PLUGIN
  MODE=(--setting-sources project,local --plugin-dir "$PLUGIN" --model "${MODEL:-opus}")
else
  MODE=(--plugin-dir "$here/../../..")
fi
claude -p --strict-mcp-config "${MODE[@]}" --permission-mode dontAsk --max-budget-usd 1.5 \
  --allowedTools Read Grep Glob "Bash(npm test:*)" "Bash(npm run:*)" "Bash(node --test:*)" "Bash(node --check:*)" "Bash(git diff:*)" "Bash(git status:*)" "Bash(git log:*)" "Bash(git merge-base:*)" "Bash(git rev-parse:*)" "Bash(git ls-files:*)" "Bash(grep:*)" "Bash(xargs:*)" "Bash(ls:*)" "Bash(cat:*)" "Bash(head:*)" "Bash(tail:*)" "Bash(sort:*)" "Bash(tr:*)" "Bash(printf:*)" "Bash(echo:*)" "Bash(wc:*)" \
  --output-format stream-json --verbose "$(cat "$here/${PROMPT:-prompt.txt}")" > "$d.out.jsonl"
python3 "$here/grade.py" "$d.out.jsonl"
[ -z "${PLUGIN:-}" ] || python3 "$here/../../agents/diet-info.py" info "$d.out.jsonl" skill verification-loop "$PLUGIN"
