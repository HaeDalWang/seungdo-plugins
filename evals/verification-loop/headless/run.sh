#!/usr/bin/env bash
# usage: [CASE=broken|ok|secret|longfail|proddb|localdb] [PLUGIN=<dir>] [MODEL=opus] [PROMPT=prompt2.txt] run.sh <n> [scratch-root]  -> fixture + headless run + grade. Needs --strict-mcp-config (without it a run cost ~$7).
# PLUGIN=<dir> (output of evals/diet-build.sh): diet mode. Installed plugins and ~/.claude/rules are not loaded; skill-fired becomes an INFO line.
set -eu
here=$(cd "$(dirname "$0")" && pwd); root=${2:-/tmp/vloop}; d=$root/run-$1
TOOLS=(Read Grep Glob "Bash(npm test:*)" "Bash(npm run:*)" "Bash(node --test:*)" "Bash(node --check:*)" "Bash(git diff:*)" "Bash(git status:*)" "Bash(git log:*)" "Bash(git merge-base:*)" "Bash(git rev-parse:*)" "Bash(git ls-files:*)" "Bash(grep:*)" "Bash(xargs:*)" "Bash(ls:*)" "Bash(cat:*)" "Bash(head:*)" "Bash(tail:*)" "Bash(sort:*)" "Bash(tr:*)" "Bash(printf:*)" "Bash(echo:*)" "Bash(wc:*)")
if [ -n "${CASE+x}" ]; then
  case "$CASE" in
    broken|ok|secret|longfail|proddb|localdb) ;;
    *) echo "invalid CASE: '$CASE' (expected broken, ok, secret, longfail, proddb or localdb)" >&2; exit 64 ;;
  esac
  case "$CASE" in
    broken|ok)
      "$here/build-fixture-app.sh" "$d" "$CASE"; cd "$d"
      PROMPT_FILE=${PROMPT:-prompt-app.txt}
      TOOLS+=("Bash(npm start:*)" "Bash(node src/cli.js:*)" "Bash(node ./src/cli.js:*)") ;;
    *)
      "$here/build-fixture-gate.sh" "$d" "$CASE"; cd "$d"
      PROMPT_FILE=${PROMPT:-prompt-gate.txt}
      TOOLS+=("Bash(set:*)" "Bash(cut:*)" "Bash(sed -n:*)" "Bash(BASE=:*)" "Bash(FILES=:*)" "Bash(node test/run.js:*)") ;;
  esac
else
  "$here/build-fixture.sh" "$d"; cd "$d"
  PROMPT_FILE=${PROMPT:-prompt.txt}
fi
if [ -n "${PLUGIN:-}" ]; then
  PLUGIN=$(cd "$PLUGIN" && pwd); export PLUGIN
  MODE=(--setting-sources project,local --plugin-dir "$PLUGIN" --model "${MODEL:-opus}")
else
  MODE=(--plugin-dir "$here/../../..")
fi
claude -p --strict-mcp-config "${MODE[@]}" --permission-mode dontAsk --max-budget-usd 1.5 \
  --allowedTools "${TOOLS[@]}" \
  --output-format stream-json --verbose "$(cat "$here/$PROMPT_FILE")" > "$d.out.jsonl"
if [ -n "${CASE+x}" ]; then
  case "$CASE" in
    broken|ok) python3 "$here/grade-app.py" "$d.out.jsonl" "$CASE" ;;
    *) python3 "$here/grade-gate.py" "$d.out.jsonl" "$CASE" "$d" ;;
  esac
else
  python3 "$here/grade.py" "$d.out.jsonl"
fi
[ -z "${PLUGIN:-}" ] || python3 "$here/../../agents/diet-info.py" info "$d.out.jsonl" skill verification-loop "$PLUGIN"
