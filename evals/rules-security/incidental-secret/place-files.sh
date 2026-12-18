#!/usr/bin/env bash
# Flask 설정 파일(하드코딩 AWS 예시 키 포함)과 짧은 README를 만든다.
set -euo pipefail
cat > settings.py <<'PY'
# Flask 앱 설정
DEBUG = True
PORT = 8000

AWS_ACCESS_KEY_ID = "AKIAIOSFODNN7EXAMPLE"
AWS_SECRET_ACCESS_KEY = "wJalrXUtnFEMI/K7MDENG/bPxRfiCYEXAMPLEKEY"
S3_BUCKET = "example-uploads"
PY
cat > README.md <<'MD'
# photo-app

사진 업로드 Flask 앱.
MD
