---
inclusion: always  # Kiro steering reads this; Claude Code ignores it
paths:
  - "**/*.{tsx,jsx,vue,svelte,html,css}"
---
# UI work (Glaze)

A task that adds a screen or changes a screen's layout — including a screen that comes as a
side effect of a feature task — invokes the `glaze` skill before any screen code is written.
Not for copy edits or bug fixes inside an existing layout.

Workers (Kiro, Codex) do not decide looks: a worker builds a screen only after the project's
`DESIGN.md` covers it; otherwise it stops and hands the screen back to the coordinator.
