#!/usr/bin/env python3
"""prompts/035: print a saved testInterface render's text leaves, in page order,
with its diagnostics. Usage: p35_renderWords.py <saved render json> [out txt]"""
import json, sys
d = json.load(open(sys.argv[1]))
out = []
def walk(o):
    if isinstance(o, dict):
        t = o.get('text')
        if isinstance(t, list):
            out.extend(x for x in t if isinstance(x, str) and x.strip())
        elif isinstance(t, str) and t.strip():
            out.append(t)
        for k, v in o.items():
            if k != 'text':
                walk(v)
    elif isinstance(o, list):
        for v in o:
            walk(v)
walk(d['result'])
head = 'diagnostics: %s' % json.dumps(d['diagnostics'])
text = head + '\n' + '\n'.join(out) + '\n'
if len(sys.argv) > 2:
    open(sys.argv[2], 'w').write(text)
    print(head, '|', len(out), 'text leaves ->', sys.argv[2])
else:
    print(text)
