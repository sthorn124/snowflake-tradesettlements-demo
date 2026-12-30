#!/usr/bin/env python3
"""prompts/042: SO_planForCase as deployed (version 11) against the body of
version 10 (.work/p41/SO_planForCase.sail), output by output, in one
expression. A copy of p41_inline.py with three changes: the inlined body is
the OLD one (the comparison was wanted after the save); light and caseRow go
to the deployed rule too; and the control set gives light to the inlined body
only (inlineLight), so seven outputs must differ there. Expected on every
other set: differ=[assetClass], the one output version 11 added.

  p42_inline.py plan <caseId>

--- p41_inline.py's own header follows ---

prompts/041: a deployed rule against a new body, output by output, in one expression.

Writes an expression for validateExpression that, for each set of inputs, calls
the DEPLOYED rule and evaluates the NEW body (its ri! inputs bound as locals)
and lists the outputs whose a!toJson differs. Nothing is created on the site:
the text comes back in the error of index({"ok"}, <text>).

  p41_inline.py plan  <caseId>            SO_planForCase, four sets of inputs
  p41_inline.py facts <id> <id> ...       SO_caseScreenFacts, one set per case

/*ASSERT:<expected>*/ mode: add --assert "<expected text>" to get the form that
validates clean only when the text equals the expectation.
"""
import os, re, sys, json
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
which = sys.argv[1]
ids = [a for a in sys.argv[2:] if a.isdigit()]
expect = sys.argv[sys.argv.index('--assert') + 1] if '--assert' in sys.argv else None

if which == 'plan':
    rule, src = 'SO_planForCase', 'SO_planForCase.sail'
    # name, how a set's value is read, passed to the deployed rule?
    inputs = [('caseId', 'tointeger', True), ('dataMode', None, True), ('usual', None, True),
              ('withCloseNote', 'toboolean', True), ('borrowQuantity', 'tointeger', True),
              ('noteWhy', None, True), ('noteTerm', None, True), ('changeReason', None, True),
              ('approverName', None, True), ('light', 'toboolean', True), ('caseRow', None, True)]
    n = ids[0]
    sets = ['a!map(tag: "a", caseId: %s)' % n,
            'a!map(tag: "b", caseId: %s, borrowQuantity: 80000, changeReason: "We already hold 20,000 in inventory", approverName: "Alex Analyst")' % n,
            'a!map(tag: "c", caseId: %s, withCloseNote: true)' % n,
            'a!map(tag: "d", caseId: %s, noteWhy: "Our onward delivery is at risk.", noteTerm: "Open term, recall at will.", changeReason: "Wording only", approverName: "Alex Analyst")' % n,
            'a!map(tag: "e light", caseId: %s, light: true)' % n,
            # the control: light goes to the inlined body only, so seven more outputs must differ
            'a!map(tag: "control (inlined side light)", caseId: %s, inlineLight: true)' % n]
else:
    rule, src = 'SO_caseScreenFacts', 'SO_caseScreenFacts.sail'
    inputs = [('caseId', 'tointeger', True), ('rowsGiven', 'toboolean', True), ('caseRow', None, True),
              ('events', None, True), ('notes', None, True), ('messages', None, True), ('clock', None, True)]
    sets = ['a!map(tag: "SO-%s", caseId: %s)' % (i, i) for i in ids]
    # the control: the deployed rule reads the last case and the new body the first
    sets.append('a!map(tag: "control (old SO-%s, new SO-%s)", caseId: %s, oldCaseId: %s)' % (ids[-1], ids[0], ids[0], ids[-1]))

body = open(os.path.join(ROOT, 'p41', src)).read().rstrip()
for name, _, _ in inputs:
    body = re.sub(r'ri!%s\b' % name, 'local!ri_%s' % name, body)
def minify(t):
    out, i, n = [], 0, len(t)
    while i < n:
        if t.startswith('/*', i):
            j = t.find('*/', i + 2); i = n if j < 0 else j + 2
        elif t[i] == '"':
            j = i + 1
            while j < n:
                if t[j] == '"':
                    if j + 1 < n and t[j + 1] == '"':
                        j += 2; continue
                    break
                j += 1
            out.append(t[i:j + 1]); i = j + 1
        elif t[i] == "'":
            j = t.find("'", i + 1); out.append(t[i:j + 1]); i = j + 1
        else:
            out.append(t[i]); i += 1
    lines = [l.strip() for l in ''.join(out).split('\n')]
    return '\n'.join(l for l in lines if l)
body = minify(body)
left = re.findall(r'ri!\w+', re.sub(r'/\*.*?\*/', '', body, flags=re.S))
if left:
    sys.exit('unbound inputs: %s' % sorted(set(left)))

# the facts map hands out the case row itself (c), and the new row holds three
# more fields: print both rows' JSON lengths, and the rows themselves for the
# first case, so the difference can be read.
extra = ''
if which == 'facts':
    extra = '''
      & " cLen=" & len(a!toJson(a!map(v: index(local!old, "c", null)))) & "/" & len(a!toJson(a!map(v: index(local!new, "c", null))))
      & if(fv!isFirst, " OLDROW=" & a!toJson(a!map(v: index(local!old, "c", null))) & " NEWROW=" & a!toJson(a!map(v: index(local!new, "c", null))), "")'''
binds = []
for name, cast, _ in inputs:
    v = 'index(fv!item, "%s", null)' % name
    binds.append('    local!ri_%s: %s,' % (name, '%s(%s)' % (cast, v) if cast else v))
binds = [b.replace('local!ri_light: toboolean(index(fv!item, "light", null))', 'local!ri_light: toboolean(a!defaultValue(index(fv!item, "inlineLight", null), index(fv!item, "light", null)))') for b in binds]
call = ', '.join('%s: local!ri_%s' % (name, name) for name, _, old in inputs if old)
call = call.replace('light: local!ri_light', 'light: toboolean(index(fv!item, "light", null))')
call = call.replace('caseId: local!ri_caseId', 'caseId: tointeger(a!defaultValue(index(fv!item, "oldCaseId", null), local!ri_caseId))')
text = '''joinarray(a!forEach(
  items: {%s},
  expression: a!localVariables(
%s
    local!old: rule!%s(%s),
    local!new: %s,
    local!keys: a!keys(local!old),
    local!nkeys: a!keys(local!new),
    local!differ: a!flatten(a!forEach(
      items: local!keys,
      expression: if(a!toJson(a!map(v: index(local!old, fv!item, null))) = a!toJson(a!map(v: index(local!new, fv!item, null))), {}, fv!item)
    )),
    index(fv!item, "tag", "") & ": keys=" & length(local!keys) & "/" & length(local!nkeys)
      & " sameKeys=" & (joinarray(local!keys, ",") = joinarray(local!nkeys, ","))
      & " differ=[" & joinarray(local!differ, ",") & "]"%s
  )
), " || ")''' % (', '.join(sets), '\n'.join(binds), rule, call, body, extra)
if expect is None:
    out = 'index({"ok"}, %s)' % text
else:
    out = 'index({"ok"}, if(%s = "%s", 1, 0))' % (text, expect.replace('"', '""'))
dest = os.path.join(ROOT, 'p42', 'checks', 'inline_%s%s.sail' % (which, '_assert' if expect is not None else ''))
open(dest, 'w').write(out)
print(dest, len(out), 'bytes')
