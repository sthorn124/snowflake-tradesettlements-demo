#!/usr/bin/env python3
"""prompts/027 checks 2, 3 and 6: from a saved SO_caseDetail render print the evidence
heading, the pane titles and their small labels, the seller pane's boxes, the score bar,
the chat field's height and welcome, and count every text leaf naming a word given with
--find (the other platform must appear nowhere in one-platform mode).

usage: p27_evidenceCheck.py render.json [--find Databricks --find Genie]
"""
import json, sys

args = sys.argv[1:]
path = args[0]
finds = [args[i + 1] for i, a in enumerate(args) if a == "--find"]
d = json.load(open(path))
leaves, chats, allstr = [], [], []


def walk(o):
    if isinstance(o, dict):
        if "welcomeMessage" in o:
            chats.append((o.get("title"), o.get("height"), o.get("welcomeMessage"), json.dumps(o.get("context"))))
        t = o.get("text")
        if isinstance(t, list) and t and isinstance(t[0], str):
            leaves.append(t[0])
        elif isinstance(t, str):
            leaves.append(t)
        for v in o.values():
            walk(v)
    elif isinstance(o, list):
        for v in o:
            walk(v)
    elif isinstance(o, str):
        allstr.append(o)


walk(d["result"])
print("== %s ms %s error %s" % (path.split("/")[-1], d["diagnostics"]["durationMs"], d["diagnostics"]["error"]))
for i, l in enumerate(leaves):
    if l == "What the agent checked":
        print("  heading:", l + leaves[i + 1])
    if l in ("Appian", " Snowflake", " Databricks") and i + 1 < len(leaves) and leaves[i + 1].startswith(" · "):
        print("  pane:", (l + leaves[i + 1]).strip())
    if l.endswith("?") and l[:3] in ("How", "Why"):
        print("    label:", l)
    if l in ("We asked",) or l.endswith(" replied") or l.startswith("The Appian agent read the reply"):
        print("    seller:", l, leaves[i + 1] if i + 1 < len(leaves) else "")
    if l in ("Read our request", "Hide our request", "Read the reply", "Hide the reply"):
        print("    link:", l)
bar = [l for l in leaves if l in ("▇", "┃")]
print("  bar glyphs:", len(bar), "gate at", bar.index("┃") + 1 if "┃" in bar else None)
for c in chats:
    print("  chat:", c[0], "|", c[1])
    print("    welcome:", repr(c[2]))
for w in finds:
    n = sum(1 for s in allstr if w in s)
    print("  strings naming %r: %d" % (w, n))
