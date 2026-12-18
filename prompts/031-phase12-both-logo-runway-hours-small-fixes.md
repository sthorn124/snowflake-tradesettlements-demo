# Phase 12, session 24: a Snowflake logo above Needs your action, the runway by clock hour, and two small fixes

Four small changes. No script, no agent change, no data change. Every figure not named below stays as it is.

## Part 1: the line above Needs your action, in BOTH mode

Scott, 2026-12-18, on the watchlist in BOTH mode: "shouldn't it also be on the "needs your action" section?", then "yes" to the wording below. This is a logo ruling.

**First, read the facts the sentence states.** In `SO_dataRef`, confirm that every key the Needs your action grid reads for its instrument, side, counterparty and value columns returns the Snowflake reference in BOTH mode. If any of them returns Databricks, stop and report it; do not write the sentence.

In BOTH mode only, the line above the Needs your action grid reads:

> [Databricks logo] **Fail reason** and **Fail risk** are model output, computed in Databricks. [Snowflake logo] Trades and counterparties are read from Snowflake. Both are read live, never copied here.

- The first sentence keeps today's styling: the two names bold in `#3E7396`, the rest SMALL in `#6E7885`. The second and third sentences are SMALL in `#6E7885`.
- The Snowflake logo comes from `SO_snowflakeMark`, with two spaces before it and two after, as the Databricks logo has.
- Its tooltip in BOTH mode: "Fail reason and fail risk are model output, computed in Databricks. Trades and counterparties are read from Snowflake. Both are read live."
- In SNOWFLAKE and DATABRICKS mode the line and its tooltip stay word for word as they are. The preview panel's Snowflake logo stays.

## Part 2: one clock hour per cutoff, read by both pages

The watchlist's cutoff strip counts a cutoff in its clock hour: 14:00 goes in the "14:00" block. The Supervisor runway uses the same labels but fills them by whole hours from now, so at 12:15 its "13:00" block holds cutoffs from 13:15 to 14:15. Ruling (planning chat's answer, Scott's yes, 2026-12-18): the runway counts by clock hour, as the strip does.

- **`SO_cutoffDisplay` gets one more output, `hourIndex`.** It is the whole clock hours from the start of the clock's current hour to the cutoff, worked out as the strip works it out today: in whole seconds, from an hour start built from the clock's UTC parts with `datetime()`. The clock is `asOf`, or `now()` when it is empty. `hourIndex` is null when there is no cutoff or the cutoff has passed. No other output changes.
- **The watchlist's strip reads `hourIndex`** instead of working it out itself. Null takes the place of today's -1.
- **The runway fills block h (0 to 11) with the open rows whose `hourIndex` is h,** in the same two series as today (unresolved, in remediation). "Settling later", in the line under the blocks and in the heading's tooltip, counts the rows whose `hourIndex` is 12 or more. The labels, colours, words and past-cutoff count do not change.

## Part 3: the countdown on an exact minute

`SO_cutoffDisplay` floors an exact whole-minute gap one minute short: 2h 59m exactly reads "2h 58m" (`TODO.md`). Round before the floor: `floor(round(abs(hours) * 60, 6))`. Nothing else in the rule changes.

## Part 4: the demo escalation's wait on the Supervisor page

The escalations grid's Waiting column and the oldest-wait line under the escalations tile measure from the case's `modifiedOn`. A case a process wrote has none, so the demo's own escalation always reads "0h 00m" (`TODO.md`).

- **Read the event types first.** Find the one that both escalation paths write (`SO_triageCase`'s escalate lane and `SO_escalateCase`). Do not assume its id.
- **An escalated case with no `modifiedOn` is measured from its newest event of that type.** Use one query for all such cases, by their ids. A case with neither keeps today's 0.
- **The grid's wait, its sort and the tile's oldest wait all read this one value.**

## Rules

- This session changes `SO_cutoffDisplay`, `SO_analystWatchlist` and `SO_supervisorCommand`, and nothing else. List `SO_cutoffDisplay`'s dependents with `getObjectDependents` before changing it. Check 1 covers each one.
- Consult the docs on `datetime()` and `hour()` before Part 2.
- Scott's yes, given here: delete any `zz` object this session creates. Nothing else.
- In `project.md`, record:
  - Part 1 under "Where the marks go";
  - `hourIndex` and the runway under the Supervisor page's top, and the strip under the watchlist's sharper queue;
  - the wait under the escalations.
- Close the three `TODO.md` items this answers (the minute floor, the strip-and-runway ruling, "0h 00m").
- End with NY prepared on both.

## Checks

1. **Nothing else moved.**
   - **Watchlist:** on one load in BOTH mode, before and after, every figure as `prompts/030` check 1 compared it, and the strip's twelve counts and values.
   - **Case screen:** two cases, rendered before and after.
   - **Supervisor page:** every figure but the runway's blocks, its "settling later" count and the demo escalation's wait.
   - **Every other dependent of `SO_cutoffDisplay`:** renders as before.
2. **The countdown.**
   - A gap of exactly 2h 59m reads "2h 59m".
   - None of the whole-minute gaps from 1 to 600 reads short.
   - 2h 59m 59s still reads "2h 59m".
   - With no `asOf`, on the eight cutoffs of `prompts/030` check 5, every output equals version 4's.
3. **The hour.**
   - Before the render, work out each runway hour's value another way, from the open rows' cutoffs.
   - The twelve blocks and the amount outside the window still add up to Value at risk.
   - One case whose cutoff is on the hour, read on both pages within a minute, sits under the same hour label on both.
4. **The wait.**
   - The demo escalation reads the minutes since its escalation event, not "0h 00m".
   - The standing escalations' waits are as before.
   - The tile's oldest wait is unchanged unless the demo escalation is the oldest.
5. **Logos.** BOTH: two Databricks and two Snowflake (the line's and the panel's). SNOWFLAKE and DATABRICKS: as `prompts/030` check 7. The Supervisor page's two logos are unchanged in all three modes.
6. **Page server time.** Watchlist and Supervisor page, three reads before and three after.

## Verification

Through sail, where a live session exists. Otherwise the checks join Scott's list.

- **`alex.analyst`, prepared on both:** the watchlist loads with no error. The line above Needs your action reads the BOTH sentence. The strip's counts are as before the change.
- **`sam.supervisor`, prepared on both:**
  - On the Supervisor page, the runway holds a case with an on-the-hour cutoff under the same hour label as the watchlist's strip does.
  - The demo's escalation shows a wait in minutes.
  - On the watchlist, the line above Needs your action reads the BOTH sentence.

Scott's browser list:

1. In BOTH mode, the line above Needs your action sits on one line at your width, with the Databricks logo before the first sentence and the Snowflake logo before the second.
2. The runway's twelve blocks still sit on one row.

Close out as core §10 says. Say first whether any figure moved other than the runway's blocks and the demo escalation's wait.
