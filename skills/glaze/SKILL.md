---
name: glaze
description: 글레이즈(Glaze, 디자인 틀 붓기). Run the whole UI design cycle for an app project yourself — shadcn setup, impeccable PRODUCT.md and 3 concept drafts, DESIGN.md, named type steps, @shadcn/lint, then per-screen build → lint → DESIGN.md update → better-interface review — without the user typing any design command. Use when the user says 글레이즈, Glaze, 디자인 해줘, 디자인 입혀줘, 화면 만들어줘, 화면 다시 만들어줘, 화면 손봐줘, UI 정리, 컨셉 잡아줘, 시안, or when any task (including a feature task) adds a new screen or changes a screen's layout. Not for copy edits or bug fixes inside an existing layout.
---

# Glaze

The user does not remember design commands and will not type them. You run every step,
and before each step that needs the user, say in one Korean line what is missing and what
you propose ("컨셉이 아직 없어요. 시안 3개 뽑아 볼까요?"). Never ask the user to type a
slash command.

## Start: check the project

Run `scripts/glaze-check.sh <project-root>` (this skill's folder). It prints one ✓/✗ line
per setup item. Do only the ✗ items, in order. If you cannot run shell commands, read the
same files by hand (list below) and say the check was manual.

Before step 1, read the project's own rules for screens (AGENTS.md, CLAUDE.md, and the design,
UX and lint docs they point to). They win over this skill. A lint policy the project wrote down
stays as it is: propose more rules, never turn them on. An app with a DESIGN.md or a look its
users already know keeps that look: no new concept unless the user asks for one.

## Setup (once per project)

1. **shadcn** — `components.json` exists. Precondition: React + Tailwind + npm build. If the
   project is not that, stop and ask before converting (it changes the build).
2. **impeccable** — `.claude/skills/impeccable/SKILL.md` exists; if not, install it:
   `npx impeccable install -y --providers=claude --scope=project`.
   No `PRODUCT.md` → "제품 컨셉 문서가 아직 없어서 몇 가지 먼저 물을게요" → invoke the
   `impeccable` skill with `init`.
3. **Concept** — no `DESIGN.md` → "컨셉이 아직 없어요. 시안 3개 뽑아 볼까요?"
   Yes → invoke `impeccable` for the first screen; its direction round shows the drafts and
   writes DESIGN.md. No → build from the closest existing screen and say which one.
   One of the three drafts is always the plain one: white, neutral, thin lines, close to the
   shadcn defaults, strong colour only for states and the main button.
4. **Fix the system** (after DESIGN.md exists):
   - Register DESIGN.md's type steps and table shapes as named classes or `ui/` parts
     (follow the shadcn skill's `design-system.md` procedure if that skill is available).
   - Add `@shadcn/lint` as a dev dependency and write `.oxlintrc.shadcn.json` next to
     `package.json`:
     `{"jsPlugins":["@shadcn/lint"],"rules":{"shadcn/no-arbitrary-values":"error","shadcn/no-raw-colors":"error","shadcn/no-inline-styles":"error","shadcn/no-unknown-classes":"error","shadcn/require-static-classes":"error","shadcn/no-restyle":["error",{"allow":["layout"]}]}}`
   - Make the `lint` script run it too (e.g. `oxlint && oxlint -c .oxlintrc.shadcn.json`).
   - First wiring: report the violation counts by rule; fix only files this task touches.

## Every screen

5. Invoke `impeccable` before writing the screen. A screen DESIGN.md does not cover → the
   step-3 question for that screen. Decide what fills every region before data exists;
   never drop a new screen into another screen's frame and leave regions empty.
   Pick each part's source from `parts.md` (this skill's folder) before writing it.
   A part from a "Not tried" row: before its first use, say in the plan that it goes through
   the throwaway-branch check under that table (`tsc`, lint, `git diff` of global CSS and `components/ui/`).
6. Build → `npm run lint` → a part that styles itself outside `ui/` → move only that part in.
   A new type size, table shape or token → add it to DESIGN.md in the same commit.
7. Review once, for a new screen or a changed layout (skip it for a small edit). Read
   `review/better-interface/SKILL.md` in this skill's folder and the seven `review/better-*`
   skills it names, from there, not from the project. Review the rendered screen, not only the
   code, and operate it: delete something, save with a wrong value, open each dialog, use only
   the keyboard, look at 320px and 390px (a desktop app: its minimum window width). Then run
   `scripts/axe-check.sh <url of each screen>` on the running preview (behind a login: save a
   Playwright storage state of a test account outside the repo and set `AXE_STATE=<file>`; the
   output names the page it saw, a login page is not a pass): reading and clicking miss what it
   catches. Fix every HIGH and MEDIUM finding in the token or the
   shared part first, then run lint and the axe check again. List every line axe still
   prints, with the reason it stays. DESIGN.md and shadcn token names win over a
   `better-*` rule. Adding undo, a confirm step, focus moves or clearer messages is part of the
   fix. Removing a feature or changing its result is not: report that as a proposal.
   No way to run the app here? Do the review anyway: read the same files, review the code you
   wrote (every delete, save, error, label and focus path), fix what the source proves, and list
   what was not seen on screen. Only the clicking and the axe check may be skipped.

## Done means

- `glaze-check.sh` prints no ✗ (paste its output).
- Lint exit 0 for the touched files.
- Step 7 ran (or say why it was skipped): list what it found and fixed in one line each.
- One capture of each changed screen shown to the user — how it looks is theirs to judge.

Anything not met: say which, and do not call the work done.

Files the check reads: `components.json`, `.claude/skills/impeccable/SKILL.md`,
`PRODUCT.md`, `DESIGN.md` (root, `docs/` or the UI folder), `package.json` (`@shadcn/lint`, `lint` script),
`.oxlintrc.shadcn.json`.
