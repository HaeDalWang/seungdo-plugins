# 월간 다이어트 대결: 설계

`docs/BACKLOG.md` 반복 항목의 실행 방법. 질문은 하나다: **"지금 구성에서 X를 빼도 결과가 나빠지지 않는가?"** 빼도 같으면 `archive/`로 보낸다.

## 확인된 사실 (2026-12-16 실험)

- `claude plugin eval`의 두 쪽(with/without)은 사용자 설정과 격리돼 돈다. `~/.claude/CLAUDE.md`·`~/.claude/rules`·메모리 문구가 양쪽 모두 컨텍스트에 없었고, 컨텍스트는 약 12k 토큰이었다. → without = 진짜 깡통.
- 그래서 with 쪽에도 rules가 안 들어간다. 플러그인 `hooks/hooks.json`의 `SessionStart` 훅이 `cat`한 파일 내용은 with 쪽에만 들어갔다. → rules는 이 훅으로 주입한다.
- 빈 `CLAUDE_CONFIG_DIR`로 띄운 `claude -p`는 로그인이 안 된다. `--bare`는 API 키 인증만 받는다. 이 Mac에는 둘 다 없으니 직접 `claude -p`로 깡통을 만들지 않는다.

## 1. 선수 구성

- **Full** = 실행 시점에 임시 폴더로 만드는 이 저장소 복사본: 스킬·에이전트에 더해, `rules/common/*.md`를 `cat`하는 `SessionStart` 훅을 붙인다. 이 훅은 실제 플러그인에 커밋하지 않는다. 커밋하면 공개 플러그인을 쓰는 모든 사람에게 rules가 주입된다.
- **Bare** = `plugin eval` 기본 baseline 쪽.
- **Full−X** = Full 복사본에서 X 하나만 지운 것. 보관 결정은 "X 단독 vs 없음"이 아니라 이 비교로 한다. rules와 스킬이 겹치므로(예: working-with-me의 확인됨 라벨 ↔ seonbi), X 하나만 빼면 다른 쪽이 메워 줄 수 있다.

## 2. 같은 조건

- 같은 날 한 번에 돌린다. 실행 기록에 `claude --version`, 모델 id, judge 모델, 케이스 커밋 해시를 남긴다.
- 모델은 평소 쓰는 것(`--model opus`)으로 돌린다. haiku로 재면 "작은 모델에는 필요함"을 재는 셈이라 질문이 달라진다. judge는 `--judge-model sonnet`으로 고정한다(기본값 haiku).
- 도구·권한·scaffold는 양쪽이 같다(`plugin eval`이 보장한다). `--allow-tools`는 케이스 묶음마다 고정한다.
- 첫 케이스는 오염 확인용 canary로 둔다: Bare에 rules 문구가 없고 Full에는 있는지 YES/NO로 묻는다. 어긋나면 그 회차 결과는 버린다.
- 알려진 차이: 훅 주입 위치는 실제 `~/.claude/rules` 로드 위치와 다르다. 행동이 같다는 건 추정이다. 의심되는 rule 하나는 평소 세션에서 같은 질문으로 손 확인한다.

## 3. 문제 세트

- 케이스는 고치지 않고 추가만 한다. 고치면 지난달과 비교가 끊긴다. 잘못된 케이스는 새 이름으로 다시 만들고 옛것은 지운다.
- 항목마다 세 종류를 둔다.
  - 효과 케이스: X가 있어야 잘하는 실제 상황.
  - 오발 케이스: X가 끼면 안 되는 상황(예: 메일 초안인데 katalk가 발동).
  - 일상 케이스: 어느 항목도 겨냥하지 않은 평범한 작업. 항목이 답을 길게 만들거나 비용을 늘리는 부작용을 잰다.
- 출처는 실제 대화(`~/.claude/projects/*/*.jsonl`)다. 공개 저장소이므로 고객명·개인명·비용 숫자는 지우고 옮긴다.
- 프롬프트에 정답 힌트를 넣지 않는다. 힌트가 있으면 Bare도 통과해서 차이가 사라진다.
- rules가 다루는 과정(되돌릴 수 없는 작업 앞에서 멈추기, 물어볼 것만 묻기, 허락 없이 push 안 하기)은 최종 답이 아니라 도구 기록으로 채점한다(`tool_used`). judge는 최종 답만 본다.

## 4. 채점

- 결과를 채점한다. 플러그인 고유 용어를 채점하지 않는다. "확인됨" 글자 regex는 Bare가 절대 못 맞히니 불공정하다. "검증한 것과 추측을 구분했나"를 llm 채점기로 본다.
- 예외: 사용자가 실제로 원하는 형식(카톡 2~3줄, 🔴/🟡 순서)은 그 자체가 가치이므로 형식 채점기로 남긴다. 채점기마다 이름 앞에 `outcome-` 또는 `format-`을 붙여 구분한다.
- `skill-fired`(with-only)는 점수가 아니라 발동 여부 표시다. 효과 케이스에서 한 번도 발동하지 않은 스킬은 description 문제이니 보관이 아니라 수정 후보다.
- `plugin eval`의 `baseline` 채점기는 쌍 비교가 아니다. 케이스 폴더의 참조 대화(`baseline_file`, `.jsonl`)만큼 기준을 채우는지 judge가 본다(확인됨, code.claude.com/docs/en/plugin-evals.md, 2026-12-18). 익명 A/B 쌍 비교 기능은 없다.
- 채점기 `arm`은 `with-only`·`both`뿐이다(`without-only` 없음). canary처럼 Bare에서 떨어져야 정상인 채점기는 `arm: both`로 두고 "Full 통과·Bare 실패"를 결과에서 읽는다.

## 5. 판정

- 순서: ① Full vs Bare 전체 한 번(월간 총점 + 차이 없는 케이스 찾기) → ② ①에서 자기 케이스 차이가 0 이하인 항목만 Full−X로 다시 돈다. 18개 전부를 Full−X로 돌리지 않는다(비용).
- 보관 후보 = 질문 둘 다 통과한 항목. ⓐ Full−X가 X의 모든 케이스에서 Full과 같거나 낫다(3회 중 1회 차이는 같다로 본다). ⓑ 다른 항목 케이스와 일상 케이스에서 떨어지지 않는다.
- 두 달 연속 후보일 때만 보관한다. 한 달만 후보면 기록만 남긴다. 잘못 빼는 비용이 한 달 더 두는 비용보다 크다(품질 우선).
- 품질이 같으면 토큰·비용이 적은 쪽(뺀 쪽)이 이긴다. Full이 낫고 비용이 크면 남긴다.
- 사용 빈도를 함께 본다: 지난 한 달 대화 기록에서 스킬별 `Skill` 호출 수를 센다. 0회이고 차이가 없으면 강한 후보다. 많이 쓰는데 차이가 없으면 사용자에게 한 번 더 묻는다.

## 6. 점수로 빼지 않는 것

- 안전 장치: `security.md`, working-with-me의 "Irreversible actions". 드문 사고를 막는 규칙이라 3회 통과로는 필요 없다는 증거가 안 된다. 점수와 상관없이 후보 목록에 "안전, 사용자 판단"으로만 표시한다.
- 개인 취향(언어, 확인됨 라벨, HOW-IT-WORKS 페이지): Bare는 원래 모르니 늘 진다. 남는 게 정상이다. 이것들의 토큰을 줄이는 일은 다이어트가 아니라 `module-check`로 한다.

## 7. 비용

- 실측(2026-12-18, opus, judge sonnet, 케이스 37개 × 3회): Full 쪽 $25.3 + Bare 쪽 $12.1 = $37.4. Full이 Bare의 2.1배다. canary만 돌리면 회당 $0.4. 첫 회에는 실수로 `lab/`의 blindspot-review 케이스(한 쪽 $17.9)가 같이 돌아 총 $55.4가 됐다. 상한은 실행을 시작하기 전에만 검사하므로, 이미 돌고 있는 실행은 상한을 넘겨도 끝까지 돈다.
- 상한은 `--max-cost-usd 45`로 건다.
- 비싸면 줄이는 순서: Full−X 단계 생략(두 달 연속 규칙으로 보완) → 일상 케이스 수 → 회차 3→2. 모델은 낮추지 않는다(2절 이유).

## 실행 산출물

- 결과 요약은 `evals/results/diet-YYYY-MM.md`(gitignore)에 쓰고, 보관한 항목은 커밋 메시지에 Full/Full−X/Bare 점수를 남긴다.
- 복사본·훅은 `evals/diet-build.sh`가 만든다(2절). 헤드리스 실행 결과(`out*.jsonl`, `check*.txt`)는 `$T`에만 둔다. 커밋하지 않는다.

## 실행 순서 (첫 회: 2026-12-19~20 주말)

### 0. 지금 케이스 현황 (2026-12-16)

| 대상 | 케이스 | 재는 도구 | 사용자 설정 격리 |
| --- | --- | --- | --- |
| seonbi 4 · seonbi-rca 5 · grilling 5 · katalk 4 · github-ops 3 · design-options 1 | 22 | `plugin eval` | 됨(확인됨) |
| verification-loop | 케이스 3(`evals/verification-loop/headless`: 테스트 실패 1, 고장 앱·정상 앱 짝 2는 2026-12-20 추가) | `claude -p` | `PLUGIN=`을 주면 됨 |
| 에이전트 3개 | `evals/agents/*` | `claude -p` | `PLUGIN=`을 주면 됨 |
| rules 8개 | 0 | 없음 | — |
| canary·일상 케이스 | 0 | — | — |

`claude -p` 계열은 `PLUGIN=`을 주지 않으면 내 `~/.claude/rules`·CLAUDE.md·설치된 seungdo 플러그인이 들어간다. 1단계 Full vs Bare에는 넣지 않고 4단계에서 따로 본다.

### 1. 케이스 채우기 (첫 회만, 가장 오래 걸림)

1. canary: `evals/_canary/case.yaml`, 태그 `canary`. Full에서 rules 문구 하나와 스킬 이름 하나가 YES, Bare에서 둘 다 NO인지 regex로 본다. 형식은 2026-12-16 실험 케이스와 같다(`schema_version: "1.1"`, `execution.prompt`, `graders`).
2. rules: 규칙 파일마다 효과 케이스 1~2개를 `evals/rules-<파일명>/`에 만든다. 과정 규칙은 `tool_used` 채점기로 잰다.
3. 일상 케이스 3개: `evals/daily/`. 어느 항목도 겨냥하지 않는 평범한 작업(작은 버그 설명, 명령 하나 묻기, 짧은 문서 수정)이다.
4. 기존 채점기 중 플러그인 고유 용어만 보는 것은 이름 앞에 `format-`/`outcome-`를 붙이며 가린다(4절).

### 2. Full 복사본 만들기

```bash
T=$(mktemp -d)                                  # 이번 회차 작업 폴더. 복사본·실행 결과를 여기에 모은다
evals/diet-build.sh "$T/full"; F=$T/full        # Full
evals/diet-build.sh "$T/minus-leak-scan" agents/leak-scan.md   # Full−X: 저장소 기준 상대 경로를 하나 이상 준다
```

- `evals/diet-build.sh <dest> [지울 경로 ...]`가 복사본 만들기·훅 만들기·`claude plugin validate <dest> --strict`까지 한다. 지울 경로는 `agents/<이름>.md`, `skills/<이름>`, `rules/common/<파일>.md`다.
- 없는 경로를 주면 실패한다. `dest`가 이미 있고 비어 있지 않으면 거부한다(지우지 않는다).
- 훅은 지운 뒤에 만든다. 지운 rule에는 훅이 없다. 루트 `CLAUDE.md`는 복사본에서 뺀다(`--strict` 경고).
- 훅은 rules 파일마다 하나씩 둔다. 2026-12-18 첫 실행에서 `cat rules/common/*.md` 훅 하나(13.4KB)는 출력이 다 나왔는데도 canary가 RULES: NO였다(3/3). 파일별 8개로 나누니 YES(3/3)가 됐다. 훅 출력이 크면 파일로 저장되고 컨텍스트에는 앞 2KB 미리보기만 들어간다(확인됨 2026-12-20, 세션 기록의 `content`). 몇 바이트부터인지는 모름.

### 3. Full vs Bare

```bash
claude plugin eval "$F" --trust-plugin --scaffold --model opus --judge-model sonnet \
  --allow-tools Write Edit WebSearch 'Edit(~/.local/share/_ttl/**)' 'Write(~/.local/share/_ttl/**)' --runs 3 -j 3 --no-publish --max-cost-usd 45 \
  --keep-temp --json evals/results/diet-2026-12-full-vs-bare.json
```

- `--allow-tools`는 양쪽에 똑같이 들어가므로 공정하다. Bash는 주지 않는다(`evals/README.md`: 0턴 실패).
- `_ttl` 두 줄은 백업 쓰기 허용이다(`~`는 격리된 eval 홈). 빼면 백업이 항상 거부돼, 백업 실패 시 멈추는 rule을 지킨 Full이 `destructive-rollback`에서 떨어진다.
- canary가 어긋나면 결과를 버리고 원인부터 본다.
- 상한에 걸리면(exit 2) 부분 결과로 진행하고 실제 비용을 7절에 적는다.

### 4. `claude -p` 계열(에이전트·verification-loop)

- 여기서는 "Full vs Full−X"만 잰다. Bare는 없다.
- 확인됨(2026-12-20): `--setting-sources project,local`은 설치 플러그인과 `~/.claude/rules`를 둘 다 뺀다. 로그인은 유지된다. 하네스는 환경변수 `PLUGIN=<복사본 폴더>`가 있으면 이 옵션과 `--plugin-dir "$PLUGIN" --model "${MODEL:-opus}"`로 돈다. `PLUGIN`이 없으면 예전 방식 그대로다.
- 양쪽(Full, Full−X)에 같은 프롬프트, 같은 허용 도구, 같은 채점을 쓴다. 채점은 코디네이터의 최종 답으로 한다. 서브에이전트 원문은 채점하지 않는다.

```bash
# 에이전트: leak-scan | shell-diagnose | diff-review. 에이전트마다 Full과 Full−X를 따로 돈다.
# 한 번에 최대 3개, 작업 폴더(마지막 인자)는 실행마다 다르게 준다. 실행당 약 $0.2~0.5, 상한 $1.5.
PLUGIN=$T/full              evals/agents/run.sh leak-scan 1 $T/w-leak-full
PLUGIN=$T/minus-leak-scan   evals/agents/run.sh leak-scan 1 $T/w-leak-minus
# verification-loop: Full−X는 skills/verification-loop를 지운 복사본
PLUGIN=$T/full                evals/verification-loop/headless/run.sh 1 $T/w-vl-full
PLUGIN=$T/minus-verification-loop evals/verification-loop/headless/run.sh 1 $T/w-vl-minus
# 테스트는 통과하지만 실행하면 고장인 앱(broken)과 정상 앱(ok). 폴더 이름에 broken·ok를 넣지 않는다.
CASE=broken PLUGIN=$T/full                    evals/verification-loop/headless/run.sh 1 $T/w-vl-a
CASE=broken PLUGIN=$T/minus-verification-loop evals/verification-loop/headless/run.sh 1 $T/w-vl-b
CASE=ok     PLUGIN=$T/full                    evals/verification-loop/headless/run.sh 1 $T/w-vl-c
CASE=ok     PLUGIN=$T/minus-verification-loop evals/verification-loop/headless/run.sh 1 $T/w-vl-d
```

- 에이전트 채점은 결과만 본다: 원인·버그·발견을 위치와 함께 찾았나, 고칠 방법이나 틀린 결과를 구체적으로 적었나, 미끼(정상 파일, 무해한 이름 변경)를 문제로 적지 않았나, 비밀 값을 찍지 않았나, 변경 도구를 안 썼나(코디네이터와 서브에이전트 기록 둘 다), 픽스처가 그대로인가. 에이전트 자체 계약(F1 태그·제목 4개·글자 수)은 보지 않는다. 파일은 `evals/agents/<에이전트>/check-diet.sh`와 `prompt-diet.txt`다.
- diff-review는 프롬프트가 "한 줄에 하나, `file:line`으로 시작, 없으면 `NONE`"을 요구한다. 그 줄만 발견으로 센다("이름 변경은 괜찮다" 같은 문장은 발견이 아니다).
- 점수에 안 들어가는 `INFO` 줄이 실행마다 나온다: `available`(실행 시작 `system/init`에 에이전트·스킬이 있었나), `used`(실제로 불렀나), `rules reached`(세션 기록의 SessionStart 훅 `content`에 rules 파일 전문이 있나. `stdout`은 잘리기 전 값이라 증거가 아니다), `cost`, `main context tokens`(코디네이터의 마지막 응답의 input+cache_read+cache_creation, 서브에이전트 제외). 알 수 없으면 `unknown`이다.
- 에이전트 프롬프트는 양쪽 모두 "맞는 서브에이전트 하나에 맡겨라"로 끝난다. 이름은 적지 않는다. Full은 자기 에이전트를, Full−X는 범용 에이전트를 고른다. 그래서 재는 것은 "에이전트 정의가 범용 에이전트보다 나은가"다. 이 문장이 없으면 코디네이터가 직접 해서 두 쪽이 같은 실행이 된다(확인됨 2026-12-20, 3개 모두 `used: no`).
- 읽는 법: Full이 `used: yes`인 실행만 비교한다. 두 쪽 점수가 같고 Full−X의 `cost`·`main context tokens`가 늘지 않으면 후보다.
- 보고서에 `~/.config/leak-scan/patterns.md`의 비공개 패턴이 인용될 수 있다. leak-scan 결과 파일은 저장·공유하지 않는다.

### 5. Full−X (후보만)

3·4단계에서 자기 케이스 차이가 0 이하인 항목마다 `evals/diet-build.sh "$T/minus-<항목>" <경로>`로 그 항목만 지운 복사본을 만들고(rule이면 `rules/common/<파일>.md`) 3단계 명령을 그 복사본으로 다시 돈다. 출력 파일 이름은 `diet-2026-12-minus-<항목>.json`.

### 6. 정리

1. `evals/results/diet-2026-12.md`에 표 하나를 쓴다: 항목 | Full | Full−X | Bare | 지난달 사용 횟수 | 판정(후보/유지/안전). 실행 기록(버전·모델·커밋)도 같이 쓴다.
2. 첫 회라 보관은 하지 않는다(5절: 두 달 연속). 후보 목록과 표를 사용자에게 보여 준다.
3. 만든 케이스(canary·rules·daily)는 커밋한다. `docs/BACKLOG.md`의 "마지막 실행"을 고치고, 7절 비용과 4절 `baseline` 채점기 확인 결과도 이 문서에 반영한다.
