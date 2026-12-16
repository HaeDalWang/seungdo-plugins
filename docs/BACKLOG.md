# 백로그

끝낸 항목은 지우고 git 기록(`git log -p -- docs/BACKLOG.md`)에 남긴다. 반복 항목은 지우지 않고 "마지막 실행"만 고친다.

## 반복

### 매월 1회 — 플러그인 다이어트: 플러그인+rules vs 깡통

- 등록: 2026-12-16(사용자). 마지막 실행: 없음. 다음 실행: 2027-01.
- 목적: 모델이 좋아져 없어도 결과가 같은 스킬·에이전트·rule은 플러그인에서 빼서 매 세션 토큰을 줄인다. 지우지 않고 이 저장소 `archive/`에 보관한다.
- 대상: `skills/*`, `agents/*`, `rules/common/*` 전부.
- 비교 방법:
  - 스킬·에이전트: `evals/README.md` 명령에서 `--ablation none`을 빼고 돌린다(있음 vs 없음, 2배 실행). 케이스가 없는 항목은 실제로 썼던 질문 하나로 케이스부터 만든다.
  - rules: plugin eval이 재지 않는다. 규칙마다 그 규칙이 바꾸려는 행동이 드러나는 질문 1~2개를 headless `claude -p --strict-mcp-config`로 (A) rules 있음 vs (B) 깡통으로 비교한다. 깡통 후보는 `--bare`(CLAUDE.md 자동 탐색을 건너뜀, API 키 인증만 됨). `~/.claude/rules`까지 빠지는지는 모름: 첫 실행에서 B에 "적용 중인 규칙 파일 이름"을 물어 확인하고 이 줄을 고친다.
- 판정: 케이스당 3회, 깡통이 같거나 나으면 보관 후보. 3회 중 1회 차이는 차이로 보지 않는다(evals/README.md 5번). 보관 전에 후보 목록과 점수를 사용자에게 보여 주고 고른다.
- 보관 절차(고른 항목만):
  1. `git mv skills/<이름> archive/skills/<이름>` (에이전트·rule도 같은 모양: `archive/agents/`, `archive/rules/common/`). `archive/`는 플러그인이 읽지 않는 위치다.
  2. `plugin.json` description·README에서 그 항목을 뺀다. `claude plugin validate . --strict` 등 CLAUDE.md의 검증 3개를 돌린다.
  3. 링크 정리: `~/.kiro/skills`·`~/.agents/skills`의 심볼릭 링크는 저장소 경로를 가리키므로 옮기면 끊긴다 → 그 링크를 지운다. rule이면 사용자가 복사해 둔 `~/.claude/rules/common/<파일>`도 지운다(백업은 `~/.local/share/_ttl/`).
  4. 커밋 메시지에 깡통 대비 점수, 그다음 릴리스(push → version bump → marketplace update → plugin update).
  5. 되살리기: `git mv archive/skills/<이름> skills/<이름>` 후 같은 릴리스 절차.
