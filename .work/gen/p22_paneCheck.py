#!/usr/bin/env python3
"""Read the evidence panes of a saved SO_caseDetail render (prompts/022).

usage: p22_paneCheck.py render.json [OTHER_PLATFORM]

Prints the render's diagnostics, then every row of evidence panes in page
order (a row is a columns layout whose columns hold a pane whose first line is
"Appian · …", "Snowflake · …" or "Databricks · …"), each pane's header and
width, and the text of each "Appian · Past cases" pane. Then the past-cases
list, if open: its grid's column labels and widths and each row's cells.
With OTHER_PLATFORM ("Snowflake" or "Databricks") it searches every string in
the render, tooltips and captions included, and prints each place naming it.
"""
import json
import sys

j = json.load(open(sys.argv[1]))
other = sys.argv[2] if len(sys.argv) > 2 else None
print("diagnostics:", {k: j["diagnostics"].get(k) for k in ("error", "durationMs", "timedOut", "truncated")})


def texts(o, acc):
    """Text leaves of a subtree, in order; a link is marked [LINK]."""
    if isinstance(o, dict):
        t = o.get("text")
        if isinstance(t, list):
            s = "".join(x if isinstance(x, str) else "" for x in t)
            if s:
                acc.append(s + (" [LINK]" if o.get("link") else ""))
        elif isinstance(t, str) and t:
            acc.append(t + (" [LINK]" if o.get("link") else ""))
        for k, v in o.items():
            if k != "text":
                texts(v, acc)
    elif isinstance(o, list):
        for v in o:
            texts(v, acc)
    return acc


HEADS = ("Appian · ", " Snowflake · ", " Databricks · ", "Snowflake · ", "Databricks · ")


def pane_head(col):
    t = texts(col, [])
    if len(t) >= 2:
        h = (t[0] + t[1]).strip()
        for p in ("Appian · ", "Snowflake · ", "Databricks · "):
            if h.startswith(p):
                return h
    return None


rows = []
grids = []


def walk(o):
    if isinstance(o, dict):
        cols = o.get("columns")
        if isinstance(cols, list) and cols and all(isinstance(c, dict) for c in cols):
            heads = [pane_head(c) for c in cols]
            if any(heads) and all(h is not None for h in heads):
                rows.append([(h, c.get("width"), c) for h, c in zip(heads, cols)])
                return
        if o.get("columns") is not None and isinstance(o.get("columns"), list) and any(
            isinstance(c, dict) and "label" in c and "value" in c for c in o["columns"] if isinstance(c, dict)
        ) and o.get("data") is not None:
            grids.append(o)
        for v in o.values():
            walk(v)
    elif isinstance(o, list):
        for v in o:
            walk(v)


walk(j["result"])
print(f"evidence rows: {len(rows)}")
for i, r in enumerate(rows, 1):
    print(f"  row {i}: " + " | ".join(f"{h} ({w})" for h, w, _ in r))
    for h, w, c in r:
        if h.startswith("Appian · Past cases"):
            for line in texts(c, [])[2:]:
                print("      " + line.replace("\n", " ⏎ "))

print(f"grids: {len(grids)}")
for g in grids:
    labels = [(c.get("label"), c.get("width")) for c in g["columns"]]
    if labels and labels[0][0] == "Closed":
        print("  past-cases grid columns:", labels)
        data = g.get("data")
        n = len(data) if isinstance(data, list) else data
        print("  rows in data:", n)
        # rendered cells, column by column
        for c in g["columns"]:
            vals = texts(c.get("value"), [])
            print(f"    {c.get('label')}: {len(vals)} leaves; first 3: {[v.replace(chr(10), ' ⏎ ') for v in vals[:3]]}")

if other:
    hits = []

    def find(o, path):
        if isinstance(o, dict):
            for k, v in o.items():
                find(v, path + [k])
        elif isinstance(o, list):
            for i, v in enumerate(o):
                find(v, path + [str(i)])
        elif isinstance(o, str) and other.lower() in o.lower():
            hits.append(("/".join(path[-3:]), o[:120]))

    find(j["result"], [])
    print(f"places naming {other}: {len(hits)}")
    for p, s in hits[:20]:
        print("   ", p, "|", s)
