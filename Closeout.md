# Closeout — 2026-12-17 — prompts/024: the Supervisor page's straight-through figures read the last 30 days, and the House line with them

## What the two tiles read

Readings on a fresh Prepare on both platforms (run 74), taken once the status line said Ready. `sam.supervisor` saw the same through sail.

**"Straight-through · 30 days": 63 %, "134 of 212 resolved · gate at 80".**
- The agent closed 132 of the 208 cases the desk closed in the last 30 days.
- Two of the page's four resolved cases are agent releases: SO-50 and the run's released case, SO-369.
- (132 + 2) / (208 + 4) = 63.2%.

**"Penalties avoided · 30 days": 207.9K USD eq., "of ~403.8K a month lost to fails".**
- 2,724.88 USD eq. comes from the four resolved cases: SO-41 6.17, SO-42 5.10, SO-50 2,033.29 and SO-369 680.31.
- 205,161.27 comes from the 183 cases closed on time in the last 30 days (`SO_penaltiesAvoidedRecent`).
- Together that is 207,886.15. The tooltip's count is 187.

**Once the main case is closed: about 224.3K.**
- SO-367's expected penalty is 15,174.94 EUR, which is 16,388.93 USD eq.; adding it gives 224,275.08.
- This is computed, not read: the case was left open.

**The page's other 30-day figures on that Prepare:**
- **The trend card:** "STRAIGHT-THROUGH RATE BY WEEK", with points 58, 61, 65 and 68 at "4 wks ago", "3 wks ago", "2 wks ago" and "Last 7 days", under the dashed 60% target line, ending "Gate held at 80 throughout."
- **The desk grid's STP column:** EQ_FLOW 51% (amber), FX_DESK 72%, CREDIT 66%, ETF_MM 70%.
- **The House line under the grid:** "16 open · 262.4M USD eq. · 7 inside 4h · 4 escalated · 63% straight-through". This is round 2, on Scott's ruling.

## Scope and identity

- **The session:** ran in Claude Code from `prompts/024-phase12-supervisor-last-30-days.md`, pulled at `9f32f1f`; `prompts/025` was not run. `credits.py` was not run, because Claude Code has no Kiro session store. The context was summarized once mid-session.
- **Two rounds:**
  - Round 1 ran the prompt and was pushed as `a554ddb`.
  - The planning chat then pushed `1a8e8e4`. It accepts round 1 and puts the House line into `prompts/025` as Part 4.
  - Round 2 made the House line change on Scott's ruling, "Make it 30 days", to the words of that Part 4.
- **Dev MCP:** every read, write, render and process run went through it as `scott.thorn@appian.com`. That account is in `SO Supervisors`, `SO Users` and `SO Demo Admins`, so its reads are full scope; it is not in `SO Analysts`.
- **sail, reading only:** `~/.sail-sam.supervisor` (`sam.supervisor`) on the Supervisor page, and `~/.sail-alex.analyst` (`alex.analyst`, desk EQ_FLOW) on the Cases page and the main case. Both live.
- **Not used:** the runtime server; Snowflake or Databricks except through Appian record types; Designer; Agent Studio. No script for Scott.
- **Docs:** the Line Chart and Chart Reference Line components were consulted before the chart edit.

## What changed, by object

- **`SO Past Case`** 4 → 5.
  - New field `desk` (`db205c85-fcf8-4f43-a6ee-b39cf238d6eb`, Text), empty on rows 1 to 35.
  - Rows 36 to 60 deleted by id, after a read showed all 25.
  - Rows 36 to 243 of `fixtures/past-cases.csv` inserted by id, after a read showed none of them existed.
- **`SO_pastCases`** 1 → 2. A row with `closedDaysAgo` filled is not read, so the case screen still reads rows 1 to 35 only.
- **`SO_penaltiesAvoidedRecent`** 1 → 2.
  - One query over the 30-day rows.
  - The on-time total, count and `windowDays` are as before.
  - New: `closedCount`, `agentCount`, `byWeek` and `byDesk`.
- **`SO_supervisorCommand`** 20 → 21 → **22**, from `.work/gen/p24_sup_patch.py`.
  - Version 21: the Straight-through tile, the weekly trend card, the desk STP column and its tooltip. The Penalties tile's value follows the new rows; its words did not change.
  - Version 22: the House line ends with the tile's percentage. Same words, one clause.
- **Prepare on both:** run 74, process 536925020, pressed 02:24:37 UTC.
- **Sources:** in `.work/p24/`, with the hand table of the 183 on-time rows (`on-time-hand-table.tsv`, from `.work/gen/p24_hand_table.py`).

## Checks

1. **The rows: PASS.**
   - 243 rows.
   - The 208 new rows: ids 29,016, notional 291,250,000, days late 84, days ago 2,976, note lengths 13,551, all equal to the file.
   - Rows 1 to 35 unchanged.
   - The 15 counterparty ids and names equal their records on both platforms.
2. **`SO_pastCases`: PASS.**
   - The three findings of `prompts/022` read word for word, from 14, 8 and 9 rows.
   - Summit Finance (CP0012), funding gap, BUY returns no rows and no finding. Before the filter it returned six rows and a finding.
3. **The rule: PASS.**
   - 208 closed, 132 by the agent, 183 on time.
   - By week: 29 of 50, 33 of 54, 33 of 51, 37 of 53.
   - By desk: EQ_FLOW 37 of 72, ETF_MM 28 of 40, CREDIT 21 of 32, FI_TRADING 23 of 32, FX_DESK 23 of 32.
   - Total: 205,161.27 USD eq., the same as the hand table.
   - The results were identical in all modes and with `stats`. A control with one wrong expectation failed.
   - No scaling was needed.
4. **The page after a fresh Prepare on both: PASS.** The figures are above, and each equals the counts added by hand. All four resolved cases are on EQ_FLOW.
5. **Page server time:** 3,266, 3,264 and 3,203 ms before; 3,187, 3,237 and 3,366 ms after. Version 22: 3,282 ms.
6. **Against renders saved before each change: PASS.**
   - Version 20 to 21: only the two tiles, the trend card and the STP column changed.
   - Version 21 to 22: only the House line clause changed.
   - Both comparisons also showed clock-driven text in code the edits did not touch.

## As personas, through sail (run 74)

- **`sam.supervisor`, Supervisor page:** loaded with no error.
  - The tile: "Straight-through · 30 days", "63 %", "134 of 212 resolved · gate at 80".
  - The trend card shows the chart and no "cycle on record" text.
  - STP: 51%, 72%, 66%, 70%.
  - After round 2, the House line ends "· 63% straight-through".
- **`alex.analyst`, main case SO-367:** the pane "Appian · Past cases" reads "9 of 14 past cases were covered by a borrow.", and "See the 14 cases" opens a grid showing 1-14 of 14.

## Not verified, and why

- **Geometry** is browser-only: tile heights, one-line labels, and the chart's line and labels.
- **The trend card's fallback text** (shown only when the rule returns no rows) was not rendered on the new versions; its expression is version 20's.
- **The tile's empty branch** was not rendered.
- **The Penalties tile after the main case closes** is computed, not read.

## Browser checklist for Scott (also in `TODO.md`)

NY is prepared on both (run 74; main case SO-367). As `sam.supervisor`, open the Supervisor page:
1. The six tiles are the same height. On the fifth, "Straight-through · 30 days" and "134 of 212 resolved · gate at 80" each fit one line.
2. STRAIGHT-THROUGH RATE BY WEEK draws four points joined by a line (58, 61, 65, 68) under the dashed "target 60%" line. Its labels do not overlap.
3. The desk STP column has a figure on every row: EQ_FLOW 51% (amber), FX_DESK 72%, CREDIT 66%, ETF_MM 70%. The House line under it ends "63% straight-through".
4. Hover the tile: "The share of cases closed in the last 30 days that the agent released without a person. The gate has been 80 throughout."

## Rulings needed

None from this session. **For whoever runs `prompts/025`:** Part 4's first bullet (the House line) is already done. Read the line, find the tile's percentage there, and record that instead of changing it. The prompt file is left as banked.

## Deviations

- The tile's empty line reads "nothing resolved yet" ("… today" before). The prompt did not word it.
- A week with no cases would show a gap, not 0. All four weeks have cases.
- Rows 103 and 188 went in with the file's note "Onward delivery 1 days late.", so the note lengths matched the file. The planning chat has since fixed the generator and the file (`1a8e8e4`). NY still holds the old words; `prompts/025` Part 4 writes the two notes by id.
- The House line was built in round 2 rather than in `prompts/025`, on Scott's ruling.

## Findings

- **The avoided total is 205.2K, not the prompt's estimate of about 196K.** The planning chat has since traced the gap: the estimate assumed 7.5 days late where nothing was measured, and the measured average, weighted by value, is 7.81.
- **Two renders sent at the same moment took 4.8 and 4.6 s, against 2.9 to 3.4 s one at a time.** One draw each.

## Throwaway objects

None was created. The application lists no `zz` rule or interface.

## Promotion candidates

Promotion candidates: 0 found; none promoted. No open trigger fired. Checkpoint current through session 17, round 2.

## TODO changes

- **Round 1 added:**
  - "Browser checks of `prompts/024`".
  - "The House line under the desk grid still gives the resolved cases' rate".
  - "Two of the 30-day past cases say '1 days late'".
- **The planning chat then annotated them** (`1a8e8e4`), and added the page-timing item.
- **Round 2 closed** "The House line under the desk grid still gives the resolved cases' rate" (✅, version 22). The closing note says `prompts/025` Part 4's first bullet is done.

## BUILD_PLAN.md changes

- The `prompts/024` item is marked ✅ 2026-12-17. Under it, Scott's browser checks stay open, and the House line is marked ✅ (version 22).
- The `prompts/025` item notes that Part 4 now leaves only the two notes.

## `project.md` changes

- **`SO Past Case`:** the `desk` field and the 243 rows.
- **`SO_pastCases`:** version 2.
- **`SO_penaltiesAvoidedRecent`:** version 2, its outputs and measurements.
- **The Penalties tile:** 207.9K on a fresh Prepare, 224.3K once the main case is closed.
- **New entry:** the page's 30-day straight-through figures (versions 21 and 22, the House line included).
- **Files list and fixtures line:** `.work/p24/`, the two generators, and the 243 rows.

## End state

- NY is prepared on both, run 74: "Ready to present on Snowflake and Databricks. Loaded today at 9:25 PM by Scott Thorn."
- Main case SO-367 Pending Analyst, SO-368 Escalated, SO-369 Resolved - Straight Through.
- `SO_supervisorCommand` is at version 22.
