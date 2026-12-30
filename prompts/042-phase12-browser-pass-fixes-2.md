# 042 · Phase 12 · What Scott flagged in his browser on 30 December

Run after `prompts/041`. `prompts/043` (the timing) runs after this one.

Scott looked at what `prompts/040` built, on the main case in both mode, and agreed on 2026-12-30 to the changes below. No mockup: each one changes a built screen in that screen's own style. **No figure, order or behaviour changes except where a part says so.**

## How to work

- **Budget:** one `testInterface` render for each interface changed, the sail reads in Checks, and the browser checks. No throwaway `zz` objects.
- Read each object from NY before changing it. **If it differs from the repo copy only in the site's versioned function names** (a function name followed by `_26r` and a number), go on from the live source and say so in the close-out. For any other difference, stop and say so.
- Repo copies: the case screen's templates in `.work/p41/tpl/` with `.work/gen/p41_build.py` (copy it to `p42_build.py`); `.work/p41/SO_approvePlanCaseForm.sail`; `.work/p40/SO_watchlistPreviewRail.sail`; `.work/p34/SO_caseNextStep.sail`. Put what this prompt deploys in `.work/p42/`.
- Docs-search before each layout or styling edit, as core §5 asks. That includes the icon names in Part 4.
- Work in both mode. Prepare using both first, unless the console reads Ready.

## Part 1 · The watchlist panel's two labels

In `SO_watchlistPreviewRail`, the labels "Why" and "Appian's rule" are bold in `#454F5C`, the colour of "RECOMMENDED ACTION". They stay SMALL and in sentence case. Nothing else in the panel changes.

## Part 2 · The trade strip

Scott: its labels are hard to read, and it is shorter than the action pane beside it. It gets bigger type and one more line, so it ends about level with the pane on the main case as it opens.

- **Line one:** the side letter and "Bayer AG · BUY 340,000 shares · 18.7M EUR", the text in MEDIUM bold.
- **Line two, new:** the priority chip, the status chip and "desk <desk>". They leave line one, so the 58-character branch goes.
- **The three cells,** under the thin line as today:
  - labels ("Counterparty", "Fail probability", "Cutoff"): SMALL bold `#454F5C`;
  - values: MEDIUM bold, in the colours they have today (the counterparty's name moves up from STANDARD);
  - sub-lines ("the seller", "predicted: …", the cutoff's line): STANDARD `#454F5C`.
- Card padding STANDARD.
- **No fixed `height` on either card.** Level them with type, padding and margins only (Part 7 measures it).
- A resolved case and a past-cutoff case keep their words and colours.

## Part 3 · The written assessment as rows

In `SO_casePlanCard`, the panel "THE AGENT'S WRITTEN ASSESSMENT" draws one row for each point in place of the bulleted list.

- **Left,** about a sixth of the panel's width: the point's label in SMALL bold `#1B2330`, without its colon. A point with no label has an empty left side.
- **Right:** the point's sentences in STANDARD `#454F5C`, **each sentence on its own line** with a little space between them.
- A thin line between rows, drawn as this card draws its other thin lines.
- **The split does not change,** and no word changes: the rows' sentences, joined in order with their labels, give the stored text back.

## Part 4 · The chat's two buttons

In `SO_caseChat`, the two buttons sit in a tinted strip directly under the chat field, where they are today.

- The strip: fill `#ECECFF`, headed "USE THIS ANSWER" in SMALL bold `#2322F0`.
- "Add to the case notes": SOLID, STANDARD size, with a note icon.
- "Draft a note to <team>": OUTLINE, STANDARD size, with an envelope icon.
- The strip shows when the buttons show today. What each button does, when it is disabled, the lines under it and the draft are unchanged.

## Part 5 · The Approve Plan dialog

In `SO_approvePlanCaseForm`:

- **Remove the grey line under the title** (instrument, side and quantity, counterparty, case number) **and the query that fed it.** The form then runs no query of its own.
- "Drafted by Fail Prevention AI Agent" (from the constant), without " · you can edit it".
- **"Edit the wording" moves up** to the end of that "Drafted by" line. It still hides once pressed, and "Reset to the agent's draft" still brings it back.
- "Needed by" stays on one line: give the note's labels the width for it.
- Set `isButtonFooterFixed: true` and `isTitleBarFixed: true` on the form layout. The 26.12 docs say both are already fixed in a dialog by default, and Scott's button was cut off all the same.
- **Read the record action's dialog height and width settings and report them.** Do not change them.

## Part 6 · Two small things from the evaluation of `prompts/040`

- **`SO_caseEvidence`** accepts "EXTRA_WIDE", the eighth width name in the docs, and the constant's description lists it.
- **An escalated case, for a member of `SO Supervisors`:** `SO_caseNextStep` returns the action RECORD_DISPOSITION, so the pane draws the Record Disposition button under "Decide this escalation." For anyone else the state has no action, as today. Run the rule's truth table with this row added and a control that fails.

## Part 7 · Measure the looks in a browser

Use the Playwright MCP's browser tools in this session, at a window of 1440 by 800. Read the site's hostname from the sail session file's `hostname` field with the one-line extractor and open the site. Then stop and ask Scott to sign in as `alex.analyst` in that window. Never type, ask for or store a password. **If the tools are not in this session or the sign-in cannot be done, say so, skip this part, and leave these looks to Scott.** No hostname, cookie or screenshot goes in the repo.

On the main case:

1. **Strip and pane:** the pixel positions of their bottom edges. If they are more than 8 px apart, adjust the strip's padding or margins and measure again, twice at most. Report the final difference.
2. **Line one of the strip** is on one line, and so is line two.
3. **Evidence, detail open:** how many cards each row holds at the constant's value today. Report it. Scott sets the constant.
4. **The chat:** ask "Does Diamond Trust's record back up this prediction?" and wait for the answer. The strip and its two buttons are under the chat field.
5. **The dialog:** on opening, "Approve and send both" is whole inside the window, "Needed by" is on one line, and no box scrolls. If the button is still cut off, say by how many pixels and what the dialog's settings are.

## Records

- **`project.md`,** in place: the trade strip, the assessment panel, the chat's strip, the dialog, the panel's labels, the escalated row of `SO_caseNextStep` and the actions table's note on the pane, the constant's eight values, the Files line (`.work/p42/`).
- **`TODO.md`:** close items 1, 2, 3, 5 and 6 of "What Scott flagged in his browser pass of 2026-12-30" with what was built, and close "Three small things the evaluation of `prompts/040` found" except its third.
- **`browser-walkthrough.md`:** bring steps 2, 3, 4, 7 and 8 up to date.

## Checks

Through sail. If a persona's session is not live, say so and skip its checks.

**As `alex.analyst`:**

1. **Watchlist, the main case's row selected:** "Why" and "Appian's rule" with their sentences; the stored page data holds both labels bold in `#454F5C`.
2. **Main case:** the strip's two lines and three cells, every word as before.
3. **The written assessment** opens as rows. Joined in order, they equal the stored text.
4. **The dialog:** no grey line; "Drafted by Fail Prevention AI Agent"; "Edit the wording" turns "Why" and "Term" into fields and Reset turns them back.
5. **Put 80,000 and a reason and approve.** A fresh read shows "Waiting for Stock Loan Desk…". After 60 seconds the case has closed itself and its note names 80,000 shares.
6. **The escalated demo case:** the pane has no button.

**As `sam.supervisor`:**

7. **The escalated demo case:** the pane has the Record Disposition button, and it opens the form.

**Last:** Prepare using both.

## Scott's browser checklist

Only what Part 7 could not settle, or all five of its looks if it was skipped. And one step that is his alone: set `SO_EVIDENCE_CARD_WIDTH` to "MEDIUM" in Designer, refresh the main case and press "Show the detail". Two cards a row, the same size.
