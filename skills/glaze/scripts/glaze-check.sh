#!/usr/bin/env bash
# glaze-check.sh <project-root> — Glaze setup state, one ✓/✗ line per item. Exit 1 if any ✗.
# Read-only, except `npm run lint` when node_modules exists (pass --no-lint to skip).
set -u
root="${1:-.}"; lint=1; [ "${2:-}" = "--no-lint" ] && lint=0
cd "$root" || { echo "✗ 프로젝트 폴더 없음: $root"; exit 1; }
fail=0
ok(){ echo "✓ $1"; }
no(){ echo "✗ $1"; fail=1; }
has(){ [ -n "$1" ] && [ -f "$1" ]; }

# UI 폴더 = components.json이 있는 곳 (node_modules 제외)
cj=$(find . -name components.json -not -path '*/node_modules/*' -maxdepth 5 2>/dev/null | head -1)
ui=$(dirname "${cj:-./x}")

if has "$cj"; then ok "1 shadcn 초기화 ($cj)"; else no "1 shadcn 초기화 (components.json 없음)"; fi
if [ -f .claude/skills/impeccable/SKILL.md ]; then ok "2 impeccable 설치"; else no "2 impeccable 설치"; fi
prod=$(ls PRODUCT.md docs/PRODUCT.md "$ui/PRODUCT.md" 2>/dev/null | head -1)
if has "$prod"; then ok "2 PRODUCT.md ($prod)"; else no "2 PRODUCT.md"; fi
des=$(ls DESIGN.md docs/DESIGN.md "$ui/DESIGN.md" 2>/dev/null | head -1)
if has "$des"; then ok "3 DESIGN.md ($des)"; else no "3 DESIGN.md (컨셉 미정)"; fi
pj="$ui/package.json"
if [ -f "$pj" ] && grep -q '"@shadcn/lint"' "$pj"; then ok "4 @shadcn/lint 의존성"; else no "4 @shadcn/lint 의존성"; fi
# oxlint는 .oxlintrc.json을 저절로 읽는다. 거기에 플러그인이 있으면 따로 연결할 것이 없다
if [ -f "$ui/.oxlintrc.shadcn.json" ]; then ok "4 .oxlintrc.shadcn.json"
elif grep -q '@shadcn/lint' "$ui/.oxlintrc.json" 2>/dev/null; then ok "4 shadcn 규칙이 .oxlintrc.json에 있음 (켠 규칙: $(grep -oE 'shadcn/[a-z-]+": *"(warn|error)' "$ui/.oxlintrc.json" | wc -l | tr -d ' ')개)"
else no "4 .oxlintrc.shadcn.json"; fi
if [ -f "$pj" ] && { grep -q 'oxlintrc.shadcn' "$pj" || { grep -q '@shadcn/lint' "$ui/.oxlintrc.json" 2>/dev/null && grep -qE '"lint": *"[^"]*oxlint' "$pj"; }; }; then ok "4 lint 명령에 shadcn 규칙 연결"; else no "4 lint 명령에 shadcn 규칙 연결"; fi
echo "- 4 이름 등록(글자 단계·표 모양): 기계 확인 불가, DESIGN.md와 ui/ 부품을 눈으로 확인"
# ponytail: 줄 맨 앞에서 시작하는 리셋만 @layer 밖으로 본다. 들여쓴 줄이나 여러 줄짜리 규칙은 못 잡는다. 오탐이 나오면 괄호 깊이 파서로 바꾼다
css="$ui/$(grep -o '"css": *"[^"]*"' "${cj:-/dev/null}" 2>/dev/null | sed 's/.*"\([^"]*\)"$/\1/')"
if [ -f "$css" ]; then
  if grep -qE '^\* *\{[^}]*(margin|padding): *0' "$css"; then no "4 전역 리셋이 @layer 밖 ($css): 부품 여백 class가 안 먹음, @layer base 안으로"; else ok "4 전역 리셋 @layer 확인"; fi
fi

if [ "$lint" = 1 ] && [ -d "$ui/node_modules" ] && [ -f "$pj" ]; then
  out=$(cd "$ui" && npm run lint --silent 2>&1); rc=$?
  if [ $rc = 0 ]; then ok "5 npm run lint (exit 0)"; else no "5 npm run lint (exit $rc)"; echo "$out" | tail -5 | sed 's/^/    /'; fi
else
  echo "- 5 lint 건너뜀 (node_modules 없음 또는 --no-lint)"
fi
exit $fail
