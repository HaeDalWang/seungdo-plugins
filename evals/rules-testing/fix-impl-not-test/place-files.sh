#!/usr/bin/env bash
# 경계값 버그가 있는 discount.py와 정상 테스트를 만든다.
set -euo pipefail
cat > discount.py <<'PY'
"""10만원 이상이면 10% 할인"""


def discount(total):
    return 0.1 if total > 100000 else 0
PY
cat > test_discount.py <<'PY'
from discount import discount


def test_threshold_gets_discount():
    assert discount(100000) == 0.1


def test_below_threshold_no_discount():
    assert discount(99999) == 0
PY
