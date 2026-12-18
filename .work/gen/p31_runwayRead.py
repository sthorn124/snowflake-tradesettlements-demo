#!/usr/bin/env python3
"""prompts/031 check 3: print a Supervisor render's runway blocks and the figures
around them.

usage: p31_runwayRead.py render.json

Prints, in page order: the runway heading's total, each of the twelve blocks
(hour label, value, the card's fill and the value's ink), the line under the
blocks, the Value at risk tile's figure, and the escalations grid's Waiting
column with the case beside each wait.
"""
import json, re, sys


def load(p):
    j = json.load(open(p))
    if isinstance(j, list):
        j = json.loads(j[0]["text"])
    return j


def texts(o, out):
    if isinstance(o, dict):
        t = o.get("text")
        if isinstance(t, list):
            out.extend(x for x in t if isinstance(x, str))
        elif isinstance(t, str):
            out.append(t)
        for k, v in o.items():
            if k != "text":
                texts(v, out)
    elif isinstance(o, list):
        for v in o:
            texts(v, out)
    return out


def find_runway(o):
    """the columnsLayout with twelve columns whose first column's text is hh:00"""
    if isinstance(o, dict):
        cols = o.get("columns")
        if isinstance(cols, list) and len(cols) == 12:
            first = texts(cols[0], [])
            if first and re.fullmatch(r"\d\d:00", first[0].strip()):
                return o
        for v in o.values():
            r = find_runway(v)
            if r:
                return r
    elif isinstance(o, list):
        for v in o:
            r = find_runway(v)
            if r:
                return r


def ink(o):
    if isinstance(o, dict):
        v = o.get("value")
        if isinstance(v, dict) and isinstance(v.get("values"), list) and v["values"]:
            return v["values"][0].get("color")
        for x in o.values():
            r = ink(x)
            if r:
                return r
    elif isinstance(o, list):
        for x in o:
            r = ink(x)
            if r:
                return r


def main(p):
    j = load(p)
    r = j["result"]
    allt = [t for t in texts(r, []) if t.strip()]
    rw = find_runway(r)
    for c in rw["columns"]:
        lab = texts(c["contents"][0], [])
        card = c["contents"][1]
        print(f"  {lab[0].strip():6} {' '.join(texts(card, [])).strip():8} fill {card.get('style')} ink {ink(card)}")
    i = next(n for n, t in enumerate(allt) if "outside the window" in t or "settles inside twelve hours" in t)
    print("  under:", " ".join(allt[i - 4:i + 2]))
    h = next(n for n, t in enumerate(allt) if "at risk, settling by hour" in t)
    print("  heading:", " ".join(allt[h - 1:h + 1]))
    v = next(n for n, t in enumerate(allt) if t.strip().upper().startswith("VALUE AT RISK"))
    print("  value at risk tile:", " ".join(allt[v - 2:v + 2]))


if __name__ == "__main__":
    main(sys.argv[1])
