#!/usr/bin/env python3
"""prompts/020 check 3: the standing cases before and after SO_caseDetail version 26.

  p20_standingCheck.py <before dir> <after dir> <facts file>

Each dir holds c<caseId>.json, one saved testInterface render per case. The
facts file is one line per case, as the throwaway read printed it:
  caseId|status|failReason|counterpartyId|notional|currency|assetClass|days|basis|count|totalUsd
separated by ";".

For every case it (1) recomputes the daily accrual and the expected penalty
from the value, the asset class's rate and the rule's days, formats them as
the prompt says, and compares them with what the render shows; and (2) lists
every run of text that differs between the two renders, in page order, so
each difference can be read and named.
"""
import difflib, json, sys

RATE = {"equity": 1.0, "etf": 0.5, "bond": 0.1, "fx_forward": 0.0}


def fmt(x):
    if x >= 999950:
        return "%.1fM" % (round(x / 1e6, 1))
    if x >= 999.5:
        return "%.1fK" % (round(x / 1e3, 1))
    return "%d" % round(x)


def texts(o, out, color=None):
    if isinstance(o, dict):
        if "text" in o and isinstance(o["text"], list):
            for t in o["text"]:
                if isinstance(t, str):
                    out.append((t, o.get("color")))
        if isinstance(o.get("caption"), str) and "image" not in o:
            pass
        for k, v in o.items():
            if k != "text":
                texts(v, out)
    elif isinstance(o, list):
        for v in o:
            texts(v, out)
    return out


def load(p):
    return json.load(open(p))


def main():
    bdir, adir, facts = sys.argv[1:4]
    rows = [r.split("|") for r in open(facts).read().strip().split(";")]
    bad = 0
    for r in rows:
        cid, status, reason, cp, notional, ccy, ac, days, basis, count, total = r
        notional, days = float(notional), float(days)
        rate = RATE[ac]
        daily = notional * rate / 10000
        exp = daily * days
        want_daily = "~%s %s / day" % (fmt(daily), ccy)
        want_exp = "~%s %s" % (fmt(exp), ccy)
        want_line = "at %.1f days late, this counterparty's average" % days
        a = load("%s/c%s.json" % (adir, cid))
        at = [t for t, c in texts(a["result"], [])]
        def after(label):
            return at[at.index(label) + 1] if label in at else None
        got_daily = after("Penalty accrual (CSDR)")
        got_exp = after("Expected penalty")
        i = at.index("Expected penalty") if "Expected penalty" in at else -1
        got_line = at[i + 2].lstrip("\n") if i >= 0 else None
        ok = (got_daily == want_daily and got_exp == want_exp and got_line == want_line)
        res = ""
        if status.startswith("Resolved"):
            pa = after("Penalties avoided (est.)")
            res = " | avoided %r" % pa
            ok = ok and pa == want_exp
        foot = [t for t in at if "past fails for this reason accrued about" in t]
        print("%s %-4s %-10s %-6s daily %r exp %r line %r%s | foot %s" % (
            "PASS" if ok else "FAIL", cid, ac, ccy, got_daily, got_exp, got_line, res, foot[0] if foot else None))
        if not ok:
            bad += 1
            print("     want daily %r exp %r line %r" % (want_daily, want_exp, want_line))
    print("figure checks failed:", bad)
    if len(sys.argv) > 4 and sys.argv[4] == "--diff":
        for r in rows:
            cid = r[0]
            try:
                b = load("%s/c%s.json" % (bdir, cid))
            except FileNotFoundError:
                continue
            a = load("%s/c%s.json" % (adir, cid))
            bt = texts(b["result"], [])
            at = texts(a["result"], [])
            sm = difflib.SequenceMatcher(a=bt, b=at, autojunk=False)
            print("==== case", cid)
            for op, i1, i2, j1, j2 in sm.get_opcodes():
                if op == "equal":
                    continue
                print("  %s  - %r" % (op, [x for x in bt[i1:i2]]))
                print("        + %r" % ([x for x in at[j1:j2]]))


if __name__ == "__main__":
    main()
