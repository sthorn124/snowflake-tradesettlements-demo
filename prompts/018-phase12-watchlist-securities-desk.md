# Phase 12, session 11: the watchlist reads as a securities desk

Scott, 2026-12-15, looking at the watchlist's top six rows: "there are a lot of 1 month forwards and it's not really clear these are equities? kind of a wonky display..it doesn't look like stocks". This session fixes the Instrument cell and moves the standing cases off FX forwards. It also fixes the setup-status fault that `prompts/017` found. Scott does nothing before it. No agent change and no script.

No mockup, by the ruling of 2026-12-07: the cell is a change to a built screen.

## Part 0: read first, change nothing

1. Press "Prepare the demo using both", so the lists hold today's rows.
2. Read the 17 standing cases as the design account: id, status, trade, ticker, asset class, desk, direction, fail reason, counterparty, value, fail probability, confirmation lag, and whether each has an assessment and events. Report the table and the count by asset class.
3. Save renders of the watchlist, the Supervisor page and each case screen Part 2 will change.

## Part 1: the Instrument cell (`SO_analystWatchlist`)

Build the cell once, as a rule the watchlist's three grids share. Each grid keeps its colours.

- **Line one:** the side as a word, "Buy" or "Sell". Then the ticker, in bold.
- **Line two, small and muted:** the asset class from `SO_assetClassDisplay`, " · ", and the instrument's name: "Equity · Engie SA". An FX forward shows "FX forward" alone, because its name repeats its ticker.
- **The cleared-trades grid** shows a quantity where the others show the name. Its line two is the asset class, then " · " and that quantity where the row has one.
- Neither line wraps at a normal desktop width. Sorting stays on the ticker.
- Docs search on grid column widths first (core §5).

## Part 2: no standing case sits on an FX forward

A securities fails desk does not work FX forwards. Every standing case on an FX forward moves to an equity trade from the baseline. Part 0 says which cases those are. The planning chat expects three: TRD026551, TRD005533 (case 45) and TRD040366 (case 46).

1. **Pick the new trade for each case.** It must be all of these:
   - an equity on desk `EQ_FLOW`, on no case already, in an instrument no other open standing case shows;
   - the same direction and the same prediction risk tier as the old trade;
   - a trade for which `SO_remediationForReason` returns the remediation the case stores;
   - a trade whose confirmation lag keeps the stored timing verdict true at the case's cutoff offset (the headroom rule in `SO_standingCaseOffsets`). An unscored case has no verdict to keep.

   Among those, take the old trade's counterparty if one qualifies, otherwise a counterparty with the same risk tier. Then take the closest fail probability. Where none qualifies, leave the case as it is and report why.
2. **Write the case by id:** its trade and its desk, and nothing else.
3. **Rewrite its assessment by id,** where it has one. Keep the stored text. Replace what came from the old trade with the new trade's: the trade id, instrument, value, probability, lag and counterparty facts, each read from the record with the screen's rounding. Rewrite and report any sentence that no longer holds. The arithmetic stays as of the triage stamp.
4. **Its events,** where they name the trade or the desk: the same replacement, by id.
5. **Confirm nothing else moved.** The status, score, remediation, assignee and cutoff are as Part 0 read them. `SO_remediationForCase` still returns the remediation each case stores.
6. **Update what names the old trades:** the lag note in `SO_standingCaseOffsets`, and the lines of `project.md` that give these cases' trades, their desk, or how many rows `alex.analyst` sees.
7. **Write the 17 cases' table as it now stands to `.work/standing-cases.md`.**

Two results are intended. `alex.analyst` now sees these cases. If no case is left on `FX_DESK`, the Supervisor page shows one desk fewer.

The order rule is not touched. The cases keep their offsets.

## Part 3: the setup-status fault (`SO_intakePlan`)

`TODO.md` has the error and the likely line ("`SO_demoRunState` can fail for a few seconds during a Prepare using both").

1. **Reproduce it without waiting on timing.** In a `zz` copy of `SO_intakePlan`, force the trades read to return nothing while the predictions read returns a loaded run's rows. It should fail with the same error.
2. **Fix `SO_intakePlan`** so that state gives a plan with no error. Force the same state on a `zz` copy of the fixed rule, and report what it returns.
3. **On a loaded run** the fixed rule returns what the old one did: the same three stories, the same fields.
4. If step 1 does not fail, change nothing and report what the copy returned.

## Rules

- Every write to a standing case, comment or event names its id, after a check that the id exists. Nothing is selected by query.
- The baseline trades are read, never written. No script for Snowflake or Databricks.
- Do not change `SO_casePriority`, `SO_caseDetail`, the Supervisor page, the agents, `SO_triageCase` or the demo's 15 trades.
- Scott's yes, given here: delete any `zz` object this session creates. Nothing else.
- End with NY prepared on both.

## Checks

1. **The cell,** on one row of each asset class: the two lines read as Part 1 says. The cleared-trades grid has bonds and FX forwards.
2. **The watchlist as the design account, against Part 0's render:** apart from the Instrument cells and the re-pointed rows, nothing changed.
3. **Each re-pointed case's screen:** the header shows the new instrument, with "shares" for its quantity. Every figure in the assessment equals the header's. The timing card and the assessment agree on whether the fix fits the window.
4. **In Databricks mode** each re-pointed case reads the same trade values as in Snowflake mode.
5. **Prepare using both.** Read `SO_demoRunState` every few seconds from the press to Ready: no read fails. The three demo cases land in their lanes.
6. **Report, before and after:** the standing cases' count by asset class, the Supervisor page's desk count, and where the main case sits in "Needs your action" for the design account.

## Verification

Run the persona checks through sail where a live session exists for that persona. The start-up report wrongly shows both as failing (`TODO.md`), so test with `sail pages settlement-ops`. Otherwise they join Scott's list.

- **`alex.analyst`, prepared on both:**
  - Every row's Instrument cell reads "Buy" or "Sell", the ticker, then the asset class.
  - No row in "Needs your action" is an FX forward.
  - The re-pointed cases are on his list, and each opens to its new instrument.
  - Report how many rows he sees, and where the main case sits.
- **`sam.supervisor`, prepared on both:**
  - The watchlist reads the same way.
  - The Supervisor page loads with no error. Report who holds case 45.

Scott's browser list:

1. The watchlist at his usual width: each Instrument cell is two lines, and nothing wraps or is cut off.
2. The top six rows read as a securities desk.
3. The admin console: press "Prepare the demo using both" and refresh within five seconds. The page shows "Preparing the demo." and no error.

Close out as core §10 says. Say first whether any standing case still sits on an FX forward.
