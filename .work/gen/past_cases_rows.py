"""Writes fixtures/past-cases.csv: the desk's closed cases from before the demo (prompts/022).

  python3 past_cases_rows.py <repo root>

Rows 36 to 243 (prompts/024; they replace the 25 rows of prompts/023) are the cases the desk
closed in the last four weeks: 208 of them, about what a desk this size closes in a month.
They carry closedDaysAgo, a whole number of days before today from 1 to 28, a desk, and no
dates, so they never fall out of a 30-day window. They feed the Supervisor page's 30-day
figures and nothing else: SO_pastCases ignores a row that has closedDaysAgo. They are built
by the fixed patterns in recent_rows() below, with no random number anywhere, so the file is
the same on every run.

Rows 1 to 35 are written out here by hand; nothing is random. Appian side only: these are the
desk's own closed cases, not rows of the Snowflake or Databricks baseline. daysLate is how many
days after the intended date we settled what we owed: the onward delivery, the cash or the
corrected instruction (0 = on the intended date). resolution is a disposition code from project.md's
canon. Instruments are baseline tickers with the names the repo records for them.
"""
import csv, sys, datetime

INSTR = {
    "BAYN GY": ("Bayer AG", "EUR"), "SAP GY": ("SAP SE", "EUR"), "SIE GY": ("Siemens AG", "EUR"),
    "RWE GY": ("RWE AG", "EUR"), "MBG GY": ("Mercedes-Benz Group AG", "EUR"),
    "IFX GY": ("Infineon Technologies AG", "EUR"), "ENGI FP": ("Engie SA", "EUR"),
    "HOLN SW": ("Holcim AG", "CHF"), "LGEN LN": ("Legal & General Group PLC", "GBP"),
    "SSE LN": ("SSE PLC", "GBP"), "BP LN": ("BP PLC", "GBP"), "NG LN": ("National Grid PLC", "GBP"),
    "BATS LN": ("British American Tobacco PLC", "GBP"), "AAPL US": ("Apple Inc", "USD"),
}
CP = {"CP0023": "Diamond Trust", "CP0027": "Horizon Securities", "CP0037": "Rosewood Trust"}
# prompts/024: counterparties of the 30-day rows. Ids and names as packet-spec.md and the
# build log record them; the session checks each against its record before inserting.
RECENT_CP = {"CP0002": "Atlas Securities", "CP0004": "Vanguard Prime", "CP0010": "Falcon Capital",
             "CP0012": "Summit Finance", "CP0015": "Sapphire Bank", "CP0016": "Titan Custody",
             "CP0019": "Silver Creek", "CP0022": "Citadel Prime", "CP0025": "Fortress Bank",
             "CP0026": "Gold Standard", "CP0028": "Ivory Tower", "CP0031": "Liberty Trust",
             "CP0033": "Neptune Finance", "CP0041": "Vertex Holdings", "CP0046": "Alpine Partners"}
CP.update(RECENT_CP)
AGENT = "SO Triage Agent"
FX = {"USD": 1.0, "EUR": 1.08, "GBP": 1.27, "CHF": 1.13}   # SO_fxToUsd's rates
BORROW, PARTIAL, FUNDED, FIXED, PENALTY = ("Settled - Borrow Executed", "Settled - Partial Release",
    "Settled - Funding Received", "Settled - Corrected", "Failed - Penalty Accrued")

# (counterparty, fail reason, direction, ticker, notional, opened, days open, resolution, days late, closed by, note)
ROWS = [
 # Diamond Trust, short deliveries on our purchases: 14
 ("CP0023","insufficient_securities","BUY","SAP GY",  9400000,"2026-01-14",1,BORROW,0,"Alex Analyst","Seller 40,000 short. Borrowed the short from stock loan and delivered to the client on time. Seller's balance arrived 7 days later."),
 ("CP0023","insufficient_securities","BUY","SIE GY", 12650000,"2026-02-03",1,BORROW,0,"Priya Nair","Seller short on a recall. Covered by a borrow, client delivered in full. Balance came in after 9 days."),
 ("CP0023","insufficient_securities","BUY","BAYN GY", 6200000,"2026-02-19",8,PARTIAL,7,"Tom Becker","Took the partial and waited for the balance. Onward delivery 7 days late."),
 ("CP0023","insufficient_securities","BUY","RWE GY",  4850000,"2026-03-05",1,BORROW,0,"Alex Analyst","Borrowed 60,000 to cover the onward delivery. Returned the loan when the seller delivered, 6 days on."),
 ("CP0023","insufficient_securities","BUY","MBG GY", 15300000,"2026-03-24",12,PENALTY,11,"Tom Becker","No cover arranged; seller said two days. Client delivery 11 days late and the client claimed."),
 ("CP0023","insufficient_securities","BUY","ENGI FP", 7750000,"2026-04-09",1,BORROW,0,"Priya Nair","Covered by a borrow. Client delivered on time."),
 ("CP0023","insufficient_securities","BUY","IFX GY",  3900000,"2026-04-28",7,PARTIAL,6,"Alex Analyst","Accepted the partial. Balance and our onward delivery 6 days late."),
 ("CP0023","insufficient_securities","BUY","SAP GY", 11200000,"2026-05-13",1,BORROW,0,"Alex Analyst","Borrowed the short. Delivered to the client on the intended date."),
 ("CP0023","insufficient_securities","BUY","BAYN GY", 8600000,"2026-06-02",1,BORROW,0,"Tom Becker","Covered by a borrow after the seller's reply. Seller's balance arrived 10 days later."),
 ("CP0023","insufficient_securities","BUY","SIE GY",  5400000,"2026-06-25",10,PARTIAL,9,"Priya Nair","Took the partial and chased the balance. Onward delivery 9 days late."),
 ("CP0023","insufficient_securities","BUY","RWE GY",  9900000,"2026-07-16",1,BORROW,0,"Alex Analyst","Borrowed 85,000. Client delivered in full and on time."),
 ("CP0023","insufficient_securities","BUY","MBG GY",  7100000,"2026-08-20",11,PARTIAL,10,"Tom Becker","Partial accepted. Balance and our onward delivery 10 days late."),
 ("CP0023","insufficient_securities","BUY","ENGI FP",13800000,"2026-09-29",1,BORROW,0,"Priya Nair","Covered by a borrow. Returned 8 days later when the seller delivered."),
 ("CP0023","insufficient_securities","BUY","SAP GY", 10500000,"2026-11-05",1,BORROW,0,"Alex Analyst","Borrowed the short from stock loan. Client delivered on time."),
 # Diamond Trust, other reasons: 4
 ("CP0023","funding_gap","SELL","IFX GY",  4300000,"2026-03-11",2,FUNDED,1,"Priya Nair","Chased the buyer's cash. Funded a day late."),
 ("CP0023","funding_gap","SELL","BAYN GY", 6900000,"2026-07-02",1,FUNDED,0,"Tom Becker","Cash arrived before cutoff after a chase."),
 ("CP0023","operational_error","BUY","SIE GY", 2800000,"2026-05-27",1,FIXED,0,"Alex Analyst","Wrong place of settlement on our instruction. Corrected and resubmitted."),
 ("CP0023","operational_error","SELL","RWE GY", 3500000,"2026-10-08",1,FIXED,0,"Priya Nair","Instruction amended, settled on the intended date."),
 # Horizon Securities, our funding on purchases: 8
 ("CP0027","funding_gap","BUY","BATS LN", 8200000,"2026-01-22",1,FUNDED,0,"Tom Becker","Treasury funded before cutoff."),
 ("CP0027","funding_gap","BUY","LGEN LN", 5600000,"2026-02-26",1,FUNDED,0,"Alex Analyst","Funding chase, cash in place the same day."),
 ("CP0027","funding_gap","BUY","SSE LN",  9700000,"2026-04-02",3,PENALTY,2,"Priya Nair","Confirmation came too late for the cutoff. Settled 2 days late."),
 ("CP0027","funding_gap","BUY","BP LN",   4100000,"2026-05-07",1,FUNDED,0,"Tom Becker","Treasury funded before cutoff."),
 ("CP0027","funding_gap","BUY","NG LN",   6300000,"2026-06-18",1,FUNDED,0,"Alex Analyst","Slow confirmation, funded with an hour to cutoff."),
 ("CP0027","funding_gap","BUY","BATS LN",12400000,"2026-08-06",4,PENALTY,3,"Priya Nair","Window gone before the confirmation arrived. Settled 3 days late."),
 ("CP0027","funding_gap","BUY","LGEN LN", 3700000,"2026-09-17",1,FUNDED,0,"Tom Becker","Funding chase, settled on the intended date."),
 ("CP0027","funding_gap","BUY","SSE LN",  7800000,"2026-11-12",1,FUNDED,0,"Alex Analyst","Treasury funded before cutoff."),
 # Rosewood Trust, instruction errors on our sales: 9
 ("CP0037","operational_error","SELL","IFX GY",  720000,"2026-01-08",1,FIXED,0,"Priya Nair","Corrected and resubmitted."),
 ("CP0037","operational_error","SELL","SAP GY", 1150000,"2026-02-12",1,FIXED,0,"Tom Becker","Settlement date fixed on the instruction."),
 ("CP0037","operational_error","SELL","RWE GY",  540000,"2026-03-19",1,FIXED,0,"Alex Analyst","Corrected and resubmitted."),
 ("CP0037","operational_error","SELL","SIE GY",  980000,"2026-04-23",1,FIXED,0,"Priya Nair","Quantity amended before cutoff."),
 ("CP0037","operational_error","SELL","IFX GY",  610000,"2026-06-04",1,FIXED,0,"Tom Becker","Corrected and resubmitted."),
 ("CP0037","operational_error","SELL","ENGI FP", 830000,"2026-07-09",1,FIXED,0,"Alex Analyst","Account number fixed on the instruction."),
 ("CP0037","operational_error","SELL","BAYN GY", 1340000,"2026-08-27",1,FIXED,0,"Priya Nair","Corrected and resubmitted."),
 ("CP0037","operational_error","SELL","MBG GY",  470000,"2026-10-01",1,FIXED,0,"Tom Becker","Counterparty account amended before cutoff."),
 ("CP0037","operational_error","SELL","IFX GY",  690000,"2026-11-19",1,FIXED,0,"Alex Analyst","Corrected and resubmitted."),
]

# prompts/024, the last four weeks. Per week, oldest first: (weeks ago, closed, released by the
# agent, closed on time by an analyst, closed late). The agent's share rises a little each week.
WEEKS = [(4, 50, 29, 14, 7), (3, 54, 33, 14, 7), (2, 51, 33, 12, 6), (1, 53, 37, 11, 5)]
TICKERS = ["SAP GY", "BATS LN", "AAPL US", "SIE GY", "LGEN LN", "MBG GY", "HOLN SW", "RWE GY",
           "BP LN", "ENGI FP", "NG LN", "BAYN GY", "SSE LN", "IFX GY"]
DESKS = ["EQ_FLOW", "ETF_MM", "EQ_FLOW", "CREDIT", "FI_TRADING", "EQ_FLOW", "FX_DESK", "ETF_MM", "EQ_FLOW",
         "CREDIT", "EQ_FLOW", "FI_TRADING", "ETF_MM", "FX_DESK", "EQ_FLOW", "CREDIT", "EQ_FLOW", "ETF_MM",
         "FI_TRADING", "FX_DESK", "EQ_FLOW", "ETF_MM", "CREDIT", "EQ_FLOW", "FI_TRADING", "FX_DESK"]
ANALYSTS = ["Alex Analyst", "Priya Nair", "Tom Becker"]
# routine fixes the agent may release: never a borrow, which a person approves
AGENT_KINDS = [("operational_error", "SELL", FIXED), ("funding_gap", "BUY", FUNDED),
               ("operational_error", "BUY", FIXED), ("funding_gap", "SELL", FUNDED)]
PERSON_KINDS = [("insufficient_securities", "SELL", BORROW), ("insufficient_securities", "BUY", BORROW),
                ("funding_gap", "BUY", FUNDED), ("insufficient_securities", "SELL", BORROW),
                ("operational_error", "SELL", FIXED)]
LATE_KINDS = [("insufficient_securities", "BUY", PARTIAL), ("funding_gap", "BUY", PENALTY),
              ("insufficient_securities", "SELL", PENALTY), ("funding_gap", "SELL", FUNDED),
              ("insufficient_securities", "BUY", PARTIAL)]
LATE_DAYS = [4, 2, 6, 1, 7, 3, 5, 2, 9, 1]
AGENT_SIZES = [270000, 480000, 370000, 850000, 580000, 1450000, 420000, 690000, 1050000, 1750000,
               320000, 520000, 1250000]
PERSON_SIZES = [1400000, 2600000, 1700000, 4300000, 2200000, 3200000, 1150000, 4900000, 2000000,
                2900000, 1550000]
NOTES = {
 ("A", "operational_error"): ["Place of settlement corrected and resubmitted without review.",
                              "Settlement date corrected and resubmitted without review.",
                              "Quantity corrected and resubmitted without review.",
                              "Counterparty account corrected and resubmitted without review."],
 ("A", "funding_gap", "BUY"): ["Treasury funding chase released without review. Cash in place before cutoff.",
                               "Treasury funding chase released without review. Settled on the intended date."],
 ("A", "funding_gap", "SELL"): ["Funding chase to the buyer released without review. Cash received before cutoff."],
 ("P", BORROW, "SELL"): ["Short for delivery. Borrowed from stock loan and delivered on the intended date.",
                         "Short after a late recall. Borrow arranged, delivered on time."],
 ("P", BORROW, "BUY"): ["Seller short. Onward delivery covered by a borrow.",
                        "Seller short on a recall. Borrowed the short and delivered to the client on time."],
 ("P", FUNDED): ["Slow confirmation. Treasury funded before cutoff."],
 ("P", FIXED): ["Instruction amended by hand and matched before cutoff."],
}

def recent_rows():
    """The 208 rows, oldest week first. Fixed strides stand in for variety; nothing is random."""
    cps_all = sorted(RECENT_CP)                       # 15
    cps_agent = [c for c in cps_all if c != "CP0031"]  # 14: no agent release on the highest-rate counterparty
    rows, g, na, np_, nl = [], 0, 0, 0, 0
    for weeks_ago, closed, by_agent, on_time, late in WEEKS:
        assert closed == by_agent + on_time + late
        kinds = ["A"] * by_agent + ["P"] * on_time + ["L"] * late
        order = [kinds[(k * 19) % closed] for k in range(closed)]   # 19 shares no factor with any week's count
        assert sorted(order) == sorted(kinds)
        for k, kind in enumerate(order):
            ago = 7 * (weeks_ago - 1) + 1 + (k % 7)
            ticker = TICKERS[(g * 5) % 14]
            desk = DESKS[g % 26]
            if kind == "A":
                reason, direction, res = AGENT_KINDS[na % 4]
                cp = cps_agent[(g * 3) % 14]
                notional, late_days, by = AGENT_SIZES[na % 13], 0, AGENT
                notes = NOTES[("A", reason)] if reason == "operational_error" else NOTES[("A", reason, direction)]
                note = notes[(na // 4) % len(notes)]
                na += 1
            elif kind == "P":
                reason, direction, res = PERSON_KINDS[np_ % 5]
                cp = cps_all[(g * 7) % 15]
                notional, late_days, by = PERSON_SIZES[np_ % 11], 0, ANALYSTS[np_ % 3]
                notes = NOTES[("P", res, direction)] if res == BORROW else NOTES[("P", res)]
                note = notes[(np_ // 5) % len(notes)]
                np_ += 1
            else:
                reason, direction, res = LATE_KINDS[nl % 5]
                cp = cps_all[(g * 7) % 15]
                notional, late_days, by = PERSON_SIZES[(nl + 4) % 11], LATE_DAYS[nl % 10], ANALYSTS[(nl + 1) % 3]
                if res == FUNDED:
                    late_days = 1
                    note = "Buyer's cash arrived a day late."
                elif res == PARTIAL:
                    note = "Took the partial and waited for the balance. Onward delivery %d day%s late." % (late_days, "" if late_days == 1 else "s")
                elif reason == "funding_gap":
                    note = "Confirmation came after the cutoff. Settled %d day%s late." % (late_days, "" if late_days == 1 else "s")
                else:
                    note = "No lender had the line. Delivered %d day%s late." % (late_days, "" if late_days == 1 else "s")
                nl += 1
            rows.append((cp, reason, direction, ticker, notional, ago, res, late_days, by, note, desk))
            g += 1
    return rows

def main(root):
    out = []
    for i, r in enumerate(ROWS, 1):
        cp, reason, direction, ticker, notional, opened, days_open, res, late, by, note = r
        name, ccy = INSTR[ticker]
        o = datetime.date.fromisoformat(opened)
        assert o.weekday() < 5, (i, opened)
        c = o + datetime.timedelta(days=days_open)
        while c.weekday() >= 5:
            c += datetime.timedelta(days=1)
        out.append([i, cp, CP[cp], reason, direction, ticker, name, notional, ccy, o.isoformat(), c.isoformat(), res, late, by, note, "", ""])
    for j, r in enumerate(recent_rows(), len(ROWS) + 1):
        cp, reason, direction, ticker, notional, ago, res, late, by, note, desk = r
        name, ccy = INSTR[ticker]
        assert cp not in ("CP0023", "CP0027", "CP0037") and 1 <= ago <= 28, (j, cp, ago)
        assert not (by == AGENT and (res == BORROW or late != 0)), (j, "the agent releases no borrow and nothing late")
        out.append([j, cp, CP[cp], reason, direction, ticker, name, notional, ccy, "", "", res, late, by, note, ago, desk])
    with open(root + "/fixtures/past-cases.csv", "w", newline="", encoding="utf-8") as f:
        w = csv.writer(f)
        w.writerow(["id","counterpartyId","counterpartyName","failReason","direction","ticker","instrumentName","notional","currency","openedOn","closedOn","resolution","daysLate","closedBy","note","closedDaysAgo","desk"])
        w.writerows(out)
    # the figures prompts/022 states
    def grp(cp, reason):
        rows = [x for x in out if x[1] == cp and x[3] == reason]
        by = {}
        for x in rows:
            by.setdefault(x[11], []).append(x[12])
        return len(rows), {k: (len(v), round(sum(v) / len(v), 1)) for k, v in by.items()}
    for cp, reason in (("CP0023","insufficient_securities"),("CP0027","funding_gap"),("CP0037","operational_error"),("CP0023","funding_gap")):
        print(cp, reason, grp(cp, reason))
    print("rows", len(out))
    # the 30-day rows (prompts/024)
    rec = [x for x in out if x[15] != ""]
    ontime = [x for x in rec if x[12] == 0]
    agent = [x for x in rec if x[13] == AGENT]
    usd = sum(x[7] * FX[x[8]] for x in ontime)
    print("recent", len(rec), "| by the agent", len(agent), "| on time", len(ontime), "| late", len(rec) - len(ontime))
    print("on-time value USD eq.", round(usd), "| at 1 bp a day:", round(usd / 10000, 2), "a day")
    for w in (4, 3, 2, 1):
        wk = [x for x in rec if 7 * (w - 1) < x[15] <= 7 * w]
        print("  weeks ago", w, "closed", len(wk), "by the agent", sum(1 for x in wk if x[13] == AGENT),
              "=", round(100 * sum(1 for x in wk if x[13] == AGENT) / len(wk)), "%")
    for d in sorted(set(x[16] for x in rec)):
        dk = [x for x in rec if x[16] == d]
        print("  desk", d, "closed", len(dk), "by the agent", sum(1 for x in dk if x[13] == AGENT),
              "=", round(100 * sum(1 for x in dk if x[13] == AGENT) / len(dk)), "%")
    print("recent ids", sum(x[0] for x in rec), "notional", sum(x[7] for x in rec), "daysLate", sum(x[12] for x in rec),
          "daysAgo", sum(x[15] for x in rec), "note length", sum(len(x[14]) for x in rec))

if __name__ == "__main__":
    main(sys.argv[1])
