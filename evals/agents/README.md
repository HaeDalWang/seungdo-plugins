# 에이전트 평가 (leak-scan · shell-diagnose · diff-review)

`claude plugin eval`은 Bash를 줄 수 없어 헤드리스(`claude -p`)로 잰다. `--plugin-dir`로 이 작업 사본을 읽으므로(`seungdo@inline`) 설치본 버전과 상관없다.

```bash
cd evals/agents
./run.sh <leak-scan|shell-diagnose|diff-review> 3 /tmp/agent-evals   # 실행당 약 $0.25~0.45
```

- 실행마다 `<agent>/build.sh`로 새 git 픽스처를 만들고, `prompt.txt`({DIR} 치환)로 `claude -p --strict-mcp-config`를 돌린 뒤 `check.sh`가 채점한다. 허용 도구는 `<agent>/tools.txt`.
- 채점은 코디네이터의 요약이 아니라 서브에이전트의 원문(세션 트랜스크립트 `subagents/*.jsonl`의 마지막 text)으로 한다. 서브에이전트가 안 돌았으면 `subagent_ran`이 떨어진다.
- 읽기 전용: 실행 전후 `snapshot`(HEAD·ref·status·추적/비무시 파일 해시)을 비교하고, 트랜스크립트의 Bash 명령에서 변경 명령을 찾는다.
- 결과(`out*.json`, `check*.txt`)는 작업 디렉터리에만 남는다. leak-scan 보고서에는 `~/.config/leak-scan/patterns.md`의 비공개 패턴이 인용될 수 있으니 저장·공유하지 않는다.
- 허용 목록에 없는 명령은 거부된다(예: `VAR=x python3 ...` 접두 형태, 범위 밖 경로 `ls ~/.config/...`). 거부되면 에이전트가 Bash를 포기하고 이력 검사를 건너뛴다. leak-scan은 `adddir.txt`로 `~/.config/leak-scan`을 열어 둔다. `--max-budget-usd 1.5`가 실행당 상한.
- diff-review verify 모드: `diff-review/verify.sh [작업디렉터리]` (참 후보 1회 + 거짓 후보 1회, 출력 형식은 눈으로 확인).
