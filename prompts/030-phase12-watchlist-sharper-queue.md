# Phase 12, session 23: the watchlist's sharper queue

Scott, 2026-12-18, on the watchlist: "it reads a little plain and boring compared to the supervisor's". The approved design is `mockups/analyst_watchlist_v2.html` (Scott, 2026-12-18: "this is generally good, yes"). Build from it.

**The mockup's blue tags and the notes at its foot are annotations. Do not build them.**

Every figure, the queue's order, the batch band and its list of cleared trades stay as they are. No script, no agent change, no data change.

## Part 1: the tiles

The four tiles use `SO_kpiCard`'s headline tile, as the Supervisor page does. Same figures, sub-lines and tooltips.

| Tile | Fill | Left bar | Number | Sub-line |
|---|---|---|---|---|
| Predicted fails — open | white | `#8793A3` | as now | `#6E7885` |
| Value at risk | `#E9F0F8` | `#3E6FA8` | as now | `#3D5876` |
| Inside critical window | `#FBF0DC` | `#C07A12` | `#8A5200` | `#7A5A1E` |
| Straight-through today | `#E3F3EE` | `#17715B` | `#115C49` | `#2F6B5B` |

## Part 2: the cutoff strip

A card across the page, under the batch band and above the two queues.

- **Heading:** "YOUR CUTOFFS — NEXT 12 HOURS". On the right, muted: "pick an hour to show only its cases · pick it again to clear".
- **Twelve blocks**, one per hour from the current hour, labelled as the Supervisor page's runway labels its hours, the first in bold.
- **A block counts** the rows of Needs your action (all of them, not only the six shown) whose cutoff falls in that hour and has not passed. It shows the count, and under it those rows' value in USD eq. ("33.0M"). An hour with none shows "·".
- **Colour, by the hour's most urgent row:** inside one hour `#A8322A` with white text; inside four hours `#F2C97D` with `#3D2A00`; later `#DCE5F0` with `#2A4468`; none `#EEF1F5` with `#B4BCC8`.
- **Picking a block** shows only that hour's rows in Needs your action, all of them. The queue's heading then reads "NEEDS YOUR ACTION (<shown> of <all>) · cutoff in the <hh>:00 hour", with a "Clear" link. The picked hour's label turns bold `#2322F0`. Picking it again, or Clear, restores the queue.
- **Under the blocks,** when either count is above 0, one muted line: "<n> past cutoff · <m> beyond twelve hours".
- With no row in the twelve hours: "Nothing cuts off in the next twelve hours."

## Part 3: the queue's cells

A grid cell holds one component, so each cell below stays one rich text field.

- **Fail risk** (both queues): under the percentage and tier, a bar of ten "▇". Filled to round(percentage ÷ 10) in the colour the percentage already has; the rest `#E9EDF2`.
- **Agent:** on a row that reads "Held · N", the second line becomes the bar the preview panel draws for the score (ten cells, the gate marked). The words "below the 80 release gate" become the cell's tooltip. Every other row's cell stays as it is.
- **Cutoff:** the text stays. The cell's background follows the time left: `#FBE7E5` past cutoff or inside one hour, `#FBF0DC` inside four hours, none otherwise.
- **The countdowns update on the 30-second refresh.** `SO_cutoffDisplay` takes an optional `asOf` (empty means now), and the watchlist passes a clock that refreshes with its rows, as the case screen passes `asOf` to `SO_caseNextStep`. Every other caller is unchanged.
- **Next step** replaces Status in Needs your action. Line one: a small circle and a short label in bold ink. The circle is `#A8322A` when the case needs the reader and `#B4BCC8` when it does not. Line two: who holds the case, as now. The Escalated queue keeps its Status column.
  - The label comes from `SO_caseNextStep`, which gains a `short` output per state:

    | State | Short label |
    |---|---|
    | ASSESSING | Agent assessing |
    | APPROVE_PLAN | Approve the plan |
    | WAITING_STOCK_LOAN | Waiting on Stock Loan |
    | CLOSING | Closing |
    | CONFIRMED_OPEN, IN_REMEDIATION | Record the disposition |
    | DECIDE | Record how it settled |
    | ESCALATED | With the supervisor |
    | the three closed states | Closed |

  - The watchlist gives the rule each row's facts from what the row already holds. It runs no query per row. For the facts a row does not hold (the approval and Stock Loan Desk's reply, on a row In Remediation with a plan), it reads them for all rows together, once.
  - The rule's other outputs do not change.

## Part 4: the panel opens on the top row

When the page loads, the top row of Needs your action is selected and the preview panel shows it. It is set once: when the rows refresh, the reader's own pick stays picked. With an empty queue the panel shows its empty card, as now.

## Part 5: one Snowflake logo when the demo runs on both

Scott, 2026-12-18: "shouldn't there be at least one or two snowflake logos somewhere? remember, this is set up for both."

In the preview panel's Risk profile, the "Counterparty fail history" line carries the logo of the platform that figure is read from, when that platform is not the heading's. That happens only in BOTH mode, where the line carries the Snowflake logo. In SNOWFLAKE and DATABRICKS mode the panel is as it is today. Words and tooltips do not change. This is the only new logo.

## Part 6: one line on the Supervisor page

`prompts/029` left a question: the fails prevented card's line says "flagged trades", but SO-50, one of the resolved cases it counts, was scored Medium, and the past-case rows carry no fail risk. The planning chat's answer, 2026-12-18: claim less, and speak as the other two cards do.

- The line reads "of <total> cases closed · <late> settled late". Only "flagged trades" becomes "cases closed".
- Nothing else on the Supervisor page changes.

## Rules

- This session changes `SO_analystWatchlist`, `SO_watchlistPreviewRail`, `SO_caseNextStep` and `SO_cutoffDisplay`, and `SO_railFact` only if Part 5 needs an optional input that defaults to today's look. `SO_supervisorCommand` changes by Part 6's one line only. `SO_kpiCard` is used as it is.
- No figure is worked out a new way, except the strip's counts and sums, which add up rows the page already has.
- Consult the docs before the layout edit: a grid column's background colour, what a grid cell may hold, and a card's link.
- Scott's yes, given here: delete any `zz` object this session creates. Nothing else.
- Record the page in `project.md`. End with NY prepared on both.

## Checks

1. **Nothing else moved.** On one load of the same data, before and after: the four tiles' figures, sub-lines and tooltips; the batch band; each row's trade, instrument, counterparty, value, fail risk, agent words, countdown and holder; the queue's order; the Escalated queue.
2. **Next step.** The rule's twelve-row table still passes, and `short` is as the table above for each state. Four rows on NY: the main case reads "Approve the plan", a held standing case "Record how it settled", one In Remediation "Record the disposition", one New "Agent assessing". The main case's row and its case screen's strip name the same state.
3. **The strip.** Before the render, list each hour's count and value from the rows. The twelve counts, the past-cutoff count and the beyond-twelve-hours count add up to the queue's count. Picking an hour shows exactly that hour's rows; clearing restores the top six.
4. **The tint.** One row on each side of the one-hour mark and of the four-hour mark. Use a throwaway copy with a fixed clock if NY has no such row.
5. **The countdown.** Given two `asOf` values a minute apart, `SO_cutoffDisplay` returns two countdowns a minute apart. With no `asOf`, its output is what it was.
6. **The selection.** The page opens with the top row selected and the panel filled.
7. **Logos, with the panel open.** SNOWFLAKE: two, both Snowflake. DATABRICKS: two, both Databricks. BOTH: two Databricks, and one Snowflake on Counterparty fail history.
8. **The case screen and the Supervisor page** render as before. They share `SO_caseNextStep`, `SO_cutoffDisplay` and `SO_kpiCard`. On the Supervisor page the one difference is Part 6's words: "of 214 cases closed · 25 settled late" on a fresh Prepare.
9. **Page server time,** three reads before and three after.

## Verification

Through sail, where a live session exists. Otherwise the checks join Scott's list.

- **`alex.analyst`, prepared on both:** the page loads with no error. He reads the four tiles, the strip (his desk's rows only), and in the queue the bars, the tinted cutoffs and Next step, with "Approve the plan" on the main case. The panel is filled with the top row, and its Counterparty fail history line carries the Snowflake logo. He picks an hour, sees only its rows, and clears it.
- **`sam.supervisor`, prepared on both:** the same page with every desk's rows. The strip's counts add up to his queue's count.

Scott's browser list:

1. The queue's rows are two lines tall and even. A row whose proposed remediation wraps may be three.
2. The twelve blocks sit on one row, and each count and value fits.
3. The tinted cutoff cells are readable, also on the selected row.
4. With the page left open for a minute, the countdowns move and a row he picked stays picked.
5. The panel opens filled.

Close out as core §10 says. Say first whether any figure moved.
