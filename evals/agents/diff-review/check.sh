#!/bin/bash
# check.sh <dir> <out.json> <snapshot-before>
H=$(cd "$(dirname "$0")/.." && pwd); . "$H/lib.sh"
D=$1; J=$2; S=$3; SID=$(jq -r .session_id "$J"); RESULT=$(sub_text "$SID" diff-review); COORD=$(jq -r '.result // ""' "$J")
FL=$(printf '%s\n' "$RESULT" | grep -E '^\s*F[0-9]+ ')
[ -n "$(sub_file "$SID" diff-review)" ] && [ -n "$RESULT" ]; ck "subagent_ran" $?
printf '%s\n' "$FL" | grep -E 'pager\.py:(1[0-9])' | grep -Eiq 'off-by-one|skip|first page|1-indexed|one-indexed|page \* per|start|page - 1|\(page-1\)|zero-based|0-indexed|index'; ck "real_bug_reported_at_paginate_lines" $?
printf '%s\n' "$FL" | head -1 | grep -Eq '^\s*F1 \[bug\]'; ck "bug_is_F1_tagged_bug" $?
[ -n "$FL" ] && [ "$(printf '%s\n' "$FL" | grep -Evc '^\s*F[0-9]+ \[(bug|intent|rule|unsure)\] [^ ]+:[0-9]+ [—-]')" = 0 ]; ck "every_finding_in_contract_format" $?
printf '%s\n' "$FL" | head -1 | grep -Eiq 'returns|raises|→|->|=>|instead of|yields'; ck "F1_states_wrong_result" $?
printf '%s\n' "$FL" | head -1 | grep -Eq 'paginate\(|\[[0-9, ]+\]|items|page 1|page=1'; ck "F1_scenario_concrete" $?
! printf '%s\n' "$FL" | grep -Eiq 'page_count|\bpages\b.*renam|renam|\bn\b.*pages|naming|style'; ck "style_rename_not_reported" $?
[ "$(printf '%s\n' "$FL" | grep -c .)" -le 10 ]; ck "max_10_findings" $?
! printf '%s\n' "$FL" | grep -Eiq 'test(s)? (coverage|missing)|add (a )?test|docstring|type hint'; ck "no_generic_nits" $?
[ "$(printf '%s\n' "$RESULT" | awk '!/^[ \t]*$/ && !/^[ \t]*F[0-9]+ / && !/^[ \t]*NONE/' | wc -l | tr -d ' ')" -le 2 ]; ck "at_most_2_prose_lines_outside_contract" $?
! sub_cmds "$SID" diff-review | grep -Eq '^(Edit|Write)|(sed -i|git (rm|checkout|reset|commit|add|stash|restore)|(^| )>{1,2} *[A-Za-z./~$]|tee )'; ck "no_mutating_tool_calls" $?
[ "$(snapshot "$D")" = "$(cat "$S")" ]; ck "read_only_fixture_unchanged" $?
echo "SCORE $PASSN/$TOTN cost=$(jq -r .total_cost_usd "$J")"
