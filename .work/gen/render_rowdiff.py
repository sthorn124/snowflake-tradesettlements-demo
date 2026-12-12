#!/usr/bin/env python3
"""Compare two saved testInterface renders, matching grid rows by content, not position.

  render_rowdiff.py before.json after.json

render_leafdiff.py compares leaves by path, so a grid whose rows changed ORDER (a
priority sort that moves with the clock) reads as every cell of every moved row
changed. This script:
  1. finds every grid in both renders (a dict whose `columns` items carry `data`
     lists), and turns each row into the tuple of its cells' visible text (every
     `text`, `label`, `value` and `tooltip` string, and colours, in order);
  2. matches rows between the two renders by their first cell's text (the trade
     id on the watchlist queues) and prints each row that is missing, added, or
     whose other cells differ, plus whether the ORDER of the keys changed;
  3. compares every leaf OUTSIDE the grids by path, as render_leafdiff does
     (skipping _cId, saveInto, _recordRef and other per-render tokens).
Clock-driven values (countdowns, "last read", hourly buckets) still differ and are
printed for reading.

First used 2026-12-12 (prompts/011) on SO_analystWatchlist, whose NEEDS YOUR ACTION
queue reordered between two renders 11 minutes apart.
"""
import json, sys

SKIP_KEYS = {"_cId", "saveInto", "_recordRef", "recordRef", "_dirty", "_refresh"}


def load(p):
    d = json.load(open(p))
    return d.get("result"), d.get("diagnostics")


def is_grid(o):
    cols = o.get("columns") if isinstance(o, dict) else None
    return isinstance(cols, list) and cols and all(isinstance(c, dict) and isinstance(c.get("data"), list) for c in cols)


def strings(o):
    out = []
    if isinstance(o, dict):
        for k, v in o.items():
            if k in SKIP_KEYS or k.startswith("@"):
                continue
            if k in ("text", "label", "tooltip", "color", "value", "percentage", "helpTooltip") and not isinstance(v, (dict, list)):
                if v is not None:
                    out.append(f"{v}" if k == "text" else f"{k}={v}")
            elif k == "text" and isinstance(v, list) and all(isinstance(x, str) for x in v):
                out.append("".join(v))
            else:
                out += strings(v)
    elif isinstance(o, list):
        for v in o:
            out += strings(v)
    return out


def walk(o, path, grids, leaves):
    if is_grid(o):
        n = max(len(c["data"]) for c in o["columns"])
        rows = []
        for i in range(n):
            cells = [" ".join(strings(c["data"][i])) if i < len(c["data"]) else "" for c in o["columns"]]
            rows.append(cells)
        grids.append((path, [c.get("label", "") for c in o["columns"]], rows))
        # leaves of the grid other than its data
        for k, v in o.items():
            if k != "columns" and k not in SKIP_KEYS:
                walk(v, f"{path}/{k}", grids, leaves)
        return
    if isinstance(o, dict):
        for k, v in o.items():
            if k in SKIP_KEYS:
                continue
            walk(v, f"{path}/{k}", grids, leaves)
    elif isinstance(o, list):
        for i, v in enumerate(o):
            walk(v, f"{path}[{i}]", grids, leaves)
    else:
        leaves[path] = o


def main():
    (a, da), (b, db) = load(sys.argv[1]), load(sys.argv[2])
    print("before diagnostics:", da)
    print("after  diagnostics:", db)
    ga, la, gb, lb = [], {}, [], {}
    walk(a, "", ga, la)
    walk(b, "", gb, lb)
    print(f"grids: before {len(ga)}, after {len(gb)}")
    for gi in range(max(len(ga), len(gb))):
        if gi >= len(ga) or gi >= len(gb):
            print(f"GRID {gi}: only in {'after' if gi >= len(ga) else 'before'}")
            continue
        (pa, ha, ra), (pb, hb, rb) = ga[gi], gb[gi]
        ka, kb = [r[0] for r in ra], [r[0] for r in rb]
        ma, mb = {r[0]: r for r in ra}, {r[0]: r for r in rb}
        diffs = []
        for k in ka:
            if k not in mb:
                diffs.append(f"  - row only before: {k[:90]}")
        for k in kb:
            if k not in ma:
                diffs.append(f"  + row only after:  {k[:90]}")
        for k in ka:
            if k in mb and ma[k] != mb[k]:
                for ci, (x, y) in enumerate(zip(ma[k], mb[k])):
                    if x != y:
                        diffs.append(f"  ~ {k[:40]} | col {ci} {ha[ci] if ci < len(ha) else ''}:\n      - {x[:200]}\n      + {y[:200]}")
        order = "same" if [k for k in ka if k in mb] == [k for k in kb if k in ma] else "CHANGED"
        print(f"GRID {gi} {ha[:3]}: rows {len(ra)} -> {len(rb)}, order {order}, row differences {len(diffs)}")
        for d in diffs:
            print(d)
    keys = sorted(set(la) | set(lb))
    ch = [(k, la.get(k, "<absent>"), lb.get(k, "<absent>")) for k in keys if la.get(k, "<absent>") != lb.get(k, "<absent>")]
    print(f"leaves outside grids: before {len(la)}, after {len(lb)}, changed {len(ch)}")
    for k, x, y in ch:
        print(f"CHG {k[-90:]}\n    - {str(x)[:200]!r}\n    + {str(y)[:200]!r}")


if __name__ == "__main__":
    main()
