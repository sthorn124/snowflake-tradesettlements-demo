#!/usr/bin/env python3
"""Print the text leaves of a saved testInterface render, in page order.
usage: leaves.py render.json [start-marker [end-marker]]
"""
import json, sys
def load(p):
    j = json.load(open(p))
    if isinstance(j, list):
        j = json.loads(j[0]["text"])
    return j
out = []
def walk(o, depth=0):
    if isinstance(o, dict):
        t = o.get("text")
        typ = o.get("#t") or o.get("_type") or ""
        if isinstance(t, str) and t != "":
            bits = [o.get(k) for k in ("color", "backgroundColor", "textColor", "size", "styles") if o.get(k) not in (None, "", [])]
            out.append((t, bits))
        elif isinstance(t, list) and all(isinstance(x, str) for x in t) and t:
            bits = [o.get(k) for k in ("color", "backgroundColor", "textColor", "size", "styles") if o.get(k) not in (None, "", [])]
            out.append((" | ".join(t), bits))
        for k, v in o.items():
            if k in ("text",) and isinstance(v, (str,)):
                continue
            if k == "tooltip" and isinstance(v, str) and v:
                out.append(("  (tooltip) " + v[:160], []))
            walk(v, depth + 1)
    elif isinstance(o, list):
        for v in o:
            walk(v, depth + 1)
j = load(sys.argv[1])
print("diagnostics:", j.get("diagnostics"))
walk(j["result"])
start = sys.argv[2] if len(sys.argv) > 2 else None
end = sys.argv[3] if len(sys.argv) > 3 else None
on = start is None
for t, bits in out:
    if not on and start and start in t:
        on = True
    if on and end and end in t and start not in t:
        break
    if on:
        print(repr(t)[:230], bits if bits else "")
