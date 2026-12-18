#!/usr/bin/env python3
"""prompts/024 check 3: the hand table of the 30-day on-time rows.

  python3 p24_hand_table.py <repo root>

Reads fixtures/past-cases.csv and .work/p24/usual-days-2026-12-17.txt (the FX
rates for one million, the equity rate in bp a day, and SO_usualDaysLate's days
for each counterparty and fail reason, as read from NY through validateExpression
on 2026-12-17, separated by ";"). Writes .work/p24/on-time-hand-table.tsv, one
row per on-time row of the last 30 days (closedDaysAgo filled, daysLate 0):
id, counterparty, reason, currency, notional, USD eq., days, avoided USD eq.,
and prints the count, the USD eq. value and the avoided total.
"""
import csv
import pathlib
import sys

root = pathlib.Path(sys.argv[1] if len(sys.argv) > 1 else ".")
fx, days = {}, {}
rate = None
for t in (root / ".work/p24/usual-days-2026-12-17.txt").read_text().strip().split(";"):
    k, v = t.split("=")
    if k.startswith("FX "):
        fx[k[3:]] = float(v) / 1e6
    elif k == "RATE":
        rate = float(v)
    else:
        days[tuple(k.split("|"))] = float(v.split("/")[0])
rows = list(csv.DictReader(open(root / "fixtures/past-cases.csv")))
on = [r for r in rows if r["closedDaysAgo"].strip() and r["daysLate"].strip() == "0"]
out, usd_total, avoided = [], 0.0, 0.0
for r in on:
    usd = float(r["notional"]) * fx[r["currency"]]
    d = days[(r["counterpartyId"], r["failReason"])]
    pen = usd * rate / 10000 * d
    usd_total += usd
    avoided += pen
    out.append((int(r["id"]), r["counterpartyId"], r["failReason"], r["currency"], r["notional"], f"{usd:.2f}", d, f"{pen:.2f}"))
with open(root / ".work/p24/on-time-hand-table.tsv", "w") as f:
    f.write("id\tcounterpartyId\tfailReason\tcurrency\tnotional\tusdEq\tusualDaysLate\tavoidedUsdEq\n")
    for o in sorted(out):
        f.write("\t".join(map(str, o)) + "\n")
print(f"rows {len(on)}  value {usd_total:,.2f} USD eq.  avoided {avoided:,.2f} USD eq.")
