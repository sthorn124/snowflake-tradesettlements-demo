#!/usr/bin/env python3
"""prompts/028 check 1 (and 3): list the Supervisor page's figures from two
saved renders, the page before (version 22 or a copy of it) and after (version
23), taken on one load, side by side, and say whether each pair is equal.

  p28_figures.py old.json new.json            the side-by-side table
  p28_figures.py --blocks old.json [new.json] the twelve hours from the old
        page's chart: each hour's two series, their sum, and the colour Part 3
        gives it; with new.json, the block the new page drew for that hour

The old page draws the runway as a column chart, the new one as twelve blocks;
the hour's value on the new page is the sum of the old chart's two series for
that hour, so the check compares the sum (to the 0.1M the block prints).
"""
import json
import sys


def load(p):
    j = json.load(open(p))
    if isinstance(j, list):
        j = json.loads(j[0]["text"])
    return j


def leaves(tree):
    """Text leaves in page order: (text, color, bg, size, styles), plus
    ('TOOLTIP', text) and ('CHART', categories, series) entries."""
    out = []

    def walk(o):
        if isinstance(o, dict):
            if "categories" in o and "series" in o and isinstance(o.get("series"), list):
                out.append(("CHART", o["categories"], [(s.get("label"), s.get("data")) for s in o["series"]]))
            t = o.get("text")
            if isinstance(t, list) and t and all(isinstance(x, str) for x in t):
                t = "".join(t)
            if isinstance(t, str) and t != "":
                out.append(("T", t, o.get("color"), o.get("backgroundColor"), o.get("textColor"), o.get("size"), o.get("styles")))
            for k, v in o.items():
                if k == "text":
                    continue
                if k == "tooltip" and isinstance(v, str) and v:
                    out.append(("TOOLTIP", v))
                walk(v)
        elif isinstance(o, list):
            for v in o:
                walk(v)
    walk(tree["result"])
    return out


def texts(L):
    return [x[1] for x in L if x[0] == "T" and x[1] != "▇"]


def section(T, start, end=None):
    """Texts from the first containing `start` up to (not incl.) one containing `end`."""
    i = next(k for k, t in enumerate(T) if start in t)
    j = len(T)
    if end:
        j = next((k for k in range(i + 1, len(T)) if end in T[k]), len(T))
    return T[i:j]


def tooltip_after(L, marker):
    """The first tooltip that follows the leaf containing marker (old tiles put
    the tooltip after the texts of the same field)."""
    seen = False
    for x in L:
        if x[0] == "T" and marker in x[1]:
            seen = True
        elif seen and x[0] == "TOOLTIP":
            return x[1]
    return None


def tooltip_before(L, marker):
    """The last tooltip before the leaf containing marker (a card's tooltip
    is listed before its contents)."""
    last = None
    for x in L:
        if x[0] == "TOOLTIP":
            last = x[1]
        elif x[0] == "T" and marker in x[1]:
            return last
    return None


def glyphs(L, start, end):
    """Colours of the glyph cells between two markers, as runs."""
    on = False
    out = []
    for x in L:
        if x[0] != "T":
            continue
        if start in x[1]:
            on = True
        elif on and end in x[1]:
            break
        if on and x[1] == "▇":
            out.append(x[2])
    return out


def money(s):
    s = s.strip()
    mult = 1
    if s.endswith("M"):
        mult, s = 1e6, s[:-1]
    elif s.endswith("K"):
        mult, s = 1e3, s[:-1]
    return float(s.replace(",", "")) * mult


def block_colour(u, r, redmax):
    t = u + r
    if t <= 0:
        return "#EEF1F5", "#B4BCC8"
    if r > u:
        return "#D9A441", "#3D2A00"
    s = t / redmax if redmax > 0 else 0
    if s <= 1 / 3:
        return "#F3C9C4", "#6E1A14"
    if s <= 2 / 3:
        return "#DE7D74", "#FFFFFF"
    return "#A8322A", "#FFFFFF"


def old_hours(Lold):
    chart = next(x for x in Lold if x[0] == "CHART" and len(x[1]) == 12)
    cats = chart[1]
    ser = dict(chart[2])
    u = ser["Predicted fail, unresolved"]
    r = ser["In remediation"]
    tot = [a + b for a, b in zip(u, r)]
    redmax = max([t for t, a, b in zip(tot, u, r) if t > 0 and not b > a] or [0])
    return [(c, a, b, a + b, *block_colour(a, b, redmax)) for c, a, b in zip(cats, u, r)]


def new_blocks(tree):
    """(hour, text, card style, text colour) for each block, from the tree:
    a column whose first field is the hour and whose second is a card."""
    out = []

    def walk(o):
        if isinstance(o, dict):
            cs = o.get("contents")
            if isinstance(cs, list) and len(cs) == 2 and isinstance(cs[0], dict) and isinstance(cs[1], dict) \
                    and "style" in cs[1] and "shape" in cs[1]:
                hl = [x for x in leaves({"result": cs[0]}) if x[0] == "T"]
                bl = [x for x in leaves({"result": cs[1]}) if x[0] == "T"]
                if hl and len(hl[0][1]) == 5 and hl[0][1][2] == ":" and bl:
                    out.append((hl[0][1], bl[0][1], cs[1].get("style"), bl[0][2], hl[0][6]))
            for v in o.values():
                walk(v)
        elif isinstance(o, list):
            for v in o:
                walk(v)
    walk(tree["result"])
    return out


def blocks_mode(argv):
    old = load(argv[0])
    hours = old_hours(leaves(old))
    nb = new_blocks(load(argv[1])) if len(argv) > 1 else None
    ok = True
    print("hour   unresolved  remediation   sum      expected block        | new block")
    for k, (c, u, r, t, bg, ink) in enumerate(hours):
        exp_txt = "·" if t <= 0 else f"{t:.1f}M"
        line = f"{c}  {u:10.4f}  {r:11.4f}  {t:8.4f}   {exp_txt:>6} {bg} {ink}"
        if nb:
            h, txt, style, col, sty = nb[k]
            same = (h == c and style == bg and col == ink and
                    (txt == "·" if t <= 0 else abs(money(txt) / 1e6 - round(t, 1)) < 0.051))
            ok &= same
            line += f"  | {h} {txt:>6} {style} {col}  {'EQUAL' if same else 'DIFFERS'}"
        print(line)
    if nb:
        first_bold = nb[0][4] and "STRONG" in nb[0][4]
        rest_plain = all(not (b[4] and "STRONG" in b[4]) for b in nb[1:])
        print("first hour bold:", first_bold, "· others plain:", rest_plain)
        print("ALL BLOCKS EQUAL" if ok and first_bold and rest_plain else "SOME BLOCK DIFFERS")


def table_mode(argv):
    old, new = load(argv[0]), load(argv[1])
    Lo, Ln = leaves(old), leaves(new)
    To, Tn = texts(Lo), texts(Ln)
    rows = []

    def row(name, a, b):
        rows.append((name, a, b, "EQUAL" if a == b else "DIFFERS"))

    def nxt(T, label, k):
        i = next(n for n, t in enumerate(T) if t == label)
        return T[i + 1:i + 1 + k]

    def prev(T, label, k):
        i = next(n for n, t in enumerate(T) if t == label)
        return T[i - k:i]

    # Tiles 1-4: old = label, value, [unit], sub; new = value, [unit], [tag], label, sub.
    o = nxt(To, "Predicted fails — open", 2); n_ = prev(Tn, "Predicted fails — open", 1) + nxt(Tn, "Predicted fails — open", 1)
    row("Predicted fails — open: value", o[0], n_[0]); row("Predicted fails — open: sub", o[1], n_[1])
    o = nxt(To, "Value at risk", 3); n_ = prev(Tn, "Value at risk", 2) + nxt(Tn, "Value at risk", 1)
    row("Value at risk: value", o[0] + o[1], n_[0] + n_[1]); row("Value at risk: sub", o[2], n_[2])
    o = nxt(To, "Inside critical window", 2); n_ = prev(Tn, "Inside critical window", 1) + nxt(Tn, "Inside critical window", 1)
    row("Inside critical window: value", o[0], n_[0]); row("Inside critical window: sub", o[1], n_[1])
    o = nxt(To, "Escalations awaiting action", 2)
    pn = prev(Tn, "Escalations awaiting action", 2)
    nval = pn[1] if pn[1] != "PAST SLA" else pn[0]
    row("Escalations: value", o[0], nval); row("Escalations: sub", o[1], nxt(Tn, "Escalations awaiting action", 1)[0])
    for lab, mark_old, mark_new in (("Predicted fails — open", "Predicted fails — open", "Predicted fails — open"),
                                    ("Value at risk", "Value at risk", "Value at risk"),
                                    ("Inside critical window", "Inside critical window", "Inside critical window"),
                                    ("Escalations awaiting action", "Escalations awaiting action", "Escalations awaiting action")):
        row(lab + ": tooltip", tooltip_after(Lo, mark_old), tooltip_after(Ln, mark_new))
    # Tile 5 -> straight-through card; tile 6 -> penalties card.
    st = nxt(To, "Straight-through · 30 days", 3)
    pct = next(t for t in Tn if t.isdigit() and Tn[Tn.index(t) + 1] == "%")
    row("Straight-through: value", st[0] + st[1].strip(), pct + "%")
    newline = next(t for t in Tn if t.endswith("cases closed with no analyst"))
    a_of_b_old = st[2].split(" resolved")[0]
    a_of_b_new = newline.split(" cases closed")[0]
    row("Straight-through: A of B", a_of_b_old, a_of_b_new)
    row("Straight-through: gate", st[2].split("gate at ")[1], next(t for t in Tn if "gate held at" in t).split("gate held at ")[1].split(" ")[0])
    row("Straight-through: tooltip", tooltip_after(Lo, "Straight-through · 30 days"), tooltip_after(Ln, "STRAIGHT-THROUGH · LAST"))
    pa = nxt(To, "Penalties avoided · 30 days", 3)
    pn2 = nxt(Tn, "PENALTIES AVOIDED · LAST 30 DAYS", 4)
    row("Penalties avoided: value", pa[0] + pa[1], pn2[0] + pn2[1])
    monthly_old = pa[2].split("of ~")[1].split(" a month")[0] if "of ~" in pa[2] else pa[2]
    monthly_new = pn2[3].split("of the ~")[1].split(" this book")[0] if "of the ~" in pn2[3] else pn2[3]
    row("Penalties avoided: monthly figure", monthly_old, monthly_new)
    tt_old = tooltip_after(Lo, "Penalties avoided · 30 days")
    row("Penalties avoided: tooltip", tt_old, tooltip_after(Ln, "PENALTIES AVOIDED"))
    n_old = tt_old.split("An estimate. ")[1].split(" case")[0]
    n_new = pn2[3].split(" · ")[-1].split(" case")[0]
    row("Penalties avoided: N cases (tooltip vs line)", n_old, n_new)
    # Weekly figures.
    wk_old = next(x for x in Lo if x[0] == "CHART" and len(x[1]) == 4)
    wk_old_vals = [str(v) for v in wk_old[2][0][1]]
    i = Tn.index("4 wks")
    wk_new = [Tn[i - 1], Tn[i + 2], Tn[i + 5], Tn[i + 8]]
    row("Weekly figures", " ".join(wk_old_vals), " ".join(wk_new))
    # Runway total and the old sentences vs the new tooltip.
    tot_old = next(t for t in To if t.endswith(" USD eq. settling in the next 12 hours"))
    tot_new = next(t for t in Tn if t.endswith(" USD eq.") and Tn[Tn.index(t) + 1] == " at risk, settling by hour")
    row("Runway: total", tot_old.split(" USD")[0], tot_new.split(" USD")[0])
    s1 = tot_old + next(t for t in To if t.startswith("  ·  ") and "outside them" in t or t.startswith("  —  the whole"))
    s2 = next(t for t in To if t.startswith("At-risk value only"))
    row("Runway: heading tooltip = old sentences", s1 + "\n" + s2, tooltip_after(Ln, "CUTOFF RUNWAY") if False else
        next(x[1] for x in Ln if x[0] == "TOOLTIP" and x[1].startswith(tot_old.split(" USD")[0] + " USD eq. settling")))
    outside_old = next(t for t in To if "outside them (" in t)
    outside_new = next(t for t in Tn if "outside the window:" in t)
    o_amt = outside_old.split("  ·  ")[1].split(" outside")[0]
    n_amt = outside_new.split("·     ")[1].split(" outside")[0]
    o_cnt = outside_old.split("(")[1].split(")")[0].replace(", ", " / ")
    n_cnt = outside_new.split("window: ")[1].replace(", ", " / ")
    row("Runway: outside amount", o_amt, n_amt)
    row("Runway: past cutoff / later", o_cnt, n_cnt)
    # Sections whose text must be unchanged.
    row("Exposure by desk grid + House line", section(To, "EXPOSURE BY DESK", "ASK ACROSS THE BOOK"),
        section(Tn, "EXPOSURE BY DESK", "ANALYST QUEUES"))
    row("Exposure by desk bars", glyphs(Lo, "EXPOSURE BY DESK", "House"), glyphs(Ln, "EXPOSURE BY DESK", "House"))
    row("Open fails by predicted reason", section(To, "OPEN FAILS BY PREDICTED REASON", "ANALYST QUEUES"),
        section(Tn, "OPEN FAILS BY PREDICTED REASON", "ESCALATIONS AWAITING SUPERVISOR"))
    row("Reason bars", glyphs(Lo, "OPEN FAILS BY PREDICTED REASON", "ANALYST QUEUES"),
        glyphs(Ln, "OPEN FAILS BY PREDICTED REASON", "ESCALATIONS AWAITING SUPERVISOR"))
    qo = section(To, "ANALYST QUEUES", "ESCALATIONS AWAITING SUPERVISOR")
    qn = section(Tn, "ANALYST QUEUES", "ASK ACROSS THE BOOK")
    row("Analyst queues rows", qo[2:-1], qn[2:])
    row("Analyst queues count", qo[-1], qn[1].split(" · ", 1)[1])
    row("Analyst queue bars", glyphs(Lo, "ANALYST QUEUES", "ESCALATIONS"), glyphs(Ln, "ANALYST QUEUES", "ASK ACROSS"))
    row("Escalations grid", section(To, "ESCALATIONS AWAITING SUPERVISOR"), section(Tn, "ESCALATIONS AWAITING SUPERVISOR"))
    row("Ask panel", section(To, "ASK ACROSS THE BOOK", "STRAIGHT-THROUGH RATE BY WEEK"),
        section(Tn, "ASK ACROSS THE BOOK", "OPEN FAILS BY PREDICTED REASON"))
    row("Page head", To[:4][:2], Tn[:4][:2])
    bad = 0
    for name, a, b, verdict in rows:
        if verdict != "EQUAL":
            bad += 1
        sa = a if isinstance(a, str) else " | ".join(map(str, a))
        sb = b if isinstance(b, str) else " | ".join(map(str, b))
        if isinstance(a, list) and verdict == "EQUAL":
            sa = f"[{len(a)} items, equal]"
            sb = sa
        print(f"{verdict:7} {name}\n        old: {sa[:300]}\n        new: {sb[:300]}")
    print(f"{len(rows)} rows, {bad} differ")
    print("old durationMs", old["diagnostics"]["durationMs"], "new durationMs", new["diagnostics"]["durationMs"])


if __name__ == "__main__":
    if sys.argv[1] == "--blocks":
        blocks_mode(sys.argv[2:])
    else:
        table_mode(sys.argv[1:])
