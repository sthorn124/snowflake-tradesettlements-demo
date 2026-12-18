# Phase 12, session 15: how past cases like this one ended

From the CTO's notes of 2026-12-14: "AI searches can tell how they get resolved". Scott's go, 2026-12-17. The platforms hold how late a counterparty's fails ran. Appian holds what the desk did about them and how that ended. So the count comes from Appian's own closed cases: a rule counts it, the agent is given it, and the case screen shows it beside the platforms' evidence. No figure is written into an agent's instructions.

Run after `prompts/020`. Before this runs, Scott pastes the three texts of `agent/triage-past-cases.md` into Agent Studio (no new output, no Designer step). Ask him whether he has. If he has not, stop.

No mockup: one more pane on the agent card, in the card's own pattern.

## Part 1: the desk's past cases

1. **A record type `SO Past Case`,** in Appian's own database, with the columns of `fixtures/past-cases.csv` and `id` as its key. Viewer `SO Users`, administrator `SO Administrators`, no record-level rule.
2. **Write the file's 35 rows, by id, exactly as the file has them.** They are permanent, like the baseline: Prepare, Reset and the re-date never touch them. `daysLate` is how many days after the intended date we settled what we owed, 0 for on time.

## Part 2: the rule `SO_pastCases`

From a counterparty id, a fail reason and a direction: the past cases that match all three, counted by resolution. It returns the count, the rows and a finding:

- "<a> of <N> past cases <how the most common resolution ended>."
- "Those settled on time." or "Those settled <D> days late on average."
- when others remain: "The other <N − a> settled on time." or "The other <N − a> settled <D> days late on average."

| Resolution | Reads |
|---|---|
| Settled - Borrow Executed | were covered by a borrow |
| Settled - Partial Release | settled in part and waited for the balance |
| Settled - Funding Received | were funded |
| Settled - Corrected | were corrected and resubmitted |
| Settled - No Action | needed no action |
| Escalated - Credit Risk | went to credit risk |
| Failed - Penalty Accrued | failed and accrued a penalty |

Averages to one decimal place. With fewer than three matching cases it returns no finding.

## Part 3: the agent is given it (`SO_caseContext`)

One more line, after ONWARD DELIVERIES and before SELLER REPLY, only when the rule returns a finding:

```text
PAST CASES: this desk's closed cases with <counterparty name> for <fail reason in plain words> on a <purchase | sale>: <the finding>
```

`SO_triageCase` does not change. The finding is not stored on the case.

## Part 4: the case screen (`SO_caseDetail`)

On a case the agents have run (it stores a triage data mode) and the rule returns a finding for, "Evidence at triage" gains a pane **"Appian · Past cases"**, built as the seller's reply pane is:

- headline: the finding's first sentence, its "9 of 14" in the large size;
- detail: the rest of the finding;
- lineage box: "LINEAGE · read live from this desk's closed cases", then "SO Past Case · <counterparty name> · <fail reason label>", then the link "See the 14 cases".

The link opens the cases in place, newest first: closed, instrument, value, resolution, days late, closed by, note.

Where it sits: after the seller's reply pane, or first when there is none. A row holds at most three panes. With four, the two Appian panes take the first row and the two platform panes the second.

## Part 5: the money after the trade sizes were scaled

On 2026-12-17 Scott ruled the generated trades too small, and `snowflake/scale-trade-sizes.sql` and `databricks/scale-trade-sizes.sql` scale the 50,000 by asset class: equity and ETF ten times, bond five times, FX forward unchanged. The 17 standing cases' trades and the demo's own trades are untouched. No Appian object changes: the totals are read live. Scott ran both on 2026-12-17; `TODO.md` holds the Snowflake grid.

If `SO_failsCostPerYear` still returns about 549K, the scripts have not run: skip this part and say so. Otherwise:

1. Read `SO_failsCostPerYear` and Diamond Trust's total for `insufficient_securities` in Snowflake mode and in Databricks mode. The two modes agree, and each equals what the Snowflake script's grid gives: 214,801.07 for Diamond Trust, and about 4,845,395 a year for the book.
2. The 17 standing cases' daily and expected penalties are what the `prompts/020` close-out recorded.
3. As `sam.supervisor`, the Supervisor tile's line reads "of ~<amount> a year lost to fails". Report it.
4. In `project.md`, replace the measured figures under "What a fail costs" with the new ones, and record the scaling under the Snowflake and Databricks sections: the factors, the two `TRADES_SIZE_ORIG` tables and the restore.

## Rules

- The finding is evidence. It changes no score, lane or remediation.
- In Snowflake mode the word Databricks appears nowhere on the case screen, and the reverse.
- Scott's yes, given here: delete any `zz` object this session creates. Nothing else.
- End with NY prepared on both.

## Checks

State each expected value before the run.

1. **The rows.** 35, of which 18 Diamond Trust (CP0023), 8 Horizon Securities (CP0027), 9 Rosewood Trust (CP0037).
2. **The rule.**
   - CP0023, `insufficient_securities`, BUY: "9 of 14 past cases were covered by a borrow. Those settled on time. The other 5 settled 8.6 days late on average."
   - CP0027, `funding_gap`, BUY: "6 of 8 past cases were funded. Those settled on time. The other 2 settled 2.5 days late on average."
   - CP0037, `operational_error`, SELL: "9 of 9 past cases were corrected and resubmitted. Those settled on time."
   - CP0023, `funding_gap`, SELL (2 cases): no finding.
   - A check with one expectation made wrong on purpose fails.
3. **The context.** Against copies saved before any change: the 17 standing cases' context is unchanged in all three modes, except on a case the rule returns a finding for. List those.
4. **The agents, prepared on Snowflake, on Databricks and on both.** In each:
   - each of the three cases' assessments holds one sentence that begins "Past cases:" and gives its line's figures;
   - the main case is Pending Analyst, held for the borrow; the second is Escalated; the third is Resolved - Straight Through;
   - the escalated case's assessment does not say where the case goes or who gets it.
   - in the Snowflake run and in the Databricks run, the main case's screen holds the other platform's name nowhere, tooltips included (`prompts/020` rendered its new lines in both mode only).

   Report each score beside the last close-out's.
5. **The screen, prepared on both.** The main case shows four panes on two rows, the new pane reads as check 2 gives, and the link lists 14 cases. The escalated case's pane reads "6 of 8 …" and the released case's "9 of 9 …". A standing case shows no such pane.

## Verification

Through sail, where a live session exists (`sail pages settlement-ops`). Otherwise the checks join Scott's list.

- **`alex.analyst`, prepared on both:** the main case shows "Appian · Past cases" with "9 of 14 past cases were covered by a borrow." He opens "See the 14 cases" and the 14 rows load with no error.
- **`sam.supervisor`, prepared on both:** the escalated case shows the pane with "6 of 8 past cases were funded." and its list of 8 loads.

Scott's browser list:

1. The main case, prepared on both: the two rows of panes read well at his width.
2. "See the 14 cases": the list is readable and the notes do not wrap badly.

Close out as core §10 says. Say first the three findings and whether each agent's assessment carried them in each mode.
