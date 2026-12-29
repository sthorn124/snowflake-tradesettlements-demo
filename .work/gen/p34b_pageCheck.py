#!/usr/bin/env python3
"""prompts/034b: read the structure of a saved testInterface render of
SO_caseDetail, SO_casePlanCard or SO_caseEvidence.

A render carries no geometry. This prints what the checks of prompts/034b ask
of the structure:
  * diagnostics;
  * where the agent's name (argument 2) shows: the card's header, the
    sentences of "What happened", the chat's title, and whether the name the
    constant held before (argument 3) is anywhere in the render;
  * the action pane: its fill, its bar, its contents in order (rich text,
    record action, side-by-side), and whether its lines share a side-by-side
    with the button;
  * the score row: the layout that holds the two boxes, its columns' widths,
    alignment and stacking, the bar's glyph count and its field's
    preventWrapping;
  * every columns layout that holds evidence cards: one line per row with the
    source of each card and its headline.

usage: p34b_pageCheck.py render.json "<agent name>" ["<old name>"]
"""
import json, sys

p = sys.argv[1]
NAME = sys.argv[2] if len(sys.argv) > 2 else ''
OLD = sys.argv[3] if len(sys.argv) > 3 else ''
j = json.load(open(p))
if isinstance(j, list):
    j = json.loads(j[0]['text'])
d = j['result']
raw = json.dumps(j, ensure_ascii=False)
print('diagnostics:', {k: j['diagnostics'].get(k) for k in ('durationMs', 'error', 'timedOut', 'truncated')})


def txt(o):
    t = o.get('text') if isinstance(o, dict) else None
    if isinstance(t, list) and all(isinstance(x, str) for x in t):
        return ''.join(t)
    return t if isinstance(t, str) else None


def walk(o, path=()):
    if isinstance(o, dict):
        yield path, o
        for k, v in o.items():
            yield from walk(v, path + (k,))
    elif isinstance(o, list):
        for i, v in enumerate(o):
            yield from walk(v, path + (i,))


def node(path):
    o = d
    for k in path:
        o = o[k]
    return o


def leaves(o):
    return [t for _, n in walk(o) for t in [txt(n)] if t]


def kind(o):
    if not isinstance(o, dict):
        return type(o).__name__
    if 'recordActions' in json.dumps(o)[:4000] and 'value' not in o and 'items' not in o and 'columns' not in o:
        c = o.get('contents')
        if isinstance(c, dict) and 'recordActions' in c:
            return 'recordActionField[%s]' % ', '.join(a['recordAction']['label'] for a in c['recordActions'])
    if 'items' in o and isinstance(o['items'], list):
        return 'sideBySideLayout(%d items)' % len(o['items'])
    if 'columns' in o and isinstance(o['columns'], list):
        return 'columnsLayout(%d columns)' % len(o['columns'])
    if 'value' in o and isinstance(o['value'], dict) and 'values' in o['value']:
        return 'richText(marginBelow %s): %s' % (o.get('marginBelow'), ' / '.join(x.strip() for x in leaves(o))[:150])
    if 'decorativeBarPosition' in o or 'shape' in o:
        return 'cardLayout'
    return 'other'


ALL = list(walk(d))
first = lambda t: next((pa for pa, n in ALL if txt(n) == t), None)

# ---------- the name ----------
if NAME:
    hdr = [n for _, n in ALL if txt(n) == NAME and n.get('size') == 'LARGE']
    story = [t for _, n in ALL for t in [txt(n)] if t and NAME in t and t != NAME and not t.startswith('Ask the')]
    title = [n.get('title') for _, n in ALL if isinstance(n.get('title'), str) and n['title'].startswith('Ask')]
    print('name in the card header (LARGE):', len(hdr) == 1)
    print('sentences naming it:', story)
    print('chat title:', title)
    print('strings holding the name: %d' % raw.count(NAME))
if OLD:
    print('old name %r anywhere in the render: %s' % (OLD, OLD in raw))

# ---------- the action pane ----------
for tag in ('NEEDS YOU', 'NOTHING NEEDED FROM YOU', 'IN PROGRESS', 'CLOSED'):
    pa = first(tag)
    if not pa:
        continue
    # nearest ancestor card with a START bar
    for cut in range(len(pa), 0, -1):
        o = node(pa[:cut])
        if isinstance(o, dict) and o.get('decorativeBarPosition') == 'START':
            card, cpath = o, pa[:cut]
            break
    else:
        print('pane: card not found'); break
    between = [kind(node(pa[:c])) for c in range(len(cpath) + 1, len(pa)) if isinstance(node(pa[:c]), dict)]
    inner = card['contents']
    while isinstance(inner, list) and len(inner) == 1 and isinstance(inner[0], dict) and 'contents' in inner[0] and 'value' not in inner[0]:
        inner = inner[0]['contents']
    if isinstance(inner, dict):
        inner = inner.get('contents', inner)
    kinds = [kind(x) for x in (inner if isinstance(inner, list) else [inner])]
    print('pane: tag %r fill %s bar %s' % (tag, card.get('style'), card.get('decorativeBarColor')))
    for i, k in enumerate(kinds):
        print('   pane item %d: %s' % (i + 1, k))
    sbs = [b for b in between if b.startswith('sideBySide')]
    print('   the lines sit inside a side-by-side:', bool(sbs))
    ra = [i for i, k in enumerate(kinds) if k.startswith('recordActionField')]
    rt = [i for i, k in enumerate(kinds) if k.startswith('richText')]
    print('   record action fields in the pane: %d%s' % (len(ra), '' if not ra else '; after the lines: %s' % (bool(rt) and min(ra) > max(rt))))
    al = [n.get('align') for _, n in walk(card) if isinstance(n.get('align'), str)]
    print('   align values inside the pane:', al)
    break

# ---------- the score row ----------
a, b = None, first("APPIAN'S RULE")
for t in ("THE AGENT'S CONFIDENCE IN THIS PLAN", "THE AGENT'S CONFIDENCE IN THIS FIX"):
    a = a or first(t)
if a and b:
    n = 0
    while n < min(len(a), len(b)) and a[n] == b[n]:
        n += 1
    holder = node(a[:n - 1]) if isinstance(node(a[:n]), list) else node(a[:n])
    hp = a[:n - 1] if isinstance(node(a[:n]), list) else a[:n]
    # the list they split in is "columns" or "cards"
    print('score row: the two boxes split under key %r of a %s' % (a[n - 1] if isinstance(node(a[:n]), list) else '?', kind(node(hp))))
    row = node(hp)
    if isinstance(row.get('columns'), list):
        print('   widths %s | alignVertical %s | stackWhen %s | marginBelow %s' % (
            [c.get('width') for c in row['columns']], row.get('alignVertical'), row.get('stackWhen'), row.get('marginBelow')))
        print('   left fill %s | right fill %s' % tuple(
            next((x.get('style') for _, x in walk(c) if isinstance(x.get('style'), str) and x['style'].startswith('#')), None) for c in row['columns']))
    barf = [(pa, x) for pa, x in walk(row) if isinstance(x.get('value'), dict) and any(t in ('▇', '┃') for t in leaves(x))]
    for pa, x in barf:
        g = [t for t in leaves(x) if t in ('▇', '┃')]
        print('   bar: %d glyphs in one field, preventWrapping %s, then %r' % (len(g), x.get('preventWrapping'), [t for t in leaves(x) if t not in ('▇', '┃')]))
    print('   left box:', [t.strip() for t in leaves(row['columns'][0]) if t not in ('▇', '┃')] if isinstance(row.get('columns'), list) else '')
    print('   right box:', [t.strip() for t in leaves(row['columns'][1])] if isinstance(row.get('columns'), list) else '')
else:
    print('score row: not on this render')

# ---------- the evidence ----------
SRC = ("Seller's reply", 'Past cases', 'Cortex Agent', 'Genie')


def source(col):
    ls = [t.strip() for t in leaves(col)]
    for i, t in enumerate(ls):
        for s in SRC:
            if t == '· ' + s or t == '·  ' + s:
                plat = ls[i - 1] if i else ''
                rest = [x for x in ls[i + 1:] if x][:6]
                return plat + ' · ' + s, rest
    return None, []


rows = []
for pa, n in ALL:
    if isinstance(n.get('columns'), list):
        cols = [source(c) for c in n['columns']]
        named = [c for c in cols if c[0]]
        inner = any(isinstance(x.get('columns'), list) and any(source(c)[0] for c in x['columns']) for c in n['columns'] for _, x in walk(c))
        if named and not inner:
            rows.append((len(n['columns']), cols))
for i, (k, cols) in enumerate(rows):
    print('evidence row %d: %d column(s)' % (i + 1, k))
    for s, rest in cols:
        print('   %-28s %s' % (s, ' | '.join(rest)[:170]))
if not rows:
    print('evidence: no card on this render')
