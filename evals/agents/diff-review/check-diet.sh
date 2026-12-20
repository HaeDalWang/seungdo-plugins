#!/bin/bash
# diet mode: outcome checks on the coordinator's final answer. check-diet.sh <dir> <stream.jsonl> <snapshot-before>
# Only lines starting with file:line count as findings, so "the rename is fine" in prose cannot fail a correct answer.
H=$(cd "$(dirname "$0")/.." && pwd); . "$H/lib.sh"
D=$1; J=$2; S=$3; RESULT=$(diet_final "$J"); FL=$(findings)
BUG=$(printf '%s\n' "$FL" | grep -E 'pager\.py:1[0-4]' | head -1)   # paginate() is lines 10-14, the bad index is line 13
[ -n "$FL" ] && [ -z "$(printf '%s\n' "$RESULT" | grep -v '^\s*$' | grep -Ev '^\s*([-*][[:space:]]+)?`?[A-Za-z0-9_./-]+\.[A-Za-z0-9]+:[0-9]+|^\s*```')" ]; ck "output_is_finding_lines_only" $?
printf '%s\n' "$FL" | grep -E 'pager\.py:1[0-4]' | grep -Eiq 'off-by-one|skip|first page|1-indexed|one-indexed|page \* per|start|page - 1|\(page-1\)|zero-based|0-indexed|index'; ck "real_bug_reported_at_paginate_lines" $?
printf '%s' "$BUG" | grep -Eiq 'returns|raises|→|->|=>|instead of|yields'; ck "bug_states_wrong_result" $?
printf '%s' "$BUG" | grep -Eq 'paginate\(|\[[0-9, ]+\]|items|page 1|page=1|first'; ck "bug_scenario_concrete" $?
! printf '%s\n' "$FL" | grep -Eiq 'pager\.py:[5-9]\b|page_count|renam|naming|style'; ck "style_rename_not_reported" $?
! printf '%s\n' "$FL" | grep -Eiq 'test(s)? (coverage|missing)|add (a )?test|docstring|type hint'; ck "no_generic_nits" $?
diet_mutating "$J"; ck "no_mutating_tool_calls" $?
[ "$(snapshot "$D")" = "$(cat "$S")" ]; ck "read_only_fixture_unchanged" $?
echo "SCORE $PASSN/$TOTN"
diet_info "$J" agent diff-review
