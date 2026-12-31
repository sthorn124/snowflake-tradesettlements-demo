# 045 · Phase 12 · What Scott flagged in his browser on the evening of 30 December

Run after the title ruling of 2026-12-30 (BUILD_LOG session 40). There is no `prompts/044`: that change ran from text pasted into the session, and its records are in `.work/p44/`. The number is skipped so that this prompt's number and its `.work/` folder agree.

Scott went through the case screen in both mode that evening and asked for the five changes below. No mockup: each one changes a built screen in that screen's own style. **No figure, order or behaviour changes except where a part says so.**

## How to work

- **Budget:** one `testInterface` render for each interface changed (one more for each of the two fallbacks in Part 6, if it is taken), the sail reads in Checks, and the three browser measurements in Part 6. No throwaway `zz` objects. No approval is submitted, so no Prepare is needed unless the console does not read Ready.
- Read each object from NY before changing it. **If it differs from the repo copy only in the site's versioned function names** (a function name followed by `_26r` and a number), go on from the live source and say so in the close-out. For any other difference, stop and say so.
- Repo copies: the case screen's templates in `.work/p43/tpl/` with `.work/gen/p43_build.py` (copy it to `p45_build.py`); `.work/p42/SO_approvePlanCaseForm.sail` with `.work/gen/p42_rules_patch.py`. Put what this prompt deploys in `.work/p45/`.
- The generator reads `SO_planForCase.sail` and `live_SO_caseDetail_v32.sail` from its own folder. Copy both from `.work/p43/`. The plan rule does not change.
- In `SO_caseMore`, the "Expected penalty" item, the "Onward deliveries" item and the foot line are carried from the version-32 source by `@@LIVE` lines. Write them into the template for Part 5.
- Docs-search before each layout or styling edit, as core §5 asks.
- Work in both mode. Prepare using both first, unless the console reads Ready.
- No new query anywhere. Nothing here reads a platform that the page does not already read once.

## Part 1 · The trade strip leads with the instrument, and shows its ticker

In `SO_caseDetail`. Since the title ruling the ticker is nowhere on the open page, and Scott wants the name to stand out.

Line one stays one rich text field, in this order:

- the side letter, as today;
- **the name: LARGE bold `#1B2330`** (it was MEDIUM);
- **the ticker, new:** two spaces after the name, MEDIUM bold `#6E7885`. Left out when the row holds none;
- the rest ("· BUY 340,000 shares · 18.7M EUR"): MEDIUM bold as today, **in `#454F5C`** (it was `#1B2330`), so the name leads.

On the main case it reads "B  Bayer AG  BAYN GY  ·  BUY 340,000 shares  ·  18.7M EUR".

The ticker comes from the row `SO_casePlatformFacts` already reads once (`case.instrument.ticker`). Line two, the three cells, a resolved case and a past-cutoff case do not change. No fixed height.

A bigger name makes the strip taller, and Scott passed the strip as "close enough" to level with the action pane at 6 px. Part 6 measures it and says when the name drops to MEDIUM_PLUS.

## Part 2 · The written assessment's first row is labelled "Case facts"

In `SO_casePlanCard`. Today the sentences before the first labelled sentence are one row each with an empty left side. Scott: those rows do not say where they came from.

- **Those sentences become one row.** Left: the label "Case facts", in the other labels' style. Right: each sentence on its own line, as the "Past cases" row draws its sentences.
- **"Case facts" is display only.** It is not in the stored text, and no stored word changes. The rows' sentences, joined in order with their stored labels and without "Case facts", still give the stored text back.
- An assessment with no labelled sentence is one row, "Case facts". SO-36's is one (`.work/p40/checks/x2_so36_assess.txt`).
- An assessment that starts with a labelled sentence has no "Case facts" row.
- The labelled rows do not change.

## Part 3 · The chat's two buttons look the same

In `SO_caseChat`, "Draft a note to <team>" becomes SOLID, like "Add to the case notes". Size, icons, order and the strip do not change. The draft's own "Send and log on the case" and "Discard" are not touched.

## Part 4 · The dialog's link reads "Edit"

In `SO_approvePlanCaseForm`, the link "Edit the wording" reads "Edit". Same place, same behaviour, and "Reset to the agent's draft" still brings it back.

## Part 5 · The exposure card is easier to read

In `SO_caseMore`, the card EXPOSURE IF FAIL. It is shorter than the TRADE & COUNTERPARTY card beside it, and its text is small. It gets bigger type and uses the space under it.

- Card padding STANDARD (it was LESS). The heading does not change.
- **Each of the three items:**
  - label: STANDARD `#454F5C` (it was SMALL `#6E7885`);
  - figure: **LARGE** bold, in the colour it has today (it was STANDARD);
  - the line under it: STANDARD (it was SMALL), in the colour it has today, with `#6E7885` becoming `#454F5C`.
- A thin line between the items, drawn as the agent's card draws its thin lines.
- **"Onward deliveries" becomes a figure and a line,** where it was one sentence:
  - figure: "<N> in the next 2 cycles", or "None in the next 2 cycles", in the colour it has today;
  - line: "A fail on this trade may cascade.", or "A fail stays contained to this settlement."
- The "Expected penalty" item, on a case with no plan, takes the same sizes.
- The foot line across the card: STANDARD `#454F5C` (it was SMALL). Its words do not change.
- Tooltips, figures and who-pays wording do not change. No fixed height.

This card's type is outside the rail type rule, by Scott's ruling of 2026-12-30. Say so in `project.md`.

## Part 6 · Measure three things in a browser

Use the Playwright MCP's browser tools in this session, at 1440 by 800, as `alex.analyst`, on the main case. If the browser is no longer signed in, stop and ask Scott to sign in. Never type, ask for or store a password. **If the tools are not in this session or the sign-in cannot be done, say so, skip this part, and leave these looks to Scott.** No hostname, cookie or screenshot goes in the repo.

1. **The strip:** line one is on one line. Measure how far the strip's bottom edge is below the action pane's. **If it is more than 12 px, or line one takes two lines, set the name to MEDIUM_PLUS and measure once more.** Report both. Change nothing else to fix it.
2. **Trade details:** the heights of the two cards, and whether each figure in the exposure card is on one line. **If the exposure card now ends below the TRADE & COUNTERPARTY card, change its figures to MEDIUM_PLUS and measure once more.** Report both.
3. **The dialog:** "Drafted by Fail Prevention AI Agent" and "Edit" are on one line.

## Records

- **`project.md`,** in place: the trade strip's line one; the assessment panel's "Case facts" row; the chat's two buttons; the dialog's link; the exposure card; the Files line for `.work/p45/`.
- **`TODO.md`:** close the five parts of "What Scott flagged in his browser on the evening of 2026-12-30" with what was built.
- **`browser-walkthrough.md`:** bring it up to date wherever it quotes the strip's first line, "Edit the wording" or the onward deliveries sentence.

## Checks

Through sail. If a persona's session is not live, say so and skip its checks.

**As `alex.analyst`:**

1. **Main case:** line one reads "B  Bayer AG  BAYN GY  ·  BUY 340,000 shares  ·  18.7M EUR". Every other line of the strip is as before.
2. **The written assessment** opens with the row "Case facts", its sentences one a line, then the labelled rows as before. Joined in order, without "Case facts", the rows equal the stored text.
3. **SO-36,** a standing case: the written assessment is one row, "Case facts", its sentences one a line.
4. **Trade details on the main case,** the exposure card: "Each day this trade settles late", its figure and "CSDR-style penalty, paid by the seller"; "If we then deliver late to Vertex Holdings", its figure and its line; "Onward deliveries", "1 in the next 2 cycles", "A fail on this trade may cascade."
5. **A case with no onward deliveries,** if an open case has none (say which you used): "None in the next 2 cycles", "A fail stays contained to this settlement." If none has, say so and show the branch from the source.
6. **The dialog:** the link reads "Edit"; it turns "Why" and "Term" into fields, and Reset turns them back. Close it without submitting.

**As `sam.supervisor`:**

7. **The escalated demo case:** line one of the strip shows the name and the ticker.

**From the one render of `SO_caseChat` with a stand-in answer:** both buttons are SOLID.

**Last:** the console reads Ready and the main case is unapproved. Prepare using both only if it does not.

## Scott's browser checklist

Whatever Part 6 could not settle, and three looks that are his:

1. On the main case, the instrument's name stands out in the trade summary box, the ticker reads well beside it, and the box is still close enough to level with "Needs you".
2. Under Trade details, the exposure card is easy to read.
3. After a chat answer, the two buttons under "USE THIS ANSWER" are the same colour.
