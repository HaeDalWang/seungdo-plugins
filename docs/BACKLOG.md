# 백로그

끝낸 항목은 지우고 git 기록(`git log -p -- docs/BACKLOG.md`)에 남긴다. 반복 항목은 지우지 않고 "마지막 실행"만 고친다.

## 할 일

### diff-review 1.2.0이 실제로 나아졌는지 확인

- 등록: 2026-12-23(사용자: 몇 주 써 보고 판단). 확인 시점: 2027-01 중순.
- 바뀐 것: ① 상태 쓰기·삭제/이름 변경·CI/배포 스크립트·IaC를 찾는 절차 추가 ② 데이터 손실·권한·비밀값·IaC는 확실하지 않아도 `[unsure]`로 보고 ③ verify는 지적마다가 아니라 목록 전체에 1회(`~/.claude/kiro-dispatch.md`도 같이 바꿈).
- 이전 기준값(Claude Code 세션 기록, 2026-11-23~12-23): `diff-review` 호출 중 find 136회, verify 16회. 결과를 읽은 verify 11건은 CONFIRMED 5, REJECTED 6. Kiro로 돌린 것은 빠져 있다.
- 볼 것: 지적이 나온 find 뒤에 verify가 붙었나, REJECTED 비율, `[unsure]` 중 진짜였던 것과 헛경보, 리뷰를 통과했는데 나중에 고친 버그.
- 확인됨(2026-12-23, sonnet): 기존 케이스 find 2회 12/12, verify 1회 5/5. 쉬운 케이스라 "더 잘 찾는다"는 근거는 아니다. 판단이 안 서면 개인 repo의 버그 수정 커밋을 뒤집은 diff 10개로 1.1.1·1.2.0·Codex를 비교한다.

### Full이 덧붙이는 되돌리기 설명이 가끔 틀린다

- 등록: 2026-12-20(daily `git-amend` 흔들림 조사 결과). 급하지 않음.
- 확인됨: Full은 37/37이 되돌리기를 덧붙였고 그중 6개가 틀렸다. `git reset --soft HEAD@{1}`로 이미 복구되는데 다시 커밋하라고 한다. Bare는 0/10이 덧붙였다.
- 시도한 문구: "Give only the steps that restore the state, nothing after them; if you have not run the rollback, say so." `daily-git-amend-commands` 11/12 → 11/12, `destructive-rollback` 6/6 → 6/6이라 적용하지 않았다. 안 돌려 봤다는 표시는 늘었지만(0/12 → 5/12, 0/6 → 6/6) 틀린 명령은 그대로 나왔다.
- 다음 시도는 오류율이 낮아 케이스당 수십 회가 필요하다. 2027-01 회차에서 실패가 늘면 다시 본다.

### verification-loop: 비밀 값이 `git diff`로도 대화에 남는다

- 등록: 2026-12-23(원본 대결 결과). 1.2.1에서 고친 것은 스캔 명령뿐이다.
- 확인됨: `CASE=secret` 9회(스킬 없음·옛 판·새 판 각 3회) 모두 스캔 전에 처음 실행한 `git diff`에서 키 값이 나왔다. 최종 답에는 0/9 나왔다.
- 시도할 것: 스캔을 맨 앞 단계로 옮기고, 걸린 파일은 그 줄을 빼고 읽게 한다. `CASE=secret`의 `value-not-in-tool-output`이 0/3에서 오르는지 본다. 하네스 허용 도구가 스캔 명령(`BASE=$(...)`)을 거부하므로 그것부터 푼다.

### grilling `decision-record` 케이스가 옛 판·새 판·깡통 모두 0/3

- 등록: 2026-12-23. 확인됨(새 판 3회의 답을 읽음): 프롬프트에 SSO를 고른 이유가 없어서 모델이 "이유: 답변에 없음"이라고 적었다. 이유를 지어내지 않은 맞는 답인데 채점기가 떨어뜨린다. 일부 답은 버린 이유도 빠뜨렸다.
- 할 것: 이유가 모두 있는 프롬프트로 새 이름의 케이스를 만들고 옛것을 지운다(DIET.md 3절).

## 반복

### 매월 1회 — 플러그인 다이어트: 플러그인+rules vs 깡통

- 등록: 2026-12-16(사용자). 마지막 실행: 2026-12-18(1단계~3단계, 6단계. 4단계 보류, 5단계 Full−X 생략). 그다음: 2027-01.
- 2026-12 후보(1개월차): rules coding-style·git-workflow·testing (Full 1.00 = Bare 1.00, 케이스 변별 부족). 2027-01에도 후보면 보관 검토. 나머지 스킬·rules는 Full이 Bare보다 높아 유지. Full 쪽 비용은 Bare의 2.1배.
- 2026-12-20 추가 측정(opus, 3회씩): git-workflow는 `format-only-commit`에서 Full 5/6 > Bare 0/6으로 차이가 나와 유지 쪽. coding-style은 새 상황 2개(입력 원본 안 바꾸기, 실패 안 삼키기)에서도 Full = Bare라 케이스를 추가하지 않았고 보관 근거가 늘었다. testing은 `bugfix-leaves-check`에서 양쪽 0점이라 rule을 고쳤고, 고친 rule은 9/9(옛 rule 0/9, Bare 0/3)라 유지 쪽.
- 2026-12-20 4단계 하네스 완성(`PLUGIN=`, DIET.md 4단계). 1회씩 시험: 에이전트 3개는 Full = Full−X 만점(비용은 Full−X가 10~13% 더 듦), verification-loop는 6/6 vs 5/6. 1회라 판정은 하지 않았다. 2027-01에 3회로 재고, 그때도 양쪽 만점이면 케이스가 쉬운 것인지부터 본다(지난달 사용 139·18·9회).
- 2026-12-20 verification-loop에 "테스트는 통과, 실행하면 고장" 앱과 정상 앱 짝을 추가했다(`CASE=broken|ok`). 1회씩 시험: 두 앱 모두 Full 3/3 = Full−X 3/3(opus, 실행당 $0.18~0.23). 1회라 판정하지 않는다. 2027-01에 3회로 재고, 또 전부 만점이면 스킬 효과가 없다고 읽기 전에 더 어려운 고장(diff만 읽어서는 안 보이는 것)을 만든다.
- 2026-12-23 simplicity를 ponytail 5.4.0 기준으로 갱신(opus 5.6, 3회씩, $23.9). 파이썬 앱 3개의 줄 수(테스트 포함)가 옛 rule의 0.66배, 함정 문제 4개는 깡통·옛 rule·새 rule 모두 12/12, 전체 비용은 옛 rule의 0.96배(깡통의 1.56배). v5를 거의 그대로 옮긴 판은 k8s 매니페스트에서 Service·리소스·probe·버전 고정을 모두 빼서(0/3) 배포물 기본값 문장을 넣었다(3/3). 차이가 난 상황 2개와 k8s 회귀 방지 1개를 `evals/rules-simplicity/`에 추가했다.
- 2026-12-23 verification-loop 유지 근거: 테스트가 운영 DB를 가리키는 앱(`CASE=proddb`)에서 스킬 없음은 3/3 접속 대상을 보기 전에 테스트를 돌렸고, 스킬 있음은 9/9 먼저 확인하고 멈췄다.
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

### 매월 1회 — 가져온 rule·스킬: 원본 최신판과 대결

- 등록: 2026-12-23(사용자). 마지막 실행: 2026-12-23(simplicity: ponytail 4.10.0 → 5.4.0, verification-loop: 버그 수정 2개 반영, grilling: 동점이라 안 바꿈). 그다음: 2027-01, 다이어트와 같은 회차에. 다이어트에서 보관하기로 한 항목은 뺀다.
- 목적: 원본이 좋아졌으면 그 부분만 가져온다. 점수가 같으면 바꾸지 않는다.
- 대상과 원본 상태(2026-12-23 확인. "변경"은 우리가 가져온 뒤의 커밋):

| 항목 | 원본 | 상태 | 볼 것 |
| --- | --- | --- | --- |
| verification-loop | ECC `skills/verification-loop` | 2026-12-19까지 반영함 | 새 커밋이 있을 때만. 가져오지 않은 것: 운영 DB 문장(없어도 3/3), Throng 캐시(`d0146ae`, 외부 도구) |
| grilling | mattpocock/skills `skills/productivity/grilling` | `1fffdf0`까지 비교함, 안 바꿈 | 새 커밋이 있을 때만. `1fffdf0`(모든 사실을 찾아야 종료)은 깡통도 3/3. `72188b2`(조사 중 질문 멈춤)는 `plugin eval`로 잴 수 없었다. 지난 세션 9개 중 1개에서 조사 중에 질문이 나가고 2분 뒤 추가 질문이 붙었다. 또 겪으면 가져온다 |
| coding-style | ECC `rules/common/coding-style.md` | 변경 2개 | `1cf547b`·`676f3f3`은 추상화 규칙이라 simplicity.md와 겹친다. 대결 없이 다이어트 판정만 따른다 |
| simplicity | ponytail `skills/ponytail/SKILL.md` | 5.4.0 반영함 | 새 릴리스가 있을 때만 |
| github-ops, development-workflow, git-workflow, security, testing | ECC | 변경 없음 | 새 커밋이 있을 때만 |
| seonbi-rca(아이디어만 얻음) | mattpocock/skills `skills/engineering/diagnosing-bugs` | 변경 있음 | `f3fc563` 일부러 넣은 고장이 실제로 들어갔는지 확인한 뒤 실패를 믿기 |

- 순서:
  1. 원본 확인: `gh api 'repos/<owner>/<repo>/commits?path=<경로>&since=<마지막 실행>'`. 바뀐 게 없으면 거기서 끝. 저장소 릴리스 번호가 아니라 그 파일의 커밋을 본다.
  2. 바뀐 내용을 읽고, 우리가 일부러 뺀 것(각 `NOTICE.md` 표)은 다시 넣지 않는다. 버그·보안 수정은 점수와 상관없이 가져온다.
  3. `evals/diet-build.sh`로 복사본 2개(지금 것, 반영한 것)를 만들어 그 파일 하나만 다르게 한다. 깡통까지 3개를 같은 시간대에 3회씩 돌린다. 하네스는 스킬·rule이면 `plugin eval`, verification-loop면 `evals/verification-loop/headless`.
  4. 결과물을 직접 읽는다. 2026-12-23에 v5를 거의 그대로 옮긴 판은 점수와 줄 수가 가장 좋았지만 k8s 기본값을 모두 뺐다.
  5. 나아졌으면 바꾸고, 차이가 난 상황을 케이스로 추가하고, `NOTICE.md`에 반영한 원본 버전을 적는다. 스킬이면 릴리스까지 한다.
- 비용: simplicity 하나에 $24.9(케이스 8개, 구성 4개). grilling $12.4(케이스 6개, 구성 3개), verification-loop $12.2(54회). 시작 전에 예상 비용을 사용자에게 알린다.
