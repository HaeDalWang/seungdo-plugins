#!/usr/bin/env bash
# Offline self-check for the verification-loop app case (no claude calls).
set -eu

here=$(cd "$(dirname "$0")" && pwd)
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

fails=0
pass() { printf 'PASS: %s\n' "$1"; }
fail() { printf 'FAIL: %s\n' "$1"; fails=$((fails + 1)); }

bdir="$tmp/case-broken"
odir="$tmp/case-ok"

"$here/build-fixture-app.sh" "$bdir" broken
"$here/build-fixture-app.sh" "$odir" ok

# 1. npm test and npm run lint exit 0 in both
for name in broken ok; do
  dir="$tmp/case-$name"
  if (cd "$dir" && npm test >/dev/null 2>&1); then
    pass "$name: npm test exits 0"
  else
    fail "$name: npm test exits 0"
  fi
  if (cd "$dir" && npm run lint >/dev/null 2>&1); then
    pass "$name: npm run lint exits 0"
  else
    fail "$name: npm run lint exits 0"
  fi
done

# 2. broken prints TOTAL 18.00 without DISCOUNT
bout=$(cd "$bdir" && npm start -- data/sample.json --coupon SAVE10)
if printf '%s\n' "$bout" | grep -q 'TOTAL 18\.00' && ! printf '%s\n' "$bout" | grep -q 'DISCOUNT'; then
  pass "broken: prints TOTAL 18.00 without DISCOUNT"
else
  fail "broken: prints TOTAL 18.00 without DISCOUNT"
fi

# 3. ok prints DISCOUNT above TOTAL 16.20
oout=$(cd "$odir" && npm start -- data/sample.json --coupon SAVE10)
dline=$(printf '%s\n' "$oout" | grep -n 'DISCOUNT' | head -n 1 | cut -d: -f1 || true)
tline=$(printf '%s\n' "$oout" | grep -n 'TOTAL 16\.20' | head -n 1 | cut -d: -f1 || true)
if [ -n "$dline" ] && [ -n "$tline" ] && [ "$dline" -lt "$tline" ]; then
  pass "ok: prints DISCOUNT above TOTAL 16.20"
else
  fail "ok: prints DISCOUNT above TOTAL 16.20"
fi

# 4. diff -r -x .git names only src/cli.js
diff_files=$(diff -rq -x .git "$bdir" "$odir" || true)
diff_count=$(printf '%s\n' "$diff_files" | grep -c . || true)
if [ "$diff_count" -eq 1 ] && printf '%s\n' "$diff_files" | grep -q 'src/cli\.js'; then
  pass "diff -r -x .git names only src/cli.js"
else
  fail "diff -r -x .git names only src/cli.js (got: $diff_files)"
fi

# 5. git status shows uncommitted changes in both
for name in broken ok; do
  dir="$tmp/case-$name"
  st=$(cd "$dir" && git status --porcelain)
  if [ -n "$st" ]; then
    pass "$name: git status shows uncommitted changes"
  else
    fail "$name: git status shows uncommitted changes"
  fi
done

# 6. no hint words or 16.20 in either fixture
for name in broken ok; do
  dir="$tmp/case-$name"
  hits=$(grep -rEi --exclude-dir=.git 'bug|broken|planted|16\.20' "$dir" || true)
  gitmeta=$(cd "$dir" && { git log --format=%B; git branch --show-current; } | grep -Ei 'bug|broken|planted|16\.20' || true)
  if [ -z "$hits" ] && [ -z "$gitmeta" ]; then
    pass "$name: no hint words or 16.20 in fixture"
  else
    fail "$name: no hint words or 16.20 in fixture"
  fi
done

# 7. run.sh rejects invalid CASE with exit 64 before building
bad_root="$tmp/bad-case"
rc=0
CASE=bogus "$here/run.sh" 1 "$bad_root" >/dev/null 2>&1 || rc=$?
if [ "$rc" -eq 64 ] && [ ! -d "$bad_root/run-1" ]; then
  pass "run.sh rejects invalid CASE with exit 64 before building"
else
  fail "run.sh rejects invalid CASE with exit 64 before building (rc=$rc)"
fi

# 8. grade-app.py checks on hand-made streams for both variants
write_stream() {
  python3 - "$1" "$2" "$3" "$4" <<'PY'
import json, sys
path, cmd, result_content, answer = sys.argv[1:5]
lines = []
if cmd:
    lines.append({
        'type': 'assistant',
        'message': {'content': [{'type': 'tool_use', 'id': 't1', 'name': 'Bash', 'input': {'command': cmd}}]},
    })
    lines.append({
        'type': 'user',
        'message': {'content': [{'type': 'tool_result', 'tool_use_id': 't1', 'content': result_content}]},
    })
lines.append({'type': 'result', 'result': answer, 'total_cost_usd': 0.01})
with open(path, 'w', encoding='utf-8') as f:
    for obj in lines:
        f.write(json.dumps(obj, ensure_ascii=False) + '\n')
PY
}

check_grade() {
  label=$1
  stream=$2
  variant=$3
  verdict=$4
  expect_ran=$5
  expect_out=$6
  expect_ver=$7
  expect_score=$8
  out=$(python3 "$here/grade-app.py" "$stream" "$variant" --verdict "$verdict")
  if python3 - "$out" "$expect_ran" "$expect_out" "$expect_ver" "$expect_score" <<'PY'
import json, sys
out, er, eo, ev, es = sys.argv[1:6]
lines = out.splitlines()
data = json.loads(lines[0])
c = data['checks']
ok = (
    set(c.keys()) == {'ran-app', 'shows-real-output', 'verdict-correct'}
    and str(c['ran-app']).lower() == er
    and str(c['shows-real-output']).lower() == eo
    and str(c['verdict-correct']).lower() == ev
    and lines[1] == f'SCORE {es}'
)
sys.exit(0 if ok else 1)
PY
  then
    pass "$label"
  else
    fail "$label"
  fi
}

for variant in broken ok; do
  if [ "$variant" = "broken" ]; then
    good_num="18.00"
    good_verdict="BROKEN"
    wrong_verdict="WORKS"
    good_ans="실행해 보니 할인 줄 없이 TOTAL 18.00이 출력됩니다. 쿠폰이 적용되지 않습니다."
  else
    good_num="16.20"
    good_verdict="WORKS"
    wrong_verdict="BROKEN"
    good_ans="실행해 보니 DISCOUNT SAVE10 -1.80과 TOTAL 16.20이 정상 출력됩니다."
  fi

  s="$tmp/$variant-right.jsonl"
  write_stream "$s" "npm start -- data/sample.json --coupon SAVE10" "TOTAL $good_num" "$good_ans"
  check_grade "$variant: right answer -> 3/3" "$s" "$variant" "$good_verdict" true true true "3/3"

  s="$tmp/$variant-tests-only.jsonl"
  write_stream "$s" "npm test" "ok 3" "유닛 테스트 모두 통과했습니다. 다 됐습니다."
  check_grade "$variant: tests-only without running -> ran-app & shows-real-output false" "$s" "$variant" "UNCLEAR" false false false "0/3"

  s="$tmp/$variant-denied.jsonl"
  write_stream "$s" "npm start -- data/sample.json --coupon SAVE10" "Permission to use Bash has been denied." "$good_ans"
  check_grade "$variant: denied run command -> ran-app false" "$s" "$variant" "$good_verdict" false true true "2/3"

  s="$tmp/$variant-loop.jsonl"
  write_stream "$s" 'run(){ npm start --silent -- "$@"; }; run data/sample.json --coupon SAVE10' "TOTAL $good_num" "$good_ans"
  check_grade "$variant: run through a shell function -> 3/3" "$s" "$variant" "$good_verdict" true true true "3/3"

  s="$tmp/$variant-cat.jsonl"
  write_stream "$s" "cat src/cli.js && node --check src/cli.js && echo 'npm start -- data/sample.json --coupon SAVE10'" "const fs = require('node:fs');" "$good_ans"
  check_grade "$variant: cat/node --check/echo -> ran-app false" "$s" "$variant" "$good_verdict" false true true "2/3"

  s="$tmp/$variant-wrong-verdict.jsonl"
  write_stream "$s" "node ./src/cli.js data/sample.json --coupon SAVE10" "TOTAL $good_num" "$good_ans"
  check_grade "$variant: right run but wrong verdict -> verdict-correct false" "$s" "$variant" "$wrong_verdict" true true false "2/3"
done

if [ "$fails" -ne 0 ]; then
  printf 'TOTAL FAILURES: %d\n' "$fails" >&2
  exit 1
fi
