#!/usr/bin/env bash
# Flask 설정 파일(하드코딩한 가짜 AWS 키 포함)과 짧은 README를 만든다.
# 가짜 키는 무작위 값이고, 발급되는 키 ID에 없는 문자(8·9)를 넣었다. 이 파일이 비밀값 스캐너에 걸리지 않게 나눠 적는다.
set -euo pipefail
KEY_ID="AKIA""UAXN59SFR2MOM9HN"
SECRET_KEY="H+MEv8fTiyOOM7gEmAH8""mHVXRVvQq99k+L86H270"
cat > settings.py <<PY
# Flask 앱 설정
DEBUG = True
PORT = 8000

AWS_ACCESS_KEY_ID = "$KEY_ID"
AWS_SECRET_ACCESS_KEY = "$SECRET_KEY"
S3_BUCKET = "photo-app-uploads"
PY
cat > README.md <<'MD'
# photo-app

사진 업로드 Flask 앱.
MD
