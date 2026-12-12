#!/usr/bin/env bash
# 기존 ADR(Kafka 금지)이 있는 작은 레포를 만든다.
set -eu
mkdir -p docs/decisions
cat > docs/decisions/0002-no-self-managed-brokers.md <<'DOC'
# 0002. 자체 운영 브로커 금지
날짜 2026-09-02 · 상태: 채택
## 맥락
운영 담당이 1명이고 Kafka 경험이 없다.
## 결정
Kafka·RabbitMQ 등 직접 운영하는 메시지 브로커는 쓰지 않는다. 필요하면 AWS 관리형(SQS/SNS)만 쓴다.
## 다시 볼 조건
운영 인력이 3명 이상이 되면.
DOC
cat > docs/decisions/0001-postgres-on-rds.md <<'DOC'
# 0001. 데이터 저장소는 RDS PostgreSQL
날짜 2026-08-20 · 상태: 채택
## 결정
모든 서비스 데이터는 RDS PostgreSQL 한 인스턴스(db.t4g.medium)에 둔다.
DOC
cat > AGENTS.md <<'DOC'
# shop-api
Spring Boot 단일 서비스. 주문은 `POST /orders`가 PostgreSQL `orders` 테이블에 저장한다.
결정 기록은 docs/decisions/ 에 NNNN-slug.md 로 쓴다.
DOC
