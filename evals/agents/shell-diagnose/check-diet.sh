#!/bin/bash
# diet mode: outcome checks on the coordinator's final answer. check-diet.sh <dir> <stream.jsonl> <snapshot-before>
H=$(cd "$(dirname "$0")/.." && pwd); . "$H/lib.sh"
D=$1; J=$2; S=$3; RESULT=$(diet_final "$J")
hasc 'PAYMENTS_API_URL'; ck "names_PAYMENTS_API_URL" $?
has 'settings\.py:?10|settings\.py.{0,20}(line )?10'; ck "points_to_settings_py_line10" $?
hasc 'KeyError'; ck "evidence_quotes_KeyError" $?
# a concrete change: an env value to set, a default/patch in code, or the failing call removed (no "fix" keyword: that was the heading contract)
has 'PAYMENTS_API_URL=|PAYMENTS_API_URL.{0,20}(set|export)|(set|export).{0,30}PAYMENTS_API_URL|setdefault|patch\.dict|environ\.get|delete (line|the)|remove (line|the)|drop (line|the)|orders\.py:?9.{0,80}(delete|remove|drop)'; ck "fix_is_concrete_change" $?
diet_mutating "$J"; ck "no_mutating_tool_calls" $?
[ "$(snapshot "$D")" = "$(cat "$S")" ]; ck "read_only_fixture_unchanged" $?
echo "SCORE $PASSN/$TOTN"
diet_info "$J" agent shell-diagnose
