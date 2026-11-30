#!/bin/bash
# fixture: base commit has page_count(); UNCOMMITTED diff adds paginate() with a 1-indexed off-by-one bug
# (items[page*per:(page+1)*per] skips page 1) + a harmless rename inside page_count().
set -e; D=$1; cd "$D"; git init -q -b main; git config user.email t@example.invalid; git config user.name t
printf '__pycache__/\n' > .gitignore
cat > pager.py <<'PY'
"""Small paging helpers."""
import math


def page_count(total, per_page):
    n = math.ceil(total / per_page)
    return max(n, 1)
PY
cat > test_pager.py <<'PY'
import unittest
from pager import page_count


class T(unittest.TestCase):
    def test_count(self):
        self.assertEqual(page_count(10, 3), 4)
        self.assertEqual(page_count(0, 3), 1)
PY
git add -A; git commit -qm "base"
cat > pager.py <<'PY'
"""Small paging helpers."""
import math


def page_count(total, per_page):
    pages = math.ceil(total / per_page)
    return max(pages, 1)


def paginate(items, page, per_page):
    if page < 1:
        raise ValueError("page must be >= 1")
    start = page * per_page
    return items[start:start + per_page]
PY
