# Closeout — 2026-12-28 — prompts/035: the analyst can change the agent's draft before approving, and three small fixes

`prompts/035` is on NY. In the Approve Plan dialog the analyst can change how much to borrow and the borrow request's "Why" and "Term" lines, and must give a reason once anything differs. The case keeps the agent's proposal and what was approved side by side, and the case screen shows a change in three places. All seven checks in the prompt passed. NY is prepared on both and read Ready (run 109, loaded 11:41 PM ET; main case SO-540). What is left is Scott's browser checklist.

The session ran in Claude Code. `credits.py` was not run, so there is no credits or elapsed-time line. The context was summarized and the work carried on from the summary.

## Scope and identity

- **Dev MCP**, as `scott.thorn@appian.com`: every read, write, render, process start and both Prepares. Group readback at preflight: `SO Users` holds the groups `SO Administrators`, `SO Analysts` and `SO Supervisors`; `SO Analysts` holds `alex.analyst` alone; `SO Supervisors` holds 12 users, `sam.supervisor` and the design account among them; `SO Demo Admins` holds 10 users. Its reads are full scope.
- **sail, as `alex.analyst`** (`~/.sail-alex.analyst`, live; `SO Analysts`, desk EQ_FLOW): opened the main case SO-530, filled the Approve Plan dialog and submitted it. One write. The process it started (536925908) read back with `initiator` `alex.analyst`. Later one read of the watchlist.
- **sail, as `sam.supervisor`**: live at preflight, not used after.
- **Not used:** the runtime server, Designer, Agent Studio, any Snowflake or Databricks path but Appian record types, any delete, any throwaway object. One subagent read the process model and wrote nothing.
- **Prompt:** `prompts/035-phase12-approve-plan-editable.md`. `git pull origin main`: already up to date at `3736f26`.
- **Preflight:** plan real; design surface present; plugin 26.9.35, build `20261207-185142`, against the pin `20260930-110421` (drift, reported, not acted on; the tool says the App Market has 26.9.40); sail 26.9.35; the repo's `appian-supplemental` equals the installed copy (2026-12-08); both persona sessions live, checked by hand; the default `~/.sail` holds an expired session for another account, not touched. NY read Ready on both at the start (run 107).
- **Read before the work:** appian-supplemental `SKILL.md` and its files for interfaces, process models, expressions and record types; the pack's `SKILL.md`, process models, the interface checklist and the side-by-side layout file; the 26.12 docs for `a!integerField`, `a!paragraphField` and `a!textField`.

## What changed on NY

Versions are from readback at close-out. One rule was created; nothing was deleted.

| Object | Version | What |
|---|---|---|
| `SO Settlement Case` | 37 → 39 | Two fields: `approvedBorrowQuantity` (Integer) and `approvalReason` (EXTRA_LONG_TEXT) |
| `SO_stockLoanNoteText` (new, `…_650323`) | 1 | The borrow request's text, from the agent's note and what the analyst changed |
| `SO_planForCase` | 7 → 9 | Five optional inputs, eight new outputs; the borrow's words follow the quantity |
| `SO_approvePlanCase` | 10.0 → 15.0 | Four optional parameters; nodes 3, 4 and 7; the start form's input map |
| `SO_approvePlanCaseForm` | 3 → 4 | The editable dialog |
| `SO_caseScreenFacts` | 2 → 4 | The plan built with the two new fields |
| `SO_casePlanCard` | 5 → 7 | "one approval does both" until approval; the change line |
| `SO_caseEvidence` | 4 → 6 | "N answers" counts the cards shown |
| `SO_caseStory` | 3 → 5 | The approval row's three sentences |
| `SO_caseDetail` | 35 → 37 | The Resolution card's verdict; the case row's two fields |
| `SO_watchlistPreviewRail` | 21 → 24 | "Confidence N of 100, releases on its own at G" |

Where a version rose by two, the second is the description. `SO_watchlistPreviewRail` 23 is a save that changed nothing, sent without its description by mistake. The sources read back equal to `.work/p35/`. `SO_caseChat` and `SO_caseMore` were not saved: the generator wrote them equal to `prompts/034b`'s.

## How it works

- **The dialog.** Two cards. The left one, the reply to the seller, is read-only. The right one, the borrow request, has an integer field "Shares to borrow" opening on the agent's quantity, the note's "Why" and "Term" lines as paragraph fields opening on the agent's words, and "Borrow" and "Needed by" read-only. The second line of the plan, the subject and the "Borrow" line follow the quantity as it is typed. Once anything differs from the draft, "Why you changed it" shows and is required, and "Reset to the agent's draft" shows. The quantity is a whole number from 1 to the agent's. The button sends the process only what was changed.
- **The note's text** has one home, `SO_stockLoanNoteText`. The dialog calls it as the analyst types and `SO_planForCase` calls it for what is sent. With nothing changed the body is the agent's note, character for character. A reason becomes a fifth line, "Note from <approver>: <reason>".
- **The process** takes `borrowQuantity`, `noteWhy`, `noteTerm` and `changeReason`, all optional. It writes nothing when a quantity is given and is not from 1 to the stored short quantity. On the case it stores the approved quantity and the reason with the status; `shortQuantity` and `stockLoanNote` keep the agent's proposal. The note, the event, Stock Loan Desk's reply and the close note follow the approved quantity.
- **The case screen, after an approval with a change.** The agent's card: the borrow half is titled "Borrow 80,000 of the 100,000 short", with a USR chip, "<Approver> changed the agent's draft: borrow 80,000, not 100,000." and the reason in quotation marks under its line; the cost figure follows the quantity. "What happened": "<Name> approved the plan with one change: borrow 80,000 shares (the agent proposed 100,000). …". The Resolution card: "Accepted with a change. Borrowed 80,000, not 100,000." A case approved as written reads as before.
- **The three small fixes.** The evidence heading's "N answers" is the number of cards shown. "one approval does both" shows only until the plan is approved. The watchlist's preview panel reads "Confidence N of 100, releases on its own at G"; the watchlist's cells and the event text are unchanged.

## Verified

As the design account through the Dev MCP unless a persona is named. The printed results are in `.work/p35/checks/`.

1. **`SO_stockLoanNoteText`:** 16 rows through `validateExpression`, 16 pass. A control of two rows with one expectation wrong read pass, fail.
2. **`SO_planForCase` on the main case, before and after, no new input:** 31 of 32 outputs equal. The one that differs is `usual.totalUsd`, in its 17th significant digit (214801.06959228992 and …995): a live total this session did not change.
3. **The dialog** rendered on SO-530 with no error.
4. **The guard.** `SO_approvePlanCase` started with a quantity of 0 and of 100,001 on SO-530: both completed, and the case's status, two messages and two events read the same before and after.
5. **Approve with a change, as `alex.analyst` through sail, by filling the dialog** (80,000; "We already hold 20,000 in inventory"). The button with no reason typed was refused. Then:
   - The note: subject "Borrow request: BAYN GY, 80,000 shares, needed by 30 Dec 2026"; body "Borrow: 80,000 shares of Bayer AG …" and, last, "Note from Alex Analyst: We already hold 20,000 in inventory".
   - The case: `approvedBorrowQuantity` 80000, `approvalReason` the reason, `shortQuantity` still 100000.
   - The event: "Plan approved with a change: accept partial delivery of 240,000 shares and borrow 80,000 shares (the agent proposed 100,000 shares) for the onward delivery on 30 Dec 2026. Reason: We already hold 20,000 in inventory. Sent to Stock Loan Desk and Diamond Trust Settlements."
   - The page under 25 s after: "Borrow 80,000 of the 100,000 short"; "Alex Analyst changed the agent's draft: borrow 80,000, not 100,000."; the reason in quotation marks; "THE BORROW COSTS ~298"; "Alex Analyst approved the plan with one change: borrow 80,000 shares (the agent proposed 100,000). Two messages went out: …"; "Waiting for Stock Loan Desk".
   - The page about 60 s after: Stock Loan Desk's reply "Covered. 80,000 BAYN GY borrowed …" ("SENT 23:36 · CONFIRMED 23:36"); the close note "Closed automatically when Stock Loan Desk confirmed the borrow of 80,000 shares, under the plan approved at 23:36."; the verdict "Accepted with a change. Borrowed 80,000, not 100,000."
6. **Approve as written, on a Snowflake-only run** (run 108, main case SO-535). Before: "4 answers" over four cards, "one approval does both" shows, and no string in the render names Databricks. The approval was started through `testProcessModel` with the case id alone. After: "Borrow the other 100,000", no change line, no "one approval does both", "THE BORROW COST ~372", "Accepted as proposed."
7. **Prepare on both** (run 109): Ready, "Ready to present on Snowflake and Databricks. Loaded today at 11:41 PM by Scott Thorn."; SO-540 held at 0.45, SO-541 escalated, SO-542 to SO-544 released. **The watchlist as `alex.analyst` through sail:** the panel on the main case's row reads "Held for review / Confidence 45 of 100, releases on its own at 80".

## Not verified

- **Geometry:** the dialog's two cards side by side, the fields' heights, how the change line wraps on the agent's card.
- **A number over 100,000 typed in the browser, and "Reset to the agent's draft":** not exercised. The process's own refusal of 100,001 is check 4.
- **Edited "Why" or "Term" wording in an approval,** and a reason with the agent's quantity. The rule's handling is in check 1; the sentences "… edited the borrow request." and the event text "Plan approved with the borrow request edited: …" did not run on NY.
- **The dialog's character limits** (1,000 and 500 in the source): the one render showed none on the paragraph fields.
- **An open page updating itself** after the approval; a bond; a Databricks-only run; the new main case SO-540's page.

## Scott's browser checklist

NY is prepared on both; the main case is SO-540 (TRD9DEMO01). As `alex.analyst`:

1. Open Approve Plan: the two cards sit side by side and nothing is cut off.
2. Change the quantity to 80,000: the title, the subject and the "Borrow" line follow it, and "Why you changed it" appears and is required.
3. "Reset to the agent's draft" puts everything back and hides the reason field.
4. Type a number over 100,000: the field refuses it.
5. Approve with the change: the agent's card shows "Borrow 80,000 of the 100,000 short" and the change line, and "What happened" names the change.
6. About 45 seconds later: Stock Loan Desk confirms 80,000 and the case closes itself. The Resolution card reads "Accepted with a change."
7. On a fresh case (press Prepare again), approve without touching anything: the page reads as it does today.
8. The watchlist's side panel reads "Confidence N of 100, releases on its own at 80".

## Deviations from the prompt

- Check 1's control is two rows, not the whole table.
- Check 2 is 31 of 32 outputs, for the reason above.
- The dialog reads `SO_planForCase` again on each change while something differs. The prompt does not say how the second line and the subject follow the quantity.
- The field limits (1,000 and 500 characters) are the session's.
- `SO_planForCase` also reads the stored approved quantity and reason itself when a caller passes neither. The close note depends on it.
- A third event text, "Plan approved with the borrow request edited: …", for a change that leaves the quantity alone. The prompt words the changed-quantity case only.
- `SO_caseScreenFacts` no longer returns `evidenceCount`; "What happened" keeps the old count of sources as its own.

## Rulings needed

- **Three things `prompts/035` left** (`TODO.md`): an approval that changes only the wording, started without a reason, leaves no trace on the case (a person cannot do it through the dialog); the wording of the reason-only event text; the character limits.
- **`SO Administrators` is a member of `SO Users`** and the Security groups build parameter does not say so.
- **Still open from before:** whether the watchlist's Agent cell and the event text say "confidence"; the two settlement dates on an evening load.

## Findings

- sail 26.9.35 refused a submit the form's validation would stop, naming the empty required field. Core §4 records such a submit as "✓ Interacted" with exit 0.
- `or(right(x, 1) = {".", "!", "?"})` did not detect a trailing full stop; `find()` in ".!?" did. Seen once.
- `testProcessModel`'s `maxResponseSizeBytes` did not shorten a reply.
- As `alex.analyst`, the plan's `usual.totalUsd` is withheld (the row-security rule of 2026-12-17), seen in the process's variables.

Promotion candidates: 2 new, staged (the sail refusal; `or()` over a text and a list); 7 staged carried, one of whose triggers fired (the sail grid selection: the working form used a third time, re-staged with a new trigger); none promoted. Promotion checkpoint: current through this session's entry.

## Records

- **`project.md`**, changed in place: the Approve Plan action and process; `SO_planForCase`; the new `SO_stockLoanNoteText`; the case's two new fields; the dialog; the agent's card; the evidence heading; "What happened"; the Resolution verdict; the panel's "Confidence" line; the generator and `.work/p35/` as where the next change to the case screen starts; frame B of `mockups/case_screen_v2.html` marked built.
- **`BUILD_PLAN.md`:** the frame B item marked done, with Scott's browser checks and the three unruled points under it; the two lines on the third layout's open points brought up to date.
- **`BUILD_LOG.md`:** session 29.
- **`.work/pm_SO_approvePlanCase.md`:** the outline at version 15.0.

TODO changes:
- **Added:** "Browser checks of `prompts/035`"; "Three things `prompts/035` left that nobody has ruled on"; "`SO Administrators` is a member of `SO Users`, and the Security groups build parameter does not say so".
- **Changed:** "Three things on the third layout that a session noticed and did not change": (a) and (b) closed, (c) still open. "Does the watchlist say "confidence" too?": the panel now does; the Agent cell and the event text do not.
