# seungdo-plugins

스킬을 고치거나 새로 만들 때는 `evals/README.md`의 평가 절차를 따른다.

## 저장소 구조

```
.claude-plugin/   plugin.json(이 저장소 = seungdo 플러그인) + marketplace.json(다른 저장소 플러그인도 등록)
skills/           seungdo 플러그인의 스킬 (grilling·verification-loop·github-ops는 NOTICE.md 포함)
agents/           플러그인이 자동으로 읽는 에이전트 (leak-scan, shell-diagnose, diff-review)
rules/            플러그인 아님 — 사용자가 직접 복사. rules/NOTICE.md = 가져온 파일 출처(ponytail·ECC)
docs/BACKLOG.md   할 일·반복 작업(매월 깡통 대비 다이어트 → archive/)
```

매니페스트를 고쳤다면 커밋 전에:

```bash
claude plugin validate . --strict
claude plugin validate skills --strict
claude plugin validate agents --strict
```

## 밤 작업 (Claude Duet)

`[duet]` 백로그 항목과 `duet/` 브랜치는 클라우드에서 도는 Claude Duet 몫이다. 사용자가 시킬 때만 건드린다.

백로그 항목을 등록하거나 고칠 때 아래 조건에 모두 맞으면 "밤에 Duet에 맡길까요?"라고 한 줄로 묻는다. 맡기자고 하면 제목 앞에 `[duet]`을 붙이고 main에 푸시한다.

- 이 저장소의 파일만으로 끝난다(맥의 세션 기록·로컬 파일·Kiro가 필요 없다).
- 돈이 드는 평가를 돌리지 않는다.
- `rules/`·`skills/`·`agents/`의 문구를 바꾸지 않는다.
