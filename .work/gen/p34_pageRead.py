#!/usr/bin/env python3
"""prompts/034: read a saved testInterface render of SO_caseDetail.

Prints the diagnostics, then the page's text leaves in order from the top to
the end of "What happened" (bar cells collapsed to one line), then the chat's
title, height and border, whether "Trade details" is on the page, the action
pane's fill, bar and button, and the milestone's steps.

usage: p34_pageRead.py render.json [--all]
"""
import json, sys, subprocess, os, re
p = sys.argv[1]
d = json.load(open(p))
print('diagnostics:', {k: d['diagnostics'].get(k) for k in ('durationMs', 'error', 'timedOut', 'truncated')})
raw = open(p).read()
here = os.path.dirname(os.path.abspath(__file__))
out = subprocess.run([sys.executable, os.path.join(here, 'render_leaves.py'), p], capture_output=True, text=True).stdout.split('\n')
lines, bar = [], 0
for l in out[1:]:
    if l.startswith("'▇'") or l.startswith("'┃'"):
        bar += 1
        continue
    if bar:
        lines.append('   [bar of %d glyphs]' % bar); bar = 0
    lines.append(l)
stop = len(lines)
if '--all' not in sys.argv:
    for i, l in enumerate(lines):
        if l.startswith("'Trade details'"):
            stop = i; break
for l in lines[:stop]:
    print(l[:230])
print('---')
print('Trade details on page:', any(l.startswith("'Trade details'") for l in lines))
m = re.search(r'"title":"(Ask[^"]*)"', raw)
print('chat title:', m.group(1) if m else None, '| heights:', sorted(set(re.findall(r'"height":"(\w+)"', raw))), '| chat showBorder false:', '"showBorder":false' in raw)
# milestone steps and active
m = re.search(r'"steps":\[([^\]]*)\]', raw)
print('steps:', m.group(1) if m else None)
m = re.search(r'"active":(\d+|null)', raw)
print('active:', m.group(1) if m else None)
print('record action labels/aligns:', re.findall(r'"align":"(START|END)"', raw)[:4], 'approvePlanCase' in raw, 'recordDispositionCase' in raw)
for col in ('#FDF1EF', '#F3F5F8', '#E9F6F1'):
    print('pane fill', col, raw.count('"style":"%s"' % col))
for col in ('#B3261E', '#8793A3', '#17715B'):
    print('pane bar', col, raw.count('"decorativeBarColor":"%s"' % col))
for w in ('Snowflake', 'Databricks'):
    print('strings naming', w, len(re.findall(w, raw)))
