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
