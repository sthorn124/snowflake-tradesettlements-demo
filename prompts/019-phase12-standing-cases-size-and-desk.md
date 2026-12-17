# Phase 12, session 12: the five moved standing cases get full-size trades on their own desks

`prompts/018` moved standing cases 39, 43, 44, 45 and 46 from FX forwards to equities. Its picking rules, written by the planning chat, left out size and put every trade on `EQ_FLOW`. The result: trades of 7.1K JPY to 388.5K EUR, a Supervisor page that reads "1 desk", and Value at risk down from 698.4M to 238.1M USD eq. This session picks the five again. Scott does nothing before it. No agent change and no script.

## Part 1: pick again

Read first: the watchlist, the Supervisor page and the five case screens as they stand, saved for the checks.

For each of the five cases, the new trade must be all of these:

- an equity, on no case, in an instrument no other standing case and none of the demo's 15 trades shows;
- worth 1M to 50M USD eq. through `SO_fxToUsd`;
- the direction and prediction risk tier the case shows now, with a counterparty of the same risk tier;
- a trade for which `SO_remediationForReason` returns the remediation the case stores;
- a trade whose confirmation lag keeps the stored timing verdict, by the lag windows `prompts/018` used (`.work/standing-cases.md`).

Among those, choose in this order:

1. The desk the case was on before `prompts/018`: 39 `EQ_FLOW`, 43 `CREDIT`, 44 `FI_TRADING`, 45 `FX_DESK`, 46 `ETF_MM`. Take another desk only where that desk has no trade that qualifies.
2. Worth 5M USD eq. or more.
3. The fail probability closest to the case's now.

Before picking, report how many trades qualified for each case, by desk. Where none qualifies on any desk, leave the case as it is and report the three nearest.

The reader `prompts/018` used is `.work/gen/p18_candidates.sailt`.

## Part 2: write, as `prompts/018` did

1. **The case by id:** its trade and its desk, and nothing else.
2. **Its assessment by id,** where it has one, and events 117 and 118 on case 39. Keep the stored text and replace what came from the old trade, read from the record with the screen's rounding. Rewrite and report any sentence that no longer holds. Add no sentence about size.
3. **Confirm nothing else moved:** the status, score, remediation, assignee and cutoff. `SO_remediationForCase` still returns the remediation each case stores.
4. **Update what names these trades:** `.work/standing-cases.md`, the notes in `SO_standingCaseOffsets`, and the lines of `project.md` and `BUILD_PLAN.md` that `prompts/018` changed on desks and on what `alex.analyst` sees.

## Rules

- Every write names its id, after a check that the id exists. Only these five cases, their four assessments and those two events.
- The baseline trades are read, never written.
- Do not change `SO_casePriority`, any offset, any screen, the agents or the demo's 15 trades.
- Scott's yes, given here: delete any `zz` object this session creates. Nothing else.
- End with NY prepared on both.

## Checks

1. **Each of the five case screens:** the header shows the new instrument with "shares". Every figure in the assessment equals the header's. The Timing card and the assessment agree on whether the fix fits.
2. **In Databricks mode** the five cases read the same trade values as in Snowflake mode.
3. **The watchlist against the render saved in Part 1:** only the five rows and the money totals changed.
4. **Report, before and after:** each of the five's desk and value, the Supervisor page's desk count and Value at risk, and where the main case sits for the design account.

## Verification

Through sail, where a live session exists (`sail pages settlement-ops`). Otherwise the checks join Scott's list.

- **`alex.analyst`, prepared on both:** report how many rows he sees and where the main case sits. Each moved case he can see opens to its new instrument. No moved row shows a value under 1M USD eq.
- **`sam.supervisor`, prepared on both:** the Supervisor page loads with no error. Report its desk count, its Value at risk and who holds case 45.

Scott's browser list is the one from `prompts/018`, still owed. Its second item now also asks that the top rows show sizes a desk would recognise.

Close out as core §10 says. Say first where each of the five cases landed: its desk and its value.
