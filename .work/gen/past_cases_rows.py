"""Writes fixtures/past-cases.csv: the desk's closed cases from before the demo (prompts/022).

  python3 past_cases_rows.py <repo root>

Rows 36 to 60 (prompts/023) are the cases the desk closed in the last 30 days. They carry
closedDaysAgo, a whole number of days before today, and no dates, so they never fall out of a
30-day window. Their counterparties are on no standing or demo case, and no counterparty, fail
reason and side occurs three times among them, so no case screen ever lists them.

Every row is written out here by hand; nothing is random. Appian side only: these are the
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
# prompts/023: counterparties of the 30-day rows, ids and names as packet-spec.md records them
CP.update({"CP0002": "Atlas Securities", "CP0010": "Falcon Capital", "CP0016": "Titan Custody",
           "CP0019": "Silver Creek", "CP0022": "Citadel Prime", "CP0026": "Gold Standard",
           "CP0028": "Ivory Tower", "CP0033": "Neptune Finance", "CP0046": "Alpine Partners"})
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

# prompts/023, the last 30 days:
# (counterparty, fail reason, direction, ticker, notional, closed days ago, resolution, days late, closed by, note)
RECENT = [
 ("CP0002","insufficient_securities","SELL","SAP GY", 14200000, 1,BORROW,0,"Alex Analyst","Short 30,000 for delivery. Borrowed from stock loan and delivered on the intended date."),
 ("CP0010","funding_gap","BUY","BATS LN",  9600000, 2,FUNDED,0,AGENT,"Treasury funding chase released without review. Cash in place before cutoff."),
 ("CP0033","operational_error","SELL","AAPL US", 11800000, 2,FIXED,0,AGENT,"Place of settlement corrected and resubmitted without review."),
 ("CP0016","insufficient_securities","BUY","SIE GY", 16500000, 3,BORROW,0,"Priya Nair","Seller short on a recall. Covered our onward delivery with a borrow."),
 ("CP0022","funding_gap","SELL","LGEN LN",  7400000, 4,FUNDED,0,"Tom Becker","Chased the buyer's cash. Funded before cutoff."),
 ("CP0028","operational_error","BUY","MBG GY",  8900000, 5,FIXED,0,AGENT,"Settlement date corrected and resubmitted without review."),
 ("CP0022","insufficient_securities","BUY","RWE GY",  8400000, 6,PARTIAL,4,"Tom Becker","Took the partial and waited for the balance. Onward delivery 4 days late."),
 ("CP0046","funding_gap","BUY","HOLN SW", 10300000, 7,FUNDED,0,"Alex Analyst","Slow confirmation. Treasury funded with two hours to cutoff."),
 ("CP0019","insufficient_securities","SELL","RWE GY",  6700000, 8,BORROW,0,"Tom Becker","Short for delivery after a late recall. Borrowed and delivered on time."),
 ("CP0026","operational_error","SELL","BP LN", 12100000, 9,FIXED,0,"Priya Nair","Counterparty account amended before cutoff."),
 ("CP0002","funding_gap","BUY","ENGI FP", 13400000,10,FUNDED,0,AGENT,"Treasury funding chase released without review. Settled on the intended date."),
 ("CP0010","operational_error","BUY","NG LN",  5200000,11,FIXED,0,AGENT,"Quantity corrected and resubmitted without review."),
 ("CP0046","funding_gap","BUY","SSE LN",  5900000,12,PENALTY,2,"Priya Nair","Confirmation came after the cutoff. Settled 2 days late."),
 ("CP0033","insufficient_securities","BUY","BAYN GY",  9800000,14,BORROW,0,"Alex Analyst","Seller 45,000 short. Borrowed the short and delivered to the client on time."),
 ("CP0016","funding_gap","SELL","SSE LN",  8100000,15,FUNDED,0,"Priya Nair","Buyer's cash chased and received before cutoff."),
 ("CP0022","operational_error","SELL","IFX GY",  4600000,16,FIXED,0,AGENT,"Corrected and resubmitted without review."),
 ("CP0028","insufficient_securities","SELL","SAP GY", 17900000,17,BORROW,0,"Tom Becker","Short 60,000. Borrow arranged the same morning, delivered on time."),
 ("CP0046","operational_error","BUY","AAPL US", 14600000,18,FIXED,0,"Alex Analyst","Trade date mismatch on our instruction. Amended and matched before cutoff."),
 ("CP0019","insufficient_securities","SELL","SIE GY", 10600000,19,PENALTY,6,"Alex Analyst","No lender had the line. Delivered 6 days late."),
 ("CP0019","funding_gap","BUY","BATS LN",  6200000,21,FUNDED,0,AGENT,"Treasury funding chase released without review. Cash in place before cutoff."),
 ("CP0026","insufficient_securities","BUY","MBG GY", 11300000,22,BORROW,0,"Priya Nair","Seller short. Onward delivery covered by a borrow, returned 5 days later."),
 ("CP0002","operational_error","SELL","HOLN SW",  7800000,24,FIXED,0,"Tom Becker","Wrong place of settlement. Corrected and resubmitted."),
 ("CP0010","insufficient_securities","SELL","ENGI FP", 12700000,25,BORROW,0,"Alex Analyst","Short for delivery. Borrowed from stock loan, delivered on the intended date."),
 ("CP0026","funding_gap","SELL","BP LN",  7300000,26,FUNDED,1,"Tom Becker","Buyer's cash arrived a day late."),
 ("CP0033","funding_gap","BUY","LGEN LN",  9100000,28,FUNDED,0,"Priya Nair","Funding chase, cash in place the same day."),
]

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
        out.append([i, cp, CP[cp], reason, direction, ticker, name, notional, ccy, o.isoformat(), c.isoformat(), res, late, by, note, ""])
    seen = {}
    for j, r in enumerate(RECENT, len(ROWS) + 1):
        cp, reason, direction, ticker, notional, ago, res, late, by, note = r
        name, ccy = INSTR[ticker]
        assert cp not in ("CP0023", "CP0027", "CP0037") and 1 <= ago <= 29, (j, cp, ago)
        assert not (by == AGENT and res == BORROW), (j, "a borrow is never released without a person")
        seen[(cp, reason, direction)] = seen.get((cp, reason, direction), 0) + 1
        assert seen[(cp, reason, direction)] < 3, (j, cp, reason, direction)
        out.append([j, cp, CP[cp], reason, direction, ticker, name, notional, ccy, "", "", res, late, by, note, ago])
    with open(root + "/fixtures/past-cases.csv", "w", newline="", encoding="utf-8") as f:
        w = csv.writer(f)
        w.writerow(["id","counterpartyId","counterpartyName","failReason","direction","ticker","instrumentName","notional","currency","openedOn","closedOn","resolution","daysLate","closedBy","note","closedDaysAgo"])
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
    # the 30-day rows (prompts/023)
    rec = [x for x in out if x[15] != ""]
    ontime = [x for x in rec if x[12] == 0]
    usd = sum(x[7] * FX[x[8]] for x in ontime)
    print("recent", len(rec), "on time", len(ontime), "by the agent", sum(1 for x in rec if x[13] == AGENT),
          "| on-time value USD eq.", round(usd), "| at 1 bp a day:", round(usd / 10000, 2), "a day")
    print("recent ids", sum(x[0] for x in rec), "notional", sum(x[7] for x in rec), "daysLate", sum(x[12] for x in rec),
          "daysAgo", sum(x[15] for x in rec), "note length", sum(len(x[14]) for x in rec))

if __name__ == "__main__":
    main(sys.argv[1])
