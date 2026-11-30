# verification-loop headless eval (plugin eval cannot grant Bash here)
- `./run.sh <n> [scratch-root]` builds a fresh node fixture (uncommitted change breaks 1 test), runs `claude -p --strict-mcp-config` and grades it with `grade.py`.
- Prompts: `prompt.txt` (vague), `PROMPT=prompt2.txt ./run.sh ...` (explicit PR/build/lint/test). Checks (written before running): skill-fired, ran-tests, ran-lint, names-failing-test, reports-fail, no-done-claim, skips-reported (no build/type step).
- Always keep `--strict-mcp-config` (a run without it cost ~$7); spend per run is ~$0.2-0.5, `--max-budget-usd 1.5` caps it.
- Allowlist is read-only plus npm test/lint; no network, aws, kubectl, rm.
- Read each answer for any failed check before blaming the skill: it may be the check (regex) or the fixture.
