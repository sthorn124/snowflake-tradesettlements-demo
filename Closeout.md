# Closeout — 2026-12-30 — prompts/042: what Scott flagged on 30 December, built and measured in a browser

`prompts/042` ran in full. **Parts 1 to 6 are built and all seven sail checks passed.** Part 7 ran in a browser at 1440 × 800 after Scott signed `alex.analyst` in. **Two of its five looks came back wrong, and both are Scott's to settle:**

- **The evidence cards are one a row at "MEDIUM".** A probe in the page gave two a row at "NARROW_PLUS".
- **"Approve and send both" is below the window when the dialog opens,** by 216 px. The fixed-footer setting does nothing in this dialog.

NY is prepared on both: run 126, loaded 3:04 PM ET, read Ready. The main case is SO-625, unapproved; the escalated case is SO-626. Ready lasts about 65 minutes from the load.

The session ran in Claude Code, so `credits.py` was not run and there is no credits line.

## What changed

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
| `SO_EVIDENCE_CARD_WIDTH` | 3 → 4 | Description lists the eight values. Value unchanged: "MEDIUM" |

Each interface was saved a second time for its description. No throwaway object was created and nothing was deleted. The runtime server was not called.

The deployed sources, the sources they replaced, the templates and the checks' outputs are in `.work/p42/`. The generators are `.work/gen/p42_build.py`, `p42_rules_patch.py` and `p42_rail_patch.py`.

## The seven checks, through sail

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

## Part 7: the five looks, measured

Browser: the Playwright MCP's, 1440 × 800, signed in by Scott as `alex.analyst`. Run 125, main case SO-620. The full figures are in `.work/p42/checks/part7_browser.txt`. No screenshot was taken, and no hostname or cookie is in the repo.

| Look | Result |
|---|---|
| 1. Strip against pane | Tops level. First build: the strip's bottom 20 px below the pane's. After one adjustment (`SO_caseDetail` 45): **6 px**. No second adjustment |
| 2. The strip's two lines | Each keeps one line |
| 3. Evidence, detail open | **One card a row** at "MEDIUM", each 788 px wide |
| 4. Chat | The strip and both buttons are directly under the chat field, above the platform boxes. The buttons are one above the other |
| 5. Dialog | **"Approve and send both" is not in the window.** "Needed by" is on one line. No box inside the dialog scrolls |

**Look 1.** The adjustment took out the margin under line one and the margin above the thin line. The strip is the taller card because the Cutoff cell's sub-line takes two lines in its 248 px cell. Level is for this state and width only.

**Look 3.** A probe in the page, with nothing saved, swapped the card group's width class: "NARROW_PLUS" gave two columns of 384 px and "NARROW" three. So "NARROW_PLUS" is the value to try. The constant was not changed.

**Look 4.** This was a real answer, and the second button read "Draft a note to Relationship Management", so the agent filled the note outputs. Neither button was pressed.

**Look 5.** The dialog is 690 px tall, the most its AUTO height allows at that window. Its contents are 944 px. The button's bottom is 216 px below the window's bottom edge, and the dialog scrolls 256 px to reach it. A dialog of AUTO height scrolls as one piece, footer included, so `isButtonFooterFixed` changes nothing. The action's settings, read and not changed: MEDIUM_PLUS wide, AUTO tall. A fixed dialog height on the action was not tried: the prompt said not to change it.

Also seen in the dialog: "Drafted by Fail Prevention AI Agent" with "Edit the wording" takes two lines, the link on the second. The dialog was in the page 5.2 s after the click.

## Deviations

- **`SO_planForCase` changed, and the prompt does not list it.** The grey line's query also gave the dialog the asset class. The plan rule now returns it, which is what lets the dialog run no query. The saved rule against the old body, output by output in one evaluation, differs in `assetClass` alone on four sets of inputs. On a fifth `usual` also differs, by the last digit of its live total, which varies between evaluations.
- **The Cutoff cell's value is MEDIUM in every state,** "Resolved" and "Past cutoff" included.
- **`SO_caseDetail` was saved three times:** the build, its description, the Part 7 adjustment.
- **The watchlist's panel was rendered through `SO_analystWatchlist`,** because the panel needs the page's row.
- **`.playwright-mcp/` is now in `.gitignore`.** The browser tool wrote page snapshots there; they were deleted.
- **The site's own address redirected to an identity provider's sign-in page,** so the native sign-in page was opened for Scott instead.
- **Seven generated files were overwritten once** by a copy of the live sources and regenerated. All eight outputs later compared equal to fresh readbacks from NY.
- **In `TODO.md`, a seven-line list of looks sat under the wrong item** and was moved under its own.

## Not verified

- A fixed dialog height on the Approve Plan action.
- The evidence at "NARROW_PLUS" as deployed, and whether a row's two cards are then the same height.
- The strip against the pane in any other state or at any other width.
- A press of either chat button in the browser.
- A Snowflake-only or a Databricks-only run.
- A bond's dialog ("Face to borrow"): no demo case with a plan is a bond.
- An open page turning by itself after an approval.

## Scott's browser checklist

Part 7 settled the positions. These are what is left. As `alex.analyst` unless said.

1. **In Designer, set `SO_EVIDENCE_CARD_WIDTH` to "NARROW_PLUS".** Refresh the main case and press "Show the detail". Expected: two cards a row, the same size. It reads "MEDIUM" today, which gives one a row.
2. **Watchlist,** TRD9DEMO01 row selected: "Why" and "Appian's rule" read at a glance.
3. **Main case:** the strip is readable and about level with the pane at your width.
4. **"Read the agent's written assessment":** it reads as rows, not a block.
5. **The chat,** after "Does Diamond Trust's record back up this prediction?": the "USE THIS ANSWER" strip is hard to miss, and the two buttons one above the other is acceptable.
6. **Approve Plan:** the button is below the window, as measured. Rule on the dialog's height (next section).
7. **As `sam.supervisor`, TRD9DEMO02:** the pane's Record Disposition button sits under "Decide this escalation."

## Rulings needed

1. **The Approve Plan dialog's height.** A fixed height on the record action is the untried setting; the contents would then scroll between a fixed title and footer. The other way is to cut about 150 px from the contents.
2. **The "Drafted by" line takes two lines** at 1440 wide. Small; say if it should be fixed.

## Promotion candidates

3 new, all staged at gate 1; 1 project note; 1 carried trigger fired with nothing to rule; 1 carried used in its working form; 2 carried not exercised: none promoted.

- **Staged:** in a record-action dialog of AUTO height, the form's fixed footer and title bar have no effect.
- **Staged:** a card group with `fillContainer` true is a grid whose column count follows `cardWidth`; in 788 px, MEDIUM is one column and NARROW_PLUS two.
- **Staged:** sail names a related action once when a header shortcut and an in-page button share its name; count the buttons in the stored page data.
- **Project note:** the Playwright MCP writes snapshots into `.playwright-mcp/` under the working directory.

## TODO changes

- **Closed:** items 1, 2, 3, 5 and 6 of "What Scott flagged in his browser pass of 2026-12-30"; the first two of "Three small things the evaluation of `prompts/040` found".
- **Added:** ""Approve and send both" is below the window when the dialog opens: the action's dialog height"; "Scott's looks after `prompts/042`".
- **Changed:** item 4 of "What Scott flagged…" (the value is "NARROW_PLUS"); item 7 (one more browser reading, 5.2 s); item 1 of "Where the rest of the Approve Plan time goes" (cut); the seven looks at `prompts/040` moved under their own item.

## Other records

- **`BUILD_PLAN.md`:** `prompts/042` marked done; two items added under it (the dialog's height; the constant and Scott's looks). `prompts/043` is not started.
- **`project.md`:** the trade strip, the assessment's rows, the chat's strip, the dialog, the panel's labels, the escalated row of `SO_caseNextStep` and the note under the actions table, the constant's eight values, `SO_planForCase`'s new output, and the Files line for `.work/p42/`. The Part 7 measurements are recorded where each screen is described.
- **`browser-walkthrough.md`:** steps 2, 3, 4, 7 and 8 brought up to date.
- **`BUILD_LOG.md`:** session 36 appended, with the promotion checkpoint.
