# Phase 12, session 22: a "fails prevented" card under Penalties avoided, and a "$"

Scott, 2026-12-18, on the Supervisor page after `prompts/028`: the Penalties avoided card is shorter than the straight-through card, which leaves white space under it. He asked for one more stat there and a "$" on the 214.3K. He ruled out a busy card: "too much info for one KPI card". So the new card has the green card's anatomy: a label, one number, a bar, one line. Everything else is its tooltip.

No mockup, by the 2026-12-07 ruling: this adds one card to a built screen. Two objects change: `SO_penaltiesAvoidedRecent` and `SO_supervisorCommand`. No script, no agent change, no data change.

## Part 1: the rule returns three more values

`SO_penaltiesAvoidedRecent` gains three outputs, from the rows it already reads. No new query.

- `lateCount`: the rows whose `daysLate` is above 0.
- `lateDaysAvg`: the average `daysLate` of those rows.
- `lateAccruedUsd`: for each of those rows, its value in USD eq. (`SO_fxToUsd`), at the rule's rate, times its own `daysLate`; added up.

Its other outputs do not change.

## Part 2: the new card

In the outcomes row, in the left column, directly under the Penalties avoided card. A white card with a border, the straight-through card's shape and padding.

- **Label:** "PREDICTED FAILS PREVENTED · LAST 30 DAYS", small, `#6E7885`, bold.
- **Number:** the count the green card's tooltip already states (`local!avoidedCount`), at the green card's number size, in `#17715B`.
- **Bar:** 32 "▇" glyphs, as the green card's bar. `#17715B` up to round(32 × the number ÷ the total), `#A8322A` after. The total is the straight-through card's B (`local!st30Total`).
- **Line:** "of <total> flagged trades · <total − number> settled late", in `#454F5C`.
- **Tooltip:** "Cases closed in the last 30 days. Prevented means the trade settled on its intended date. The <lateCount> that settled late took <lateDaysAvg, one decimal> days on average, against the book's usual <the first tile's average days late>, and accrued about $<lateAccruedUsd, compact> in penalties. A case opens when a trade's fail risk is 50% or higher."
  - No average on the first tile: leave out "against the book's usual …".
  - `lateCount` 0: leave out that sentence.
  - The last sentence depends on check 3.
- With no case closed in the 30 days, the card does not show.

## Part 3: the "$" on the green card

- The number reads "$214.3K". The " USD eq." beside it goes.
- The label reads "PENALTIES AVOIDED · LAST 30 DAYS · USD EQ."
- The line reads "53% of the ~$403.8K this book loses to fails in a month". The clause "· N cases closed on time" goes: that count is now the new card's number.
- The tooltip and the withheld-yearly-figure state do not change.
- No other figure on the page takes a "$".

## Rules

- Change these two objects and nothing else. No figure is worked out a new way except the three new outputs.
- No new platform logo.
- No card height is set. If the left column's two cards end well above or below the straight-through card, say so in the close-out.
- Scott's yes, given here: delete any `zz` object this session creates. Nothing else.
- Record the card in `project.md`. End with NY prepared on both.

## Checks

1. **The rule.** The planning chat worked these out from `fixtures/past-cases.csv`: `lateCount` 25, `lateDaysAvg` 3.36, `lateAccruedUsd` 23,401.55. Read them on NY. A difference is a finding to report, not a number to adjust. The rule's other outputs equal what they were before.
2. **The card by hand.** Its number equals the N in the green card's tooltip. Its total equals the straight-through card's B. The bar's green cells are round(32 × number ÷ total). On a fresh Prepare that is 189 of 214, 25 late, 28 cells.
3. **The 50% sentence.** Read the fail-risk tier of every resolved case the page counts. If each is High or Critical, the tooltip keeps its last sentence. If one is not, leave the sentence out and name the case in the close-out.
4. **Nothing else moved.** Every other figure on the page equals the page before the change, on one load of the same data (`.work/gen/p28_figures.py` compares two renders). The page shows the same two logos.
5. **One read, building nothing from it.** Of the trades in the history that were scored High or Critical, what share failed? Report the figure and how it was read. If it cannot be read in two tries, say so and move on.

## Verification

Through sail, where a live session exists. Otherwise the checks join Scott's list.

- **`sam.supervisor`, prepared on both:** the page loads with no error. The green card reads "$214.3K" and its new label and line. The new card sits under it with its label, number, bar and line. The straight-through card is beside them, unchanged.

Scott's browser list:

1. The left column's two cards end about level with the straight-through card.
2. The new card's bar sits on one line, and nothing in either card is cut off.

Close out as core §10 says. Say first whether any other figure moved.
