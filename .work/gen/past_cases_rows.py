"""Writes fixtures/past-cases.csv: the desk's closed cases from before the demo (prompts/022).

  python3 past_cases_rows.py <repo root>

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
        out.append([i, cp, CP[cp], reason, direction, ticker, name, notional, ccy, o.isoformat(), c.isoformat(), res, late, by, note])
    with open(root + "/fixtures/past-cases.csv", "w", newline="", encoding="utf-8") as f:
        w = csv.writer(f)
        w.writerow(["id","counterpartyId","counterpartyName","failReason","direction","ticker","instrumentName","notional","currency","openedOn","closedOn","resolution","daysLate","closedBy","note"])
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

if __name__ == "__main__":
    main(sys.argv[1])
