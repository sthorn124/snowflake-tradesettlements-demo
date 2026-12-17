# Phase 12, session 13: what a fail costs, on the case and across the book

From the CTO's notes of 2026-12-14: the demo "did nothing to further the story of what am I doing to actually save the org a lot of money". Today the case screen shows a daily penalty and a cost for a fixed five days, and the Supervisor page adds one day of penalty per resolved case. This session replaces the fixed days with how long that counterparty's fails have run, which is the figure the triage agent already quotes on the main case. Scott does nothing before it. No agent change, no script, no Designer step.

No mockup, by the ruling of 2026-12-07: every change is an addition to a built screen.

## Part 1: one rule for how long a fail usually runs

`SO_usualDaysLate`, from a counterparty and a fail reason:

- the average days late of that counterparty's failed settlements for that reason, and how many there were, read live from settlement history through `SO_dataRef`;
- where the counterparty has fewer than five such fails, the average for that reason across every counterparty, and it says which of the two it returned;
- nothing where the reason has no failed settlement at all.

`SO_penaltyAccrual` gains the days as an optional input and returns the total and its display text for them, formatted as its other figures are. Its present outputs do not change.

## Part 2: the case screen (`SO_caseDetail`, `SO_planForCase`, `SO_firstOnwardDelivery`)

1. **The "Exposure if fail" card, second column.** "Five-day fail cost" becomes:
   - label "Expected penalty";
   - the value, in the colour the daily figure has: the daily accrual times the usual days, "~15.2K EUR" on the main case;
   - under it, small: "at 8.1 days late, this counterparty's average", or "at N days late, the book's average for this reason";
   - a tooltip: "Daily accrual times the days this counterparty's fails for this reason have run late: 87 past fails in settlement history, read live from <platform>. An estimate; funding cost is not included."
   - With no average: "—" and no line under it.
2. **The plan, on a case `SO_planForCase` returns a plan for.** Under the plan's two lines, the label "What it protects" in the style of "The plan", then two lines in the plan lines' style:
   - "Our delivery to Vertex Holdings on 18 Dec 2026: 340,000 shares, 18.8M EUR."
   - "If it fails with this trade, the penalty is ours: about 15.2K EUR at Diamond Trust's usual 8.1 days late."

   The client, date, quantity and value are the first onward delivery's: `SO_firstOnwardDelivery` also returns that day's value, currency and counterparty. With more than one client that day, "our clients". The penalty is the accrual on the onward delivery's value over the usual days. With the book's average, the line ends "at the book's usual N days late for this fail reason." The words come from `SO_planForCase`; the approval form does not show them.
3. **The Resolution card, on a resolved case.** After "Against cutoff": label "Penalties avoided (est.)", the case's expected penalty, and in the muted style "at 8.1 days late, this counterparty's average". Left out when there is no figure.
4. **Two riders owed to this screen (`TODO.md`).**
   - The lag's minutes are rounded, not floored: 1.15h reads "1h 09m" and 1.2h reads "1h 12m".
   - On a resolved case the lag is in plain ink, whatever the clock says.
5. **The Appian logo.** If SO Artifacts holds a document named "SO Appian logo", show it before "Appian agent" on the agent card. If not, change nothing and say so.

## Part 3: the Supervisor page (`SO_supervisorCommand`)

The tile "Penalties avoided (est.)" becomes the sum, in USD eq., of each resolved case's expected penalty as Part 2 gives it.

- The unit reads "USD eq." and the line under it stays as it is.
- The tooltip: "CSDR-style daily accrual on each resolved case, times the days its counterparty's fails for that reason have usually run late. The same figure each resolved case shows."
- The page reads the averages for all its cases in one query.

## Rules

- Settlement history is read through `SO_dataRef`, so the figures follow the data mode.
- The penalty stays out of the agent's context. Do not change `SO_caseContext`, the agents, `SO_triageCase`, the watchlist or the demo's 15 trades.
- Scott's yes, given here: delete any `zz` object this session creates. Nothing else.
- End with NY prepared on both.

## Checks

State each expected value before the run.

1. **The rule.** Diamond Trust and `insufficient_securities`: 87 fails, 8.1 days (8.114943 unrounded), in Snowflake mode and in Databricks mode. One pair with fewer than five fails returns the book's average and says so. A check with one expectation made wrong on purpose fails.
2. **The main case, prepared on both.** The exposure card reads "~1.9K EUR / day", "Paid by the counterparty", "~15.2K EUR" and "at 8.1 days late, this counterparty's average". The plan shows the two lines of Part 2 with the run's date.
3. **The 17 standing cases.** Each card's expected penalty equals its daily accrual times the rule's days. Against renders saved before any change, nothing else on those screens changed but the riders.
4. **The riders.** The main case's lag reads "1h 09m", case 39's "1h 12m", and a resolved case's lag is in plain ink.
5. **The Supervisor tile** equals the sum of the resolved cases' figures, listed. The other five tiles are unchanged. Report the page's server time before and after.
6. **Resolve the main case:** Approve Plan, then Record Disposition with "Settled - Borrow Executed". Its Resolution card reads "Penalties avoided (est.)" and "~15.2K EUR". The Supervisor tile rose by that case's figure in USD eq.

## Verification

Through sail, where a live session exists (`sail pages settlement-ops`). Otherwise the checks join Scott's list.

- **`alex.analyst`, prepared on both:** the main case shows "Expected penalty", the two "What it protects" lines and the lag "1h 09m". He can still approve the plan and record the disposition. Run check 6 as him if his session is live.
- **`sam.supervisor`, prepared on both:** the Supervisor page loads with no error. Report the tile's value before and after check 6.

Scott's browser list:

1. The main case: the two new lines under the plan read well and do not wrap badly. The exposure card's three columns line up.
2. The Supervisor page: the six tiles are the same height.
3. After the main case is resolved: the Resolution card's new line.

Close out as core §10 says. Say first what the Supervisor tile read before, and after the main case was resolved.
