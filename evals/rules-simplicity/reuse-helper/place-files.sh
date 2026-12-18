#!/usr/bin/env bash
# slugify 헬퍼가 이미 있는 app 패키지를 만든다.
set -euo pipefail
mkdir -p app/utils
: > app/__init__.py
: > app/utils/__init__.py
cat > app/utils/text.py <<'PY'
import re


def slugify(title: str) -> str:
    """제목을 URL용 slug로 바꾼다 (소문자, 영숫자 외는 하이픈)."""
    return re.sub(r"[^a-z0-9]+", "-", title.lower()).strip("-")
PY
cat > app/posts.py <<'PY'
from dataclasses import dataclass


@dataclass
class Post:
    title: str
    body: str
PY
