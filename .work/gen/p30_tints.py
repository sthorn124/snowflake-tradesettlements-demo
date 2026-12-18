#!/usr/bin/env python3
"""prompts/030 check 4: each NEEDS YOUR ACTION row's countdown, cutoff time and
the Cutoff column's background, from a saved render. usage: p30_tints.py r.json"""
import json, sys
sys.path.insert(0, __file__.rsplit('/', 1)[0])
from p30_figures import load, leaves, grids, cells, texts
j = load(sys.argv[1])
lv = leaves(j["result"], [])
print(next(t for k, t in lv if "last read" in t).strip())
g = grids(j["result"], [])[0]
c = cells(g)
bg = next(col.get("backgroundColor") for col in g["columns"] if col.get("label") == "Cutoff")
for i, row in enumerate(c["Trade"]):
    print(f"{texts(row)[0]:<12} {' '.join(texts(c['Cutoff'][i])):<18} {bg[i]}")
