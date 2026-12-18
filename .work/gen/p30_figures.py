#!/usr/bin/env python3
"""prompts/030 check 1: the watchlist's figures before and after, on one load.

usage: p30_figures.py old.json new.json
  old.json: a render of SO_analystWatchlist version 31 (or its zz copy)
  new.json: a render of version 32 (or a copy of it)

Compares, and prints one line per comparison with SAME or DIFF:
  - the four tiles: every text and tooltip of the tile band, as a sorted list
    (the order inside a tile changed by design: the number now comes first);
  - the batch band, text for text;
  - NEEDS YOUR ACTION: the trade ids in order, the heading's count, and per
    row the trade, instrument, counterparty, value, fail risk (percentage and
    tier, glyphs left out), agent words (on a held row the new page's tooltip
    stands in for the line it replaced), countdown and cutoff time, and holder;
  - ESCALATED: every cell's text, glyphs left out.
"""
import json, re, sys

GLYPHS = {"▇", "┃"}


def load(p):
    j = json.load(open(p))
    if isinstance(j, list):
        j = json.loads(j[0]["text"])
    return j


def leaves(o, out):
    """text leaves in page order, with tooltips as ('TT', text)."""
    if isinstance(o, dict):
        t = o.get("text")
        if isinstance(t, str) and t != "":
            out.append(("T", t))
        elif isinstance(t, list) and t and all(isinstance(x, str) for x in t):
            out.append(("T", " | ".join(t)))
        for k, v in o.items():
            if k == "text":
                continue
            if k == "tooltip" and isinstance(v, str) and v:
                out.append(("TT", v))
            leaves(v, out)
    elif isinstance(o, list):
        for v in o:
            leaves(v, out)
    return out


def grids(o, out):
    if isinstance(o, dict):
        a = o.get("@attributes")
        if isinstance(a, dict) and isinstance(a.get("@anyAttribute"), dict) and a["@anyAttribute"].get("isGridField"):
            out.append(o)
        for v in o.values():
            grids(v, out)
    elif isinstance(o, list):
        for v in o:
            grids(v, out)
    return out


def norm(s):
    return re.sub(r"\s+", " ", s).strip()


def cells(grid):
    """{label: [ [ (kind,text)... ] per row ]}"""
    res = {}
    for c in grid["columns"]:
        data = c.get("data") or []
        res[c.get("label")] = [[x for x in leaves(d, []) if x[1] not in GLYPHS] for d in data]
    return res


def texts(cell, kind="T"):
    return [norm(t) for k, t in cell if k == kind and norm(t) != ""]


def region(lv, start, end):
    i = next(n for n, (k, t) in enumerate(lv) if start in t)
    e = next(n for n, (k, t) in enumerate(lv) if end in t and n > i)
    return i, e


def main(old_p, new_p):
    old, new = load(old_p), load(new_p)
    lo, ln = leaves(old["result"], []), leaves(new["result"], [])
    out = []

    def cmp(name, a, b):
        out.append(("SAME" if a == b else "DIFF") + "  " + name + ("" if a == b else f"\n      old: {a}\n      new: {b}"))

    # tiles: everything between the "last read" line's tooltip and the band
    i0, e0 = region(lo, "Predictions are computed in", "Latest scoring batch")
    i1, e1 = region(ln, "Predictions are computed in", "Latest scoring batch")
    cmp("tiles (texts and tooltips, sorted)", sorted(norm(t) for k, t in lo[i0 + 1:e0]), sorted(norm(t) for k, t in ln[i1 + 1:e1]))

    # band: from "Latest scoring batch" to the cleared-trades link
    i0, e0 = region(lo, "Latest scoring batch", "cleared trades")
    i1, e1 = region(ln, "Latest scoring batch", "cleared trades")
    cmp("batch band", [norm(t) for k, t in lo[i0:e0 + 1]], [norm(t) for k, t in ln[i1:e1 + 1]])

    go, gn = grids(old["result"], []), grids(new["result"], [])
    co, cn = cells(go[0]), cells(gn[0])
    ids_o = [texts(x)[0] for x in co["Trade"]]
    ids_n = [texts(x)[0] for x in cn["Trade"]]
    cmp("NEEDS YOUR ACTION order (" + str(len(ids_o)) + " rows shown)", ids_o, ids_n)
    heading_o = next(t for k, t in lo if re.fullmatch(r"\(\d+\)", t))
    heading_n = next(t for k, t in ln if re.fullmatch(r"\(\d+(?: of \d+)?\)", t))
    cmp("NEEDS YOUR ACTION count", heading_o, heading_n)
    for r in range(min(len(ids_o), len(ids_n))):
        tag = ids_o[r]
        for col in ("Instrument", "Counterparty", "Value"):
            cmp(f"{tag} {col}", texts(co[col][r]), texts(cn[col][r]))
        cmp(f"{tag} Fail risk", " ".join(texts(co["Fail risk"][r])), " ".join(texts(cn["Fail risk"][r])))
        # agent: old = line + sub; new = line + (sub, or the tooltip on a held row)
        ao = texts(co["Agent"][r])
        an = texts(cn["Agent"][r]) + texts(cn["Agent"][r], "TT")
        cmp(f"{tag} Agent", ao, an)
        cmp(f"{tag} Cutoff", texts(co["Cutoff"][r]), texts(cn["Cutoff"][r]))
        cmp(f"{tag} holder", texts(co["Status"][r])[-1], texts(cn["Next step"][r])[-1])

    eo, en = cells(go[1]), cells(gn[1])
    for col in eo:
        cmp(f"ESCALATED {col}", [" ".join(texts(x)) for x in eo[col]], [" ".join(texts(x)) for x in en.get(col, [])])

    diff = sum(1 for x in out if x.startswith("DIFF"))
    print("\n".join(out))
    print(f"\n{len(out)} comparisons, {diff} different")


if __name__ == "__main__":
    main(sys.argv[1], sys.argv[2])
