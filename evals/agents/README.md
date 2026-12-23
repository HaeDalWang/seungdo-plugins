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
- diff-review verify 모드: `diff-review/verify.sh [작업디렉터리]` (참 후보와 거짓 후보를 한 목록으로 1회, 기본 모델 sonnet).

## 다이어트 모드 (`PLUGIN=`)

Full과 Full−X(에이전트 하나를 지운 복사본)를 같은 조건으로 비교한다. 설계는 `docs/DIET.md` 4절.

```bash
T=$(mktemp -d)
evals/diet-build.sh "$T/full"
evals/diet-build.sh "$T/minus" agents/leak-scan.md          # 지울 경로는 저장소 기준 상대 경로
PLUGIN=$T/full  evals/agents/run.sh leak-scan 1 $T/w-full    # 작업 폴더는 실행마다 다르게
PLUGIN=$T/minus evals/agents/run.sh leak-scan 1 $T/w-minus   # 모델은 MODEL=<이름>, 기본 opus
```

- `PLUGIN`이 없으면 위 설명 그대로다(`prompt.txt`, 서브에이전트 원문 채점, `check.sh`).
- `PLUGIN`이 있으면 `--setting-sources project,local --plugin-dir "$PLUGIN" --model "${MODEL:-opus}"`로 돈다. 설치된 플러그인과 `~/.claude/rules`는 안 들어간다. 출력은 `out1.jsonl`(stream-json)이다.
- 프롬프트는 `<agent>/prompt-diet.txt`다. 에이전트·플러그인 이름과 정답 힌트가 없고, 양쪽 모두 "맞는 서브에이전트 하나에 맡겨라"로 끝난다. diff-review는 "한 줄에 하나, `file:line`으로 시작, 없으면 `NONE`"을 요구한다.
- 채점은 `<agent>/check-diet.sh`가 코디네이터 최종 답으로 한다. 결과 검사만 있고 에이전트 계약 검사(태그·제목·글자 수·`subagent_ran`)는 없다. Full과 Full−X의 검사 수가 같다. 변경 도구 검사는 코디네이터와 서브에이전트 기록을 모두 본다.
- 점수 밑에 `INFO` 줄(점수 아님): `available`, `used`, `rules reached`, `cost`, `main context tokens`. 알 수 없으면 `unknown`. 계산은 `diet-info.py`.
- 실패한 검사는 `out1.jsonl`의 최종 답을 읽고 답이 틀렸는지 검사가 틀렸는지 가른다. 검사가 틀렸으면 저장한 답을 다시 채점한다(`bash <agent>/check-diet.sh <run 폴더> <out1.jsonl> <snap1.before>`). claude를 다시 돌리지 않는다.
