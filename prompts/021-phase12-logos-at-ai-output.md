# Phase 12, session 14: one or two platform logos a screen, where the AI output is

From the CTO's notes of 2026-12-14: "instead of Snowflake all over the screen, it's Appian branded widget and Snowflake and Databricks widgets". The case screen was rebuilt that way. The watchlist and the Supervisor page still carry a logo on totals, headers and source lines.

Scott's ruling, 2026-12-17: "we do not need a mockup for watchlist and supervisor. We should have one or two logos for snowflake/databricks where appropriate...likely where their AI output is."

It does not depend on `prompts/020` and can run before it. Scott does nothing before it. No agent change, no script, no Designer step.

## Part 1: the watchlist (`SO_analystWatchlist`, `SO_watchlistPreviewRail`)

The logo stays in two places:

1. the line above the first grid, "Fail reason and Fail risk are model output …";
2. the preview panel's "Risk profile" heading.

The logo comes off everywhere else. The words stay:

- the top line, "Predictions live from <platform> · last read …";
- the "Value at risk" tile;
- the "Latest scoring batch" band;
- the rows of the cleared-trades grid.

## Part 2: the Supervisor page (`SO_supervisorCommand`, `SO_askPanel`)

The logo stays in two places:

1. the tag on "Open fails by predicted reason";
2. the Ask panel's title.

The logo comes off everywhere else:

- the top line, "Predictions live from <platform> · house view across …": the words stay;
- the "Value at risk" tile;
- the tag on "Exposure by desk": the logo and its words go, because the column already says "Value at risk";
- the Ask panel's two "Answered by …" and "Computed in …" lines: the words stay.

## Part 3: one question in the Supervisor's Ask panel

The notes quote this kind of question as the problem: "tell me what kind of transactions are most likely to fail". The second question changes to one a supervisor acts on:

- label: "Whose fails run the longest?"
- question: "Which counterparties' settlement fails run the most days late on average?"

Test it before it ships, once, in Snowflake mode, through the panel's own integration. It passes if the answer names counterparties with an average days late, and the first one's figure equals the settlement history's, read through the record type. If it fails, keep the present question and report the answer word for word.

## Rules

- Which platform's logo shows at each place is as today (`project.md`, the two-marks rule). Only the number of places changes.
- Every tooltip that names the platform stays.
- The case screen does not change. `SO_snowflakeMark`, `SO_databricksMark` and `SO_kpiCard` do not change: their callers stop asking for the logo.
- Rewrite `project.md`'s rule on where the marks go, with Scott's words above.
- Scott's yes, given here: delete any `zz` object this session creates. Nothing else.
- End with NY prepared on both.

## Checks

1. **Logos counted from a render of each screen in each of the three modes,** before and after:
   - the watchlist: two with a row selected, one without;
   - the Supervisor page: two, before and after an answer;
   - the case screen: the same count as before.
2. **One platform only in the one-platform modes:** no Databricks logo in Snowflake mode, and no Snowflake logo in Databricks mode.
3. **Against renders saved before any change:** nothing changed but the logos, the "Exposure by desk" tag and the Ask panel's second question.
4. **The new question's test,** with the answer and the figure it was checked against.

## Verification

Through sail, where a live session exists (`sail pages settlement-ops`). Otherwise the checks join Scott's list.

- **`alex.analyst`, prepared on both:** the watchlist loads with no error. The top line and the line above the grid read as before.
- **`sam.supervisor`, prepared on both:** the Supervisor page loads with no error. The Ask panel offers "Whose fails run the longest?" second, if the test passed.

Scott's browser list:

1. The watchlist: two logos, and the top line reads well without one.
2. The Supervisor page: two logos, and "Exposure by desk" reads well without its tag.
3. In Databricks mode, ask the new question in the Supervisor's chat. No session can hold that conversation.

Close out as core §10 says. Say first how many logos each screen shows in each mode.
