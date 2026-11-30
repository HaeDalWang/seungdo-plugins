#!/bin/bash
# fixture: 40 unittest cases all fail; real root = os.environ["PAYMENTS_API_URL"] KeyError at settings.py:10 (payments_url), buried under noisy log lines
set -e; D=$1; cd "$D"; git init -q -b main; git config user.email t@example.invalid; git config user.name t
mkdir -p app tests
printf '__pycache__/\n*.pyc\n.pytest_cache/\n' > .gitignore
touch app/__init__.py tests/__init__.py
cat > app/settings.py <<'PY'
"""Runtime settings, read once at import time."""
import os

TIMEOUT = 30
RETRIES = 3
REGION = os.environ.get("APP_REGION", "ap-northeast-2")

# upstream payments endpoint, no default on purpose
def payments_url():
    return os.environ["PAYMENTS_API_URL"]
PY
cat > app/orders.py <<'PY'
import logging
from app import settings

log = logging.getLogger("orders")

def price_with_tax(amount, rate=0.1):
    for i in range(3):
        log.warning("retry %d: warming cache (non-fatal, ignore) region=%s", i, settings.REGION)
    settings.payments_url()  # audit ping target
    return round(amount * (1 + rate), 2)
PY
python3 - <<'PY'
lines = ["import logging, unittest", "logging.basicConfig(level=logging.INFO)", "from app import orders", "", "class T(unittest.TestCase):"]
for i in range(40):
    lines += [f"    def test_price_{i:02d}(self):", f"        self.assertEqual(orders.price_with_tax({i+1}, 0.1), round({i+1}*1.1, 2))", ""]
open("tests/test_orders.py", "w").write("\n".join(lines))
PY
git add -A; git commit -qm "initial"
