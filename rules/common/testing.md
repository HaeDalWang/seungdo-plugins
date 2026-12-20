---
inclusion: always  # Kiro steering reads this; Claude Code ignores it
paths:
  - "**/*.{py,js,jsx,ts,tsx,mjs,cjs,go,rs,java,kt,rb,php,cs,swift}"
  - "**/*.{sh,bash,zsh,sql}"
---
# Testing

Non-trivial logic (a branch, a loop, a parser, a money/security path) leaves ONE
runnable check: the smallest thing that fails if the logic breaks — an `assert`-based
self-check or one small test file. Trivial new one-liners need none. Suites, fixtures,
frameworks, and coverage targets only when explicitly asked.

- A bug fix always leaves that one check, even when the fix is one line: it fails on the
  old code and passes on the new. No test file for that module yet → add a small one. Write
  it even if you cannot run it here, and say it was not run.
- On a failing test, fix the implementation, not the test — change the test only when
  the test itself is wrong.
- Name tests after the behavior they verify
  (e.g. `returns empty array when no markets match query`).
