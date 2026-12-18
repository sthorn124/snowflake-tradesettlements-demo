#!/usr/bin/env python3
"""prompts/022 Part 5: read each standing case's penalty figures from saved renders.

usage: p22_penaltyRead.py <caseId>=<render.json> ...

For each render prints the case id, the value under "Penalty accrual (CSDR)",
the value under "Expected penalty", and the foot line that names the
counterparty's past fails, and compares the first two with the figures the
prompts/020 close-out recorded (EXPECTED below, copied from BUILD_LOG.md,
2026-12-17, prompts/020 check 3).
"""
import json
import sys

EXPECTED = {
    36: ("~1.2K", "~8.3K", "EUR"), 37: ("~825", "~6.3K", "GBP"), 38: ("~117", "~923", "GBP"),
    39: ("~490", "~3.2K", "CHF"), 40: ("~511", "~3.3K", "EUR"), 41: ("~120", "~922", "JPY"),
    42: ("~111", "~762", "JPY"), 43: ("~761", "~5.2K", "GBP"), 44: ("~161", "~1.2K", "GBP"),
    45: ("~130", "~1.0K", "USD"), 46: ("~512", "~3.6K", "GBP"), 47: ("~246", "~1.8K", "CHF"),
    48: ("~196", "~1.4K", "GBP"), 49: ("~488", "~3.3K", "EUR"), 50: ("~272", "~1.9K", "EUR"),
    51: ("~402", "~3.8K", "JPY"), 52: ("~375", "~3.8K", "USD"),
}


def leaves(o, acc):
    if isinstance(o, dict):
        t = o.get("text")
        if isinstance(t, list):
            s = "".join(x for x in t if isinstance(x, str))
            if s:
                acc.append(s)
        elif isinstance(t, str) and t:
            acc.append(t)
        for k, v in o.items():
            if k != "text":
                leaves(v, acc)
    elif isinstance(o, list):
        for v in o:
            leaves(v, acc)
    return acc


def after(ls, label):
    for i, s in enumerate(ls):
        if s.strip() == label:
            for nxt in ls[i + 1:i + 4]:
                if nxt.strip():
                    return nxt.strip()
    return None


ok = 0
for arg in sys.argv[1:]:
    cid, path = arg.split("=", 1)
    cid = int(cid)
    j = json.load(open(path))
    err = j["diagnostics"].get("error")
    ls = leaves(j["result"], [])
    daily = after(ls, "Penalty accrual (CSDR)")
    exp = after(ls, "Expected penalty")
    foot = next((s for s in ls if "past fails for this reason accrued" in s), None)
    want = EXPECTED.get(cid)
    got = (daily, exp)
    same = want is not None and daily is not None and exp is not None and \
        daily.startswith(want[0]) and exp.startswith(want[1]) and want[2] in (daily + exp)
    ok += same
    print(f"{cid}: err={err} daily={daily!r} expected={exp!r} {'EQUAL' if same else 'DIFF ' + repr(want)}")
    if foot:
        print(f"     foot: {foot}")
print(f"{ok} of {len(sys.argv) - 1} equal to the prompts/020 record")
