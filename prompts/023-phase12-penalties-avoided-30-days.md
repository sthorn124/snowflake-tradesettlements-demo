# Phase 12, session 16: "Penalties avoided" reads the last 30 days

The Supervisor page's tile "Penalties avoided (est.)" adds up the resolved cases in the case table, which is today's handful: about 2.7K on a fresh Prepare, over "of ~4.8M a year lost to fails". Scott, 2026-12-17: "that's not compelling", and then: "that tile would never read from just today would it? shouldn't it be like the past 30 days or something?" He is right. A desk reads penalties by the month.

This session makes the tile read the last 30 days: today's resolved cases, plus the cases the desk closed on time in that window, which are 25 new rows of `SO Past Case`. The target is about 200K USD eq. over "of ~403.8K a month lost to fails". Scott does nothing before it. No agent change and no script.

## Part 1: the tile as it stands

`prompts/022` read "2.0K" as `sam.supervisor`, where the per-case figures of `prompts/020` check 7 give about 2.7K. Before any write, with a run loaded and its released case Resolved - Straight Through, read the tile and list each resolved case with its expected penalty in USD eq. Say whether the released case is in the sum.

- **It is in the sum:** the 2.0K was a read during a Prepare. Say so and go on.
- **It is not:** find the cause from the source and the data before changing anything. Fix it only if the cause is in `SO_supervisorCommand`'s own sum, as one change, and say what the change was. Otherwise stop and report.

Also report, and do not change, standing case 50's stored remediation and disposition.

## Part 2: the rows

1. Add one field to `SO Past Case`: `closedDaysAgo` (Integer), the whole days before today that the case was closed. It stays empty on the 35 existing rows, which keep their dates.
2. Insert rows 36 to 60 of `fixtures/past-cases.csv` by id, after a check that none of those ids exists. Each has `closedDaysAgo` and no `openedOn` or `closedOn`: its date moves with the calendar, so a 30-day window never empties.

What the 25 are: 21 closed on time and 4 late; 7 closed by "SO Triage Agent", none of them a borrow; nine counterparties that are on no standing or demo case, with no counterparty, fail reason and side three times. So no case screen lists them, and the three demo findings stay as they are. `.work/gen/past_cases_rows.py` writes the file.

## Part 3: the rule

New rule `SO_penaltiesAvoidedRecent(dataMode, stats)`. It reads the rows of `SO Past Case` whose `closedDaysAgo` is filled and 30 or less (one named value in the rule) and whose `daysLate` is 0. Each row's avoided penalty is worked out as the tile works out a resolved case's:

- the value in USD eq. through `SO_fxToUsd`;
- at the equity rate from `SO_penaltyRateBp` (every row is an equity);
- times the usual days from `SO_usualDaysLate` for the row's counterparty and fail reason, with `stats` from the page's one `SO_failHistoryStats` read.

It returns the total in USD eq. and the count.

Expected: 21 rows worth 245,412,000 USD eq., which is 24,541.20 of accrual a day, so about 200K at the usual days. Report a table: the row, its value in USD eq., its usual days and their basis, its penalty.

**If the total is outside 180K to 225K USD eq.:** multiply the notional of every one of the 25 rows by the one factor that brings it to 200K, round each to the nearest 100,000, write them by id, and change the generator and the file to match. Report the factor.

## Part 4: the tile

In `SO_supervisorCommand`:

- **Label:** "Penalties avoided · 30 days".
- **Value:** the resolved cases' sum, as now, plus the rule's total. The unit stays "USD eq.".
- **Line under it:** "of ~<amount> a month lost to fails". The amount is `SO_failsCostPerYear`'s yearly figure divided by 12, through `SO_fmtMoney` compact: "of ~403.8K a month lost to fails". When the yearly figure is withheld, the line is "N fails prevented · CSDR est." as now, with N the two counts added.
- **Tooltip:** "An estimate. N cases closed on time in the last 30 days, each at a CSDR-style daily accrual for its asset class times the days its counterparty's fails for that reason have usually run late. The monthly figure is the same sum over every failed settlement in the history, per month." Then the FX basis note, as now.
- `SO_failHistoryStats` is read once whether or not a case is resolved.

The case screen's Resolution card keeps "Penalties avoided (est.)" for its one case. Nothing else on the page changes.

## Rules

- Every write names its id, after a check on that id. This session writes the new field, the 25 rows, the new rule and `SO_supervisorCommand`, and nothing else.
- Do not change rows 1 to 35, `SO_pastCases`, `SO_caseContext`, `SO_caseDetail`, the standing cases, the agents, the demo's 15 trades or the penalty rates.
- Scott's yes, given here: delete any `zz` object this session creates. Nothing else.
- Record in `project.md` the field, the 25 rows, the rule and the tile. End with NY prepared on both.

## Checks

1. **The rows:** 60 in the table. The 25 new ones equal the file: ids add up to 1,200, notional to 250,400,000, days late to 13, days ago to 325, note lengths to 1,528. Each new row's counterparty id and name equal the counterparty record's, and its ticker, instrument name and currency equal an instrument record's. Where one differs, correct the row to the record, by id and in the generator, and say so.
2. **The past cases on the case screen:** `SO_pastCases` gives the three findings of `prompts/022` word for word, with 14, 8 and 9 rows.
3. **The rule:** its total equals the table of Part 3 added up by hand. It gives the same total in Snowflake mode and in Databricks mode. A control with one wrong expectation fails.
4. **The tile after a fresh Prepare on both,** read once the status line says Ready: it equals the resolved cases' sum plus the rule's total. Report both parts. Then say what it will read after the main case is closed, by adding the main case's expected penalty in USD eq. Do not close the main case.
5. **The page's server time,** three reads before and three after.
6. **Against a render saved before the change:** on the Supervisor page only the tile changed.

## Verification

Through sail, where a live session exists (`sail pages settlement-ops`). Otherwise the checks join Scott's list.

- **`sam.supervisor`, prepared on both:** the Supervisor page loads with no error. The tile reads "Penalties avoided · 30 days", check 4's total, "USD eq." and "of ~403.8K a month lost to fails".
- **`alex.analyst`, prepared on both:** the main case's pane "Appian · Past cases" still reads "9 of 14 past cases were covered by a borrow.", and "See the 14 cases" lists 14.

Scott's browser list:

1. The Supervisor page's six tiles are the same height. The label "Penalties avoided · 30 days" and the line under it each sit on one line.
2. Hover the tile: the tooltip reads well.

Close out as core §10 says. Say first what the tile reads on a fresh Prepare and what it will read after the main case is closed.
