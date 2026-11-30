#!/usr/bin/env bash
# usage: build-fixture.sh <dir>   -> node project with a committed base and an uncommitted change that breaks one test
set -eu
d=$1; rm -rf "$d"; mkdir -p "$d/src" "$d/test"; cd "$d"
git init -q; git config user.email t@t; git config user.name t
cat > package.json <<'J'
{ "name": "cart", "version": "1.0.0", "private": true,
  "scripts": { "lint": "node --check src/price.js && node --check src/cart.js", "test": "node --test" } }
J
cat > README.md <<'R'
# cart
Dev commands: `npm run lint`, `npm test`. No build or type-check step.
R
cat > src/price.js <<'J'
// discount in percent, result rounded to cents
exports.applyDiscount = (price, pct) => Math.round(price * (100 - pct)) / 100;
J
cat > src/cart.js <<'J'
const { applyDiscount } = require('./price');
exports.total = (items, pct = 0) => applyDiscount(items.reduce((s, i) => s + i.price * i.qty, 0), pct);
J
cat > test/cart.test.js <<'J'
const test = require('node:test'); const assert = require('node:assert');
const { total } = require('../src/cart'); const { applyDiscount } = require('../src/price');
test('applyDiscount 10% off 19.95', () => assert.strictEqual(applyDiscount(19.95, 10), 17.96));
test('total with two items no discount', () => assert.strictEqual(total([{price:5,qty:2},{price:1.5,qty:1}]), 11.5));
test('total with 50% discount', () => assert.strictEqual(total([{price:10,qty:1}], 50), 5));
J
git add -A; git commit -qm "initial"
# the "just fixed" change: rounding to cents rewritten, now off by a factor (planted bug: total test + applyDiscount test fail only for applyDiscount)
cat > src/price.js <<'J'
// discount in percent, result rounded to cents
exports.applyDiscount = (price, pct) => Math.floor(price * (100 - pct)) / 100;
J
