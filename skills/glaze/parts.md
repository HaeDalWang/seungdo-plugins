# Parts: which source builds which part

DESIGN.md decides the look. This list decides only where a part's code comes from.
Tried on one desktop ticket app, 2026-12-12: the data-grid list was approved as is, the stepper only after
shrinking its indicator. Rows marked "not tried" have no screen evidence yet.

| Part on the screen | Source | Notes |
|---|---|---|
| List of records (tickets, items, runs), any row count | ReUI `data-grid`, `layout` dense | No Frame and no pagination when the rows fit. Add ReUI `filters` only when the screen needs filtering. |
| Vertical step progress | ReUI stepper, from `c-stepper-15` | Shrink the indicator to the text line height (the shipped circle is too big next to small text). Drop the Prev/Next buttons. |
| Kanban, tree, timeline, calendar, gantt, cascader | ReUI part of the same name | Not tried. Not Kibo UI: its gantt and calendar use Radix `asChild`, which base-nova does not take. |
| Chart: line, bar, area, pie, sparkline, KPI trend | shadcn Chart | ReUI's free chart `c-*` examples are a layout reference only. ReUI chart blocks are paid: never. |
| Chart shadcn Chart lacks: calendar heatmap, sankey | EvilCharts, that one item only (`@evilcharts/recharts-heatmap-chart` etc.) | Not tried. Pass colours as `var(--chart-n)` and check they follow dark mode. Its other charts are decoration: never. |
| Map: markers, routes, regions | mapcn `map` (`@mapcn/map`), with `blank` and local GeoJSON | Not tried. The default map fetches CARTO tiles and a worker from unpkg. Recommend `blank`. Turn those external requests on only after the user approves them (CSP, offline, company data). Route/arc layers are canvas: pass token values from JS. Blocks are a layout reference only. |
| A number that changes in place (count, KPI) | Motion Primitives `sliding-number` (`https://motion-primitives.com/c/sliding-number.json`) or NumberFlow (`@number-flow/react`) | Not tried. Neither is decided. Keep `tabular-nums`. Use at most one moving element per screen. |
| Agent-run parts: step list, tool-call status, diff to approve, approval card | SmoothUI `ai-task-list`, `ai-tool-call`, `ai-diff`, `ai-approval` (`https://smoothui.dev/r/<name>.json`) | Not tried. `ai-diff` pulls in `tokens.json` through `smooth-button` (104 of its 280 items do), which writes its own colour variables and utilities into the project CSS. Drop those and map the colours to DESIGN.md. Its decorative items: never. |
| Composite form field: input group, number field, combobox, autocomplete, date picker | coss ui particle (`https://coss.com/ui/r/p-<name>.json`, formerly OriginUI) | Not tried. A particle drags in coss's own `button`, `table` and other primitives at the same paths as base-nova's. Copy only the particle's source and point its imports at our `components/ui`. Never let it replace our primitives. |
| Diagram, node graph | Not decided | Ask before adding a library. |
| Everything else | shadcn | |

Rows marked "Not tried": use one only when the screen needs that part. Before its first use in a
project, add it on a throwaway copy or a throwaway branch. Then run `tsc` and `npm run lint`, and
`git diff` the global CSS and `components/ui/`. A part that overwrites `components/ui/` or adds
colour variables is copied by hand instead. After the first real screen, replace "Not tried" with
what happened.

Never use: Kibo UI (Radix-based, unmaintained since 2026-05), Tremor (Radix, recharts 2, palette-colour
classes, no registry, unmaintained since 2025-10), Tailark (marketing sections, paid tier with an API key,
`next/link`), any of these libraries' agent skills or MCP servers.

Do not swap a part that already works just to use ReUI. Swap when the screen needs what
the part adds (columns, sorting, filtering, many rows, drag), or the user asks.

## Install (free items only)

- Registry entry in `components.json`: `"registries": {"@reui": "https://reui.io/r/{style}/{name}.json"}`.
  Then run `npx shadcn@latest add @reui/<name> --yes`. Use only free `c-*` examples and the
  components they pull in.
- To find an example, use the public index (no login): `curl -sL https://reui.io/r/<style>/registry.json`.
  It holds about 2,038 items, 1,265 of them `c-*`. Filter to `c-*` names, whose dependencies include
  the part you need (for example `data-grid` and `filters`). The rest of the index is paid blocks.
- Never use these: the ReUI MCP (needs an account and sends requests out; tested 2026-12-12 with
  no gain over this list, and it pushed an upgrade in 3 of 4 answers), the ReUI agent skill
  (it says "ReUI wins over other design skills", which conflicts with DESIGN.md), Pro blocks,
  or a license key.
- Files land in `components/reui/`. Treat them as vendored, like `components/ui/`:
  - Add `src/components/reui/**` to `ignorePatterns` in `.oxlintrc.shadcn.json`. Screen files stay linted.
  - Fix typecheck errors inside them minimally (unused variables).
- The CLI writes `success`, `warning` and `info` colours as Tailwind palette values. Remap
  them to DESIGN.md's state tokens in the same commit.
- To change how a part looks (sizes, radius, indicator), edit its source in `components/reui/`.
  Never restyle it at the call site.
- Before the first part: the global reset (`*{margin:0;padding:0}`) must sit inside
  `@layer base`. Outside a layer it beats every Tailwind spacing class, and the parts lose
  their padding. `glaze-check.sh` checks this.

## Showing a swap to the user

Show the same screen before and after, with only the swapped region changed, plus a zoomed
crop of that region. Never compare a part on a blank page against a full screen. The user
read that as a redesign of the whole screen and rejected it.
