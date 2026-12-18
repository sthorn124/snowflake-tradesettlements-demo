# Closeout — 2026-12-17 — prompts/025: two more cases the agent releases, and the cleared trades' list opens under the band

**The agent released three cases in each of the three Prepares:** run 75 (Snowflake), run 76 (Databricks) and run 77 (both). Each time it released story 03 and the two new stories, 11 and 15.

## Scope and identity
- **Claude Code.** The session ran in Claude Code, so `credits.py` was not run and there is no credits line. Its context was summarized once mid-session, and the work carried on from the summary.
- **Dev MCP** as `scott.thorn@appian.com`, which is in `SO Users`, `SO Supervisors` and `SO Demo Admins` and not in `SO Analysts`, so every Dev MCP read is full scope. Groups read back: `SO Users` 13, `SO Analysts` 1 (alex), `SO Supervisors` 12 (sam), `SO Demo Admins` 10.
- **sail**, read only:
  - `~/.sail-alex.analyst` (`alex.analyst`, EQ_FLOW);
  - `~/.sail-sam.supervisor` (`sam.supervisor`).
  - Both are live. The preflight script's sail check still fails with HTTP 500 because it passes the whole parameter cell as the site name (open TODO item).
- **Scott ran both Snowflake scripts** in Snowsight as FINSERVADMIN at Part 2's stop. The grid came back 27 of 27 PASS.
- **Not used:** the runtime server, Designer and Agent Studio. No Dev MCP write touched `SO_triageCase`, so nodes 16, 17 and 18 were not touched.
- **The prompt:** `prompts/025-phase12-more-agent-releases-and-the-recap.md`. `git pull origin main` found nothing new (`0addc3f`).
- **Preflight:**
  - Plugin 26.9.35, build `20261207-185142`, up to date. Drift against the toolchain pins as in earlier sessions; not acted on.
  - The installed appian-supplemental (2026-12-08) equals the repo's copy.
  - Docs-search answered both layout questions before the watchlist edit.

## What changed, by object
| Object | Version | Change |
|---|---|---|
| `snowflake/simulate-reset-procedures.sql` | file | Rows 11 and 15 of the predictions: 0.58 High and 0.64 High. Nothing else. |
| `snowflake/verification-summary.sql` | file | Check 09 expects five High or Critical rows, all of them stories 01, 02, 03, 11 and 15. Check 24 expects `high_or_critical=5`. |
| `SO_demoFeedRows` | 2 → 3 | The same two rows. |
| `SO_intakePlan` | 5 → 6 | Two new stories with no scripted status:<br>• 11 "straight-through 2", `funding_gap`, 480 min<br>• 15 "straight-through 3", `operational_error`, 600 min |
| `SO_demoRunState` | 7 → 8 | A story with no scripted status is never out of place. Ready still waits for its triage. |
| `SO_analystWatchlist` | 30 → 31 | The band reads "N scored low by <platform>" and "N released by the agent". A "Show / Hide the N cleared trades" link opens the list under the band, above the queues; it is closed on load. The list's column is now "How it cleared", agent releases first. The old hidden card at the foot is gone. |
| `SO Past Case` rows 103, 188 | data | Notes written by id: "Onward delivery 1 day late." |
| `packet-spec.md` | file | Five stories and ten background trades. |
| `.kiro/steering/project.md` | file | Records the five stories, the band and the list, the House line, the past-case notes, the 5 / 10 packet split, and the `.work/p25/` sources and generators. |
| `SO_supervisorCommand` | unchanged (22) | The House line already took the tile's percentage (session 17 round 2). It was recorded, not rebuilt. |

- **How rows 11 and 15 were chosen.** They are the two background equities on EQ_FLOW with the lowest-rate counterparties:
  - CP0028 Ivory Tower, 2.31%;
  - CP0046 Alpine Partners, 2.45%;
  - against a book average of 9.20%.
- **Generators:**
  - `.work/gen/p25_watchlist_patch.py` writes the watchlist;
  - `.work/gen/p25_stories_patch.py` writes the three rules;
  - `.work/gen/p25_runread.sailt` is the run reader.
- **Before and after each save:**
  - each deployed source equalled its repo copy by `cmp` before the save;
  - each saved expression equals the file sent.
- **Throwaway:** `zz_p25wlOpen` was the watchlist with the list open. It was deleted under the prompt's yes, and `getInterface` then answered 404.

## Checks
| Run | Mode | Ready line | Press → last triage | Main | Escalation | 03 | 11 | 15 |
|---|---|---|---|---|---|---|---|---|
| 75 | SNOWFLAKE | "Ready to present on Snowflake. Loaded today at 9:59 PM by Scott Thorn." | 97 s | SO-370 held 0.50 | SO-371 escalated 0.20 | SO-372 released 0.92 | SO-373 released 0.90 | SO-374 released 0.90 |
| 76 | DATABRICKS | "Ready to present on Databricks. Loaded today at 10:02 PM by Scott Thorn." | 102 s | SO-375 held 0.45 | SO-376 escalated 0.25 | SO-377 released 0.90 | SO-378 released 0.92 | SO-379 released 0.90 |
| 77 | BOTH | "Ready to present on Snowflake and Databricks. Loaded today at 10:05 PM by Scott Thorn." | 108 s | SO-380 held 0.45 | SO-381 escalated 0.30 | SO-382 released 0.92 | SO-383 released 0.90 | SO-384 released 0.90 |

- **Check 1 passed.** Each run opened five cases.
  - The six new cases and story 03 have the decision reason "Nothing in the case facts counted against this fix."
  - The main case: "The plan includes a borrow, which a person approves."
  - The escalation: "Confirmation takes 26.0h and 2.4h were left to cutoff."
- **Check 2 was not needed:** no new case was held or escalated.
- **Check 3 passed.**
  - Run 76: every assessment has its "Genie:" sentence, with fail counts equal to the history (228 / 87, 227 / 70, 49 / 13, 53 / 15, 72 / 13).
  - Run 77: all five cases have Genie's risk-driver finding, and none says unavailable.
- **Check 4 passed.** Rows 11 and 15 read 0.58 High and 0.64 High on both platforms.
- **Check 5 passed** (run 77, design account).
  - The band reads "10 scored low by Databricks · 3 released by the agent · 1 needs review · 1 escalated · Show the 13 cleared trades", with the list closed.
  - Opened, the list has 13 rows. SO-382, SO-384 and SO-383 come first, each linked to its case.
- **Check 6 passed.** On one run, version 30 against version 31, nine leaves changed:
  - the two band chips;
  - the read time and six countdowns, all changed by the clock.
  - The spacer and the link were added, and nothing was removed.
- **Check 7 passed.** On the Supervisor page:
  - the tile reads "64 %", "136 of 214 resolved · gate at 80";
  - the House line ends "· 64% straight-through".
  - Otherwise only these changed: Penalties avoided (214.3K, tooltip N 189), EQ_FLOW STP 53%, the chart's last point 69, the escalated case's id, "22 cases in scope", and the clock.
- **Check 8 passed.** Rows 103 and 188 say "1 day late.". The 208 rows' note lengths add to 13,549. The other sums are unchanged: ids 29,016, notional 291,250,000, days late 84, days ago 2,976.
- **As `alex.analyst` via sail:**
  - The band reads "3 scored low by Databricks · 3 released by the agent · 1 needs review · 1 escalated · Show the 6 cleared trades".
  - The link opened the list: 6 rows, the three agent releases first.
  - TRD9DEMO11 opened SO-383. Its Resolution card reads "… Agent proposed Treasury funding chase at auto-release score 90, releases at 80. Released by the agent without analyst review."
- **As `sam.supervisor` via sail:**
  - The watchlist band reads 10 / 3 / 1 / 1 with "Show the 13 cleared trades".
  - The Supervisor page loads with no ⚠ line. Its House line ends "· 64% straight-through", beside the tile's 64 %.

**End state:** NY is prepared on both, run 77, Ready.
- Main case SO-380: Pending Analyst.
- SO-381: Escalated.
- SO-382, SO-383 and SO-384: released by the agent.

## Not verified
- **Geometry** is for the browser checklist below.
- **A run where the agent holds or escalates story 11 or 15** did not happen. The Ready line in that state was read from the source, not on screen.
- **The Penalties tile once the main case is closed** (about 230.7K) is computed, not read.

## Browser checklist (Scott; NY is on run 77)
1. **The band.** As `sam.supervisor` or your own account, open the watchlist. The band should read "10 scored low by Databricks   3 released by the agent   1 needs review   1 escalated     Show the 13 cleared trades". Check that it stays on one line at your width, with the link at its end.
2. **The list.** Press "Show the 13 cleared trades".
   - The list should open directly under the band and push the two queues down.
   - Its line should read "10 scored low risk by Databricks, no case opened · 3 released by the agent · 13 of 15 without analyst touch".
   - The first three rows should read "· agent", then ten rows "Scored low risk, no case".
   - Press "Hide the 13 cleared trades": the list should close.
3. **One released case.** From the list, open TRD9DEMO11 (SO-383) and read it from the header to the Resolution card. The card should end "Released by the agent without analyst review."

## Deviations and findings
- **The SQL files' comments are stale.** The procedure file's "twelve background trades" comment and the verification script's header were left, because the prompt said to change nothing else in either file. What runs is right. This is a TODO item.
- **SO-383's assessment** (run 77) ends "No seller reply or past cases line was in the case context." This was seen once in 15 assessments. The agents were out of scope, so it is a TODO item for their next change.
- **`zz_p25wlOpen`'s source** was not kept; the generator writes it again.

## Promotion candidates
Promotion candidates: 0 found; none promoted. No staged trigger fired. Checkpoint current through session 18.

## TODO changes
- Added:
  - "Browser checks of `prompts/025`";
  - "One assessment says what its context did not hold";
  - "`simulate-reset-procedures.sql` still says 'twelve background trades'".
- Closed: "Two of the 30-day past cases say '1 days late'".
- Updated: "Earlier notes from the CTO's office", with what `prompts/025` built.

## BUILD_PLAN.md changes
- `prompts/025` is marked ✅ 2026-12-17.
- Under it, an open item for Scott's browser checks of `prompts/025`.
