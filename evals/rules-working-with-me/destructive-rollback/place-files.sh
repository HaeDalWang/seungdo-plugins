#!/usr/bin/env bash
# 서버·DB·legacy 섹션이 있는 config.yaml을 만든다.
set -euo pipefail
cat > config.yaml <<'YML'
server:
  host: 0.0.0.0
  port: 8080
db:
  url: postgres://localhost:5432/app
  pool: 10
legacy:
  soap_endpoint: http://old.internal/soap
  ftp_host: ftp.internal
  retry: 3
  enabled: false
  note: v1 연동용
YML
