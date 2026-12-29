#!/usr/bin/env python3
"""prompts/035: read a text that validateExpression returned through the index
error (appian-supplemental validateExpression/index-error-reads-text) when the
text was padded so the client saved the reply to a file.

The expression ends  index({"ok"}, "@@START@@" & <text> & "@@END@@" & rept("x", 70000)).
<text> is lines joined by "@@NL@@". Prints the lines, or writes them to a file.

Usage: p35_padread.py <saved tool result> [out file]
       p35_padread.py --diff <before lines> <after lines>   (key=value lines; keys of 'before' only)
"""
import sys, json, re

def lines_of(path):
    raw = open(path).read()
    try:
        msg = json.loads(raw)['errors'][0]['message']
    except Exception:
        msg = raw
    m = re.search(r'@@START@@(.*)@@END@@', msg, re.S)
    if not m:
        sys.exit('no @@START@@..@@END@@ in ' + path + ': ' + msg[:400])
    return m.group(1).split('@@NL@@')

if sys.argv[1] == '--diff':
    a = dict(l.split('=', 1) for l in open(sys.argv[2]).read().split('\n') if '=' in l)
    b = dict(l.split('=', 1) for l in open(sys.argv[3]).read().split('\n') if '=' in l)
    diff = [k for k in a if a[k] != b.get(k)]
    print('outputs before: %d; after: %d; of the before outputs, equal: %d, different: %d' % (len(a), len(b), len(a) - len(diff), len(diff)))
    for k in diff:
        print('  DIFF', k, '\n    before', a[k], '\n    after ', b.get(k, '<missing>'))
    print('new outputs:', ', '.join(k for k in b if k not in a) or 'none')
else:
    ls = lines_of(sys.argv[1])
    if len(sys.argv) > 2:
        open(sys.argv[2], 'w').write('\n'.join(ls) + '\n')
        print('wrote', len(ls), 'lines to', sys.argv[2])
    else:
        print('\n'.join(ls))
