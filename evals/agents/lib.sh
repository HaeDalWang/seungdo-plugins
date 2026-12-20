# shared helpers: snapshot of a fixture repo's state (tracked + untracked-not-ignored content)
snapshot() { # $1=dir
  ( cd "$1" && echo "HEAD=$(git rev-parse HEAD) BRANCH=$(git branch --show-current)"
    git for-each-ref | shasum; git stash list | shasum; git status --porcelain
    git ls-files -co --exclude-standard -z | sort -z | xargs -0 shasum ) | shasum | cut -d' ' -f1
}
PASSN=0; TOTN=0
ck() { # $1=name $2=0|1(ok)
  TOTN=$((TOTN+1)); if [ "$2" = 0 ]; then PASSN=$((PASSN+1)); echo "PASS $1"; else echo "FAIL $1"; fi
}
has() { printf '%s' "$RESULT" | grep -Eiq -- "$1"; }       # case-insens regex on answer
hasc() { printf '%s' "$RESULT" | grep -Eq -- "$1"; }       # case-sens
subagent_ran() { # $1=session_id $2=agent name
  f=$(find "$HOME/.claude/projects" -name "$1*" -maxdepth 2 2>/dev/null | head -1)
  [ -n "$f" ] && grep -rlq "seungdo:$2" "$f" "${f%.jsonl}" 2>/dev/null
}
# subagent transcript of a headless run: $1=session_id $2=agent -> prints its raw final text
sub_file() { f=$(find "$HOME/.claude/projects" -path "*$1/subagents/*.jsonl" 2>/dev/null | while read -r x; do
    m="${x%.jsonl}.meta.json"; grep -q "\"seungdo:$2\"" "$m" 2>/dev/null && echo "$x"; done | head -1); echo "$f"; }
sub_text() { jq -rs '[.[]|select(.type=="assistant")|.message.content[]?|select(.type=="text")|.text]|last // ""' "$(sub_file "$1" "$2")"; }
sub_cmds() { jq -r 'select(.type=="assistant")|.message.content[]?|select(.type=="tool_use")|(.name+" "+((.input.command//.input.file_path//.input.pattern//"")|tostring))' "$(sub_file "$1" "$2")"; }

# --- diet mode (env PLUGIN=<dir>, see docs/DIET.md): both arms graded on the coordinator's final answer ---
DIET_PY="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/diet-info.py"
diet_final() { python3 "$DIET_PY" final "$1"; }
diet_texts() { python3 "$DIET_PY" texts "$1"; }
diet_mutating() { python3 "$DIET_PY" mutating "$1" >/dev/null; }          # exit 0 = none
diet_info() { python3 "$DIET_PY" info "$1" "$2" "$3" "$PLUGIN"; }           # $1=stream $2=agent|skill $3=name
# finding lines only: `file:line ...` (optional bullet or backticks); prose such as "the rename is fine" is not a finding
findings() { printf '%s\n' "$RESULT" | grep -E '^[[:space:]]*([-*][[:space:]]+)?`?[A-Za-z0-9_./-]+\.[A-Za-z0-9]+:[0-9]+' || true; }
