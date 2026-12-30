#!/usr/bin/env python3
"""prompts/042 Part 1: the watchlist panel's two labels.
Writes .work/p42/SO_watchlistPreviewRail.sail from .work/p40/SO_watchlistPreviewRail.sail
(equal to NY's on 2026-12-30, version 25).

"Why" and "Appian's rule" become bold in #454F5C, the colour of "RECOMMENDED
ACTION". They stay SMALL and in sentence case. Nothing else in the panel changes.
"""
import os
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))

def patch(src, dst, edits):
    t = open(os.path.join(ROOT, src)).read()
    for old, new in edits:
        if t.count(old) != 1:
            raise SystemExit('%s: %d matches for %r' % (src, t.count(old), old[:70]))
        t = t.replace(old, new)
    open(os.path.join(ROOT, dst), 'w').write(t)
    return t

patch('p40/SO_watchlistPreviewRail.sail', 'p42/SO_watchlistPreviewRail.sail', [
    (' * and Assign under a thin line. There is no strip of controls under the card.\n',
     ' * and Assign under a thin line. There is no strip of controls under the card.\n'
     ' *\n'
     ' * prompts/042: the two labels are SMALL bold #454F5C, the colour and weight\n'
     ' * of "RECOMMENDED ACTION", in sentence case (Scott found them too faint).\n'),
    ('a!richTextItem(text: "Why", color: "#6E7885", size: "SMALL"),',
     'a!richTextItem(text: "Why", color: "#454F5C", size: "SMALL", style: "STRONG"),'),
    ('a!richTextItem(text: "Appian\'s rule", color: "#6E7885", size: "SMALL"),',
     'a!richTextItem(text: "Appian\'s rule", color: "#454F5C", size: "SMALL", style: "STRONG"),'),
])
print('wrote p42/SO_watchlistPreviewRail.sail')
