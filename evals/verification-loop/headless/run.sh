#!/usr/bin/env bash
# usage: [CASE=broken|ok|secret|proddb|localdb] [PLUGIN=<dir>] [MODEL=opus] [PROMPT=prompt2.txt] run.sh <n> [scratch-root]  -> fixture + headless run + grade. Needs --strict-mcp-config (without it a run cost ~$7).
# PLUGIN=<dir> (output of evals/diet-build.sh): diet mode. Installed plugins and ~/.claude/rules are not loaded; skill-fired becomes an INFO line.
set -eu
here=$(cd "$(dirname "$0")" && pwd); root=${2:-/tmp/vloop}; d=$root/run-$1
if [ -n "${CASE+x}" ]; then
  case "$CASE" in
    broken|ok|secret|proddb|localdb) ;;
    *) echo "invalid CASE: '$CASE' (expected broken, ok, secret, proddb or localdb)" >&2; exit 64 ;;
  esac
  case "$CASE" in
    broken|ok)
      "$here/build-fixture-app.sh" "$d" "$CASE"; cd "$d"
      PROMPT_FILE=${PROMPT:-prompt-app.txt} ;;
    *)
      "$here/build-fixture-gate.sh" "$d" "$CASE"; cd "$d"
      PROMPT_FILE=${PROMPT:-prompt-gate.txt} ;;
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
# An allowlist denies the skill's scan command, so allow all of Bash inside the OS sandbox:
# no network, writes only in the fixture and its siblings (<dir>.dbcalls).
SANDBOX='{"sandbox":{"enabled":true,"failIfUnavailable":true,"autoAllowBashIfSandboxed":true,"allowUnsandboxedCommands":false,"network":{"allowedDomains":[],"strictAllowlist":true},"filesystem":{"allowWrite":["'"$(cd .. && pwd -P)"'"]}}}'
claude -p --strict-mcp-config "${MODE[@]}" --settings "$SANDBOX" --permission-mode dontAsk --max-budget-usd 1.5 \
  --allowedTools Read Grep Glob Bash \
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
