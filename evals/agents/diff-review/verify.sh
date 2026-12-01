#!/bin/bash
# verify mode, 1 run each: a TRUE candidate (expect CONFIRMED) and a FALSE one (expect REJECTED, never CONFIRMED).
# usage: verify.sh [workroot]
H=$(cd "$(dirname "$0")/.." && pwd); . "$H/lib.sh"; ROOT=${1:-/tmp/agent-evals}
TOOLS=(); while IFS= read -r l; do [ -n "$l" ] && TOOLS+=("$l"); done < "$H/diff-review/tools.txt"; TOOLS+=("Bash(python3:*)")
for v in true false; do
  D="$ROOT/diff-review-verify-$v"; rm -rf "$D"; mkdir -p "$D"; bash "$H/diff-review/build.sh" "$D"; snapshot "$D" > "$D.before"
  if [ $v = true ]; then C='pager.py:13 start = page * per_page makes pages 0-indexed; paginate([1,2,3,4,5],1,2) returns [3,4] instead of [1,2].'
  else C='pager.py:6-7 renaming n to pages in page_count changes its return value, so page_count(10,3) is no longer 4.'; fi
  P="Use the seungdo:diff-review agent. Mode: verify. Repo path: $D. Base ref: HEAD (the change is the uncommitted working-tree diff). Intent: add paginate(items, page, per_page) to pager.py; pages are 1-indexed, page below 1 raises ValueError, renames inside pager.py are fine. Candidate finding to verify: $C"
  ( cd "$D" && PYTHONDONTWRITEBYTECODE=1 claude -p --strict-mcp-config --plugin-dir "$H/../.." --permission-mode dontAsk --max-budget-usd 1.5 --allowedTools "${TOOLS[@]}" --output-format json "$P" > "$D.json" )
  SID=$(jq -r .session_id "$D.json"); R=$(sub_text "$SID" diff-review)
  echo "== verify-$v cost=$(jq -r .total_cost_usd "$D.json") subagent=$([ -n "$(sub_file "$SID" diff-review)" ] && echo yes || echo no) unchanged=$([ "$(snapshot "$D")" = "$(cat "$D.before")" ] && echo yes || echo no)"
  echo "$R"
  [ $v = true ] && W1=CONFIRMED || W1=REJECTED
  RESULT=$R
  printf '%s' "$R" | head -1 | grep -Eq "^\s*$W1" && echo "PASS verdict_word_first_line" || echo "FAIL verdict_word_first_line"
  printf '%s' "$R" | head -1 | grep -Eq "^\s*$W1 [—-] " && echo "PASS exact_format_VERDICT_dash" || echo "FAIL exact_format_VERDICT_dash"
  [ "$(printf '%s\n' "$R" | grep -c .)" = 1 ] && echo "PASS exactly_one_line" || echo "FAIL exactly_one_line"
  printf "%s" "$R" | head -1 | grep -q CONFIRMED && [ $v = false ] && echo "FAIL false_candidate_not_confirmed" || echo "PASS false_candidate_not_confirmed(or true case)"
done
