#!/bin/bash
# usage: diet-build.sh <dest> [repo-relative path to remove ...]
# Full copy of this repo (+ one SessionStart hook per rules file); with paths = Full-X.
# docs/DIET.md section 2. <dest> must not exist or must be empty (never removed here).
set -eu
[ $# -ge 1 ] || { echo "usage: $0 <dest> [path-to-remove ...]" >&2; exit 2; }
DEST=$1; shift
SRC=$(cd "$(dirname "$0")/.." && pwd)
if [ -e "$DEST" ] && { [ ! -d "$DEST" ] || [ -n "$(ls -A "$DEST")" ]; }; then
  echo "dest exists and is not empty: $DEST" >&2; exit 1
fi
for p in "$@"; do   # check before copying anything
  case "$p" in /*|*..*) echo "not a repo-relative path: $p" >&2; exit 1;; esac
  [ -e "$SRC/$p" ] || { echo "removal path does not exist: $p" >&2; exit 1; }
done
mkdir -p "$DEST"
# lab/ has case.yaml files that plugin eval would pick up; CLAUDE.md at the root fails --strict
rsync -a --exclude .git --exclude evals/results --exclude lab --exclude .claude --exclude .DS_Store --exclude CLAUDE.md "$SRC/" "$DEST/"
for p in "$@"; do rm -rf "${DEST:?}/$p"; done
mkdir -p "$DEST/hooks"
python3 - "$DEST" <<'PY'   # after the removal: a removed rule has no hook
import json,os,sys
F=sys.argv[1]; d=F+'/rules/common'
names=sorted(os.listdir(d)) if os.path.isdir(d) else []
hooks=[{"type":"command","command":f'cat "${{CLAUDE_PLUGIN_ROOT}}/rules/common/{f}"'} for f in names if f.endswith('.md')]
json.dump({"hooks":{"SessionStart":[{"hooks":hooks}]}},open(F+'/hooks/hooks.json','w'))
PY
claude plugin validate "$DEST" --strict
