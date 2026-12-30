#!/usr/bin/env python3
"""prompts/043: writes one recorded browser step from p43_record.js.tpl.

usage: p43_rec.py <step> <out.js>      steps are listed in STEPS below
       p43_rec.py dump <out.js>        writes a snippet that returns everything recorded so far
       p43_rec.py md <raw.json> <title> writes the markdown table of a raw dump to stdout
"""
import json, sys, pathlib

HERE = pathlib.Path(__file__).parent
MAIN = "TRD9DEMO01"

def click(expr):
    return "await %s.click();" % expr

STEPS = {
    # a: from the watchlist, open the main case
    "a": dict(action=click("page.getByRole('link', { name: '%s', exact: true }).first()" % MAIN),
              milestones="[['What happened is drawn', page.getByText('What happened', { exact: true }).first()], ['Trade details is drawn', page.getByText('Trade details', { exact: true }).first()]]"),
    # Part 2: the same on standing case SO-36
    "a36": dict(action=click("page.getByRole('link', { name: 'TRD026800', exact: true }).first()"),
              milestones="[['What happened is drawn', page.getByText('What happened', { exact: true }).first()], ['Trade details is drawn', page.getByText('Trade details', { exact: true }).first()]]"),
    # back to the watchlist (not a recorded step of the prompt; timed all the same)
    "wl": dict(action=click("page.getByRole('link', { name: 'Watchlist', exact: true }).first()"),
               milestones="[['the queue is drawn', page.getByRole('link', { name: '%s', exact: true }).first()]]" % MAIN),
    # b: open Add Comment, then close it
    "b_open": dict(action="const opt = page.getByRole('option', { name: /^Add Comment/ }).first(); if (!(await opt.isVisible().catch(() => false))) { await page.getByRole('button', { name: 'More actions' }).first().click(); await opt.waitFor({ state: 'visible' }); await page.waitForTimeout(400); } await opt.click();",
                   milestones="[['the dialog frame is there', page.getByRole('dialog').first()], ['the form is drawn', page.getByRole('dialog').getByRole('button', { name: 'Add Comment', exact: true }).first()]]"),
    "b_close": dict(action=click("page.getByRole('dialog').getByRole('button', { name: 'Close modal' }).first()"),
                    milestones="[['the dialog is gone', page.getByRole('dialog').first(), 'hidden']]"),
    # c: press Approve Plan, until the dialog is drawn
    "c_open": dict(action=click("page.getByRole('button', { name: /^Approve Plan/ }).first()"),
                   milestones="[['the dialog frame is there', page.getByRole('dialog').first()], ['Approve and send both is drawn', page.getByRole('button', { name: 'Approve and send both' }).first()]]"),
    "c_close": dict(action=click("page.getByRole('dialog').getByRole('button', { name: 'Close modal' }).first()"),
                    milestones="[['the dialog is gone', page.getByRole('dialog').first(), 'hidden']]"),
    # d: 80,000 and a reason, then approve
    "d_qty": dict(action="const f = page.getByRole('dialog').getByLabel('Shares to borrow').first(); await f.fill('80000'); await f.press('Tab');",
                  milestones="[['Why you changed it is drawn', page.getByRole('dialog').getByLabel('Why you changed it').first()]]"),
    "d_reason": dict(action="const f = page.getByRole('dialog').getByLabel('Why you changed it').first(); await f.fill('We already hold 20,000 in inventory'); await f.press('Tab');",
                     milestones="[]"),
    "d_submit": dict(action=click("page.getByRole('dialog').getByRole('button', { name: 'Approve and send both' }).first()"),
                     milestones="[['the dialog is gone', page.getByRole('dialog').first(), 'hidden'], ['the page reads Waiting for Stock Loan Desk', page.getByText('Waiting for Stock Loan Desk to confirm the borrow').first()]]"),
    # e: leave the page alone for 75 seconds
    "e": dict(action="", milestones="[]", holdMs=75000, maxMs=20000,
              watch=["Waiting for Stock Loan Desk to confirm the borrow", "Closing the case", "the case closed itself", "CONFIRMED"]),
}

def main():
    if sys.argv[1] == "dump":
        pathlib.Path(sys.argv[2]).write_text("async (page) => { const r = page.__rec || []; await page.evaluate((x) => { window.__dump = x; }, r); return r.length; }\n")
        return
    if sys.argv[1] == "reset":
        pathlib.Path(sys.argv[2]).write_text("async (page) => { page.__rec = []; return 0; }\n")
        return
    if sys.argv[1] == "md":
        md(json.loads(pathlib.Path(sys.argv[2]).read_text()), sys.argv[3])
        return
    name, out = sys.argv[1], sys.argv[2]
    label = sys.argv[3] if len(sys.argv) > 3 else name
    s = STEPS[name]
    cfg = {"name": label, "quietMs": 2000, "maxMs": s.get("maxMs", 60000), "holdMs": s.get("holdMs", 0), "watch": s.get("watch", [])}
    t = (HERE / "p43_record.js.tpl").read_text()
    t = t.replace("__CFG__", json.dumps(cfg)).replace("__ACTION__", s["action"]).replace("__MILESTONES__", s["milestones"])
    pathlib.Path(out).write_text(t)

def md(raw, title):
    print("### %s\n" % title)
    for st in raw:
        print("**%s**\n" % st["step"])
        for label, t in st["marks"]:
            print("- %s: %.2f s after the click" % (label, t))
        if st.get("settled"):
            print("- the page stopped changing %.2f s after the click (last request activity %.2f s)" % (st["settled"]["lastMut"], st["settled"]["lastNet"]))
        else:
            print("- the page did not go quiet inside the wait")
        for k, v in (st.get("watch") or {}).items():
            print("- first read \"%s\": %.1f s" % (k, v))
        print()
        print("| # | Request | Kind | Status | Start (s) | Server wait (s) | Duration (s) | Sent (bytes) | Response (bytes) |")
        print("|---|---|---|---|---|---|---|---|---|")
        for i, r in enumerate(st["reqs"], 1):
            f = lambda v, p="%.2f": "" if v is None else p % v
            print("| %d | %s %s | %s | %s | %s | %s | %s | %s | %s |" % (i, r["m"], r["p"], r["ty"], r["st"] if r["st"] is not None else ("failed" if r["failed"] else ""), f(r["at"]), f(r["wait"]), f(r["dur"]), f(r["up"], "%d"), ("(cached)" if (r["down"] is not None and r["down"] < 0) else f(r["down"], "%d"))))
        print()

if __name__ == "__main__":
    main()
