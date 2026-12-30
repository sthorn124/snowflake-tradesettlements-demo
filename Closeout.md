# Closeout — 2026-12-30 — prompts/042 built and measured; the Approve Plan dialog's height; the evidence cards' width

Three pieces of work, the same day.

1. **`prompts/042` ran in full:** Parts 1 to 6 built, all seven sail checks passed, Part 7 measured in a browser.
2. **The Approve Plan dialog was given a fixed height, EXTRA_TALL,** on Scott's word. Its button row stays in the window at both window sizes measured.
3. **`SO_EVIDENCE_CARD_WIDTH` was set to "NARROW_PLUS",** on Scott's word. At 1440 × 800 each row holds two cards of the same size that fill the row. That holds in a window 1241 px wide and wider; in a narrower one the cards are one a row.

NY is on run 126, prepared on both, loaded 3:04 PM ET. The main case is SO-625, unapproved; the escalated case is SO-626. Ready lasts until about 4:10 PM ET. No Prepare was run after piece 1, and nothing was submitted in pieces 2 and 3.

The session ran in Claude Code, so `credits.py` was not run and there is no credits line.

## The evidence cards' width (the third piece)

Scott's instruction: set the constant to "NARROW_PLUS" and change nothing else; confirm from the deployed page at 1440 × 800; report the window widths over which "NARROW_PLUS" and "NARROW" hold two cards a row.

**Changed:** `SO_EVIDENCE_CARD_WIDTH`, version 4 → 5, "MEDIUM" → "NARROW_PLUS". Nothing else.

The browser was still signed in as `alex.analyst` from the second piece, so no new sign-in was needed. Main case SO-625, detail open.

**1. The deployed page at 1440 × 800, not a probe.** Each row holds two cards of the same width and height that fill the row, with 20 px between them and nothing empty at the right.

| Row | Cards | Each card |
|---|---|---|
| 1 | Seller's reply; past cases | 383.8 × 268.0 px |
| 2 | Counterparty history; risk drivers | 383.8 × 228.8 px |

The two rows differ in height from each other, because each row is as tall as its own text.

**2. Window widths, 1920 down to 1024** (800 high; every 16 px, then every 1 px round each change).

| Value | Two cards a row, no empty column | Otherwise |
|---|---|---|
| "NARROW_PLUS", as deployed | **1241 px and wider,** up to 1920 | One a row at 1240 px and narrower |
| "NARROW", by the in-page probe | **1024 to 1396 px** | A third, empty column at 1397 px and wider |

- Both values give two full cards a row from 1241 to 1396 px.
- With "NARROW_PLUS" the cards are 320 px wide at 1241, 384 px at 1440, and 423 px from about 1568 up, where the page stops growing.
- The page stays two columns over the whole range.
- "NARROW" was read by swapping the width class in the page and putting it back. Nothing was saved, so it is not a deployed reading.

After the change, as `alex.analyst` through sail: "Show the detail" opened the four cards with their words.

Figures: `.work/p42/checks/evidence_width_browser.txt`.

## The dialog's height (the second piece)

**Kept: EXTRA_TALL.** Record type `SO Settlement Case` 40 → 43; only Approve Plan's `dialogHeight` changed. The other four actions are still AUTO.

Measured as `alex.analyst` on SO-625. Figures are pixels from the window's top.

| Height | 1440 × 800 | 1100 × 850 |
|---|---|---|
| AUTO (as it was) | Dialog 690 tall. Button's bottom at 997: 197 px below the window | Dialog 740 tall. Button's bottom at 997: 147 px below the window |
| **EXTRA_TALL (kept)** | Dialog 8 to 792. Button 734 to 772 | Dialog 15 to 835. Button 777 to 815 |
| "Full" (a trial) | Dialog 24 to 776. Button 718 to 756 | Dialog 26 to 825. Button 767 to 805 |

With EXTRA_TALL, at both sizes:

- The whole dialog, button row included, is inside the window.
- Scrolling the contents to their end leaves the title and the button exactly where they were.
- The one thing that scrolls is the form's contents, as one piece. No box inside it scrolls.

EXTRA_TALL is 820 px tall, capped at 98% of the window's height. "Full" also pins both and is shorter at both sizes. TALL, MEDIUM and SHORT were not tried. The Dev MCP names "Full" FIT; that match is from the two lists of names, not from Designer.

Figures: `.work/p42/checks/dialog_height_browser.txt`.

## prompts/042: what changed

| Object | Version | Change |
|---|---|---|
| `SO_watchlistPreviewRail` | 25 → 27 | "Why" and "Appian's rule" are SMALL bold `#454F5C` |
| `SO_caseDetail` | 42 → 45 | Trade strip: line one MEDIUM bold; chips and desk on line two; labels SMALL bold `#454F5C`, values MEDIUM bold, sub-lines STANDARD `#454F5C`; padding STANDARD. Version 45 is the Part 7 adjustment |
| `SO_casePlanCard` | 8 → 10 | The written assessment draws one row a point: label left, sentences right, a thin line between rows |
| `SO_caseChat` | 5 → 7 | The two buttons in a strip filled `#ECECFF`, headed "USE THIS ANSWER"; SOLID and OUTLINE, STANDARD size, each with an icon |
| `SO_caseEvidence` | 8 → 10 | Accepts "EXTRA_WIDE" |
| `SO_approvePlanCaseForm` | 6 → 8 | No grey line and no query of its own; "Edit the wording" on the "Drafted by" line; wider note labels; title bar and footer set fixed |
| `SO_caseNextStep` | 6 → 8 | On an escalated case a member of `SO Supervisors` gets the Record Disposition button in the pane |
| `SO_planForCase` | 10 → 11 | One more output, `assetClass` |
| `SO_EVIDENCE_CARD_WIDTH` | 3 → 4 | Description lists the eight values (the value changed later, above) |

Each interface was saved a second time for its description. No throwaway object was created and nothing was deleted, in any of the three pieces. The runtime server was not called.

Sources, templates and the checks' outputs are in `.work/p42/`. The generators are `.work/gen/p42_build.py`, `p42_rules_patch.py` and `p42_rail_patch.py`.

## prompts/042: the seven checks, through sail

| # | As | Result |
|---|---|---|
| 1 | `alex.analyst` | Pass. Main case's row selected: "Why" and "Appian's rule" with their sentences; the page data holds both labels bold in `#454F5C` |
| 2 | `alex.analyst` | Pass. The strip's two lines and three cells on SO-615, every word as before |
| 3 | `alex.analyst` | Pass. The assessment opens as five rows; joined in order they equal the stored text (743 characters). A control did not |
| 4 | `alex.analyst` | Pass. No grey line; "Drafted by Fail Prevention AI Agent"; "Edit the wording" turns Why and Term into fields and Reset turns them back |
| 5 | `alex.analyst` | Pass. 80,000 with a reason approved (process 536926132, initiator `alex.analyst`). At once: "Waiting for Stock Loan Desk…". After 60 s: closed itself, and the note names 80,000 shares |
| 6 | `alex.analyst` | Pass. Escalated SO-616: the pane has no button |
| 7 | `sam.supervisor` | Pass. Escalated SO-616: the pane has Record Disposition and it opens the form. Not submitted |

Also run as the design account: the next-step truth table (15 rows pass; the control fails on the two escalated rows), and one render of each interface changed, each with no error.

## prompts/042 Part 7: the five looks

Browser at 1440 × 800, signed in by Scott as `alex.analyst`, run 125, main case SO-620. Figures: `.work/p42/checks/part7_browser.txt`. No screenshot was taken, and no hostname or cookie is in the repo.

| Look | Result |
|---|---|
| 1. Strip against pane | Tops level. First build: the strip's bottom 20 px below the pane's. After one adjustment (`SO_caseDetail` 45): **6 px** |
| 2. The strip's two lines | Each keeps one line |
| 3. Evidence, detail open | One card a row at "MEDIUM". Settled by the third piece |
| 4. Chat | The strip and both buttons are directly under the chat field, above the platform boxes. The buttons are one above the other. A real answer; the second button named Relationship Management. Neither was pressed |
| 5. Dialog | Under AUTO the button was below the window. Settled by the second piece |

Look 1 holds for the main case as it opens at that width. The strip is the taller card because the Cutoff cell's sub-line takes two lines there.

## Deviations

- **`SO_planForCase` changed, and `prompts/042` does not list it.** The grey line's query also gave the dialog the asset class. The plan rule now returns it, which is what lets the dialog run no query. Against the old body, output by output in one evaluation, it differs in `assetClass` alone on four sets of inputs. On a fifth `usual` also differs, by the last digit of its live total.
- **The Cutoff cell's value is MEDIUM in every state,** "Resolved" and "Past cutoff" included.
- **`SO_caseDetail` was saved three times:** the build, its description, the Part 7 adjustment.
- **One trial dialog height beyond what the choice needed:** "Full", which cost two record type versions.
- **`.playwright-mcp/` is in `.gitignore`.** The browser tool writes page snapshots there; they were deleted each time.
- **The site's own address redirects to an identity provider's sign-in,** so the native sign-in page was opened for Scott, twice.
- **Seven generated files were overwritten once** by a copy of the live sources and regenerated. All eight outputs later compared equal to fresh readbacks from NY.
- **In `TODO.md`, a seven-line list of looks sat under the wrong item** and was moved under its own.

## Not verified

- "NARROW" as deployed: it was probed in the page only.
- The evidence cards on a case with more or less text than the main case's, at a window height other than 800, above 1920 or below 1024 wide, or at a browser zoom other than 100%.
- The dialog at any other window size.
- Anything in Scott's own browser.
- An approval submitted through the dialog at its new height. Only the height changed; the form was opened through sail and read.
- TALL, MEDIUM and SHORT dialog heights.
- The strip against the pane in any other state or at any other width.
- A press of either chat button in the browser.
- A Snowflake-only or a Databricks-only run.
- A bond's dialog ("Face to borrow"): no demo case with a plan is a bond.
- An open page turning by itself after an approval.

## Scott's browser checklist

As `alex.analyst` unless said. Press Prepare first if the console does not read Ready.

1. **Main case, "Show the detail", at your own window:** two cards a row, each row's two the same size. If your window is narrower than 1241 px they are one a row; say so.
2. **Approve Plan, at your own window:** "Approve and send both" is in view when the dialog opens, and the two cards scroll between the title and the button row.
3. **Watchlist,** TRD9DEMO01 row selected: "Why" and "Appian's rule" read at a glance.
4. **Main case:** the strip is readable and about level with the pane at your width.
5. **"Read the agent's written assessment":** it reads as rows, not a block.
6. **The chat,** after "Does Diamond Trust's record back up this prediction?": the "USE THIS ANSWER" strip is hard to miss, and the two buttons one above the other is acceptable.
7. **As `sam.supervisor`, TRD9DEMO02:** the pane's Record Disposition button sits under "Decide this escalation."

## Rulings needed

1. **Do you present in a window narrower than 1241 px?** If so, the evidence cards stack there. The fix is a small build that picks the card width by page width; it is not built.
2. **The "Drafted by" line takes two lines** in the dialog, the link on the second. The planning chat's view is to leave it.

## Promotion candidates

Session 36: 3 new, all staged at gate 1; 1 project note. Session 37: 1 new, staged at gate 1; 1 trigger fired and re-staged with its working form; 1 carried with more evidence. Session 38: 0 new; 1 trigger fired and re-staged at gate 5; 3 carried not exercised. None promoted.

- **Re-staged at gate 5:** a card group with `fillContainer` true is a grid with 20 px between cards; a NARROW_PLUS card is at least 320 px wide and a NARROW card at least 240 px. One site, one browser; the other six widths are not measured.
- **Re-staged with its working form:** under AUTO a record-action dialog scrolls as one piece and the form's fixed title bar and footer do nothing; under a fixed height they stay put and the contents scroll.
- **Staged:** sail names a related action once when a header shortcut and an in-page button share its name.
- **Staged:** the site's content security policy blocks `eval` in the page, so browser helpers are re-sent after each reload.
- **Project note:** the Playwright MCP writes snapshots into `.playwright-mcp/` under the working directory.

## TODO changes

- **Closed:** items 1 to 6 of "What Scott flagged in his browser pass of 2026-12-30" (item 4 by the third piece); the first two of "Three small things the evaluation of `prompts/040` found"; ""Approve and send both" is below the window when the dialog opens: the action's dialog height".
- **Added:** "Scott's looks after `prompts/042`", seven looks; "In a window narrower than 1241 px the evidence cards are one a row".
- **Changed:** item 7 of "What Scott flagged…" (one more browser reading, 5.2 s); item 1 of "Where the rest of the Approve Plan time goes" (cut); the seven looks at `prompts/040` moved under their own item.

## Other records

- **`BUILD_PLAN.md`:** `prompts/042`, the dialog's height and the constant marked done; Scott's looks and his word on a narrow window are the open items under them. `prompts/043` is not started.
- **`project.md`:** everything `prompts/042` built, the Part 7 measurements, the dialog's height with its figures, and the evidence cards as deployed with the window widths.
- **`browser-walkthrough.md`:** steps 2, 3, 4, 7 and 8 brought up to date; step 3 again after the constant was set.
- **`BUILD_LOG.md`:** sessions 36, 37 and 38 appended, each with its promotion checkpoint.
