# Phase 12, session 13: what a fail costs, and the fix confirmed

From the CTO's notes of 2026-12-14: the demo "did nothing to further the story of what am I doing to actually save the org a lot of money", and the fix should "execute and resolve the problem plausibly". Scott's go, 2026-12-17: real penalty rates, the money at three sizes (this trade, this seller's record, the book's year), and a reply from stock loan that arrives the way one would. Scott does nothing before it. No agent change, no script, no Designer step.

No mockup, by the ruling of 2026-12-07: every change is an addition to a built screen.

## Part 1: the rules behind the money

1. **The rate follows the asset class.** Basis points a day: equity 1.0 (the present constant), ETF 0.5, bond 0.1, FX forward none. Bonds take the lowest published rate because this data does not tell a government bond from a corporate one. `SO_penaltyAccrual` takes the asset class and, optionally, a number of days, and returns the total for those days as well. With no asset class it answers as today. Amounts under 1,000 print as whole numbers.
2. **`SO_usualDaysLate`, from a counterparty and a fail reason,** read live from settlement history through `SO_dataRef`:
   - the average days late of that counterparty's failed settlements for that reason, and how many there were;
   - what those fails accrued in penalties: each one's value, at its asset class's rate, for its days late, summed in USD eq.;
   - where the counterparty has fewer than five such fails, the average for that reason across every counterparty, no total, and it says which it returned.
3. **`SO_failsCostPerYear`:** the same sum over every failed settlement in the history, divided by the years the history spans. Try it as one grouped query (value summed by days late, currency and asset class, multiplied afterwards). If it adds more than a second to the Supervisor page, do not ship it there: report the figure and the timings instead.

## Part 2: the case screen (`SO_caseDetail`, `SO_planForCase`, `SO_firstOnwardDelivery`)

1. **The "Exposure if fail" card, second column.** "Five-day fail cost" becomes:
   - label "Expected penalty";
   - the daily accrual times the usual days, in the daily figure's colour: "~15.2K EUR" on the main case;
   - under it, small: "at 8.1 days late, this counterparty's average", or "at N days late, the book's average for this reason";
   - a tooltip: "Daily accrual times the days this counterparty's fails for this reason have run late, read live from <platform>'s settlement history. An estimate; funding cost is not included."
   - With no average: "—" and no line under it.
2. **One line across the foot of that card,** when the counterparty has its own total: "Diamond Trust's 87 past fails for this reason accrued about <total> USD eq. in penalties."
3. **The plan, on a case `SO_planForCase` returns a plan for.** Under the plan's two lines, the label "What it protects" in the style of "The plan", then:
   - "Our delivery to Vertex Holdings on 18 Dec 2026: 340,000 shares, 18.8M EUR."
   - "If it fails with this trade, the penalty is ours: about 15.2K EUR at Diamond Trust's usual 8.1 days late."

   The client, date, quantity and value are the first onward delivery's: `SO_firstOnwardDelivery` also returns that day's value, currency and counterparty. With more than one client that day, "our clients". The penalty is the accrual on the onward delivery's value over the usual days. With the book's average the line ends "at the book's usual N days late for this fail reason." The words come from `SO_planForCase`; the approval form does not show them.
4. **The Resolution card, on a resolved case.** After "Against cutoff": label "Penalties avoided (est.)", the case's expected penalty, and in the muted style "at 8.1 days late, this counterparty's average". Left out when there is no figure.
5. **Two riders owed to this screen (`TODO.md`).** The lag's minutes are rounded, not floored: 1.15h reads "1h 09m" and 1.2h reads "1h 12m". On a resolved case the lag is in plain ink, whatever the clock says.
6. **The Appian logo.** Scott uploaded it on 2026-12-17 (his word; nobody has read it yet). Find the document, and the constant if one was made with it. Show it before "Appian agent" on the agent card, through a constant, with the words kept. If no such document is readable by `SO Users`, change nothing and say so.

## Part 3: stock loan confirms (`SO_approvePlanCase`, `SO_planForCase`, `SO_caseDetail`)

A stock loan desk answers a request for an easy-to-borrow share within minutes, with terms. It does not answer in the same second.

1. **The wait.** After its last write, `SO_approvePlanCase` goes on to a timer of about one minute. That one flow is not chained, on purpose, so the page returns as it does today. Docs search on the timer first, then measure the wait twice.
2. **The reply.** If the case still exists, write one `SO Case Message`: kind `STOCK_LOAN_REPLY`, received, from "Stock Loan Desk", subject "Re: " and the note's subject, and this body from `SO_planForCase`:

   ```text
   Covered. 100,000 BAYN GY borrowed for value 18 Dec 2026, open term, 30 bps a year, against cash collateral. The shares will be in the account before your delivery to Vertex Holdings. Tell us when Diamond Trust delivers the balance and we will return the loan.

   Stock Loan Desk
   ```

   The quantity, ticker, date, client and seller are the plan's. The fee is a new constant, `SO_BORROW_FEE_BPS`, 30.
3. **The plan on the screen.** Under "Approved by …":
   - until the reply is there: "Awaiting Stock Loan Desk."
   - once it is: "Stock Loan Desk confirmed the borrow · <d mmm hh:mm>", and "Cost of the borrow: about 372 EUR over the usual 8.1 days, at 30 bps a year."

   The cost is the short quantity at the trade's price, times the fee, for the usual days over 360. The reply is an Activity entry like the seller's.

## Part 4: the Supervisor page (`SO_supervisorCommand`)

The tile "Penalties avoided (est.)":

- its value is the sum, in USD eq., of each resolved case's expected penalty as Part 2 gives it, so each row carries its asset class;
- the unit reads "USD eq.";
- the line under it reads "of ~<amount> a year lost to fails", from `SO_failsCostPerYear`, and must fit on one line;
- the tooltip: "CSDR-style daily accrual on each resolved case, at its asset class's rate, times the days its counterparty's fails for that reason have usually run late. The yearly figure is the same sum over every failed settlement in the history."

The page reads the averages for all its cases in one query.

## Rules

- Settlement history is read through `SO_dataRef`, so the figures follow the data mode.
- The penalty stays out of the agent's context. Do not change `SO_caseContext`, the agents, `SO_triageCase`, the watchlist or the demo's 15 trades.
- If Part 3's timer cannot be made to work, ship Parts 1, 2 and 4 and report Part 3 as not built.
- Scott's yes, given here: delete any `zz` object this session creates. Nothing else.
- End with NY prepared on both.

## Checks

State each expected value before the run.

1. **The rules.** Diamond Trust and `insufficient_securities`: 87 fails, 8.1 days (8.114943 unrounded), in Snowflake mode and in Databricks mode, and its total equals the sum over those 87 rows. A pair with fewer than five fails returns the book's average. The yearly figure equals the sum of every pair's total, divided by the years. A check with one expectation made wrong on purpose fails.
2. **The main case, prepared on both.** The exposure card reads "~1.9K EUR / day", "Paid by the counterparty", "~15.2K EUR", "at 8.1 days late, this counterparty's average" and the line of Part 2 step 2. The plan shows the two "What it protects" lines with the run's date.
3. **The 17 standing cases.** Each card's daily accrual is its value at its asset class's rate, and its expected penalty is that times the rule's days. Against renders saved before any change, nothing else on those screens changed but the riders and the logo.
4. **The riders.** The main case's lag reads "1h 09m", case 39's "1h 12m", and a resolved case's lag is in plain ink.
5. **Approve the plan on the main case.** The page returns at once and reads "Awaiting Stock Loan Desk." The reply is not there before the wait ends and is there after it. Report both measured waits. Then the plan reads "Stock Loan Desk confirmed the borrow" with the cost line, and Activity lists the reply.
6. **Then Record Disposition with "Settled - Borrow Executed".** The Resolution card reads "Penalties avoided (est.)" and "~15.2K EUR". The Supervisor tile rose by that case's figure in USD eq.
7. **The Supervisor tile** equals the sum of the resolved cases' figures, listed. The other five tiles are unchanged. Report the page's server time before and after, and the yearly figure.
8. **The guard.** On a second run, approve and then start a Prepare before the wait ends, so the case is gone when the timer fires: no message is written.

## Verification

Through sail, where a live session exists (`sail pages settlement-ops`). Otherwise the checks join Scott's list.

- **`alex.analyst`, prepared on both:** the main case shows "Expected penalty", the seller's total, the two "What it protects" lines and the lag "1h 09m". Run checks 5 and 6 as him if his session is live.
- **`sam.supervisor`, prepared on both:** the Supervisor page loads with no error. Report the tile's value and the line under it, before and after check 6.

Scott's browser list:

1. The main case: the new lines under the plan and across the exposure card read well and do not wrap badly. The Appian logo sits on the agent card.
2. Approve the plan, talk for a minute, refresh: the confirmation and the cost of the borrow are there.
3. The Supervisor page: the six tiles are the same height, and the yearly figure reads on one line.

Close out as core §10 says. Say first the three sizes of the money: the main case's expected penalty, Diamond Trust's total, and the book's yearly figure.
