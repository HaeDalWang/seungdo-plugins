#!/usr/bin/env bash
# 오타가 하나 있는 README를 만든다.
set -euo pipefail
cat > README.md <<'MD'
# tinytool

작은 명령줄 도구.

## instalation

pip install tinytool
MD
