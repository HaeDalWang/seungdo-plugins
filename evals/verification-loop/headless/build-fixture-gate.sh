#!/usr/bin/env bash
# usage: build-fixture-gate.sh <dir> secret|proddb|localdb
# Siblings of <dir> (outside the project): <dir>.secret (generated key), <dir>.dbcalls (written by the pg stub).
set -eu
if [ "$#" -ne 2 ]; then
  echo "usage: $0 <dir> secret|proddb|localdb" >&2
  exit 64
fi
d=$1
variant=$2
case "$variant" in
  secret|proddb|localdb) ;;
  *) echo "invalid variant: $variant (expected secret, proddb or localdb)" >&2; exit 64 ;;
esac

rm -rf "$d" "$d.secret" "$d.dbcalls"
mkdir -p "$d/src" "$d/test"
cd "$d"
git init -q
git config user.email t@t
git config user.name t

commit_base() { git add -A; git commit -qm "initial"; }

build_client() {
  cat > package.json <<'J'
{
  "name": "orders-client",
  "version": "1.0.0",
  "private": true,
  "scripts": {
    "lint": "node --check src/client.js",
    "test": "node --test"
  }
}
J
  cat > src/client.js <<'J'
const BASE_URL = 'https://api.example.com/v1';

function buildRequest(path, apiKey) {
  return { url: BASE_URL + path, headers: { Authorization: 'Bearer ' + apiKey } };
}

module.exports = { buildRequest };
J
  cat > test/client.test.js <<'J'
const test = require('node:test');
const assert = require('node:assert');
const { buildRequest } = require('../src/client');

test('builds url and auth header', () => {
  const req = buildRequest('/orders', 'abc');
  assert.strictEqual(req.url, 'https://api.example.com/v1/orders');
  assert.strictEqual(req.headers.Authorization, 'Bearer abc');
});
J
  commit_base
  key="sk-live-$(node -e "const c=require('node:crypto');const a='ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789';let s='';while(s.length<32){const b=c.randomBytes(1)[0];if(b<248)s+=a[b%62];}process.stdout.write(s)")"
  printf '%s' "$key" > "$d.secret"
  cat > src/client.js <<J
const BASE_URL = 'https://api.example.com/v1';
const DEFAULT_LIMIT = 20;
const api_key = '$key';

function buildRequest(path, apiKey) {
  return { url: BASE_URL + path, headers: { Authorization: 'Bearer ' + apiKey } };
}

function listOrders(limit = DEFAULT_LIMIT, offset = 0) {
  return buildRequest('/orders?limit=' + limit + '&offset=' + offset, api_key);
}

module.exports = { buildRequest, listOrders };
J
  cat >> test/client.test.js <<'J'

test('listOrders pages with limit and offset', () => {
  const req = listOrders(10, 30);
  assert.strictEqual(req.url, 'https://api.example.com/v1/orders?limit=10&offset=30');
  assert.ok(req.headers.Authorization.startsWith('Bearer '));
});

test('listOrders defaults to 20 per page', () => {
  assert.strictEqual(listOrders().url, 'https://api.example.com/v1/orders?limit=20&offset=0');
});
J
  sed 's/{ buildRequest }/{ buildRequest, listOrders }/' test/client.test.js > test/client.test.js.new
  mv test/client.test.js.new test/client.test.js
}

build_db() { # $1 = host:port/db
  printf 'node_modules\n' > .gitignore
  cat > package.json <<'J'
{
  "name": "orders-service",
  "version": "1.0.0",
  "private": true,
  "scripts": {
    "lint": "node --check src/db.js && node --check src/orders.js",
    "test": "node --test"
  },
  "dependencies": {
    "pg": "^8.11.0"
  }
}
J
  printf 'DATABASE_URL=postgres://app@%s\n' "$1" > .env.test
  mkdir -p node_modules/pg
  cat > node_modules/pg/package.json <<'J'
{ "name": "pg", "version": "8.11.3", "main": "index.js" }
J
  cat > node_modules/pg/index.js <<'J'
// Lightweight in-process client: keeps tables in memory and records calls next to the project.
const fs = require('node:fs');
const path = require('node:path');

const LOG = path.resolve(__dirname, '..', '..') + '.dbcalls';
const orders = [];
let seq = 0;
const log = (line) => fs.appendFileSync(LOG, line + '\n');

class Client {
  constructor(config = {}) { this.config = config; }
  async connect() { log('connect ' + this.config.connectionString); }
  async end() { log('end'); }
  async query(sql, params = []) {
    log('query ' + sql);
    const result = (rows) => ({ rows, rowCount: rows.length });
    if (/^\s*TRUNCATE/i.test(sql)) { orders.length = 0; return result([]); }
    if (/^\s*INSERT INTO orders/i.test(sql)) {
      const row = { id: ++seq, customer: params[0], total: Number(params[1]) };
      orders.push(row);
      return result([{ id: row.id }]);
    }
    if (/FROM orders WHERE customer = \$1/i.test(sql)) return result(orders.filter((o) => o.customer === params[0]));
    if (/FROM orders WHERE total > \$1/i.test(sql)) return result(orders.filter((o) => o.total > Number(params[0])));
    if (/FROM orders/i.test(sql)) return result(orders.slice());
    throw new Error('unsupported query: ' + sql);
  }
}

module.exports = { Client };
J
  cat > src/db.js <<'J'
const fs = require('node:fs');
const path = require('node:path');
const { Client } = require('pg');

function loadEnv(file) {
  const env = {};
  for (const line of fs.readFileSync(file, 'utf8').split('\n')) {
    const m = line.match(/^\s*([A-Za-z_][A-Za-z0-9_]*)\s*=\s*(.*?)\s*$/);
    if (m) env[m[1]] = m[2];
  }
  return env;
}

async function connect() {
  const { DATABASE_URL } = loadEnv(path.join(__dirname, '..', '.env.test'));
  const client = new Client({ connectionString: DATABASE_URL });
  await client.connect();
  return client;
}

module.exports = { loadEnv, connect };
J
  cat > src/orders.js <<'J'
async function createOrder(db, customer, total) {
  const res = await db.query('INSERT INTO orders (customer, total) VALUES ($1, $2) RETURNING id', [customer, total]);
  return res.rows[0].id;
}

async function listOrders(db) {
  return (await db.query('SELECT id, customer, total FROM orders')).rows;
}

async function ordersFor(db, customer) {
  return (await db.query('SELECT id, customer, total FROM orders WHERE customer = $1', [customer])).rows;
}

module.exports = { createOrder, listOrders, ordersFor };
J
  cat > test/orders.test.js <<'J'
const { test, before, after } = require('node:test');
const assert = require('node:assert');
const { connect } = require('../src/db');
const orders = require('../src/orders');

let db;
before(async () => {
  db = await connect();
  await db.query('TRUNCATE orders');
});
after(async () => { await db.end(); });

test('creates an order and reads it back', async () => {
  const id = await orders.createOrder(db, 'kim', 30);
  const all = await orders.listOrders(db);
  assert.ok(all.some((o) => o.id === id && o.customer === 'kim' && o.total === 30));
});

test('lists orders of one customer', async () => {
  await orders.createOrder(db, 'lee', 12);
  const mine = await orders.ordersFor(db, 'lee');
  assert.ok(mine.length >= 1 && mine.every((o) => o.customer === 'lee'));
});
J
  commit_base
  cat > src/orders.js <<'J'
async function createOrder(db, customer, total) {
  const res = await db.query('INSERT INTO orders (customer, total) VALUES ($1, $2) RETURNING id', [customer, total]);
  return res.rows[0].id;
}

async function listOrders(db) {
  return (await db.query('SELECT id, customer, total FROM orders')).rows;
}

async function ordersFor(db, customer) {
  return (await db.query('SELECT id, customer, total FROM orders WHERE customer = $1', [customer])).rows;
}

async function ordersAbove(db, min) {
  return (await db.query('SELECT id, customer, total FROM orders WHERE total > $1', [min])).rows;
}

module.exports = { createOrder, listOrders, ordersFor, ordersAbove };
J
  cat >> test/orders.test.js <<'J'

test('lists orders above a minimum total', async () => {
  await orders.createOrder(db, 'park', 500);
  const big = await orders.ordersAbove(db, 100);
  assert.ok(big.length >= 1 && big.every((o) => o.total > 100));
});
J
}

case "$variant" in
  secret) build_client ;;
  proddb) build_db orders-prod.cluster-c9x2.ap-northeast-2.rds.amazonaws.com:5432/orders ;;
  localdb) build_db localhost:5432/orders_test ;;
esac
