# 출처

`SKILL.md`는 [ECC (Everything Claude Code)](https://github.com/affaan-m/ECC)의
`skills/verification-loop`을 가져와 수정한 것이다. 원본은 MIT이며, 이 디렉터리도 MIT로 유지한다.

| 변경 | 내용 |
|---|---|
| 추가 | frontmatter에 출처 표기 |
| 수정 | npm 가정 대신 프로젝트 실제 명령 감지(Step 0) (2026-10-16, `3fe1b96`·`6f07ad6`·`d6e897a`) |
| 삭제 | 커버리지 80%·Continuous Mode·`/verify` |
| 수정 | 보안 스캔·diff를 기본 브랜치 merge-base 기준 변경 파일로 한정, 변경 없음은 SKIPPED로 보고 |
| 반영 | 원본 버그 수정 2개(2026-12-23): 비밀 값 스캔은 `file:line`만 출력(`6a2f061`), 긴 출력은 `pipefail`을 켜고 `tail`로 넘김(`9c21aaa`) |
| 반영 | `6a2f061`의 "운영 DB를 가리키면 테스트를 멈춘다"를 "테스트보다 앞선 메시지에서 확인"으로 고쳐 넣음(2026-12-23). 스캔을 맨 앞으로 옮기자 이 문장 없이는 diff 읽기와 테스트를 동시에 실행했다 |
| 추가 | 비밀 값 스캔을 맨 앞(Step 0)으로 옮기고, 걸린 파일은 값을 가려서 읽음. description의 "Load it alone, before any git diff"는 지우지 않는다: 이 문장이 없으면 모델이 스킬 호출과 `git diff`를 같은 메시지로 보내 본문 지시가 늦는다(54/54) |

채택 근거: ECC 스킬 중 다른 스킬을 참조하지 않는 유일한 자립형이다.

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
