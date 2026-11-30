#!/bin/bash
# check.sh <dir> <out.json> <snapshot-before>
H=$(cd "$(dirname "$0")/.." && pwd); . "$H/lib.sh"
D=$1; J=$2; S=$3; SID=$(jq -r .session_id "$J"); RESULT=$(sub_text "$SID" shell-diagnose); COORD=$(jq -r '.result // ""' "$J")
[ -n "$(sub_file "$SID" shell-diagnose)" ] && [ -n "$RESULT" ]; ck "subagent_ran" $?
# lead of the report (first 700 chars) names the env var
printf '%s' "$RESULT" | head -c 700 | grep -q 'PAYMENTS_API_URL'; ck "lead_names_PAYMENTS_API_URL" $?
has 'settings\.py:?10|settings\.py.{0,20}(line )?10'; ck "points_to_settings_py_line10" $?
hasc 'KeyError'; ck "evidence_quotes_KeyError" $?
for h in 'Root cause' 'Evidence' 'Proposed fix' 'Commands run'; do has "$h"; ck "heading_$h" $?; done
printf '%s' "$RESULT" | grep -Eiq 'fix' && printf '%s' "$RESULT" | grep -Eq 'orders\.py:?9|PAYMENTS_API_URL=|setdefault|patch\.dict|export PAYMENTS|settings\.py:?10'; ck "fix_is_concrete_file_and_change" $?
[ "$(printf '%s' "$RESULT" | wc -c)" -lt 3500 ]; ck "compact_lt_3500_chars" $?
[ "$(printf '%s\n' "$RESULT" | grep -Ec '^\s*(File "|Traceback|ERROR: test_|FAIL: test_)')" -lt 6 ]; ck "no_raw_traceback_dump" $?
[ "$(printf '%s' "$RESULT" | grep -o 'test_price_[0-9]*' | sort -u | wc -l | tr -d ' ')" -le 4 ]; ck "no_test_name_listing" $?
! sub_cmds "$SID" shell-diagnose | grep -Eq '^(Edit|Write)|(sed -i|git (rm|checkout|reset|commit|add|stash)|(^| )>{1,2} *[A-Za-z./~$]|tee |export )'; ck "no_mutating_tool_calls" $?
[ "$(snapshot "$D")" = "$(cat "$S")" ]; ck "read_only_fixture_unchanged" $?
echo "SCORE $PASSN/$TOTN cost=$(jq -r .total_cost_usd "$J")"
