# Phase 12, session 21: the Supervisor page gets a louder top and loses its white space

Scott, 2026-12-17, on the Supervisor page: "either open fails by reason or analyst queues should sit beneath exposure by desk where all that [white] space is. KPIs across the top are much better numbers wise...but they are kind of muted and not 'in your face'. would be great to see some cool visualizations or something that really makes the screen pop. a bar chart is not eye grabbing in 2026".

The approved design is `mockups/supervisor_command_v2.html` (Scott, 2026-12-17: "yep"). Build from it. Every figure, sub-line and tooltip on the page stays what it is today; this session changes how they are shown and where they sit. One object changes, `SO_supervisorCommand`. No script and no agent change. It can run before or after `prompts/026` and `prompts/027`.

## Part 1: two outcome cards lead the page

A row of two cards above the tiles. They replace the fifth and sixth tiles and the card STRAIGHT-THROUGH RATE BY WEEK, which goes.

- **Penalties avoided**, a card in solid `#0F5E4B` with light text:
  - "PENALTIES AVOIDED · LAST 30 DAYS", small, in `#BFE5DA`;
  - the tile's value, white, at the largest text size, with "USD eq.";
  - a bar filled to the value's share of the monthly figure, 100 at most;
  - "<P>% of the ~<monthly figure> this book loses to fails in a month · <N> cases closed on time", N being the count in the tile's tooltip.
  - When the yearly figure is withheld: no bar, and the line the tile shows then.
- **Straight-through**, a white card:
  - on the left a gauge (`a!gaugeField`, the largest size): the 30-day percentage, "target 60" under it, green `#17715B` at 60 or more and amber `#96590A` below;
  - "STRAIGHT-THROUGH · LAST 30 DAYS", small, muted;
  - "<A> of <B> cases closed with no analyst", large;
  - the four weekly figures in a row, labelled "4 wks", "3 wks", "2 wks" and "last 7 days", the last one filled green;
  - "▲ <d> points in four weeks · gate held at <G> throughout", d being the last figure minus the first. Falling: "▼", in amber. Level: "No change in four weeks".
  - When the 30-day rule returns no rows: the gauge and the count only.
- Each card keeps its tile's tooltip.

## Part 2: four filled tiles

The first four tiles, one row, same figures, sub-lines and tooltips, with larger numbers:

| Tile | Fill | Left bar |
|---|---|---|
| Predicted fails — open | white | `#8793A3` |
| Value at risk | `#E9F0F8` | `#3E6FA8` |
| Inside critical window | `#FBF0DC`, the number in `#8A5200` | `#C07A12` |
| Escalations awaiting action | solid `#A8322A` with white text and a "PAST SLA" tag while the oldest escalation has waited more than the SLA; otherwise white with the red bar | `#7C211B` |

`SO_kpiCard` is shared with the watchlist. The watchlist's tiles must look exactly as they do now.

## Part 3: the runway becomes twelve hour blocks

In CUTOFF RUNWAY, the column chart gives way to one row of twelve blocks, one per hour, from the same two series.

- Above each block its hour; the first one in bold.
- In the block, that hour's value at risk ("36.4M"), or "·" when it is zero.
- **Colour:** zero `#EEF1F5`. An hour whose value is mostly in remediation `#D9A441` with dark text. Any other hour red in three steps by its share of the largest such hour: up to a third `#F3C9C4` with dark text, up to two thirds `#DE7D74` with white, above that `#A8322A` with white.
- **Heading, right side:** "<total> USD eq." in bold, then "at risk, settling by hour".
- **One line under the blocks:** a red square "Predicted fail, unresolved (darker = more)", an amber square "In remediation", then "<amount> outside the window: <n> past cutoff, <m> settling later".
- The two sentences under today's chart move into the heading's tooltip, word for word.
- With nothing in the window, the card's empty state is as now.

## Part 4: the layout

- ANALYST QUEUES moves from the right rail to the left column, under EXPOSURE BY DESK. Its line "N in queue across M holders" moves up beside its heading.
- The right rail holds ASK ACROSS THE BOOK, then OPEN FAILS BY PREDICTED REASON.
- The escalations grid at the foot, the title lines, the column widths and everything not named here stay as they are.

## Rules

- This session changes `SO_supervisorCommand`, and `SO_kpiCard` only if Part 2 needs an optional input that defaults to today's look. Nothing else.
- No figure is worked out a new way. Each new element reads a value the page already has.
- No new platform logo. The two on the page stay where they are.
- Consult the docs before the layout edit: the gauge, the card's style and bar parameters, and how many columns a columns layout takes without stacking.
- Scott's yes, given here: delete any `zz` object this session creates. Nothing else.
- Record the page in `project.md`. End with NY prepared on both.

## Checks

1. **Every figure equals the page before the change,** on one load of the same data: the six tile values and sub-lines (two of them now in the outcome cards), the four weekly figures, the twelve hourly values and their total, the desk grid, the House line, the reasons, the queues and the escalations grid. List them side by side.
2. **The outcome cards by hand:** P is the value divided by the monthly figure; d is the fourth weekly figure minus the first; the gauge's colour follows the 60 mark.
3. **The blocks:** each hour's value is the sum of the chart's two series for that hour; each colour follows Part 3 from those values. State the expected colour of each block before the render.
4. **The escalations tile both ways:** solid red with the tag while the oldest is past the SLA; white when it is not. Show the second in a throwaway copy if NY cannot produce it.
5. **The watchlist** renders leaf for leaf as before.
6. **Logos:** the page shows the same two as before, in each data mode read.
7. **Page server time,** three reads before and three after.

## Verification

Through sail, where a live session exists. Otherwise the checks join Scott's list.

- **`sam.supervisor`, prepared on both:** the page loads with no error. He reads the two outcome cards' texts, the four tiles, the twelve blocks' values, and ANALYST QUEUES under EXPOSURE BY DESK. No card is titled STRAIGHT-THROUGH RATE BY WEEK.

Scott's browser list:

1. The two outcome cards are the same height, and the big number and the gauge are not cut off.
2. The four tiles are the same height.
3. The twelve blocks sit on one row at his width, and each value fits its block.
4. The left column no longer ends in white space beside the rail.

Close out as core §10 says. Say first whether any figure moved.
