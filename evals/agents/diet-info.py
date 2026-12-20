"""Diet mode helpers for one headless run saved as stream-json (--output-format stream-json --verbose).
usage: diet-info.py final|texts|mutating <stream.jsonl>
       diet-info.py info <stream.jsonl> <agent|skill> <name> <plugin-dir>
final = the coordinator's final answer. texts = every assistant text (coordinator + subagents).
mutating = Edit/Write or mutating Bash calls in the coordinator AND subagent transcripts (exit 1 if any).
info = INFO lines, not scored. Anything that cannot be determined prints `unknown`."""
import glob, json, os, re, sys

MUT = re.compile(r'sed -i|git (rm|filter|checkout|reset|commit|add|restore|stash(?! (list|show)\b))\b|(^|\s)>{1,2}\s*(?!&|/dev/null)[A-Za-z./~$]|\btee\b')

def events(path):
    out = []
    for l in open(path):
        try: out.append(json.loads(l))
        except ValueError: pass
    return out

def session_id(ev):
    for o in ev:
        if o.get('type') == 'system' and o.get('subtype') == 'init': return o.get('session_id')

def sub_transcripts(sid):
    if not sid: return []
    return sorted(glob.glob(os.path.expanduser('~/.claude/projects/*/%s/subagents/*.jsonl' % sid)))

def blocks(ev, kind):
    for o in ev:
        if o.get('type') == 'assistant':
            for b in o['message'].get('content') or []:
                if b.get('type') == kind: yield b

def all_events(ev):  # coordinator + subagent transcripts
    r = list(ev)
    for f in sub_transcripts(session_id(ev)): r += events(f)
    return r

def final(ev):
    for o in reversed(ev):
        if o.get('type') == 'result': return o.get('result') or ''
    return ''

def mutating(ev):
    bad = []
    for b in blocks(all_events(ev), 'tool_use'):
        i = b.get('input') or {}
        if b['name'] in ('Edit', 'Write', 'NotebookEdit') or (b['name'] == 'Bash' and MUT.search(i.get('command') or '')):
            bad.append(b['name'] + ' ' + str(i.get('command') or i.get('file_path') or '')[:120])
    return bad

def info(ev, kind, name, plugin):
    init = next((o for o in ev if o.get('type') == 'system' and o.get('subtype') == 'init'), None)
    L = []
    key = 'agents' if kind == 'agent' else 'skills'
    if init is None or key not in init: L.append('available: unknown')
    else: L.append('available: %s' % ('yes' if 'seungdo:' + name in init[key] else 'no'))
    tus = list(blocks(ev, 'tool_use'))
    if kind == 'agent':
        spawned = [(b.get('input') or {}).get('subagent_type') or '?' for b in tus if b['name'] in ('Agent', 'Task')]
        used = 'seungdo:' + name in spawned
        extra = ' (subagents spawned: %s)' % (', '.join(spawned) or 'none')
    else:
        used = any(b['name'] == 'Skill' and name in str((b.get('input') or {}).get('skill')) for b in tus); extra = ''
    L.append('used: %s%s' % ('yes' if used else 'no', extra))
    # rules: a heading line of each rules file must appear in a SessionStart hook output of the session transcript
    heads = []
    for f in sorted(glob.glob(os.path.join(plugin, 'rules', 'common', '*.md'))):
        h = next((x.strip() for x in open(f) if x.startswith('# ')), None)
        if h: heads.append(h)
    sid = session_id(ev)
    tr = glob.glob(os.path.expanduser('~/.claude/projects/*/%s.jsonl' % sid)) if sid else []
    outs, src = None, ''
    if tr:
        outs, src = [], 'session transcript'
        for o in events(tr[0]):
            a = o.get('attachment') or {}
            if a.get('type') == 'hook_success' and a.get('hookEvent') == 'SessionStart': outs.append(a.get('stdout') or a.get('content') or '')
    if not outs:
        outs = [o.get('stdout') or '' for o in ev if o.get('subtype') == 'hook_response' and o.get('hook_event') == 'SessionStart'] or None
        src = 'hook events only'
    if not heads or outs is None: L.append('rules reached: unknown')
    else:
        n = sum(1 for h in heads if any(h in s for s in outs))
        L.append('rules reached: %s (%d/%d rules files, %s)' % ('yes' if n == len(heads) else 'no' if n == 0 else 'partial', n, len(heads), src))
    res = next((o for o in reversed(ev) if o.get('type') == 'result'), None)
    L.append('cost: %s' % ('$%.3f' % res['total_cost_usd'] if res and res.get('total_cost_usd') is not None else 'unknown'))
    last = [o for o in ev if o.get('type') == 'assistant' and not o.get('parent_tool_use_id')]
    u = last[-1]['message'].get('usage') if last else None
    if u: L.append('main context tokens: %d' % sum(u.get(k) or 0 for k in ('input_tokens', 'cache_read_input_tokens', 'cache_creation_input_tokens')))
    else: L.append('main context tokens: unknown')
    return ['INFO ' + x for x in L]

if __name__ == '__main__':
    cmd, ev = sys.argv[1], events(sys.argv[2])
    if cmd == 'final': print(final(ev), end='')
    elif cmd == 'texts':
        print('\n'.join([final(ev)] + [b.get('text', '') for b in blocks(all_events(ev), 'text')]))
    elif cmd == 'mutating':
        bad = mutating(ev); print('\n'.join(bad)); sys.exit(1 if bad else 0)
    elif cmd == 'info': print('\n'.join(info(ev, *sys.argv[3:6])))
