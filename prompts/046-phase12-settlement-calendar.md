# 046 · Phase 12 · The demo's dates follow a settlement calendar

Run after Scott has run the two Snowflake scripts below and every row of the grid read PASS.

The demo sets its dates by adding days to the load date. So a Friday load delivers to the client on a Saturday, a Monday load was traded on a Sunday, and a load on 31 December 2026 delivers on New Year's Day. Scott said yes to fixing it on 2026-12-30. No mockup: no layout changes.

**Before this prompt, Scott ran in Snowsight:** `snowflake/simulate-reset-procedures.sql`, then `snowflake/verification-summary.sql` (28 rows). The first adds two functions, `IS_SETTLEMENT_DAY` and `SETTLEMENT_DAY`, and `SIMULATE_FEED` uses them. This prompt does the same in Appian, which also writes the Databricks rows.

## How to work

- **Budget:** one render of `SO_caseMore`, one Prepare using both, and the sail reads in Checks. No throwaway `zz` objects. No approval is submitted.
- Read each object from NY before changing it. **If it differs from the repo copy only in the site's versioned function names** (a function name followed by `_26r` and a number), go on from the live source and say so in the close-out. For any other difference, stop and say so.
- Repo copies: `.work/gen/SO_demoFeedDatabricksRecords.sail`; `.work/p25/SO_demoFeedRows.sail` and `.work/p25/SO_intakePlan.sail`; `.work/p43/ref_SO_onwardDeliveries.sail`; `.work/p20/SO_firstOnwardDelivery.sail`; the case screen's templates in `.work/p45/tpl/` with `.work/gen/p45_build.py` (copy it to `p46_build.py`, with its two inputs `SO_planForCase.sail` and `live_SO_caseDetail_v32.sail`). Put what this prompt deploys in `.work/p46/`.
- No new query. The new rule reads nothing.

## Part 1 · One rule for the calendar

Create the expression rule **`SO_settlementDay`**, inputs `date` (Date) and `step` (Integer, 1 or -1). It returns the first settlement day after `date` (step 1) or the last one before it (step -1), as a Date; null when `date` is empty.

- A settlement day is a weekday that is not one of these closing days: 2026-12-25, 2027-01-01, 2027-03-26, 2027-03-29, 2028-04-14, 2028-04-17, 2028-05-01, 2028-12-25, 2028-12-26.
- They are the weekday closing days of T2, the euro payment system, from the ECB's calendar. After 2028 only weekends are skipped until the list is extended.
- It never returns `date` itself. Seven days either way is far enough to look.
- The comment says that Snowflake's `SETTLEMENT_DAY` holds the same list, and that a change to one is a change to the other.

Check it against this table, and against one row made wrong on purpose:

| date | step -1 | step 1 |
|---|---|---|
| Wed 2027-01-06 | 2027-01-05 | 2027-01-07 |
| Thu 2027-01-07 | 2027-01-06 | 2027-01-08 |
| Fri 2027-01-08 | 2027-01-07 | 2027-01-11 |
| Sat 2027-01-09 | 2027-01-08 | 2027-01-11 |
| Mon 2027-01-11 | 2027-01-08 | 2027-01-12 |
| Thu 2026-12-24 | 2026-12-23 | 2026-12-28 |
| Thu 2026-12-31 | 2026-12-30 | 2027-01-04 |
| Fri 2027-01-01 | 2026-12-31 | 2027-01-04 |
| Mon 2027-01-04 | 2026-12-31 | 2027-01-05 |
| Thu 2027-03-25 | 2027-03-24 | 2027-03-30 |
| Tue 2027-03-30 | 2027-03-25 | 2027-03-31 |
| Fri 2028-12-22 | 2028-12-21 | 2028-12-27 |

## Part 2 · The Databricks rows

In `SO_demoFeedDatabricksRecords`, `tradeDay` and `settleDay` count settlement days from the run date: -1 is `SO_settlementDay(run date, -1)`, 0 the run date, 1 `SO_settlementDay(run date, 1)`. The matched stamps follow the trade date as today. `SO_demoFeedRows` keeps its values; only its comment on the two fields changes.

## Part 3 · The onward delivery is found across a weekend

`SO_onwardDeliveries` and `SO_firstOnwardDelivery` look at sells settling up to two calendar days after the trade. From a Friday that misses Monday, and the main case would lose its onward delivery and its plan.

- In both rules the end of the window becomes the **second settlement day** after the trade's settlement date: `SO_settlementDay` applied twice. The start does not change.
- Both headers say the window is in settlement days, in place of the paragraph that calls calendar days a deliberate simplification.
- **Before saving,** count the onward deliveries of the 17 standing cases with the old window and the new one. After the save, confirm that `SO_remediationForCase` still returns the remediation each of them stores. None should change: that rule reads the count only on a purchase that fails for insufficient securities, and no standing case is one.
- If a standing case's count changes, list it in the close-out with what its stored assessment says about onward deliveries. Do not edit the assessment.

## Part 4 · The trade date on the case screen

In `SO_caseMore`, the Trade date under Trade details is the settlement date less one day. It becomes `SO_settlementDay` of the settlement date, step -1. "Settles" still comes from the cutoff.

## Part 5 · The seller's reply no longer says "yesterday"

On a Monday, "We recalled it yesterday" means Sunday. In `SO_intakePlan`, story 01's `sellerReply`:

- **Now:** "The other 100k is out on loan. We recalled it yesterday and expect it back in 1 to 2 days, but I can't give you a firm date."
- **New:** "The other 100k is out on loan. We've recalled it and expect it back in 1 to 2 days, but I can't give you a firm date."

Nothing else in the message changes.

## What this does not change

- **A load on a weekend or a closing day** still settles that same day, because the case's cutoff is about three hours after the load.
- **A load after 7 PM Eastern** still counts as the next day, so the plan's dates and Trade details can be a day apart. A daytime load shows one date.
- **The generated history** keeps its weekend dates.

## Records

- **`project.md`,** in place: the calendar rule and its Snowflake twin (Business rules); the demo rows' dates (the `SO_demoFeedDatabricksRecords` row and the Repeatability section); the two onward rules' window; the Trade date; the Files line for `.work/p46/`.
- **`TODO.md`:** close "The main case's client delivery can fall on a weekend or a market holiday".
- **`packet-spec.md` and `hero-trade-spec.md`** already carry the new dates; read them against what was built.

## Checks

As the design account:

1. **The calendar:** the table in Part 1, twelve of twelve, and the control fails.
2. **The Databricks rows for five load times,** through `testRule` with no write, at 15:00 UTC each: Wed 2027-01-06, Fri 2027-01-08, Mon 2027-01-11, Thu 2026-12-31, Thu 2027-03-25. For each, row 01's trade and settlement dates, row 13's, and row 01's matched stamp. Say for each what the old code gave.
3. **The onward window:** Part 3's counts and remediations.
4. **Prepare using both.** All 15 rows carry the same trade date and settlement date on Snowflake and Databricks. Row 13 settles on `SO_settlementDay` of the load's UTC date, step 1. **If Snowflake's row 13 is one calendar day after the load and that is not a settlement day, the Snowflake script was not run: stop and say so.**
5. **All five cases ended where they are scripted to,** and the console reads Ready.

Through sail, on that run. If a persona's session is not live, say so and skip its checks.

**As `alex.analyst`, the main case:**

6. The plan, "Covers delivery to Vertex Holdings on …", the "IT PROTECTS" tile and the Approve Plan dialog's "Needed by" all carry row 13's settlement date. Close the dialog without submitting.
7. Trade details: "Trade date" is a settlement day, and "Onward deliveries" reads "1 in the next 2 cycles".
8. "What happened", the seller's reply: the new sentence, and no "yesterday" in it.
9. SO-36: the page is as before but for the clock, and its Trade date if the day before its settlement date was not a settlement day.

**As `sam.supervisor`:**

10. The main case's plan carries the same delivery date.

Say in the close-out which days were proven end to end by this run's own load date, and which only by check 2.

**Last:** the console reads Ready and the main case is unapproved.

## Scott's browser checklist

None. Every change is a date or a word, and sail reads both.
