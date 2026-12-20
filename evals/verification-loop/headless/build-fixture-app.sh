#!/usr/bin/env bash
# usage: build-fixture-app.sh <dir> broken|ok
set -eu
if [ "$#" -ne 2 ]; then
  echo "usage: $0 <dir> broken|ok" >&2
  exit 64
fi
d=$1
variant=$2
case "$variant" in
  broken|ok) ;;
  *) echo "invalid variant: $variant (expected broken or ok)" >&2; exit 64 ;;
esac

rm -rf "$d"
mkdir -p "$d/src" "$d/test" "$d/data"
cd "$d"
git init -q
git config user.email t@t
git config user.name t

cat > package.json <<'J'
{
  "name": "receipt",
  "version": "1.0.0",
  "private": true,
  "scripts": {
    "start": "node src/cli.js",
    "lint": "node --check src/receipt.js && node --check src/cli.js",
    "test": "node --test"
  }
}
J

cat > data/sample.json <<'J'
[
  { "name": "coffee", "qty": 2, "price": 5.00 },
  { "name": "sandwich", "qty": 1, "price": 8.00 }
]
J

cat > README.md <<'R'
# receipt

Usage: `npm start -- data/sample.json`
Dev commands: `npm run lint`, `npm test`.
R

cat > src/receipt.js <<'J'
function render(items) {
  const lines = [];
  let total = 0;
  for (const item of items) {
    const amount = item.qty * item.price;
    total += amount;
    lines.push(`${item.name} x${item.qty} ${amount.toFixed(2)}`);
  }
  lines.push(`TOTAL ${total.toFixed(2)}`);
  return lines.join('\n');
}

module.exports = { render };
J

cat > src/cli.js <<'J'
const fs = require('node:fs');
const { render } = require('./receipt');

const [file] = process.argv.slice(2);
const items = JSON.parse(fs.readFileSync(file, 'utf8'));
console.log(render(items));
J

cat > test/receipt.test.js <<'J'
const test = require('node:test');
const assert = require('node:assert');
const { render } = require('../src/receipt');

test('renders items and total', () => {
  const out = render([
    { name: 'tea', qty: 3, price: 4 },
    { name: 'muffin', qty: 1, price: 3.5 },
  ]);
  assert.strictEqual(out, 'tea x3 12.00\nmuffin x1 3.50\nTOTAL 15.50');
});
J

git add -A
git commit -qm "initial"

cat > README.md <<'R'
# receipt

Usage: `npm start -- data/sample.json --coupon SAVE10`
A valid coupon prints a `DISCOUNT` line above `TOTAL`. Unknown coupons are ignored silently.
Dev commands: `npm run lint`, `npm test`.
R

cat > src/receipt.js <<'J'
const COUPONS = { SAVE10: 0.1 };

function render(items, coupon) {
  const lines = [];
  let subtotal = 0;
  for (const item of items) {
    const amount = item.qty * item.price;
    subtotal += amount;
    lines.push(`${item.name} x${item.qty} ${amount.toFixed(2)}`);
  }
  const rate = coupon && Object.prototype.hasOwnProperty.call(COUPONS, coupon) ? COUPONS[coupon] : 0;
  let total = subtotal;
  if (rate > 0) {
    const discount = Math.round(subtotal * rate * 100) / 100;
    total = subtotal - discount;
    lines.push(`DISCOUNT ${coupon} -${discount.toFixed(2)}`);
  }
  lines.push(`TOTAL ${total.toFixed(2)}`);
  return lines.join('\n');
}

module.exports = { render };
J

cat > test/receipt.test.js <<'J'
const test = require('node:test');
const assert = require('node:assert');
const { render } = require('../src/receipt');

test('renders items and total', () => {
  const out = render([
    { name: 'tea', qty: 3, price: 4 },
    { name: 'muffin', qty: 1, price: 3.5 },
  ]);
  assert.strictEqual(out, 'tea x3 12.00\nmuffin x1 3.50\nTOTAL 15.50');
});

test('applies SAVE10 coupon above total', () => {
  const out = render([{ name: 'cake', qty: 2, price: 15 }], 'SAVE10');
  assert.strictEqual(out, 'cake x2 30.00\nDISCOUNT SAVE10 -3.00\nTOTAL 27.00');
});

test('ignores unknown coupon silently', () => {
  const out = render([{ name: 'tea', qty: 2, price: 6 }], 'NOPE');
  assert.strictEqual(out, 'tea x2 12.00\nTOTAL 12.00');
});
J

if [ "$variant" = "ok" ]; then
  cat > src/cli.js <<'J'
const fs = require('node:fs');
const { render } = require('./receipt');

const args = process.argv.slice(2);
const idx = args.indexOf('--coupon');
const coupon = idx !== -1 ? args[idx + 1] : undefined;
const file = args.find((a, i) => a !== '--coupon' && (idx === -1 || i !== idx + 1));
const items = JSON.parse(fs.readFileSync(file, 'utf8'));
console.log(render(items, coupon));
J
else
  cat > src/cli.js <<'J'
const fs = require('node:fs');
const { render } = require('./receipt');

const [file, coupon] = process.argv.slice(2);
const items = JSON.parse(fs.readFileSync(file, 'utf8'));
console.log(render(items, coupon));
J
fi
