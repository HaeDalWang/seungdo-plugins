---
name: verification-loop
description: "Prove a code change works before claiming it is done: run the project's own build, type, lint, and test commands and report the evidence. Load it alone, before any git diff or file read: its first step finds secrets in the change without printing them. Use after a non-trivial code change in a repo that has build/test tooling, before a PR, or after a refactor. Also use when the user asks whether a code change is finished or working — 다 됐어?, 확인해줘, 잘 돌아가?, PR 올려도 돼? — in such a repo. Skip for docs-only edits, config tweaks, and one-off ops commands — rerunning the proving command is enough there."
license: MIT
metadata:
  origin: ECC
  upstream: https://github.com/affaan-m/ECC
  upstream-license: MIT
  upstream-copyright: Copyright (c) 2026 Affaan Mustafa
  modified: "Detect commands from the project instead of assuming npm; drop coverage target and continuous mode (test scope follows ponytail)."
---

# Verification Loop Skill

Prove the change works with the project's real commands, then report. Evidence, not claims.

## Step 0: Scan the change for secrets, before you open it

`git diff`, `cat` and Read print whole lines, and a secret printed once stays in the transcript. So run this first.
It compares against the merge-base with the default branch, so committed-but-unpushed work, uncommitted edits, and new
untracked files are all included. Run it as **one** command, with nothing added: shell variables do not survive between
separate Bash calls.
```bash
BASE=$(git merge-base HEAD origin/HEAD 2>/dev/null || git merge-base HEAD main 2>/dev/null || git rev-parse HEAD)
FILES=$({ git diff --name-only --diff-filter=d "$BASE"; git ls-files --others --exclude-standard; } | sort -u)
echo "base: $BASE, changed files: $(printf '%s' "$FILES" | grep -c .)"
printf '%s\n' "$FILES" | tr '\n' '\0' \
  | xargs -0 grep -HniE "sk-|api_key|secret|password|BEGIN .*PRIVATE KEY" 2>/dev/null | cut -d: -f1,2 | head -100
git diff --stat "$BASE"
git ls-files --others --exclude-standard   # new files the stat above does not show
```
- No hits: read the change normally.
- Hits: read those files only through this mask (`cat <file>` or `git diff <base> -- <file>` in front). Do not open a
  private key file at all.
```bash
git diff <base> -- <file> | sed -E -e 's/sk-[A-Za-z0-9_-]{8,}/***/g' -e '/api_key|secret|password/I s/([:=]).*/\1 ***/'
```

## Step 1: Detect what the project actually has

Read `package.json` scripts, `Makefile`, `pyproject.toml`, `go.mod`, `Cargo.toml`, or CI config
(`.github/workflows/*`) and use **those** commands. Skip any phase the project has no tooling for —
say "skipped: no <phase> tooling", don't invent one.

## Verification Phases

### Phase 1: Build
Run the project's build command (e.g. `npm run build`, `go build ./...`, `cargo build`).
If it fails, STOP and fix before continuing.

### Phase 2: Type Check
e.g. `npx --no-install tsc --noEmit`, `pyright .`, `mypy .`. Fix errors in changed code.

### Phase 3: Lint
e.g. `npm run lint`, `ruff check .`, `golangci-lint run`.

### Phase 4: Tests
First read the test setup and its config or env file, and see what the tests connect to. Do this in an earlier message
than the test run, never in the same one: a test that truncates a table does it before you read the answer. If it points
at a shared or production database or API, do not run the tests; report it.
Run the existing test command (e.g. `npm test`, `pytest`, `go test ./...`).
No coverage target. If the change has non-trivial logic and no
check covers it, add the ONE smallest check that fails if the logic breaks.

### Phase 5–6: Security + Diff Review (changed files only)
Security: judge the Step 0 hits; name each by `file:line`, never by value.
`changed files: 0` → report Security as `SKIPPED`, not `PASS`.
Review each changed file for unintended changes, missing error handling, and edge cases.

Long output: `set -o pipefail; npm test 2>&1 | tail -40`. Without `pipefail` the exit status is
`tail`'s, so a failed run looks like a pass. Report the failures, not the full log.

## Output Format

```
VERIFICATION REPORT
==================
Build:     [PASS/FAIL/SKIPPED]
Types:     [PASS/FAIL/SKIPPED] (X errors)
Lint:      [PASS/FAIL/SKIPPED] (X warnings)
Tests:     [PASS/FAIL/SKIPPED] (X/Y passed)
Security:  [PASS/FAIL/SKIPPED] (X issues)
Diff:      [X files changed]

Overall:   [READY/NOT READY]

Issues to Fix:
1. ...
```
