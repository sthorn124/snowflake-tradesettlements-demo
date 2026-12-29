# 040 · Phase 12 · What Scott's browser pass flagged

Scott ran the ten-step pass on 2026-12-29 and every step worked. This prompt changes how four screens look. No figure, rule, process or agent changes. Speed is `prompts/041`.

**The rulings are Scott's, 2026-12-29:** "yes, as above" to the planning chat's proposals, and for the written assessment "another area where it makes sense to display it in a formatted way" (he had suggested "up by the plan or by the confidence score").

**The mockup for the case screen is `mockups/case_screen_v4.html`** (frames A to D). The other three screens are changes to built screens and have none.

## How to work

- **Budget:** the sail reads in Checks, and one `testInterface` render of `SO_caseChat` with `testAnswer`. No before-and-after comparison and no throwaway `zz` copies.
- **Save each part before starting the next,** and write one line in `BUILD_LOG.md` as you go, so a compaction loses nothing.
- Read each object from NY before changing it. **If it differs from the repo copy only in the site's versioned function names** (a function name followed by `_26r` and a number), go on from the live source and say so in the close-out. For any other difference, stop and say so.
- The case screen is generated. Copy `.work/gen/p39_build.py` and `.work/p39/tpl/` for this prompt, change the templates, save only the pieces that come out different, and put the deployed sources in `.work/p40/`.
- The other sources to start from: `.work/p38/SO_analystWatchlist.sail`, `.work/p35/SO_watchlistPreviewRail.sail`, `.work/p35/SO_approvePlanCaseForm.sail`, `.work/p38/SO_supervisorCommand.sail`.
- Prepare using both first, unless the console already reads Ready.

## Part 1 · The case screen (mockup frames A to D)

**1a. The page (`SO_caseDetail`), frame A.** Under the chevrons the page is the two columns, and nothing sits between them and the chevrons.

| Column | Top to bottom |
|---|---|
| Left, `2X` | the trade strip; the Resolution card (a resolved case only); `SO_casePlanCard` |
| Right, `1X` | the action pane; `SO_caseStory`; `SO_caseChat` |

- **The trade strip** is today's header row as two lines in one card. Line one: the side letter, the name, "· BUY 340,000 shares · 18.7M EUR", the chips and the desk. Under a thin line, three cells of equal width: Counterparty, Fail probability, Cutoff. Every word, colour and the left bar are today's.
- **The action pane** keeps its fills, its three lines and its button under them. The headline is `MEDIUM_PLUS` (it was `LARGE`) and the detail `STANDARD` (it was `MEDIUM`).
- `SO_caseMore` stays full width at the foot.

**1b. The written assessment moves to the score (`SO_casePlanCard`), frame B.**

- In the left score box, under "Why this score" (under the bar on a case that stores no such sentence): the link "Read the agent's written assessment", which reads "Hide the written assessment" while open. Closed on load. On every scored case that has a stored assessment.
- It opens one panel under the score row, across the card's width, above the plan: fill `#F5F7FA`, the heading "THE AGENT'S WRITTEN ASSESSMENT" (`SMALL` bold `#6E7885`) with the agent's run time, then a bulleted list.
- **The list is the stored text, split and never reworded:**
  - Split into sentences on ". " and give each back its full stop.
  - A sentence starts with a label when the text before its first ": " is at most three words, under 25 characters, and starts with a capital ("Cortex:", "Genie:", "Seller:", "Past cases:"). It starts a new point, with the label bold in `#1B2330`.
  - A sentence with no label that follows a labelled one joins that point. Sentences before the first label are one point each.
  - Text `STANDARD`, `#454F5C`.
- **Take the old one out:** the link and block at the foot of `SO_caseEvidence`, and the stand-alone link `SO_casePlanCard` shows on a case with no stored findings. On such a case the evidence and the thin line above it do not show.

**1c. Evidence cards of one height (`SO_caseEvidence`), frame C.**

- With the detail open, **a row of two cards is one `a!cardGroupLayout`** (`fillContainer` true, `cardHeight` "AUTO"), so both cards take the taller one's height. A row of three stays three columns as today.
- The group's `cardWidth` is a new Text constant, **`SO_EVIDENCE_CARD_WIDTH`**, value "MEDIUM_PLUS". Its description lists the valid values and says Scott sets it by eye. The docs give no pixel widths for a card group, so check appian-supplemental for a measured one and start from that if it has one.
- **"Read the reply" opens our request and the reply under the cards,** full width, above the list of past cases, and reads "Hide the reply" while open. Today it opens inside the seller's card, which would stretch both cards of the row.

**1d. The chat's buttons go under the answer (`SO_caseChat`), frame D.** Under the chat field, in this order: the two buttons; the confirmation and failure lines; the draft note; then "WHERE THE LAST ANSWER CAME FROM" and the platform boxes. Nothing else changes.

## Part 2 · The watchlist's preview panel

`SO_watchlistPreviewRail`, and `SO_analystWatchlist` only to hand it two more stored fields.

- **The block of assessment text goes.** The AI line (chip, agent's name, time) stays. Under it, two labelled lines in the panel's own label-and-value style (label `SMALL` `#6E7885`, value `STANDARD` `#1B2330`):
  - **"Why":** the first sentence of the case's stored `sellerFinding`. Where the case stores none: `SO_fixReason`'s sentence, except on a purchase predicted to fail for insufficient securities, where that sentence needs a count of onward deliveries the watchlist does not read. No sentence: no line.
  - **"Appian's rule":** the case's stored `decisionReason`. None stored: no line.
- The watchlist reads `sellerFinding` and `decisionReason` in the case query it already runs and passes them in the row. **No new query.**
- **Open case and Assign** become the Recommended action card's last row, under a thin line, side by side at the left. Open case first, as the main button: white bold text on the site's accent. A button widget cannot hold a record link, so draw it with a component that can (default: one `a!tagItem` with `backgroundColor` "ACCENT" and the record link; check docs-search). Assign beside it in the record action's "TOOLBAR" style. The unframed strip under the card goes. Who is offered Assign does not change.

## Part 3 · The Approve Plan dialog

`SO_approvePlanCaseForm`. What is submitted does not change.

- The line under the title reads **"Approving sends the two messages below."**
- **The grey line at the foot goes** ("Both are sent when you approve and logged under your name. …").
- **"Why" and "Term" open as plain text,** drawn as "Borrow" and "Needed by" are. Under the note's lines, a link **"Edit the wording"** turns both into paragraph fields (`height` "MEDIUM", required, the same saves) and is then hidden. "Reset to the agent's draft" puts them back as text.
- "Shares to borrow" and "Why you changed it" stay fields, as today.

## Part 4 · The Supervisor page's escalations grid

`SO_supervisorCommand`. The first column is **"Trade"**: the row's trade id, bold, linked to the case as the case number is today, width `NARROW_PLUS`. The case number is not shown. The rows already carry `tradeId`.

## Records

**`project.md`,** in place, as the current state: the case screen's page order, trade strip and pane sizes; where the written assessment opens and how it is split; the open evidence rows, the constant, and where the reply opens; the chat card's order; the panel's two lines and its button row; the dialog's top line, missing foot line and "Edit the wording"; the grid's Trade column; the generator pointer and the Files line (`.work/p40/`, `mockups/case_screen_v4.html`).

**`mockups/case_screen_v3.html`:** one comment line at the top saying it is superseded by the deployed screen and `case_screen_v4.html`, with the date.

**`TODO.md`:** close what this builds in "What Scott flagged in his browser pass of 2026-12-29". The speed part stays open for `prompts/041`.

**`browser-walkthrough.md`:** bring the pass's steps in line where a word or place changed.

## Checks

Through sail. If a persona's session is not live, say so and skip its checks.

**As `alex.analyst`:**

1. **Watchlist, the main case's row selected:** the panel shows no assessment paragraph; it shows "Why" and "Appian's rule" with their sentences; Open case opens the case; Assign is offered.
2. **A standing case awaiting review selected (SO-36):** the panel reads with no error, and shows no line it has no sentence for.
3. **The main case as it opens:** the pane's words ("NEEDS YOU", "Approve the plan.", its detail, Approve Plan) come before "What happened" and after the trade strip in page order; the strip holds all of today's header words.
4. **"Read the agent's written assessment":** opens the list. Give the points as read. Each labelled point starts with its label, and joining the points gives the stored text.
5. **"Show the detail":** no written-assessment link in the evidence; "Read the reply" shows our request and the reply after the four cards; "See the 14 cases" still opens the list.
6. **Approve Plan:** the dialog's top line is the new one; the foot line is gone; "Why" and "Term" are text; "Edit the wording" turns them into two fields. Then put 80,000 in "Shares to borrow", type a reason and approve. A fresh read shows "Waiting for Stock Loan Desk…", and one after 60 seconds the closed case with "Borrowed 80,000, not 100,000."
7. **A released case from "Show the cleared trades":** the Resolution card comes after the trade strip and before the agent's card; the pane reads "CLOSED".
8. **`SO_caseChat` with `testAnswer`** (one render, design account): both buttons come before "WHERE THE LAST ANSWER CAME FROM".

**As `sam.supervisor`:**

9. **Supervisor page:** the escalations grid's first column is "Trade" and holds trade ids, TRD9DEMO02 among them, and no "SO-" number. TRD9DEMO02 opens the escalated case.
10. **That case:** the pane ("NEEDS YOU", "Decide this escalation.") is the first thing in the right column, and the page reads with no error.

**Last:** Prepare using both again, so the main case is unapproved for Scott's pass.

## Scott's browser checklist

Looks only. Everything else is checked above.

1. **Watchlist panel:** the two lines read at a glance, and Open case and Assign sit together inside the card.
2. **Main case:** the pane sits top right, level with the trade strip, with nothing cut off.
3. **The written assessment:** the list reads cleanly under the score.
4. **The evidence, detail open:** two cards a row, the same height. If a row shows one card a line, set `SO_EVIDENCE_CARD_WIDTH` one step narrower ("MEDIUM") in Designer and refresh. If it leaves a gap at the right, one step wider ("WIDE").
5. **The chat:** after an answer, the buttons are directly under it.
6. **Approve Plan:** no box scrolls, and the button shows without scrolling the dialog.
7. **Supervisor page:** the grid's trade ids fit on one line.
