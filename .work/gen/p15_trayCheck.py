#!/usr/bin/env python3
"""prompts/015 checks on a saved SO_caseDetail testInterface render.

usage: p15_trayCheck.py <render.json> <SNOWFLAKE|DATABRICKS|BOTH>

Prints: diagnostics; each agent chat field the render holds (agent UUID, title,
placeholder, session picker, height, the context input, the welcome message);
the text leaves from "Sources for the latest answer" to the rail; whether the
rail still holds the Ask card; and, in SNOWFLAKE or DATABRICKS mode, every
place the other platform is named anywhere in the render (words, icon names,
bar colours, logo captions).
"""
import json
import re
import sys

AGENTS = {
    "45136da2-b5cc-4d46-9ca4-011899849ad9": "SO_AskAgentSnowflake",
    "be5142b0-da31-4e46-a242-d707d320d0e3": "SO_AskAgentDatabricks",
    "23fc8111-f54c-493b-9641-c112a0c945d6": "SO_AskAgentBoth",
}

path, mode = sys.argv[1], sys.argv[2].upper()
j = json.load(open(path))
if isinstance(j, list):
    j = json.loads(j[0]["text"])
print("diagnostics:", j.get("diagnostics"))
res = j["result"]

chats = []
leaves = []


def walk(o):
    if isinstance(o, dict):
        if "agentUuid" in o and "welcomeMessage" in o:
            chats.append(o)
        t = o.get("text")
        if isinstance(t, list) and all(isinstance(x, str) for x in t):
            t = "".join(t)
        if isinstance(t, str) and t:
            bits = [o.get(k) for k in ("color", "backgroundColor", "textColor", "size", "styles") if o.get(k) not in (None, "", [])]
            leaves.append((t, bits))
        for k, v in o.items():
            if k == "text" and isinstance(v, (str, list)) and all(isinstance(x, str) for x in ([v] if isinstance(v, str) else v)):
                continue
            walk(v)
    elif isinstance(o, list):
        for v in o:
            walk(v)


walk(res)
print(f"chat fields in render: {len(chats)}")
for c in chats:
    ctx = c.get("context", {}).get("inputs", {}).get("context", "")
    try:
        ctx = json.loads(ctx).get("#v", ctx)
    except Exception:
        pass
    print("  agent:", c["agentUuid"], AGENTS.get(c["agentUuid"], "?"))
    print("  title:", repr(c.get("title")), "| placeholder:", repr(c.get("placeholder")),
          "| sessionPicker:", c.get("showSessionPicker"), "| height:", c.get("height"),
          "| shape:", c.get("shape"), "| border:", c.get("showBorder"))
    print("  context:", ctx)
    print("  welcome:", repr(c.get("welcomeMessage")))

on = False
print("tray leaves:")
for t, bits in leaves:
    if "Sources for the latest answer" in t:
        on = True
    if on and t.strip().upper() in ("TIMING", "TRADE & COUNTERPARTY", "TRADE AND COUNTERPARTY"):
        break
    if on:
        print("  ", repr(t), bits)
print("rail holds the Ask card:", any("ASK ABOUT THIS CASE" in t for t, _ in leaves))
print("rail headings:", [t for t, _ in leaves if t.strip().upper() in ("TIMING", "ACTIVITY", "ASK ABOUT THIS CASE")])

if mode in ("SNOWFLAKE", "DATABRICKS"):
    other = ["databricks", "genie", "cubes", "#ff3621", "be5142b0", "23fc8111"] if mode == "SNOWFLAKE" \
        else ["snowflake", "cortex", "snowflake-o", "#29b5e8", "45136da2", "23fc8111"]
    s = json.dumps(res).lower()
    hits = {w: [m.start() for m in re.finditer(re.escape(w), s)] for w in other}
    print("other platform named:", {w: len(v) for w, v in hits.items()})
    for w, pos in hits.items():
        for p in pos[:3]:
            print(f"   {w} @ {p}: ...{s[max(0, p - 120):p + 60]}...")
