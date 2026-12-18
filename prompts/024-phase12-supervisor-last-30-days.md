# Phase 12, session 17: the Supervisor page's rates read the last 30 days

Three places on the Supervisor page still read only the cases resolved today, which is four on a fresh Prepare:

- the tile "Straight-through today": "50%", "2 of 4 resolved";
- the card "STRAIGHT-THROUGH RATE BY CYCLE": "1 cycle on record. A trend needs at least two settlement cycles.";
- the Exposure by desk grid's straight-through column: one desk has a figure.

Scott, 2026-12-17: "That straight through tile also shouldn't be for one day man. That number is so tiny. It's not compelling". `prompts/023` gave the Penalties tile 30 days from 25 rows; 25 cases is not a desk's month either.

This session replaces those 25 rows with 208, about what a desk this size closes in four weeks, and reads all three places and the Penalties tile from them. Scott does nothing before it. No agent change and no script.

## Part 1: the rows

In `SO Past Case`:

1. Add one field, `desk` (Text). It stays empty on rows 1 to 35.
2. Delete rows 36 to 60 by id, after a read shows all 25 are there. They are `prompts/023`'s rows, and the new set replaces them.
3. Insert rows 36 to 243 of `fixtures/past-cases.csv` by id, after a read shows none of those ids exists. Each has `closedDaysAgo` (1 to 28), a desk, and no dates.

What the 208 are (`.work/gen/past_cases_rows.py` writes the file, from fixed patterns with nothing random): 132 released by "SO Triage Agent", all on time and none a borrow; 51 closed on time by an analyst; 25 closed late. 15 counterparties, 14 equity tickers, five desks.

**`SO_pastCases` ignores them.** Add one condition to its query: a row with `closedDaysAgo` filled is not read. The case screen's past cases stay rows 1 to 35.

## Part 2: the rule

`SO_penaltiesAvoidedRecent`, version 2. It reads every row with `closedDaysAgo` filled and at most 30, once, and returns what it returned before (the on-time rows' total and count, priced as before) and also:

- `closedCount`, every row in the window, and `agentCount`, those closed by "SO Triage Agent";
- `byWeek`, four entries, oldest first: days 22 to 28, 15 to 21, 8 to 14, and 1 to 7, each with its closed and agent counts;
- `byDesk`, one entry per desk with its closed and agent counts.

Expected from the file: 208 closed, 132 by the agent, 183 on time. By week 29 of 50, 33 of 54, 33 of 51 and 37 of 53. By desk: EQ_FLOW 37 of 72, ETF_MM 28 of 40, CREDIT 21 of 32, FI_TRADING 23 of 32, FX_DESK 23 of 32. The on-time rows are worth 262,596,700 USD eq., so about 196K avoided at the usual days.

**If the avoided total is outside 180K to 225K USD eq.:** multiply the notional of every one of the 208 rows by the one factor that brings it to 200K, round each to the nearest 10,000, write them by id, and change the generator and the file to match. Report the factor.

## Part 3: the page

In `SO_supervisorCommand`, each figure is today's resolved cases plus the rule's rows.

- **The tile:** label "Straight-through · 30 days". Its value is the agent-released share of everything resolved, and its line reads "A of B resolved · gate at 80" as now. Colours as now. Tooltip: "The share of cases closed in the last 30 days that the agent released without a person. The gate has been 80 throughout."
- **The trend card:** title "STRAIGHT-THROUGH RATE BY WEEK". The line chart always shows, with four points labelled "4 wks ago", "3 wks ago", "2 wks ago" and "Last 7 days". Today's resolved cases count in the last point. The 60% target line and "Gate held at 80 throughout." stay. The "1 cycle on record" text shows only if the rule returns no rows.
- **The desk grid:** each listed desk's straight-through figure is its resolved cases today plus its rows from `byDesk`. Its tooltip says "in the last 30 days". Add no desk to the grid.
- **The Penalties tile** keeps its words. Its value comes from the new rows.

Nothing else on the page changes.

## Rules

- Every write names its id, after a check on that id. This session writes the field, the rows, `SO_pastCases`, `SO_penaltiesAvoidedRecent` and `SO_supervisorCommand`, and nothing else.
- Do not change rows 1 to 35, `SO_caseContext`, `SO_caseDetail`, the standing cases, the agents, the demo's 15 trades or the penalty rates.
- Consult the docs before the chart edit.
- Scott's yes, given here: delete any `zz` object this session creates. Nothing else.
- Record the rows, the rule and the page in `project.md`. End with NY prepared on both.

## Checks

1. **The rows:** 243 in the table. The 208 new ones equal the file: ids add up to 29,016, notional to 291,250,000, days late to 84, days ago to 2,976, note lengths to 13,551. Rows 1 to 35 are unchanged. Each of the 15 counterparty ids and names equals its counterparty record; where one differs, correct the rows to the record, by id and in the generator, and say so.
2. **`SO_pastCases`:** the three findings of `prompts/022` word for word, from 14, 8 and 9 rows. For Summit Finance (CP0012), `funding_gap`, BUY, which has six of the new rows, it returns no rows and no finding.
3. **The rule:** the counts above. Its avoided total equals a table of the 183 on-time rows added up by hand. The same in Snowflake mode and Databricks mode. A control with one wrong expectation fails.
4. **The page after a fresh Prepare on both,** read once the status line says Ready:
   - the tile reads "63%" and "134 of 212 resolved · gate at 80";
   - the chart's four points read 58, 61, 65 and 68;
   - each listed desk's figure equals its counts added by hand;
   - the Penalties tile equals the resolved cases' sum plus the rule's total. Report both parts, and what it will read after the main case is closed.
5. **The page's server time,** three reads before and three after.
6. **Against a render saved before the change:** only the two tiles, the trend card and the desk grid's straight-through column changed.

## Verification

Through sail, where a live session exists (`sail pages settlement-ops`). Otherwise the checks join Scott's list.

- **`sam.supervisor`, prepared on both:** the Supervisor page loads with no error. The tile reads "Straight-through · 30 days", "63%" and "134 of 212 resolved · gate at 80". The trend card shows the chart and no "cycle on record" text.
- **`alex.analyst`, prepared on both:** the main case's pane "Appian · Past cases" still reads "9 of 14 past cases were covered by a borrow.", and "See the 14 cases" lists 14.

Scott's browser list:

1. The six tiles are the same height, and each label and line sits on one line.
2. The trend chart draws four points with a line, and its labels do not overlap.
3. The desk grid's straight-through column has a figure on every row.

Close out as core §10 says. Say first what the two tiles read on a fresh Prepare.
