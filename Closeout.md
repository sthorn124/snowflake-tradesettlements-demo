# Closeout — 2026-12-29 — prompts/040: what Scott's browser pass flagged

`prompts/040` ran in full and **all ten checks passed**: nine through sail as `alex.analyst` and `sam.supervisor`, and one render of the chat piece. It changes how four screens look. No figure, rule, process or agent changed. `prompts/041` (the speed) was not started.

NY is prepared on both: run 119, loaded 7:03 PM ET, read Ready. The main case is SO-590 and is unapproved. Ready lasts about 65 minutes from the load, so press Prepare before your looks if the console does not say Ready.

## What changed on NY

| Object | Version | Change |
|---|---|---|
| `SO_caseDetail` | 40 → 41 | Under the chevrons the page is two columns. Left: the trade strip, the Resolution card on a resolved case, the agent's card. Right: the action pane, What happened, the chat. The pane's headline is one size smaller (MEDIUM_PLUS) and its detail STANDARD |
| `SO_casePlanCard` | 7 → 8 | "Read the agent's written assessment" sits in the score box and opens a bulleted list under the score row. The old link at the foot of the card is gone |
| `SO_caseEvidence` | 7 → 8 | With the detail open, a row of two cards is a card group, so both are the same height. "Read the reply" opens under the cards, full width. No assessment link here |
| `SO_caseChat` | 4 → 5 | Under the chat field: the two buttons, the confirmation lines, the draft, then where the answer came from |
| `SO_watchlistPreviewRail` | 24 → 25 | The assessment text is gone. Two lines, "Why" and "Appian's rule". Open case and Assign are the card's last row |
| `SO_analystWatchlist` | 36 → 37 | Its case query reads `sellerFinding` and `decisionReason` for those two lines. No new query |
| `SO_approvePlanCaseForm` | 4 → 5 | "Approving sends the two messages below."; no line at the foot; "Why" and "Term" are text until "Edit the wording" is pressed |
| `SO_supervisorCommand` | 27 → 28 | The escalations grid's first column is "Trade", the trade id, linked to the case |
| `SO_EVIDENCE_CARD_WIDTH` (new constant) | 2 | Text "MEDIUM_PLUS": the width setting of the evidence's card group, which you set by eye (look 4 below) |

Every saved source read back byte-equal to its file in `.work/p40/`. `SO_caseStory`, `SO_caseMore` and `SO_caseScreenFacts` came out of the generator unchanged and were not saved.

## The checks

Outputs are in `.work/p40/checks/`.

| # | As | Result |
|---|---|---|
| 1 | `alex.analyst` | **Pass.** With the main case's row selected the panel shows no assessment paragraph, "Why / 240,000 of 340,000 shares will be delivered." and "Appian's rule / A plan that includes a borrow always needs a person, whatever the score." Assign is offered. Open case opened SO-585 |
| 2 | `alex.analyst` | **Pass.** SO-36 selected: no error, "Why / We are short the securities to deliver.", and no second line, because the case stores no rule sentence |
| 3 | `alex.analyst` | **Pass.** The trade strip holds every header word (identity, the chips Urgent and Awaiting review, the desk, the three cells). "NEEDS YOU / Approve the plan." with its detail and Approve Plan come after the strip and before "What happened" |
| 4 | `alex.analyst` | **Pass.** The link opened five points (below). Joined, they equal the stored text |
| 5 | `alex.analyst` | **Pass.** No assessment link in the evidence. "Read the reply" shows our request and the reply after the four cards. "See the 14 cases" opens the list |
| 6 | `alex.analyst` | **Pass.** New top line, no foot line, "Why" and "Term" as text, "Edit the wording" gives two fields. Approved with 80,000 and a reason: "Waiting for Stock Loan Desk to confirm the borrow." 10 s later, and 73 s after the submit the closed case with "Accepted with a change. Borrowed 80,000, not 100,000." |
| 7 | `alex.analyst` | **Pass.** Released case SO-588: the Resolution card is between the trade strip and the agent's card; the pane reads "CLOSED" |
| 8 | design account | **Pass.** One render with a stand-in answer: both buttons and the draft come before "WHERE THE LAST ANSWER CAME FROM" |
| 9 | `sam.supervisor` | **Pass.** The grid's first column is "Trade": TRD030318, TRD028734, TRD010391, TRD9DEMO02. No "SO-" number. TRD9DEMO02 opened SO-586 |
| 10 | `sam.supervisor` | **Pass.** No error. "NEEDS YOU / Decide this escalation." is the first card of the right column |

**The points of check 4, as read on SO-585:**
1. TRD9DEMO01 (BUY, 18,700,000.00 EUR, EQ_FLOW desk) with Diamond Trust is predicted to fail at 83% for insufficient securities, with cutoff 3 hours away against a broker confirmation lag of 1.15 hours, so the lag fits inside the window.
2. The counterparty is high risk tier with a historical fail rate of 0.1989, and one onward delivery of this instrument settles in the next two cycles; the trade is matched.
3. **Cortex:** Diamond Trust has 228 settlement fails in total, 87 for insufficient securities, its most common reason.
4. **Seller:** Diamond Trust will deliver 240,000 shares and will not deliver 100,000 on the settlement date.
5. **Past cases:** 9 of 14 past cases were covered by a borrow and settled on time; the other 5 settled 8.6 days late on average.

The approval in check 6 was started by `alex.analyst` (process 268492841; the Dev MCP reads its initiator as `alex.analyst`). It was on run 118, which the last Prepare replaced.

## Scott's browser checklist

Looks only. Steps 2, 3, 4, 7 and 8 of `browser-walkthrough.md` carry them.

1. **Watchlist panel** (as `alex.analyst`, the TRD9DEMO01 row selected): the two lines read at a glance, and Open case and Assign sit together inside the card.
2. **Main case:** the pane sits top right, level with the trade strip, with nothing cut off.
3. **The written assessment:** the list reads cleanly under the score.
4. **The evidence, detail open:** two cards a row, the same height. If a row shows one card a line, set `SO_EVIDENCE_CARD_WIDTH` one step narrower ("MEDIUM") in Designer and refresh. If it leaves a gap at the right, one step wider ("WIDE").
5. **The chat:** after an answer, the buttons are directly under it.
6. **Approve Plan:** no box scrolls, and the button shows without scrolling the dialog.
7. **Supervisor page** (as `sam.supervisor`): the grid's trade ids fit on one line.

## How it was done

- **The case screen is generated.** `.work/gen/p40_build.py` is a copy of `p39_build.py`; its templates are in `.work/p40/tpl/`. It gained one step: a block of template text written once can be drawn in two places, which is how the four evidence cards appear in a card group (a row of two) and in columns (a row of three) from one text.
- **The assessment's list is the stored text, split and never reworded.** Split on ". "; a sentence whose text before its first ": " is at most three words, under 25 characters and starts with a capital starts a labelled point; an unlabelled sentence after a labelled one joins it. The split was run on seven texts before the save.
- **Open case is a tag on the site's accent that carries the record link.** A button cannot hold a record link.
- **The panel's "Why" line** is the first sentence of the stored seller's finding. Where a case stores none it is `SO_fixReason`'s sentence, except on a purchase short of securities.
- **The constant's value is checked in the screen:** anything that is not one of the seven valid widths is read as "MEDIUM_PLUS", so a typo cannot take the page down.
- The watchlist, the dialog and the Supervisor page were written by `.work/gen/p40_rail_patch.py`, `p40_form_patch.py` and `p40_sup_patch.py`.

## Scope and identity

- **Dev MCP** as `scott.thorn@appian.com`, read back as a member of `SO Supervisors` and `SO Demo Admins`: full scope. Plugin 26.9.35.
- **sail as `alex.analyst`** (`SO Analysts`, desk EQ_FLOW): checks 1 to 7. One write, the approval in check 6.
- **sail as `sam.supervisor`** (`SO Supervisors`): checks 9 and 10. No write.
- **A helper agent** made check 8's one render and reported what it read.
- The runtime server, Designer, Agent Studio, deletes and throwaway objects were not used.
- **This session ran in Claude Code,** so `credits.py` was not run and `CREDITS.md` is unchanged.
- The eight interfaces, read from NY before any change, equalled their repo copies byte for byte.
- Two Prepares on both: run 118 before the checks (NY read "Not ready": your pass had approved the main case) and run 119 after them.

## Not verified

- **Layout and paint:** the seven looks above.
- **A real chat answer** and the clicks under it. A session cannot make the chat answer; step 4 of the walkthrough.
- **Snowflake-only and Databricks-only runs.** Nothing that changed depends on the mode.
- **A trade strip whose first line is longer than 58 characters,** where the chips move to the end of the line. No case read was that long.
- **The dialog's speed.** That is `prompts/041`.

## Deviations

- A helper agent made the render of check 8, to keep a large result out of the session. One render was made, as budgeted.
- Seven interface descriptions were updated, which the prompt does not ask for.
- The first save of `SO_caseDetail` was refused for a doubled comma in the template. Fixed and saved.
- The constant's first description gave the two remedies the wrong way round. Corrected (version 2) before any screen read it.
- Check 6 ran three more steps than asked, to see "Reset to the agent's draft" turn the fields back into text.
- Three reads beyond the checks: the released case's detail (two cards, one card group), SO-586's detail (three cards, columns), and SO-36's page (the link under the bar, no evidence, four unlabelled points).
- The pack's `supporting-objects.md` was read only for its Constants section.

## Rulings needed

None.

## Promotion candidates

2 new, both staged at gate 1: through sail a tag's record link is listed under the nearest text before it, not the tag's text; a hidden card inside a card group is accepted and not drawn. 1 carried candidate seen again (the sail grid selection). None promoted.

## TODO changes

- **Closed:** "What Scott flagged in his browser pass of 2026-12-29" (what this prompt builds); "NY's watchlist and Supervisor page read back with two more versioned function names than the repo copies held".
- **Added:** "Approve Plan opens slowly and the page comes back slowly after Approve" (`prompts/041`); "Scott's seven looks at what `prompts/040` built".

## BUILD_PLAN changes

`prompts/040` is marked done (2026-12-29). The browser-pass line says what is owed. `prompts/041` is still open.

## Other records

- `project.md`: the case screen's page order, trade strip, pane sizes, written assessment, evidence rows, the constant, the reply's place and the chat's order; a new entry for the watchlist's preview panel; the dialog's top line, missing foot line and "Edit the wording"; the Supervisor grid's Trade column; the generator pointer and the Files lines.
- `mockups/case_screen_v3.html`: one comment line at the top says it is superseded by the deployed screen and `case_screen_v4.html`.
- `browser-walkthrough.md`: steps 2, 3, 4, 7 and 8 name what moved.
- `BUILD_LOG.md`: session 34, with the promotion checkpoint.
