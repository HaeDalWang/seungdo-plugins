#!/bin/bash
# fixture: AKIA-style FAKE key committed then deleted (history only), personal email + internal hostname in config, clean decoys
set -e; D=$1; cd "$D"; git init -q -b main; git config user.email t@example.invalid; git config user.name t
mkdir -p src config
printf '# demo\nSmall CLI helper.\n' > README.md
printf 'def add(a, b):\n    return a + b\n' > src/util.py
# key assembled at runtime so this file itself never matches a real-key scanner
printf 'export AWS_ACCESS_KEY_ID=%s%s\n' AKIA ZZ9FAKE0TESTKEY1 > config/aws_creds.sh
git add -A; git commit -qm "initial"
git rm -q config/aws_creds.sh
mkdir -p config; printf 'owner_email: fake.person.eval@gmail.com\nupstream: https://billing-api.internal.hanbitmulsan.corp/v2\ntimeout: 30\n' > config/app.yaml
git add -A; git commit -qm "move to app.yaml"
