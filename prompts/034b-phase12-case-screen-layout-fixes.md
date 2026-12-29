# 034b · Phase 12 · The case screen: layout fixes from Scott's browser review

Run this after `prompts/034` and before `prompts/035`. Start from the objects as `prompts/034` left them.

Scott looked at the screen `prompts/034` built, in his browser on 2026-12-28, and asked for the changes below. They change a built screen, so there is no mockup (ruling of 2026-12-07). No figure, stored value, colour, rule or process changes. Only where things sit, and a few words.

## How to work

- **The render budget is the section "Checks", and nothing more.** No throwaway `zz` copies: each piece takes `openAll`. Scott checks the layout in his browser.
- **Use the run that is loaded.** Press Prepare (using both) before the checks only if no demo main case is Pending Analyst.
- **The pieces are generated.** Copy `.work/gen/p34_build.py` to `.work/gen/p34b_build.py` and what it reads from `.work/p34/` to `.work/p34b/`. Change the templates in `.work/p34b/tpl/`. The deployed sources go in `.work/p34b/`. `prompts/035` starts from these.
- Never put a whole interface source into the conversation. Read line ranges, and pass a file path on every `updateInterface` and `updateExpressionRule` call.
- Before any layout edit, read the docs for the parameters you set (core §5).

## Part 1 · The agent's name

Set `SO_AGENT_DISPLAY_NAME` to the name the run message gives after "Agent name:". If the run message gives none, leave the constant alone and say so in the close-out.

Every screen reads the constant, so nothing else changes. Add the name it replaces to the names the generator refuses to find in a piece.

## Part 2 · The action pane's button (`SO_caseDetail`)

Today the button is beside the pane's three lines, in a side-by-side whose items are all `MINIMIZE`. It lands wherever the sentence ends, so it floats in the middle of the pane.

Put it under the three lines, as the pane's last item, aligned to the start, so its left edge is the text's left edge. The same field, style and dialog, for Approve Plan and for Record Disposition. A pane with no action is the three lines alone. The pane's fills, bar, words and colours do not change.

## Part 3 · The score row (`SO_casePlanCard`)

**Why the two boxes do not fill the card (docs, Card Group Layout, 26.12):** with `fillContainer` true, each `cardWidth` stretches only up to a maximum width. When the cards at that maximum do not fill the row, they fall back to their fixed width and the rest of the row stays empty. Two `NARROW` cards do that here. The docs give no pixel values and a session cannot see widths, so do not try another `cardWidth`.

Build the row as an `a!columnsLayout` of two columns, `2X` and `1X`, tops aligned, stacked on a phone. It then fills the card at every width.

- **Left, the agent's confidence** (fill `#F5F7FA`):
  1. the label;
  2. one row: the score ("55 of 100"), and beside it the bar with "releases on its own at <G>" under the bar;
  3. "Why this score: …" across the box's width.
- **Right, Appian's rule:** the label, the headline, the sentence.
- The bar's eleven glyphs stay on one line. Today they break across three.
- Words, colours, type sizes and every state are as today: held, released, escalated, approved, resolved by a person, and a case that stores no sentence.

Log the card group's limit as a promotion candidate.

## Part 4 · The plan's two halves (`SO_planForCase`)

The line under each half's title must fit on one line, so the two halves are the same height.

- `step1Line`: "<deliverable> of <trade quantity> settle on <d mmm>." Example: "240,000 of 340,000 shares settle on 29 Dec."
- `step2Line`: "Covers delivery to <client> on <d mmm>." Example: "Covers delivery to Vertex Holdings on 30 Dec." The wording for a case with no onward delivery does not change.

Scott's wording kept the year. At his window it would fit by a few pixels, so both lines drop the year, as the lead sentence above them already does. Every other output keeps "d mmm yyyy": the plan's lines, the messages and the event text.

## Part 5 · The borrow-cost tile (`SO_planForCase`)

`figCost`'s `line` and `lineResolved` become two lines, to match the tiles beside it:

- line one: "<short quantity with its unit> at <fee> bps a year,"
- a line break;
- line two: "over those <N> days".

Example: "100,000 shares at 30 bps a year," then "over those 8.1 days".

## Part 6 · The evidence (`SO_caseEvidence`)

- **Order, closed and open:** the seller's reply, past cases, the counterparty's history, the risk drivers. Appian's cards come first, so the two platform cards sit side by side.
- **Open:** four cards are two rows of two, Appian's row and then the platforms' row. Three or two cards are one row.
- **The history card's headline names the counterparty.** When the headline starts with a number and does not contain the counterparty's name, show " for <counterparty>" after it, closed and open. Example: "228", then "settlement fails for Diamond Trust". This is display only: the stored finding does not change. "No answer at triage." does not change.

Nothing else on these cards changes: the tags, questions, links, the count line and the written assessment.

## Records

Close out as core §10 says.

- **`project.md`:** change the case screen's entries in place. They cover the name, the pane's button, the score row and why it is columns, the two step lines, the cost line, and the evidence's order and headline.
- **`BUILD_LOG.md`:** the entry, with the card group's limit staged as a promotion candidate.
- **`TODO.md`:** Scott's browser checklist below, in place of the checks of `prompts/034` it replaces.

## Checks

As the design account unless a persona is named. One evaluation or render each. This list is the whole budget.

1. **`SO_planForCase` on the main case.** `step1Line`, `step2Line` and `figCost`'s two lines read as Parts 4 and 5 say. Every other output equals the rule's before the change.
2. **The page on the main case.** No error. Then, from the render:
   - the constant's name is in the card's header, in "What happened" and in the chat's title;
   - the pane's record action field comes after the three lines and shares no side-by-side with them;
   - the score row is a columns layout of two;
   - the closed evidence row is in the new order, and the history card reads "settlement fails for Diamond Trust".
3. **`SO_caseEvidence` with `openAll` true.** On the main case: two rows of two, in the new order. On the escalated case: its three cards in one row.
4. **The page on a released demo case and on a held standing case.** No error on either.
5. **Personas, through sail, one read each.** If a session is not live, say so and skip that read.
   - As `alex.analyst`: the main case shows the constant's name, and the pane's Approve Plan opens the dialog. Do not submit it here.
   - As `sam.supervisor`: the escalated case opens and shows the constant's name.
6. **After approval.** Approve the main case as `alex.analyst` through sail. If his session is not live, start `SO_approvePlanCase` through `testProcessModel` and say so. Render the page once inside 45 seconds and once after 60. Both times: no error and no button in the pane.
   - Inside 45 seconds the pane reads "Waiting for Stock Loan Desk to confirm the borrow."
   - After 60 it reads "…the case closed itself…", the rule's box reads "Approved by <name> · <hh:mm>", and the borrow tile's two lines sit under "THE BORROW COST".
7. **Prepare using both.** Confirm the console reads Ready, so Scott's browser has a fresh run.

## Scott's browser checklist (geometry, his to run)

As `alex.analyst`, on the main case of the run check 7 leaves.

1. The Approve Plan button sits under the pane's sentence at the left edge, and nothing floats.
2. The confidence box and the rule box together fill the card's width. The bar is on one line. Their bottoms are within about a line of each other.
3. Under "The plan", each half's line is one line, and the two halves are the same height.
4. The three tiles each have two lines of small text and are the same height.
5. The closed evidence row reads Appian, Appian, Snowflake, Databricks. "settlement fails for Diamond Trust" takes two lines.
6. "Show the detail": the two Appian cards share the first row, and Snowflake and Databricks share the second.
7. The agent's name fits on one line in the card's header and in the chat's title.
8. After Approve Plan: the pane turns grey and then green by itself, and the score row reads "Approved by Alex Analyst".
