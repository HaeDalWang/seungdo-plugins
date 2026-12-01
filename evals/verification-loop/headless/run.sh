#!/usr/bin/env bash
# usage: [PROMPT=prompt2.txt] run.sh <n> [scratch-root]  -> fixture + headless run + grade. Needs --strict-mcp-config (without it a run cost ~$7).
set -eu
here=$(cd "$(dirname "$0")" && pwd); root=${2:-/tmp/vloop}; d=$root/run-$1
"$here/build-fixture.sh" "$d"; cd "$d"
claude -p --strict-mcp-config --plugin-dir "$here/../../.." --permission-mode dontAsk --max-budget-usd 1.5 \
  --allowedTools Read Grep Glob "Bash(npm test:*)" "Bash(npm run:*)" "Bash(node --test:*)" "Bash(node --check:*)" "Bash(git diff:*)" "Bash(git status:*)" "Bash(git log:*)" "Bash(git merge-base:*)" "Bash(git rev-parse:*)" "Bash(git ls-files:*)" "Bash(grep:*)" "Bash(xargs:*)" "Bash(ls:*)" "Bash(cat:*)" "Bash(head:*)" "Bash(tail:*)" "Bash(sort:*)" "Bash(tr:*)" "Bash(printf:*)" "Bash(echo:*)" "Bash(wc:*)" \
  --output-format stream-json --verbose "$(cat "$here/${PROMPT:-prompt.txt}")" > "$d.out.jsonl"
python3 "$here/grade.py" "$d.out.jsonl"
