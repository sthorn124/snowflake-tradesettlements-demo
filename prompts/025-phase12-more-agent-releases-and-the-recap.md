# Phase 12, session 18: the agent releases three cases a run, and the watchlist says what happened to the rest

Two things from the CTO's office and Scott, 2026-12-17:

- A run scores 15 trades, opens three cases and releases one of them. "We should have some of the 12 processed by AI and auto resolved" (Scott). Two of the twelve background trades become cases the agent releases.
- The watchlist says "12 cleared by Snowflake" and lists nothing. Scott: "we want the card back but maybe it should be expandable or collapsible underneath the cleared trades banner". The list of cleared trades comes back, opening under the band.

`prompts/024` has run. This session has one stop for Scott in the middle: a Snowflake script. No agent change.

## Part 1: pick the two trades

The candidates are the four background equities on `EQ_FLOW`: rows 04, 08, 11 and 15 of `packet-spec.md` §6. Read each one's counterparty record. Take the two whose counterparties have the lowest historical fail rate. Both must be at or under the book's average rate and not in the high risk tier. If fewer than two qualify, stop and report the four.

For each of the two, change only these:

- **Fail probability and tier:** 0.58 on the lower-rate one and 0.64 on the other, both `High`. Risk factors stay the pair story 03 carries (Low Base Risk 0.02 and Normal Operations 0.01), with Counterparty Risk at 2.5 times the counterparty's rate, as the procedure already computes it.
- **A story in `SO_intakePlan`:** fail reason `operational_error` on a SELL; on a BUY, `funding_gap` for the first and `operational_error` if both are BUYs. Cutoff 480 minutes after the load for one and 600 for the other. Labels "straight-through 2" and "straight-through 3". No scripted status.

Everything else on the two rows stays: instrument, quantity, value, lag, desk, trader, matched.

**The Ready check leaves them out.** `SO_demoRunState` still waits for every story's triage to finish, and reports a story out of place only for a story that has a scripted status. A run where one of the two is held for a person still reads Ready.

## Part 2: write the change everywhere the 15 trades live

1. **Snowflake, as a script for Scott.** In `snowflake/simulate-reset-procedures.sql` change the two rows' probability and tier; the load's message then ends `high_or_critical=5`. In `snowflake/verification-summary.sql` change the checks that expect three case-opening trades to expect five, and keep the check that every other trade is under 0.5003. Change nothing else in either file.
2. **Stop.** Tell Scott to run both files in Snowsight as FINSERVADMIN, the procedures first, and to paste the summary's grid. Go on only when every row says PASS.
3. **Appian:** the two rows in `SO_demoFeedRows`, the two stories in `SO_intakePlan`, and `SO_demoRunState` as Part 1 says. `packet-spec.md` §5 and §6 say five stories and ten background trades.

## Part 3: the watchlist

In `SO_analystWatchlist`:

- **The band's words.** "N cleared by <platform>" becomes "N scored low by <platform>". "N agent-resolved" becomes "N released by the agent". The other chips stay.
- **The list opens under the band.** A link at the end of the band, "Show the N cleared trades", opens the cleared trades' grid directly under the band and above the two queues, and then reads "Hide the N cleared trades". It is closed when the page loads.
- **Above the grid, one line:** "N scored low risk by <platform>, no case opened · N released by the agent · N of N without analyst touch", with the analyst's count between the second and third as now when it is above zero.
- **The grid** keeps its columns, and "Disposition" becomes "How it cleared": "Scored low risk, no case" for a trade that opened none; the disposition and "· agent" for one the agent released; the disposition and "· analyst" for one a person closed. Agent-released rows come first, then an analyst's, then the rest, each by fail risk, highest first. A row with a case links to it, as now.
- **The old card at the foot of the page goes.** Its grid is the one that now opens under the band. No platform logo is added anywhere.

## Part 4: two leftovers from `prompts/024`

- **The House line under the desk grid** (`SO_supervisorCommand`) still ends "· 50% straight-through". That is today's resolved cases alone, under a column and a tile that read 30 days. Scott's rule of 2026-12-17: a Supervisor figure reads the last 30 days. The line takes the tile's percentage, so it ends "· 63% straight-through" on a fresh Prepare before this session's new cases. Change that one clause and nothing else on the page.
- **Two notes in `SO Past Case`.** Rows 103 and 188 say "Onward delivery 1 days late." `fixtures/past-cases.csv` now says "1 day late." Write those two notes by id from the file, after a read shows both rows hold the old words.

## Rules

- No Dev MCP write touches nodes 16, 17 or 18 of `SO_triageCase`. This session does not change that model, the agents, the lane rule or the remediation rules.
- The other thirteen demo trades do not change.
- Consult the docs before the layout edit.
- Scott's yes, given here: delete any `zz` object this session creates. Nothing else.
- Record the stories, the band, the list and the House line in `project.md`. End with NY prepared on both.

## Checks

1. **Three Prepares: Snowflake, Databricks, both.** Each opens five cases. The main case is Pending Analyst, the escalation Escalated, and story 03 Resolved - Straight Through, as before. Report each new case's lane, score and decision reason in each run. Each run's status line reads Ready. Report the seconds from the press to Ready.
2. **A new case that is not released.** If either new case is held or escalated in two of the three runs, make it an `operational_error` case in `SO_intakePlan`, prepare once more and report. That needs no script.
3. **Genie under five cases.** In the Databricks and both runs every assessment carries its "Genie:" sentence with figures. Report any that reads unavailable: five cases ask five questions in one minute.
4. **Databricks equals Snowflake** on the two changed rows: probability and tier.
5. **The band and the list,** prepared on both, as the design account: the chips read 10 scored low, 3 released by the agent, 1 needs review, 1 escalated when every new case was released. The list is closed on load. Opened, it has 13 rows, the three agent-released first, and each of those links to its case.
6. **Against a watchlist render saved before Part 3:** only the band's words, the link and the list changed. The two queues are unchanged, apart from the two new cases where one was held.
7. **The Supervisor page:** the straight-through tile reads "136 of 214 resolved" when every new case was released, and the House line ends with the tile's percentage (64% then). Against a render saved before Part 4, only that clause changed, apart from what the new cases move.
8. **The two notes:** rows 103 and 188 end "Onward delivery 1 day late.", and the 208 rows' note lengths add up to 13,549. The other sums of `prompts/024`'s check 1 are as they were.

## Verification

Through sail, where a live session exists (`sail pages settlement-ops`). Otherwise the checks join Scott's list.

- **`alex.analyst`, prepared on both:** the band's chips, reported as he sees them (his rows are one desk's). He opens the list, opens one agent-released case from it, and its Resolution card reads "Released by the agent without analyst review."
- **`sam.supervisor`, prepared on both:** the watchlist's band reads check 5's counts. The Supervisor page loads with no error, and its House line ends with the tile's percentage.

Scott's browser list:

1. The band stays on one line at his width, with the link at its end.
2. The list opens under the band and pushes the queues down, and closes again.
3. One agent-released case, opened from the list, reads well from the header to the Resolution card.

Close out as core §10 says. Say first how many cases the agent released in each of the three runs.
