#!/usr/bin/env python3
"""Print the agent card's words from a saved SO_caseDetail render (prompts/017).

usage: p17_cardWords.py render.json [OTHER_PLATFORM]

Prints, in page order, every text leaf from "Appian agent" to the end of the
card's source cards (a link is marked [LINK], an icon <icon:name>), then the
chat field's welcome message, then the panes of the evidence row by their
header ("Appian", "Snowflake", "Databricks"). With OTHER_PLATFORM given
("Snowflake" or "Databricks"), it also searches the whole render, every string
leaf including tooltips, captions and alt text, and prints each place that
names it.
"""
import json
import sys

j = json.load(open(sys.argv[1]))
other = sys.argv[2] if len(sys.argv) > 2 else None
print("diagnostics:", j.get("diagnostics"))
res = j["result"]

out = []
welcome = []


def walk(o):
    if isinstance(o, dict):
        if "welcomeMessage" in o and isinstance(o.get("welcomeMessage"), str):
            welcome.append(o["welcomeMessage"])
        t = o.get("text")
        if isinstance(t, list) and t:
            parts = [x if isinstance(x, str) else "<icon:" + str(x.get("icon")) + ">" for x in t]
            out.append(("".join(parts), bool(o.get("link"))))
        elif isinstance(t, str) and t:
            out.append((t, bool(o.get("link"))))
        for k, v in o.items():
            if k != "text":
                walk(v)
    elif isinstance(o, list):
        for v in o:
            walk(v)


walk(res)
on = False
for t, link in out:
    if t == "Appian agent":
        on = True
    if on and t.startswith("TRADE & COUNTERPARTY"):
        break
    if on:
        print(("[LINK] " if link else "       ") + repr(t)[:300])
print("\nchat welcome:", [w for w in welcome])
heads = [t for t, _ in out if t in ("Appian", " Snowflake", " Databricks")]
print("pane headers in order:", heads)

if other:
    hits = []

    def search(o, p=""):
        if isinstance(o, dict):
            for k, v in o.items():
                search(v, p + "/" + k)
        elif isinstance(o, list):
            for i, v in enumerate(o):
                search(v, f"{p}[{i}]")
        elif isinstance(o, str) and other.lower() in o.lower():
            hits.append((p[-90:], o[:160]))

    search(res)
    print(f"\nplaces naming {other}: {len(hits)}")
    for p, v in hits:
        print("  ", p, "|", repr(v))
