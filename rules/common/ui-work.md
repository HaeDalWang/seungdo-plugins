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
one Korean line what you are doing and why. Check each setup step and do only the missing
ones.

Setup (once per project):
1. shadcn initialized (`components.json`). Precondition: React + Tailwind + npm build; if the
   project is not that, ask before converting.
2. `impeccable` skill installed (`npx impeccable install -y --providers=claude --scope=project`).
   No `PRODUCT.md` → "제품 컨셉 문서가 아직 없어서 몇 가지 먼저 물을게요" and run impeccable `init`.
3. No `DESIGN.md` → "컨셉이 아직 없어요. 시안 3개 뽑아 볼까요?" Yes → impeccable's direction
   round. No → build from the closest existing screen and say which one.
4. Once DESIGN.md exists: register its type steps and table shapes as named classes or `ui/`
   parts (shadcn skill `design-system.md` procedure when that skill is available), then wire
   `@shadcn/lint` into Oxlint as `.oxlintrc.shadcn.json`:
   `{"jsPlugins":["@shadcn/lint"],"rules":{"shadcn/no-arbitrary-values":"error","shadcn/no-raw-colors":"error","shadcn/no-inline-styles":"error","shadcn/no-unknown-classes":"error","shadcn/require-static-classes":"error","shadcn/no-restyle":["error",{"allow":["layout"]}]}}`
   and add it to the project's lint command. On first wiring, report the violation counts and
   fix only files you touch; no mass cleanup.

Every screen:
5. Invoke `impeccable` before writing screen code. A screen DESIGN.md does not cover → step 3
   question for that screen. Each screen gets its own layout: decide what fills each region
   before data exists; never drop it into another screen's frame and leave regions empty.
6. Build → lint → a new part that styles itself outside `ui/` → move only that part in. A new
   type size, table shape or token → add it to `DESIGN.md` in the same commit.
7. Before calling it done, show the user one capture of the screen (how a screen looks is
   theirs to judge).

Workers (Kiro, Codex) do not decide looks: steps 2–5 stay with the coordinator; a worker
builds a screen only after DESIGN.md covers it.
