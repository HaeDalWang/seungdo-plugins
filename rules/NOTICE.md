# 출처

## `common/simplicity.md` — ponytail

`common/simplicity.md`는 [ponytail](https://github.com/DietrichGebert/ponytail) 5.4.0의
`skills/ponytail/SKILL.md`에서 가져와 수정한 것이다(2026-12-23에 4.10.0 기반에서 갱신).
원본은 MIT이며, 이 파일도 MIT로 유지한다.

| 변경 | 내용 |
|---|---|
| 제거 | Levels(lite/full/ultra)와 세션 유지 문구 — 모드 전환 장치. full 하나만 씀 |
| 제거 | 하드웨어 보정 문구 — 작업 영역 밖 |
| 이동 | "작은 테스트 하나를 남긴다" 규칙 → `common/testing.md` |
| 추가 | 적용 범위에 IaC·스크립트 명시, 사다리 3단에 인프라 예시(S3 lifecycle, chart value) |
| 추가 | Never cut에 배포물 기본값(버전 고정, 리소스, probe, 접속 경로) — 이 문장이 없으면 k8s 매니페스트에서 모두 빠졌다 |
| 추가 | Output에 확신도 표기(`working-with-me.md`) 유지 조항 |
| 추가 | Rules에 "Surgical changes" 1항목 — Karpathy식 코딩 가이드라인("Surgical Changes")에서 착안, 문장은 새로 씀 |

주석 태그는 원본 5.x의 `shortcut:` 대신, 기존 코드의 주석과 호환되도록 `ponytail:`을 그대로 쓴다.

---

MIT License

Copyright (c) 2026 DietrichGebert

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.

---

## `common/coding-style.md`·`development-workflow.md`·`git-workflow.md`·`security.md`·`testing.md` — ECC

이 다섯 파일은 [ECC (Everything Claude Code)](https://github.com/affaan-m/ECC)의 `rules/common/`에 있는
같은 이름의 파일을 가져와 수정한 것이다. 원본은 MIT이며, 이 파일들도 MIT로 유지한다.

| 파일 | 바꾼 내용 |
|---|---|
| `coding-style.md` | 심각도 표 추가, 이후 대부분 다시 씀 |
| `development-workflow.md` | 단계 이름과 순서만 남기고 본문은 다시 씀. 없는 에이전트(planner·tdd-guide·code-reviewer) 호출 삭제 |
| `git-workflow.md` | 커밋 형식·PR 절차는 거의 그대로. attribution 문장 교체 |
| `security.md` | 점검 목록은 거의 그대로. 문제를 찾았을 때의 절차를 다시 씀, 적용 파일 범위(`paths`) 추가 |
| `testing.md` | 커버리지 80%·TDD 강제 삭제 후 다시 씀 |

---

MIT License

Copyright (c) 2026 Affaan Mustafa

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
