#!/usr/bin/env python3
"""prompts/043, proof 1: every query the case page's sources hold, with its record type.

Walks the rule calls from SO_caseDetail through every interface and rule it
reaches and lists each a!queryRecordType / a!queryRecordByIdentifier it finds,
with the object, the line, the record type and the local variable (or output)
it sits in. Sources: .work/p43/<name>.sail for the objects prompts/043 saved or
generated, .work/p43/ref_<name>.sail for the ones read from NY for this proof,
and the repo's newest copy for the rest (named in the output).

  p43_queries.py            the table, as markdown
"""
import os, re, glob, sys
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
PLATFORM = {'SO Trade', 'SO Trade Predictions', 'SO Counterparty', 'SO Instrument', 'SO Settlement History',
            'SO Databricks Trade', 'SO Databricks Trade Prediction', 'SO Databricks Counterparty',
            'SO Databricks Instrument', 'SO Databricks Settlement History'}
RT_KEYS = {'rt.trade': 'SO Trade / SO Databricks Trade', 'rt.history': 'SO Settlement History / SO Databricks Settlement History',
           'rt.prediction': 'SO Trade Predictions / SO Databricks Trade Prediction',
           'rt.counterparty': 'SO Counterparty / SO Databricks Counterparty', 'rt.instrument': 'SO Instrument / SO Databricks Instrument'}


def find_source(name):
    for p, how in [(os.path.join(ROOT, 'p43', name + '.sail'), 'prompts/043'),
                   (os.path.join(ROOT, 'p43', 'ref_' + name + '.sail'), 'read from NY 2026-12-30')]:
        if os.path.exists(p):
            return p, how
    cands = [f for f in glob.glob(os.path.join(ROOT, '**', '*.sail'), recursive=True)
             if os.path.basename(f) in (name + '.sail', 'rule_' + name + '.sail') and '/checks/' not in f]
    if not cands:
        return None, None
    best = max(cands, key=os.path.getmtime)
    return best, 'repo copy ' + os.path.relpath(best, os.path.dirname(ROOT))


def strip_comments(t):
    return re.sub(r'/\*.*?\*/', lambda m: re.sub(r'[^\n]', ' ', m.group(0)), t, flags=re.S)


def arg_text(t, i):
    """the text of the call starting at t[i] == '('"""
    d, j, q = 0, i, None
    while j < len(t):
        ch = t[j]
        if q:
            if ch == q:
                q = None
        elif ch in '"\'':
            q = ch
        elif ch == '(':
            d += 1
        elif ch == ')':
            d -= 1
            if d == 0:
                return t[i:j + 1]
        j += 1
    return t[i:]


def record_type(call, text):
    m = re.search(r"recordType:\s*('recordType!\{[0-9a-f-]+\}([^'.]+)'|local!\w+|rule!SO_dataRef\([^)]*\))", call)
    if not m:
        return '?'
    if m.group(2):
        return m.group(2)
    ref = m.group(1)
    if ref.startswith('local!'):
        d = re.search(r'%s:\s*(rule!SO_dataRef\([^)]*\)|\'recordType![^\']+\')' % re.escape(ref), text)
        ref = d.group(1) if d else ref
    k = re.search(r'key:\s*"([^"]+)"', ref)
    if k:
        return RT_KEYS.get(k.group(1), k.group(1)) + ' (by data mode)'
    m2 = re.search(r"\}([^'.]+)'", ref)
    return m2.group(1) if m2 else ref


def related(call, text):
    """does the query name a field of a Snowflake or Databricks record type through a relationship?"""
    m = re.search(r'fields:\s*(\{.*?\}|local!\w+)\s*[,)]', call, flags=re.S)
    if not m:
        return False
    f = m.group(1)
    names = set(re.findall(r'local!(\w+)', f))
    defs = f + ' '.join(d.group(0) for n in names for d in re.finditer(r'local!%s:\s*[^\n]+' % re.escape(n), text))
    more = set(re.findall(r'local!(\w+)', defs)) - names
    defs += ' '.join(d.group(0) for n in more for d in re.finditer(r'local!%s:\s*[^\n]+' % re.escape(n), text))
    return bool(re.search(r'key:\s*"case\.(trade|instrument|counterparty|prediction)\.', defs)) or 'dr_case_' in defs


# who runs it when the page refreshes: (object, local) -> (answer, why)
REFRESH = {
    ('SO_caseDetail', 'caseRow'): ('YES', 'the case re-read; names the case\'s own 21 fields'),
    ('SO_caseDetail', 'events'): ('YES', 'the events re-read (eventType is an Appian record type)'),
    ('SO_caseDetail', 'notes'): ('YES', 'the notes re-read'),
    ('SO_caseDetail', 'messages'): ('YES', 'the messages re-read'),
    ('SO_caseMore', 'recentFails'): ('no', 'a!refreshVariable, refreshOnReferencedVarChange false: runs once, when the page opens'),
    ('SO_casePlatformFacts', 'row'): ('no', 'called from the page variable local!platform only: once, when the page opens (it runs again only if the case\'s stored short quantity changes between none and some, which triage writes and no action on the page does); SO_caseScreenFacts calls it only when it is given no platform'),
    ('SO_caseScreenFacts', 'caseRow'): ('no', 'skipped: the page passes rowsGiven true'),
    ('SO_caseScreenFacts', 'events'): ('no', 'skipped: the page passes rowsGiven true'),
    ('SO_caseScreenFacts', 'notes'): ('no', 'skipped: the page passes rowsGiven true'),
    ('SO_caseScreenFacts', 'messages'): ('no', 'skipped: the page passes rowsGiven true'),
    ('SO_caseScreenFacts', 'assessment'): ('YES', 'the agent\'s newest assessment comment'),
    ('SO_dataMode', 'row'): ('no', 'the page\'s local!dataMode and SO_caseChat\'s local!chatMode name no variable, so each runs once; SO_caseScreenFacts takes the mode from platform; every other caller is passed the mode'),
    ('SO_firstOnwardDelivery', 'rows'): ('no', 'called by SO_casePlatformFacts (once); SO_planForCase skips it: firstOnwardGiven is true whenever the case stores a short quantity'),
    ('SO_onwardDeliveries', 'rows'): ('no', 'called by SO_casePlatformFacts (once); SO_remediationForCase, its other caller, is no longer called from the page'),
    ('SO_usualDaysLate', 'pairRows'): ('no', 'called by SO_casePlatformFacts (once); SO_planForCase skips it: usual is passed'),
    ('SO_usualDaysLate', 'q'): ('no', 'as the row above'),
    ('SO_caseNextStep', 'c'): ('no', 'skipped: SO_caseScreenFacts passes facts'),
    ('SO_caseNextStep', 'evs'): ('no', 'skipped: SO_caseScreenFacts passes facts'),
    ('SO_caseNextStep', 'reply'): ('no', 'skipped: SO_caseScreenFacts passes facts'),
    ('SO_pastCases', 'rows'): ('YES', 'on a case that stores a triage mode'),
    ('SO_planForCase', 'c'): ('no', 'skipped: SO_caseScreenFacts passes caseRow'),
    ('SO_planForCase', 'reply'): ('YES', 'the seller\'s reply, on a case with a short quantity and a note'),
    ('SO_planForCase', 'approvedAt'): ('no', 'skipped: withCloseNote is not passed'),
    ('SO_remediationForCase', 'c'): ('no', 'reached only through SO_caseNextStep\'s own read, skipped because facts is passed'),
}


def enclosing_local(text, pos):
    best = None
    for m in re.finditer(r'^\s{2,8}local!(\w+):', text[:pos], flags=re.M):
        best = m.group(1)
    return best or '(body)'


seen, todo, rows, sources = set(), ['SO_caseDetail'], [], {}
while todo:
    n = todo.pop(0)
    if n in seen:
        continue
    seen.add(n)
    path, how = find_source(n)
    sources[n] = how or 'NO SOURCE'
    if not path:
        continue
    text = strip_comments(open(path).read())
    for m in re.finditer(r'a!(queryRecordType|queryRecordByIdentifier|recordData)\(', text):
        call = arg_text(text, m.end() - 1)
        rt = record_type(call, text)
        rows.append((n, text[:m.start()].count('\n') + 1, 'a!' + m.group(1), rt, enclosing_local(text, m.start()), related(call, text)))
    for r in sorted(set(re.findall(r'rule!(\w+)', text))):
        todo.append(r)

if __name__ == '__main__':
    print('| object | line | in | record type | platform record type? | runs when the page refreshes? | why |')
    print('|---|---|---|---|---|---|---|')
    bad = []
    for n, line, fn, rt, loc, rel in rows:
        plat = rt in PLATFORM or 'by data mode' in rt or rel
        what = rt + (' with its trade, instrument, counterparty and prediction through the case\'s relationships' if rel else '')
        ans, why = REFRESH.get((n, loc), ('?', 'NOT CLASSIFIED'))
        if ans == '?' or (plat and ans == 'YES'):
            bad.append((n, loc))
        print('| %s | %d | local!%s | %s | %s | %s | %s |' % (n, line, loc, what, 'YES' if plat else 'no', ans, why))
    print()
    yes = [r for r in rows if REFRESH.get((r[0], r[4]), ('?',))[0] == 'YES']
    print('Queries a refresh runs: %d, on %s.' % (len(yes), ', '.join(sorted({r[3] for r in yes}))))
    print('Queries on a platform record type that a refresh runs: %d.' % len([r for r in yes if r[3] in PLATFORM or 'by data mode' in r[3] or r[5]]))
    print()
    print('Objects reached: %d. No query in: %s.' % (len(seen), ', '.join(sorted(n for n in seen if n not in {r[0] for r in rows}))))
    print()
    print('Where each source came from:')
    for n in sorted(seen):
        print('- %s: %s' % (n, sources[n]))
    if bad:
        sys.exit('NOT PROVEN: %s' % bad)
