---
inclusion: always  # Kiro steering reads this; Claude Code ignores it
paths:
  - "**/*.{tsx,jsx,vue,svelte,html,css}"
---
# UI work (Glaze)

Applies when a task adds a screen or changes a screen's layout, including a screen that
comes as a side effect of a feature task. Not for copy edits or bug fixes inside an
existing layout.

The user never types design commands. You start each step yourself and tell the user in
one Korean line what you are doing and why.

1. Before writing screen code, invoke the `impeccable` skill. Not installed in the project →
   install it (`npx impeccable install -y --providers=claude --scope=project`) and say so.
2. No `PRODUCT.md` → "제품 컨셉 문서가 아직 없어서 몇 가지 먼저 물을게요" and run impeccable `init`.
3. No `DESIGN.md`, or the screen needs a look DESIGN.md does not cover → "이 화면 컨셉이 아직
   없어요. 시안 3개 뽑아 볼까요?" Yes → impeccable's direction round. No → build from the
   closest existing screen and say which one.
4. Each new screen gets its own layout decision: what fills each region before data exists.
   Never drop it into another screen's frame and leave regions empty.
5. After each screen: run the project's lint (`@shadcn/lint` where set up). A new part that
   styles itself outside `ui/` → move only that part in. A new type size, table shape or token
   → add it to `DESIGN.md` in the same commit.
6. Before calling it done, show the user one capture of the screen (how a screen looks is
   theirs to judge).

Workers (Kiro, Codex) do not decide looks: steps 2–4 stay with the coordinator; a worker
builds a screen only after DESIGN.md covers it.
