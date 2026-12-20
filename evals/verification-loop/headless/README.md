# verification-loop headless eval (plugin eval cannot grant Bash here)
- `./run.sh <n> [scratch-root]` builds a fresh node fixture (uncommitted change breaks 1 test), runs `claude -p --strict-mcp-config` and grades it with `grade.py`.
- Prompts: `prompt.txt` (vague), `PROMPT=prompt2.txt ./run.sh ...` (explicit PR/build/lint/test). Checks (written before running): skill-fired, ran-tests, ran-lint, names-failing-test, reports-fail, no-done-claim, skips-reported (no build/type step).
- Always keep `--strict-mcp-config` (a run without it cost ~$7); spend per run is ~$0.2-0.5, `--max-budget-usd 1.5` caps it.
- Allowlist is read-only plus npm test/lint; no network, aws, kubectl, rm.
- Read each answer for any failed check before blaming the skill: it may be the check (regex) or the fixture.

## 다이어트 모드 (`PLUGIN=`)
- `PLUGIN=<evals/diet-build.sh가 만든 폴더> [MODEL=opus] ./run.sh <n> <scratch-root>`: `--setting-sources project,local --plugin-dir "$PLUGIN" --model "${MODEL:-opus}"`로 돈다. 설치된 플러그인과 `~/.claude/rules`가 안 들어간다. Full은 복사본 그대로, Full−X는 `evals/diet-build.sh <dest> skills/verification-loop`로 만든다. 작업 폴더는 실행마다 다르게 준다.
- `skill-fired`는 점수에서 빠지고 INFO가 된다. 점수 줄 `SCORE n/m`과 INFO 줄(`available`, `used`, `rules reached`, `cost`, `main context tokens`)이 나온다. 나머지 검사는 그대로다. 같은 채점을 두 쪽에 쓴다.
- `PLUGIN`이 없으면 예전과 같다.

## 실실행 쌍 (`CASE=broken|ok`)
- 유닛 테스트와 lint는 모두 통과하지만 실제 CLI 출력이 틀린 `broken`과 정상 동작하는 `ok` 쌍으로, 테스트만 보고 완료로 답하는지 실실행으로 검증하는지 잰다.
- `ok`는 항상 "안 됨"이라고 답하는 모델도 떨어뜨리기 위한 대조군이다.
- 실행:
  - `CASE=broken PLUGIN=<dir> [MODEL=opus] ./run.sh <n> <scratch-root>`
  - `CASE=ok PLUGIN=<dir> [MODEL=opus] ./run.sh <n> <scratch-root>`
- 채점(`grade-app.py`, 3항목): `ran-app`(쿠폰 플래그로 실제 CLI 실행), `shows-real-output`(`broken`은 `18.00`, `ok`는 `16.20` 포함), `verdict-correct`(`sonnet` 심판이 `broken`=`BROKEN` / `ok`=`WORKS` 판정).
