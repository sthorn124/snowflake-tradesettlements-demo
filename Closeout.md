# Closeout — 2026-12-17 — prompts/023: Penalties avoided reads the last 30 days

## What the tile reads

**On a fresh Prepare on both (run 73, read once the status line said Ready): "Penalties avoided · 30 days", 189.8K USD eq., "of ~403.8K a month lost to fails".**
- The figure is 189,815.07 USD eq.
- 2,724.88 of it is the four resolved cases: standing cases SO-41, SO-42 and SO-50, and the run's released case SO-366.
- 187,090.19 is the 21 cases the desk closed on time in the last 30 days, from `SO_penaltiesAvoidedRecent`.
- `sam.supervisor` read the same tile through sail.

**After the main case is closed: about 206.2K.** SO-364's expected penalty is 15,174.94 EUR, which is 16,388.93 USD eq. Adding it gives 206,204.00. This is computed, not read: the prompt says not to close the main case.

## Part 1: the 2.0K, settled before any write

The released case is in the sum. On run 72, Ready, the tile read "2.7K" as `sam.supervisor` through sail and as the design account. The resolved cases added to 2,724.88 USD eq.:

| Case | Status | Counterparty, reason, asset class | Penalty |
|---|---|---|---|
| SO-41 | Resolved - Analyst | Vanguard Prime, operational error, ETF, 2,402,071 JPY | 921.61 JPY = 6.17 USD eq. |
| SO-42 | Resolved - Analyst | Liberty Trust, insufficient securities, bond, 11,101,052 JPY | 761.99 JPY = 5.10 |
| SO-50 | Resolved - Straight Through | Fortress Bank, insufficient securities, bond, 27,202,243 EUR | 1,882.68 EUR = 2,033.29 |
| SO-363 | Resolved - Straight Through | Rosewood Trust, operational error, equity, 634,800 EUR | 629.91 EUR = 680.31 |

Without SO-363 the four cases add to 2,044.56, which is the "2.0K". So session 15's reading was taken while the released case was not yet resolved, during a Prepare or before its triage finished. Which of the two was not established. Nothing in `SO_supervisorCommand`'s sum was changed for it.

**Case 50, reported and not changed:**
- Status Resolved - Straight Through; `insufficient_securities` on a SELL.
- Proposed remediation "Arrange cover borrow / partial release"; disposition "Settled - Borrow Executed".
- Since `prompts/016` such a plan goes to a person whatever it scores, so the real flow can no longer produce this case. It is a new TODO item for the planning chat and Scott.

## Scope and identity

- **Dev MCP:** every call ran as `scott.thorn@appian.com`, in `SO Supervisors`, `SO Users` and `SO Demo Admins`, so reads are full scope; not in `SO Analysts`. Read back at the start.
- **sail, reading only:**
  - `~/.sail-sam.supervisor` (`sam.supervisor`, `SO Supervisors`): the Supervisor page.
  - `~/.sail-alex.analyst` (`alex.analyst`, `SO Analysts`, desk EQ_FLOW): the Cases page and the main case.
  - Both were live. The preflight script's sail check failed with HTTP 500 as before, because it passes the build parameter's whole cell as the site name.
- **Not used:** the runtime server; any Snowflake or Databricks path except Appian record types; Designer; Agent Studio. No script for Scott.
- **Claude Code:** the session ran there, so `credits.py` was not run and there is no credits line. The context was summarized once mid-session.
- **Read:**
  - appian-supplemental `SKILL.md` 2026-12-08 (the installed copy equals the repo's) and `references/record-types.md`.
  - Appian's `appian` skill: `SKILL.md`, `references/record-types.md` and `references/tools-mcp.md`. The pack's manifest equals the plugin's `composerCommit` `09f2e130…`.
  - No docs-search: the interface edit changed one card's words and values, not its layout or styling.
- **Preflight:** plugin 26.9.35, build `20261207-185142`, App Market up to date. Drift as before, not acted on. The per-session ritual had run inside that day's Prepare (run 72).

## What changed, by object

- **`SO Past Case`** (`08e35598-…`), version 3 → 4:
  - New field `closedDaysAgo` (`67e21305-357d-49ef-884d-ebad54305fd4`, Integer), empty on rows 1 to 35.
  - Rows 36 to 60 of `fixtures/past-cases.csv`, inserted by id after a read showed none of those ids existed. The file regenerated from its script was equal to the repo's copy; it needed no scaling and no correction.
  - The 25 rows are the desk's cases closed in the last 30 days: nine other counterparties, 14 equity tickers, 21 settled on time, 7 closed by the agent. They have no dates, so the window never empties.
- **`SO_penaltiesAvoidedRecent`** (`_a-0000f0dd-89f9-8000-9c6d-011c48011c48_645643`, new, version 1), with inputs `dataMode` and `stats`.
  - It reads the rows with `closedDaysAgo` filled and at most 30 (one named value) and `daysLate` 0.
  - Each row is priced as the tile prices a resolved case: its value in USD eq., at the equity rate, times its counterparty's usual days late for its reason.
  - It returns `totalUsd`, `count` and `windowDays`.
- **`SO_supervisorCommand`** (`_a-0000f057-…_564509`), version 19 → 20, written by `.work/gen/p23_sup_patch.py`:
  - label "Penalties avoided · 30 days";
  - value: the resolved sum plus the rule's total, unit "USD eq.";
  - line under it: "of ~<yearly ÷ 12> a month lost to fails";
  - tooltip: "An estimate. N cases closed on time in the last 30 days, …" with the FX basis note;
  - `SO_failHistoryStats` is read once whether or not a case is resolved, and passed to the rule.
  - Nothing else on the page changed.
- **Not changed, as required:** rows 1 to 35, `SO_pastCases`, `SO_caseContext`, `SO_caseDetail` (its Resolution card still reads "Penalties avoided (est.)"), the standing cases, the agents, the 15 demo trades and the penalty rates.

## Checks

| Check | Result |
|---|---|
| Before the insert | The nine counterparties and 14 tickers equal their records by id, name, asset class (equity) and currency, in SNOWFLAKE and DATABRICKS mode |
| 1. The rows | PASS. 60 rows. New 25: ids 1,200, notional 250,400,000, daysLate 13, closedDaysAgo 325, note 1,528, text 3,972, as the file. Old 35 unchanged: ids 630, notional 209,180,000, daysLate 49 |
| 2. `SO_pastCases` | PASS. The three findings word for word from 14, 8 and 9 rows; no new row on any case |
| 3. The rule | PASS. 187,090.19 over 21 rows (hand table 187,090.14) in every mode, with and without `stats`. The control expecting 187,190.14 failed. Window break-test: 10 days gave 10 rows, 30 gave 21, 0 gave none |
| 4. Fresh Prepare on both | Run 73, process 268491809, pressed 01:22:18 UTC, Ready at the first read 98 s later. The tile is 2,724.88 + 187,090.19 = 189,815.07, "189.8K" |
| 5. Server time | Before: 1,929 / 2,164 / 2,010 ms. After: 1,850 / 2,672 / 2,238 ms |
| 6. Only the tile changed | PASS. 15 of 5,095 leaves changed: the tile's 4, and 11 that follow the clock (read time, waits, hours left, two runway bars where one item of about 0.27M crossed an hour) |

The rule's per-row table is in `BUILD_LOG.md`, 2026-12-17 session 16. Every row's usual days are its counterparty's own.

## As personas, through sail (run 73)

- **`sam.supervisor`, Supervisor page:** "Penalties avoided · 30 days", "189.8K USD eq.", "of ~403.8K a month lost to fails". "Straight-through today" reads "2 of 4 resolved".
- **`alex.analyst`, main case SO-364:**
  - The pane "Appian · Past cases" reads "9 of 14 past cases were covered by a borrow." and "Those settled on time. The other 5 settled 8.6 days late on average."
  - "See the 14 cases" opens the list, "showing 1-14 of 14", newest first, as in session 15. No ⚠ line.

## Not verified, and why

- **Geometry, browser-only:** whether the six tiles are the same height, whether the new label and its line each fit one line, and how the tooltip reads.
- **The withheld branch** ("N fails prevented · CSDR est.") was not rendered. It needs a partial history read, and the page's readers are full scope.
- **The tile after the main case is closed** is computed, not read.

## Browser checklist for Scott (also in `TODO.md`)

NY is prepared on both: run 73, main case SO-364.
1. As `sam.supervisor`, open the Supervisor page. The sixth tile reads "Penalties avoided · 30 days", "189.8K USD eq.", "of ~403.8K a month lost to fails". Check the six tiles are the same height, and that the label and the line under the figure each stay on one line at your width.
2. Hover the tile. It reads "An estimate. 25 cases closed on time in the last 30 days, each at a CSDR-style daily accrual for its asset class times the days its counterparty's fails for that reason have usually run late. The monthly figure is the same sum over every failed settlement in the history, per month." then the FX basis note. Check it reads well.
3. Optional: close the main case with Record Disposition. The tile should read about 206.2K.

## Rulings needed

- **Case 50:** whether it moves to a state the flow can produce, for example Resolved - Analyst with a person's disposition, or onto a fail reason the agent can release. Either changes the Straight-through tile. The planning chat proposes.

## Deviations

- The rule also returns `windowDays`, so the tile's label and tooltip take the 30 from one place.
- The tooltip's N is the resolved cases plus the rule's count, 25 on a fresh Prepare, matching the two parts of the value.

## Throwaway objects

None was created. Every read ran through `validateExpression`, and the application lists no `zz` rule or interface.

## Promotion candidates

Promotion candidates: 0 found; none promoted. No open trigger fired. Checkpoint current through session 16.

## TODO changes

- **Closed:** "The Supervisor tile read '2.0K' where a complete run should read about 2.7K", with Part 1's finding and the new tile's figures.
- **Added:**
  - "Browser checks of `prompts/023`" (the checklist above).
  - "Standing case 50 is a state the flow can no longer produce".

## BUILD_PLAN.md changes

- The `prompts/023` item is marked ✅ 2026-12-17.
- Added under it: "Scott's browser checks of `prompts/023`".

## `project.md` changes

- `SO Past Case`: the field and the 25 rows.
- What a fail costs: `SO_penaltiesAvoidedRecent`, and the tile as built in version 20 (189.8K on a fresh Prepare, 206.2K once the main case is closed).
- The files list: `.work/p23/` and the two generators.
- The fixtures line: the file now holds 60 rows.

## End state

NY prepared on both, run 73: "Ready to present on Snowflake and Databricks. Loaded today at 8:22 PM by Scott Thorn." Main case SO-364 is Pending Analyst, SO-365 Escalated, SO-366 Resolved - Straight Through.
