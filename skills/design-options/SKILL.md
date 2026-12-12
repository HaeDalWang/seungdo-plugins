---
name: design-options
description: 설계 고르기. Before building a feature, backend, cloud architecture or tool, lay out 3–5 candidate designs against the user's actual requirements, show what each one costs, show the point where the choice would flip, recommend one, let the user pick, and write the choice as an ADR. Use when the user says 설계 고르기, 설계안 펼쳐줘, 어떤 구조가 맞아, 아키텍처 뭐로 할까, 이거 어떻게 설계해, AWS로 이거 만들려면, 백엔드 구조 잡아줘, or is about to build something whose structure is not decided yet. Not for checking a design that is already chosen, not for drawing out a vague goal before any design exists (grilling).
---

# Design options

Asked "how should I build X?", a model answers with one design it likes, or with a survey
that ends "it depends". Both skip the work: tying each option to *this* system's numbers,
and saying what each option makes harder later. This skill does that work, then hands the
choice to the user with a recommendation.

Working code is not the bar. The bar is a choice the user can explain: why this one, what
it gave up, and when to revisit it.

## Step 0 — Read what exists

- Read the project's decision record (ADRs, `docs/decisions*`, CLAUDE.md, AGENTS.md,
  HANDOFF) and the code the feature will touch. A candidate that contradicts an earlier
  decision must say so and name that decision.
- Climb the simplicity ladder first: can an existing component, a managed service, or no
  new code at all do the job? That becomes candidate 0 below.

## Step 1 — Requirement card

Fill one card. Each value is a number, a short fact, or `모름`.

| Field | Example |
|---|---|
| 하는 일 (one line) | 주문 생성 후 결제·재고·알림 |
| 규모 | 평시 50 RPS, 피크 500 RPS, 데이터 월 10GB |
| 지연 목표 | p99 300ms (사용자 화면) |
| 일관성 | 재고는 강한 일관성, 알림은 늦어도 됨 |
| 데이터 손실 허용 (RPO) / 복구 시간 (RTO) | 0 / 1시간 |
| 가용성 목표 | 99.9% |
| 예산 | 월 $300 이하 |
| 운영 역량 | 운영 1명, Kafka 경험 없음 |
| 이미 정해진 것 | AWS, PostgreSQL, ADR-0004 |
| 바뀔 가능성 | 6개월 안에 해외 리전 추가 가능성 |

- Ask the user **once**, only for values they can judge: business numbers, budget, team,
  what may change. Default the technical ones yourself and mark them `추정`.
- Do not stop because values are `모름`. A `모름` that changes the answer becomes a flip
  point in Step 4.
- The fields above are for a server. Drop the ones that do not apply instead of filling
  them with `해당 없음`. Other kinds of work need their own fields:
  - **Local tool / CLI:** who runs it, where state lives, what happens with two copies
    running at once, how an upgrade meets old files.
  - **Security / isolation:** what is protected, from whom, whether it is a hard boundary
    or a mistake-guard, how it can be bypassed, who can switch it off, how the user sees
    it is on.

## Step 2 — Candidates (3–5)

- **Candidate 0 is always the simplest one that could work**, with no new component if
  possible. Every other candidate must beat it on a field of the card. Otherwise drop it.
- Candidates differ in **structure**, not in product names. "SQS vs Kafka" is one
  candidate with a sub-choice. "Synchronous call vs queue" is two candidates.
- Pick them from `references/catalog.md` when it covers the problem. It covers distributed
  services. For anything else, take candidates from the platform's own docs (what the
  platform can enforce) and from mechanisms the repo already uses, and say that is where
  they came from.
- Read the source page this session before you cite it. If you cannot read it, write
  `추정` next to the claim and name the page.

## Step 3 — One card per candidate

Show each candidate as a short card, not one wide table. The user skims wide text tables.

```
### 후보 1 — 주문 API가 결제를 직접 호출 + outbox로 알림
그림:  [Client] → [Order API] → [Payment]
                      └─(outbox 테이블)→ [Notifier]
맞는 조건: 피크 500 RPS까지 DB 하나로 버팀(추정, 근거: …)
대가: 결제 응답이 느리면 주문 API도 느려짐
새로 생기는 숙제:
  - 멱등성: 결제 재시도에 idempotency key 필요
  - 장애 처리: 결제 timeout 시 "결과 불명" 상태 처리
  - 관측성: outbox 적체 알람
이걸 고르면 버리는 것: 결제 장애와 주문 접수의 분리
```

"새로 생기는 숙제" uses the review lenses below, plus any field from the card that this
candidate makes worse (for a security tool: bypassable, invisible, hard to switch off).
Name only what this candidate makes harder, with one concrete line each:

트레이드오프 · 장애 처리 (느림 / 중간 실패 / 결과 불명) · 멱등성 (두 번 오면) ·
동시성 (둘이 동시에 바꾸면) · 관측성 (어떻게 알아차리나) · 하위 호환성 (누가 의존하나) ·
기술 부채 · 성능 저하와 대체 동작 · 영속성·내구성 (잃으면, 복구해 봤나)

On 대체 동작: AWS Well-Architected REL05-BP01 recommends graceful degradation. Amazon
Builders' Library "Avoiding fallback in distributed systems" warns that a fallback path
which rarely runs is itself a risk. If a candidate relies on a fallback, say how that path
gets exercised in normal operation.

## Step 4 — Flip points

List the conditions under which the recommendation would change, each tied to a card
field: "피크가 2,000 RPS를 넘으면 후보 2", "RPO가 0이 아니어도 되면 후보 0으로 충분".
Every `모름` that matters shows up here. This is what makes the choice revisitable.

## Step 5 — Recommend, then let the user pick

- Recommend one candidate in one line, with the card field that decides it.
- If the choice turns only on technical facts (no cost, permission, deletion, customer
  wording or visible behavior at stake), decide it yourself, record why in the ADR, and
  move on. Settle a fact that one quick test can answer by running the test first.
- Otherwise ask one question. The candidate cards above are the options, recommended
  first, each with its deciding field. Never a bare numbered list. Do not ask per-detail
  questions. The user tends to accept defaults, so the recommendation carries most of the
  weight. Make it right.

## Step 6 — Write the ADR

Follow the repo's existing convention (numbering, folder, language). If there is none,
use `docs/decisions/NNNN-<slug>.md`:

```
# NNNN. <결정 제목>
날짜 · 상태: 채택
## 맥락          — 하는 일, 요구 카드 (모름 포함)
## 후보          — 후보마다 한 줄 + 버린 이유
## 결정          — 고른 후보와 결정한 카드 항목
## 생긴 숙제     — 렌즈별 한 줄 (Step 3 그대로)
## 다시 볼 조건  — Step 4 flip points
```

"생긴 숙제" and "다시 볼 조건" are the input for a later milestone review. If a
`blindspot-review` skill is installed, its Method 5 reads them: tell the user that this
review exists, and that it fits after several decisions or before showing the design to
anyone. If it is not installed, do not mention it.

## What the user sees

The user cannot read long pages. What you show them (chat or note) has at most 5 headings
and at most 3 lines under each: 무엇을 정하나 / 후보 (one line each, lightest first) /
추천 + 한계 / 이러면 답이 바뀜 / 물어볼 것. Steps 1–4 in full go below a collapsed
`> [!note]- 자세히` block, or in the ADR. Never show the full candidate cards first.

## Pitfalls

- **Survey without a choice.** Ending with "상황에 따라 다릅니다" fails the skill. The
  flip points are where "it depends" belongs.
- **Fashion candidates.** Microservices, event sourcing or Kafka offered with no card
  field that needs them. Candidate 0 exists to catch this.
- **Recalled numbers as fact.** Throughput limits, prices and quotas change. Read the doc
  this session or label the number `추정`.
