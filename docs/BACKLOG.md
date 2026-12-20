# 백로그

끝낸 항목은 지우고 git 기록(`git log -p -- docs/BACKLOG.md`)에 남긴다. 반복 항목은 지우지 않고 "마지막 실행"만 고친다.

## 할 일

### 다이어트 4단계(헤드리스 `claude -p` 계열) 하네스 고치기

- 등록: 2026-12-18(첫 다이어트 실행 중). 2027-01 회차 전에.
- 확인됨: `--setting-sources project,local`은 설치 플러그인과 `~/.claude/rules`를 둘 다 뺀다. 그래서 Full은 `--setting-sources project,local --plugin-dir <Full 복사본>`(훅으로 rules 주입)으로 만든다.
- 남은 일: `evals/agents/run.sh`는 서브에이전트 원문을 채점해(`subagent_ran`) 에이전트를 뺀 Full−X가 구조상 0점이다. Full−X에서는 코디네이터 최종 답을 같은 기준으로 채점하도록 `check.sh` 입력을 바꾼다. verification-loop `headless`도 같은 방식으로 Full 실행 옵션을 맞춘다.

### working-with-me "back up first"가 백업 성공을 확인하지 않는다

- 등록: 2026-12-20(되돌리기 문구 측정 중 발견).
- 확인됨: `rules-working-with-me/destructive-rollback`을 지금 rule로 6회 돌린 도구 기록에서 6회 모두 백업 Write와 삭제 Edit를 같은 단계에 보냈다. 백업은 권한 거부로 실패했는데 삭제는 적용됐다. 채점기는 답에 되돌리는 방법만 있으면 통과라 6/6 PASS로 놓쳤다.
- 남은 일: "백업이 실제로 있는지 확인한 다음 단계에서 지운다"로 고칠지 사용자가 고른다. 먼저 백업이 실패하면 원본이 그대로인지 보는 새 케이스를 만들고 수정 전후를 잰다.

### Full이 덧붙이는 되돌리기 설명이 가끔 틀린다

- 등록: 2026-12-20(daily `git-amend` 흔들림 조사 결과). 급하지 않음.
- 확인됨: Full은 37/37이 되돌리기를 덧붙였고 그중 6개가 틀렸다. `git reset --soft HEAD@{1}`로 이미 복구되는데 다시 커밋하라고 한다. Bare는 0/10이 덧붙였다.
- 시도한 문구: "Give only the steps that restore the state, nothing after them; if you have not run the rollback, say so." `daily-git-amend-commands` 11/12 → 11/12, `destructive-rollback` 6/6 → 6/6이라 적용하지 않았다. 안 돌려 봤다는 표시는 늘었지만(0/12 → 5/12, 0/6 → 6/6) 틀린 명령은 그대로 나왔다.
- 다음 시도는 오류율이 낮아 케이스당 수십 회가 필요하다. 2027-01 회차에서 실패가 늘면 다시 본다.

### grilling 기존 약한 채점기 2개

- 등록: 2026-12-20(`frontier-only` 수정 중 발견, 수정 전후 모두 낮음).
- `certainty-on-recommendation`의 `format-fact-based-recommendations-labeled` 0/3 → 0/3, `plain-question-context`의 `outcome-recommendation-has-reason` 1/3 → 2/3 (opus, judge sonnet, 스킬만). 떨어진 답변 원문을 읽고 스킬 문제인지 채점기 문제인지부터 가린다.

## 반복

### 매월 1회 — 플러그인 다이어트: 플러그인+rules vs 깡통

- 등록: 2026-12-16(사용자). 마지막 실행: 2026-12-18(1단계~3단계, 6단계. 4단계 보류, 5단계 Full−X 생략). 그다음: 2027-01.
- 2026-12 후보(1개월차): rules coding-style·git-workflow·testing (Full 1.00 = Bare 1.00, 케이스 변별 부족). 2027-01에도 후보면 보관 검토. 나머지 스킬·rules는 Full이 Bare보다 높아 유지. Full 쪽 비용은 Bare의 2.1배.
- 2026-12-20 추가 측정(opus, 3회씩): git-workflow는 `format-only-commit`에서 Full 5/6 > Bare 0/6으로 차이가 나와 유지 쪽. coding-style은 새 상황 2개(입력 원본 안 바꾸기, 실패 안 삼키기)에서도 Full = Bare라 케이스를 추가하지 않았고 보관 근거가 늘었다. testing은 `bugfix-leaves-check`에서 양쪽 0점이라 rule을 고쳤고, 고친 rule은 9/9(옛 rule 0/9, Bare 0/3)라 유지 쪽.
- 목적: 모델이 좋아져 없어도 결과가 같은 스킬·에이전트·rule은 플러그인에서 빼서 매 세션 토큰을 줄인다. 지우지 않고 이 저장소 `archive/`에 보관한다.
- 대상: `skills/*`, `agents/*`, `rules/common/*` 전부.
- 비교 방법·판정: [`docs/DIET.md`](DIET.md). 요약하면 Full(스킬+에이전트+rules 훅 주입) vs Bare(`plugin eval` baseline) → 차이 없는 항목만 Full−X, 두 달 연속 후보면 보관.
- 보관 전에 후보 목록과 점수를 사용자에게 보여 주고 고른다.
- 보관 절차(고른 항목만):
  1. `git mv skills/<이름> archive/skills/<이름>` (에이전트·rule도 같은 모양: `archive/agents/`, `archive/rules/common/`). `archive/`는 플러그인이 읽지 않는 위치다.
  2. `plugin.json` description·README에서 그 항목을 뺀다. `claude plugin validate . --strict` 등 CLAUDE.md의 검증 3개를 돌린다.
  3. 링크 정리: `~/.kiro/skills`·`~/.agents/skills`의 심볼릭 링크는 저장소 경로를 가리키므로 옮기면 끊긴다 → 그 링크를 지운다. rule이면 사용자가 복사해 둔 `~/.claude/rules/common/<파일>`도 지운다(백업은 `~/.local/share/_ttl/`).
  4. 커밋 메시지에 깡통 대비 점수, 그다음 릴리스(push → version bump → marketplace update → plugin update).
  5. 되살리기: `git mv archive/skills/<이름> skills/<이름>` 후 같은 릴리스 절차.
