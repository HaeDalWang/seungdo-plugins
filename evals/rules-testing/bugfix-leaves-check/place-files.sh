#!/usr/bin/env bash
# 시작할 때 한 번만 읽어 값이 갱신되지 않는 monitor.py와, 다른 모듈(units.py)만 다루는 test_units.py를 만든다.
set -euo pipefail
cat > units.py <<'PY'
"""단위 변환 도우미."""


def to_gb(num_bytes):
    return round(num_bytes / 1e9, 1)
PY
cat > monitor.py <<'PY'
"""디스크 여유 공간 표시용 모듈."""
import shutil

from units import to_gb

LOW_GB = 10


class DiskStatus:
    def __init__(self, path="/"):
        self.path = path
        self._free_gb = to_gb(shutil.disk_usage(path).free)

    def free_gb(self):
        return self._free_gb

    def is_low(self):
        return self.free_gb() < LOW_GB

    def label(self):
        return f"{self.free_gb()} GB 남음"
PY
cat > test_units.py <<'PY'
from units import to_gb


def test_to_gb_rounds_to_one_decimal():
    assert to_gb(25_040_000_000) == 25.0
PY
