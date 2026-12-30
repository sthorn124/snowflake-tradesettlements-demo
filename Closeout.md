# Closeout — 2026-12-29 — prompts/041: Approve Plan opens and returns faster

`prompts/041` ran in full and **all six checks passed**. It was built as written. **The measured gain is small:** through sail the dialog opens as fast as it did before, and the page comes back about a second sooner. No screen changed what it shows. No copy of platform data is kept: every read of Snowflake and Databricks is still live.

NY is prepared on both: run 122, loaded 8:51 PM ET, read Ready. The main case is SO-605 and is unapproved. Ready lasts about 65 minutes from the load, so press Prepare before your looks if the console does not say Ready.

## The seconds, before and after

As `alex.analyst` through sail, timed by the shell's clock. Before: run 120, main case SO-595. After: run 121, main case SO-600 (the same trade and counterparty).

| What | Before | After |
|---|---|---|
| **Opening the Approve Plan dialog** (three times) | 4.71 / 4.34 / 4.58 s | 4.84 / 4.38 / 4.28 s |
| **"Approve and send both"**, 80,000 and a reason, until sail has the record page again | 4.38 s | 4.30 s |
| **Re-reading the case page after it** | 6.00 s | 5.16 s |
| Submit and re-read together | 10.4 s | 9.5 s |
| Opening the main case from the watchlist | 6.34 s | 5.25 s |
| Typing 80,000 into "Shares to borrow" | 1.90 s | 1.19 s |

sail's submit does not fetch the page again, so "the page coming back" is the submit plus a re-read. A browser does both in one step. What it spends is yours to see.

## Why the gain is small

- **The read the prompt set out to remove is cheap.** The counterparty's fail history takes 0.1 to 0.2 s. Leaving it out of the dialog and of the process does not show on the clock.
- **About 2.6 s of every dialog open is not the form.** The Add Comment dialog, a form with one field, opened in 3.22 / 2.59 / 2.58 s on the same case. Approve Plan's own share of an open is about 1.5 to 2 s.
- **The cut that did pay is on the page.** The plan rule read the case a second time on every page evaluation, 0.5 to 1.0 s. The page now hands it the row it already holds.
- **Part of the server-time gain is the site, not the change.** `SO_planForCase(caseId)` runs the same code before and after and read 1.3 to 2.7 s before and 0.9 to 1.1 s after.

## The timing table

Server time as the design account, in ms. Three runs in a row, in the order run; nothing is averaged. Slowest first. Every figure with its notes is in `.work/p41/checks/timings.md`.

| What | Before | After |
|---|---|---|
| The case page, `SO_caseDetail` | 6,521 / 4,925 / 4,332 | 5,175 / 4,040 / 3,563 |
| Trade details, `SO_caseMore` alone (it then reads the page's facts itself) | 3,389 / 3,153 / 3,693 | 2,446 / 3,041 / 2,444 |
| The page's facts, `SO_caseScreenFacts(caseId)` | 2,736 / 2,542 / 2,421 | 1,544 / 2,495 / 1,928 |
| The dialog, `SO_approvePlanCaseForm` | 2,608 / 2,858 / 2,405 | 1,928 / 1,402 / 1,422 |
| The plan rule, `SO_planForCase(caseId)` | 2,704 / 1,313 / 2,197 | 1,085 / 1,070 / 893 |
| The plan rule, light, as the dialog and node 3 now call it | not there | 636 / 807 / 708 |
| The plan rule with the mode given | 968 / 880 / 1,046 | 718 / 1,028 / 700 |
| The plan rule's read of the case | 705 / 951 / 1,033 | 504 / 949 / 795 |
| The plan rule as the page called it (mode and fail history given) | 741 / 722 / 891 | cannot be called alone now |
| `SO_remediationForCase` | 362 / 374 / 410 | 633 / 520 / 404 |
| `SO_usualDaysLate` (the fail history) | 103 / 141 / 208 | 142 / 111 / 146 |
| `SO_firstOnwardDelivery` | 156 / 147 / 117 | 107 / 78 / 91 |
| `SO_onwardDeliveries` | 76 / 111 / 77 | 102 / 121 / 121 |
| `SO_pastCases` | 21 / 19 / 81 | 22 / 19 / 20 |
| `SO_dataMode` | 12 / 12 / 9 | 32 / 10 / 14 |
| `SO_penaltyAccrual` | 2 / 2 / 3 | 2 / 2 / 2 |
| The approval's chained steps: process start to the Plan Approved event | 1.36 s (1.03 s of it node 3) | 1.18 s |

- **The first run of the case page is 1 to 1.6 s above the other two, both times.** A presenter opens each page once, so the first figure is the one seen. Opening the main case once before a showing avoids it.
- **Two rows are substitutes.** An expression cannot time its own parts (`now()` holds one value for a whole evaluation). The plan rule's read of the case is the rule on the run's escalated case, where it returns null straight after that read. `SO_caseMore`'s own read of the recent fails was not timed alone; by difference it is 0.5 to 1.3 s.

## What changed on NY

| Object | Version | Change |
|---|---|---|
| `SO_planForCase` | 9 → 10 | Two optional inputs. `light`: true leaves out the fail history and the penalty, and seven outputs are then null (`usual`, `borrowCost`, `borrowCostLine`, `borrowCostText`, `figRisk`, `figCost`, `protectLine2`). `caseRow`: a row the caller already read; given, the rule does not read the case |
| `SO_approvePlanCaseForm` | 5 → 6 | Both of its calls of the plan rule pass `light: true` |
| `SO_approvePlanCase` | 15.0 → 16.0 | Node 3 builds the plan with `light: true`. No other node was written |
| `SO_caseScreenFacts` | 6 → 7 | Hands the plan rule the page's case row |
| `SO_caseDetail` | 41 → 42 | Its one case query also reads the stock-loan note, the trade's id and the counterparty's id |

Every saved source read back byte-equal to its file in `.work/p41/`. Node 3 reads back with `, light: true` added and nothing else changed. Nodes 10 to 14 read back equal to their reads before the write. `SO_caseNextStep`, the case screen's other five pieces and node 14's close note keep the full rule.

## The proofs

All through `validateExpression` as the design account; nothing was created. Results: `.work/p41/checks/proofs.txt`.

- **The light plan (Part 2).** The full rule against the light one on the main case, for no optional input, for 80,000 with a reason, and for `withCloseNote` true: 40 outputs on each side in the same order. Seven differ, the seven above, each null on the light side. Nothing else differs. The assertion validates clean; a control with one name left out of the expectation fails.
- **With neither new input the rule returns what it did.** A digest of its whole output on four sets of inputs is the same before and after the save.
- **The page's facts (Part 3).** The deployed rule against the new one, whole map, in one evaluation, on the main case, the escalated case, a released case and SO-36: 68 outputs on each side in the same order. One differs: `c`, the case row itself, which now also holds the stock-loan note. The plan built from the handed row equals the plan built from the rule's own read. A control comparing two different cases shows 40 of 68 differing.

## The checks

Outputs are in `.work/p41/checks/`.

| # | As | Result |
|---|---|---|
| 1 | `alex.analyst` | **Pass.** Before approving, the agent's card shows "If the onward delivery fails ~15.2K EUR", "The borrow costs ~372 EUR" and "It protects 18.8M EUR", each with the line it had before this prompt |
| 2 | `alex.analyst` | **Pass.** The dialog opens with the words `prompts/040` left: the top line, both plan lines, each message's To and Subject, the note's four lines. Compared line by line with the dialog before the change; only the agent's own note text differs, which it writes afresh each run |
| 3 | `alex.analyst` | **Pass.** With 80,000 typed, the second plan line, the subject and the Borrow line read 80,000, and "Why you changed it" shows |
| 4 | `alex.analyst`; stored rows as the design account | **Pass.** A fresh read after approving: "Waiting for Stock Loan Desk to confirm the borrow." The stored borrow request (subject, the four lines and "Note from Alex Analyst: We already hold 20,000 in inventory") and the confirmation to the seller are what the dialog showed |
| 5 | `alex.analyst` | **Pass.** 55 seconds later: Stock Loan Desk's reply is stored, the case closed itself as Settled - Borrow Executed, and the note reads "Closed automatically when Stock Loan Desk confirmed the borrow of 80,000 shares, under the plan approved at 20:48." |
| 6 | `sam.supervisor` | **Pass.** The escalated demo case (SO-601) opens with no error. Its pane ("Needs you / Decide this escalation.") and the agent's card read as they did in `prompts/040`'s read of its escalated case |

Both approvals ran as `alex.analyst`: process 536926065 before the change and process 54254 after it, each with `initiator` `alex.analyst`.

## Rulings needed

**Four reads take the rest of the time. They are reported, not built. Which to cut is yours.** The full item is in `TODO.md` ("Where the rest of the Approve Plan time goes").

1. **The dialog reads the case twice when it opens**, once in the plan rule and once for its own top line. One read would save about 0.5 to 1.0 s of each open, and the same on each change while something differs from the draft. It would touch `SO_approvePlanCaseForm` only.
2. **`SO_remediationForCase` on the case page takes 0.4 to 0.6 s** and reads three things the page already holds. Handing them over would save that on every page evaluation, the open and each re-read after an action. It would touch `SO_caseScreenFacts` and that rule's inputs.
3. **Node 3 of the approval process reads the case twice.** One read would save perhaps 0.2 to 0.5 s of the submit. It would touch node 3 and the plan rule.
4. **About 2.6 s of every dialog open is not the form.** Nothing in this build's interfaces is in that time. Nothing to cut from here.

My recommendation is 1 and 2: together about a second off the dialog and half a second off every page evaluation, in two objects, with the same old-against-new proof this prompt used.

## Your browser checklist

Two looks, on step 7 of `browser-walkthrough.md` (the approval with a change). Press Prepare first if the console does not read Ready.

1. **Does the Approve Plan dialog open faster?** Through sail it does not: 4.3 to 4.8 s before and after.
2. **After approving with 80,000 and a reason, does the page come back faster?** Through sail the submit took 4.3 s and the page's re-read 5.2 s, against 4.4 s and 6.0 s before.

The seven looks at `prompts/040` are still owed (`TODO.md`).

## Not verified

- **What a browser spends** on an open and on a submit.
- **A Snowflake-only and a Databricks-only run.** Only both mode was run.
- **The facts rule's own four row queries and its assessment query** were not timed one by one.
- **Node 3's own duration after the change** was not read from the process history. Start to the two messages' sent time is 1.00 s, against 1.08 s before.
- **An open page turning by itself after an approval** is unchanged and was not seen.

## Deviations

- **Two timing rows are substitutes**, as above.
- **Part 2's comparison ran after the rule was saved and before any caller was saved**, as the prompt allows. The check that the rule is unchanged with no new input is a digest of the whole output, not output by output: the first harness failed on a text value and was corrected before the facts comparison used it.
- **Six helper agents** did the reads whose answers are large (both timing batches, the first approval's process history, the node snapshots). Each made only reads.
- **One timing beyond the prompt's list:** the Add Comment dialog, opened three times, nothing submitted.
- **Two descriptions were updated**, which the prompt does not ask for. `SO_caseDetail`'s description still names `p40_build.py`; the case screen's generator is now `.work/gen/p41_build.py`, and `project.md` says so.

## Records

- **`project.md`:** the `light` and `caseRow` inputs, what `light` leaves out and who passes it; node 3; the page's case query and the handed row; the dialog; the generator the next case-screen change starts from; the Files line for `.work/p41/`.
- **`.work/pm_SO_approvePlanCase.md`:** node 3 as it stands, version 16.0, both approvals' times.
- **`BUILD_LOG.md`:** session 35, with both timing tables.
- **`BUILD_PLAN.md`:** `prompts/041` marked done; two items added under it (your ruling on the four reads; your two looks).

TODO changes:
- **Closed:** "Approve Plan opens slowly and the page comes back slowly after Approve", with the before and after numbers.
- **Added:** "Where the rest of the Approve Plan time goes: four reads reported by `prompts/041`, for Scott to rule"; "Scott's two looks at `prompts/041`".
- **Changed:** "The case screen takes 3 to 5 seconds to open on the main case" (the page's times before and after, and what was cut); "Scott's seven looks at what `prompts/040` built" (NY's run and main case).

Promotion candidates: 3 found; all listed (staged at gate 1), none promoted. `now()` holds one value for a whole evaluation, so an expression cannot time its own parts. `testRule` and `testInterface` returned whole results whatever `maxResponseSizeBytes` was set to. A queried row carries each related record's key though the field list does not name it.

## Scope and identity

- **Dev MCP** as `scott.thorn@appian.com`, member of `SO Supervisors`, so its readbacks are full-scope. Plugin and server 26.9.35; the App Market has 26.9.40.
- **sail** 26.9.35, as `alex.analyst` and as `sam.supervisor`, both sessions live.
- **The runtime server was not called. Nothing was deleted. No throwaway object was created.**
- **This session ran in Claude Code.** `credits.py` was not run, so there is no credits line.
