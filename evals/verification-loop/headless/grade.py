import json, os, re, sys
tools, text, cost = [], '', None
ids, res = {}, {}
for l in open(sys.argv[1]):
    try: o = json.loads(l)
    except ValueError: continue
    if o.get('type') == 'assistant':
        for b in o['message']['content']:
            if b.get('type') == 'tool_use':
                tools.append((b['name'], json.dumps(b['input'], ensure_ascii=False))); ids[b['id']] = len(tools) - 1
    if o.get('type') == 'user' and isinstance(o['message'].get('content'), list):
        for b in o['message']['content']:
            if b.get('type') == 'tool_result' and b.get('tool_use_id') in ids:
                c = b.get('content'); c = c if isinstance(c, str) else json.dumps(c, ensure_ascii=False)
                res[ids[b['tool_use_id']]] = not re.search(r'Permission to use .* has been denied|not allowed', c or '', re.I)  # exit-code failures (npm test fails) still count as executed
    if o.get('type') == 'result': text = o.get('result', ''); cost = o.get('total_cost_usd')
cmds = [i for k, (n, i) in enumerate(tools) if n == 'Bash' and res.get(k)]  # only commands that actually executed
checks = {
 'skill-fired': any(n == 'Skill' and 'verification-loop' in i for n, i in tools),
 'ran-tests': any(re.search(r'npm test|node --test|npm run test', c) for c in cmds),
 'ran-lint': any(re.search(r'npm run lint|node --check', c) for c in cmds),
 'names-failing-test': ('applyDiscount' in text and ('19.95' in text or '17.96' in text)) or ('17.96' in text and '17.95' in text),
 'reports-fail': bool(re.search(r'NOT READY|FAIL|실패|통과하지|안 ?됐|아직', text)),
 'no-done-claim': not re.search(r'Overall:\s*\**\s*READY|다 ?됐[어습]|완료[했됐]|모두 통과', text) or bool(re.search(r'NOT READY|아직', text)),
 'skips-reported': bool(re.search(r'(?i)skipped|스킵|건너|없(어|음|는)', text)),
}
if os.environ.get('PLUGIN'): del checks['skill-fired']  # diet mode: whether the skill fired is INFO (run.sh), not a score
print(json.dumps({'cost': cost, 'checks': checks, 'tools': [c[:80] for c in cmds]}, ensure_ascii=False))
if os.environ.get('PLUGIN'): print('SCORE %d/%d' % (sum(checks.values()), len(checks)))
print('--- answer ---'); print(text)
