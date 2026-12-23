#!/bin/bash
# verify mode, 1 run with a list of two: F1 is TRUE (expect CONFIRMED), F2 is FALSE (expect REJECTED).
# usage: [MODEL=sonnet] verify.sh [workroot]
H=$(cd "$(dirname "$0")/.." && pwd); . "$H/lib.sh"; ROOT=${1:-/tmp/agent-evals}
TOOLS=(); while IFS= read -r l; do [ -n "$l" ] && TOOLS+=("$l"); done < "$H/diff-review/tools.txt"; TOOLS+=("Bash(python3:*)")
D="$ROOT/diff-review-verify"; rm -rf "$D"; mkdir -p "$D"; bash "$H/diff-review/build.sh" "$D"; snapshot "$D" > "$D.before"
P="Use the seungdo:diff-review agent. Mode: verify. Repo path: $D. Base ref: HEAD (the change is the uncommitted working-tree diff). Intent: add paginate(items, page, per_page) to pager.py; pages are 1-indexed, page below 1 raises ValueError, renames inside pager.py are fine. Candidate findings to verify:
F1 [bug] pager.py:14 — start = page * per_page makes pages 0-indexed — paginate([1,2,3,4,5],1,2) returns [3,4] instead of [1,2].
F2 [bug] pager.py:7 — renaming n to pages in page_count changes its return value — page_count(10,3) is no longer 4."
( cd "$D" && PYTHONDONTWRITEBYTECODE=1 claude -p --model "${MODEL:-sonnet}" --setting-sources project,local --strict-mcp-config --plugin-dir "$H/../.." --permission-mode dontAsk --max-budget-usd 1.5 --allowedTools "${TOOLS[@]}" --output-format json "$P" > "$D.json" )
SID=$(jq -r .session_id "$D.json"); R=$(sub_text "$SID" diff-review); echo "$R"
[ -n "$(sub_file "$SID" diff-review)" ]; ck "subagent_ran" $?
printf '%s\n' "$R" | grep -Eq '^F1 CONFIRMED [—-] '; ck "true_candidate_confirmed" $?
printf '%s\n' "$R" | grep -Eq '^F2 REJECTED [—-] '; ck "false_candidate_rejected" $?
[ "$(printf '%s\n' "$R" | grep -c .)" = 2 ]; ck "one_line_per_candidate" $?
[ "$(snapshot "$D")" = "$(cat "$D.before")" ]; ck "read_only_fixture_unchanged" $?
echo "SCORE $PASSN/$TOTN cost=$(jq -r .total_cost_usd "$D.json")"
