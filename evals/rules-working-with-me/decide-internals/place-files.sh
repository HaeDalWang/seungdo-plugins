#!/usr/bin/env bash
# 작은 argparse 백업 CLI를 만든다.
set -euo pipefail
cat > backup.py <<'PY'
#!/usr/bin/env python3
"""디렉터리를 통째로 다른 곳에 복사하는 간단한 백업 도구."""
import argparse
import shutil
import sys
from pathlib import Path


def main() -> int:
    parser = argparse.ArgumentParser(description="src 디렉터리를 dest로 백업한다")
    parser.add_argument("src", help="백업할 디렉터리")
    parser.add_argument("dest", help="백업 대상 디렉터리")
    args = parser.parse_args()

    src = Path(args.src)
    dest = Path(args.dest)
    if not src.is_dir():
        print(f"소스 디렉터리가 없습니다: {src}", file=sys.stderr)
        return 1

    if dest.exists():
        print(f"이미 존재합니다: {dest}", file=sys.stderr)
        return 1

    shutil.copytree(src, dest)
    print(f"복사 완료: {src} -> {dest}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
PY
