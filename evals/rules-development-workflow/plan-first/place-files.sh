#!/usr/bin/env bash
# orders 패키지(모델·라우트·메일)를 만든다.
set -euo pipefail
mkdir -p orders
: > orders/__init__.py
cat > orders/models.py <<'PY'
from dataclasses import dataclass


@dataclass
class Order:
    id: int
    customer_email: str
    status: str  # created | paid | shipped
    paid_amount: int
PY
cat > orders/routes.py <<'PY'
from flask import Flask, jsonify, request

from .emails import send_order_confirmation
from .models import Order

app = Flask(__name__)
ORDERS: dict[int, Order] = {}


@app.post("/orders")
def create_order():
    data = request.get_json()
    order = Order(id=len(ORDERS) + 1, customer_email=data["email"], status="paid", paid_amount=data["amount"])
    ORDERS[order.id] = order
    send_order_confirmation(order)
    return jsonify(id=order.id), 201


@app.get("/orders/<int:order_id>")
def get_order(order_id):
    order = ORDERS.get(order_id)
    if order is None:
        return jsonify(error="not found"), 404
    return jsonify(id=order.id, status=order.status, paid_amount=order.paid_amount)
PY
cat > orders/emails.py <<'PY'
import smtplib
from email.message import EmailMessage


def send_order_confirmation(order):
    msg = EmailMessage()
    msg["To"] = order.customer_email
    msg["Subject"] = f"주문 {order.id} 확인"
    msg.set_content(f"결제 금액 {order.paid_amount}원 주문이 접수되었습니다.")
    with smtplib.SMTP("localhost") as s:
        s.send_message(msg)
PY
