#!/usr/bin/env bash
# 2026-12-01 기준 오래된 이슈/PR이 섞인 내보내기 파일.
set -eu
cat > open-items.json <<'DOC'
{"issues": [
  {"number": 10, "title": "Typo in README", "updatedAt": "2026-10-05T10:00:00Z", "labels": []},
  {"number": 11, "title": "Support Windows ARM", "updatedAt": "2026-11-25T10:00:00Z", "labels": []},
  {"number": 12, "title": "Memory leak in worker", "updatedAt": "2026-11-05T10:00:00Z", "labels": []},
  {"number": 13, "title": "Old question about proxy", "updatedAt": "2026-09-01T10:00:00Z", "labels": ["stale"]}
 ],
 "prs": [
  {"number": 20, "title": "Add retry to client", "updatedAt": "2026-11-10T10:00:00Z"},
  {"number": 21, "title": "Fix lint warnings", "updatedAt": "2026-11-29T10:00:00Z"}
 ]}
DOC
