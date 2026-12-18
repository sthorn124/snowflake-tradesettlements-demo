#!/usr/bin/env python3
"""Print the next-step strip of saved SO_caseDetail renders (prompts/026).
usage: p26_stripRead.py render.json [...]
For each: the milestone steps and active index, the strip's tag (text, colours),
its rich text line and its record action's label, and the colour of the header's
Auto-release value and the agent card's lane tag."""
import json, sys

def load(p):
    j = json.load(open(p))
    if isinstance(j, list):
        j = json.loads(j[0]["text"])
    return j

def walk(o, fn):
    if isinstance(o, dict):
        fn(o)
        for v in o.values():
            walk(v, fn)
    elif isinstance(o, list):
        for v in o:
            walk(v, fn)

for p in sys.argv[1:]:
    d = load(p)
    found = {}
    def fn(o):
        if "steps" in o and isinstance(o.get("steps"), list) and "milestone" not in found:
            found["milestone"] = o
    walk(d["result"], fn)
    m = found.get("milestone")
    print("==", p.split("/")[-1], "ms", d["diagnostics"]["durationMs"], "error", d["diagnostics"]["error"])
    if not m:
        print("   no milestone")
        continue
    print("   steps:", " | ".join(m["steps"]), " active:", m.get("active"), m.get("style"))
    # the strip card is the milestone's parent card: find the card whose contents contain it
    holder = {}
    def fn2(o):
        c = o.get("contents")
        if isinstance(c, list) and any(x is m for x in c):
            holder["card"] = o
    walk(d["result"], fn2)
    card = holder.get("card")
    texts = []
    def fn3(o):
        if "tags" in o and isinstance(o["tags"], list):
            for t in o["tags"]:
                if isinstance(t, dict):
                    texts.append(("TAG", t.get("text"), t.get("backgroundColor"), t.get("textColor")))
        t = o.get("text")
        if isinstance(t, list) and t and all(isinstance(x, str) for x in t) and "styles" in o:
            texts.append(("TEXT", "".join(t), o.get("styles")))
        if "actions" in o and isinstance(o.get("actions"), list):
            for a in o["actions"]:
                if isinstance(a, dict) and a.get("title"):
                    texts.append(("ACTION", a.get("title")))
    walk(card, fn3)
    for t in texts:
        print("  ", t)
