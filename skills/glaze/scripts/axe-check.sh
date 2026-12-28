#!/usr/bin/env bash
# [AXE_STATE=<state.json>] axe-check.sh <url>... — 떠 있는 화면마다 axe-core 4.14.1(MPL-2.0, axe.min.js)로 접근성 자동 검사. 하나라도 걸리면 exit 1, 못 돌리면 exit 2.
# 창을 높게 잡는다: 스크롤이나 고정 막대에 가린 요소는 axe가 건너뛴다.
set -u
# AXE_STATE: 로그인이 필요한 앱용 Playwright storageState 파일(쿠키가 들어 있으니 커밋하지 않는다)
state="${AXE_STATE:-}"
[ -z "$state" ] || { [ -f "$state" ] && state="$(cd "$(dirname "$state")" && pwd)/$(basename "$state")"; } || { echo "AXE_STATE 파일 없음"; exit 2; }
[ $# -gt 0 ] || { echo "사용법: axe-check.sh <url>..."; exit 2; }
command -v playwright-cli >/dev/null || { echo "playwright-cli 없음: 자동 검사 못 함"; exit 2; }
axe="$(cd "$(dirname "$0")" && pwd)/axe.min.js"; s="axe$$"; fail=0
tmp=$(mktemp -d); trap 'playwright-cli -s=$s close >/dev/null 2>&1; rm -rf "$tmp"' EXIT
cd "$tmp" || exit 2
playwright-cli -s=$s open about:blank >/dev/null 2>&1 || { echo "브라우저를 못 띄움: 자동 검사 못 함"; exit 2; }
[ -z "$state" ] || { cp "$state" "$tmp/state.json" && playwright-cli -s=$s state-load state.json >/dev/null 2>&1; } || { echo "로그인 상태를 못 읽음"; exit 2; }
for u in "$@"; do
  playwright-cli -s=$s goto "$u" >/dev/null 2>&1 || { echo "못 엶: $u"; exit 2; }
  out=$(playwright-cli -s=$s run-code "async page => { await page.setViewportSize({ width: 1280, height: 1600 }); await page.waitForTimeout(1000); await page.addScriptTag({ path: '$axe' }); const r = await page.evaluate(() => axe.run()); return 'AXE ' + r.violations.length + ' [' + (await page.title()).replace(/[\[\];\"]/g, ' ') + ' ' + page.url() + ']' + r.violations.map(v => ' ;; ' + v.impact + ' ' + v.id + ' x' + v.nodes.length + ' ' + v.nodes[0].target.join(' ')).join('') }" 2>&1)
  line=$(printf '%s\n' "$out" | grep -o 'AXE [0-9].*' | head -1)
  [ -n "$line" ] || { echo "검사 실패: $u"; printf '%s\n' "$out" | head -5; exit 2; }
  case "$line" in "AXE 0 "*) echo "✓ $u  본 화면: $(printf %s "$line" | sed 's/^AXE 0 \[\(.*\)\].*/\1/')";; *) fail=1; echo "✗ $u  본 화면: $(printf %s "$line" | sed 's/^AXE [0-9]* \[\([^]]*\)\].*/\1/')"; printf '%s\n' "${line#AXE * ;; }" | sed 's/ ;; /\n/g; s/"$//' | sed 's/^/    /';; esac
done
exit $fail
