# Closeout — 2026-12-30 — prompts/043: where the seconds go; a refresh of the case page reads nothing from the platforms

`prompts/043` ran in full. BUILD_LOG session 39. NY is prepared on both, run 130, loaded 6:27 PM ET, main case SO-645 unapproved.

**In one paragraph.** The browser was recorded request by request before and after. A refresh of the case page no longer asks Snowflake or Databricks anything: the page's own re-read after an approval went from 1.77 s to 0.34 s, and each re-read it makes by itself while a plan waits from about 1.2 s to 0.2 to 0.3 s. The approval, press to "Waiting for Stock Loan Desk", went from 10.9 s to 9.4 s. The page's second read for the remediation is gone. **Opening the case and opening the Approve Plan dialog did not get faster.** The record title's query was measured at about 2.4 s of every dialog open and put back as it was; whether the ticker leaves the title is your ruling. Nothing a screen shows changed. All seven checks passed.

## Where the 13 seconds and the 8.5 seconds go

**The 13 seconds (press "Approve and send both" until the page is back).** In the session's browser, before any change, the page read "Waiting for Stock Loan Desk" 10.9 s after the press and its last request ended at 13.5 s. It is four requests, one after another:

| What the browser does | Before | After |
|---|---|---|
| Sends the approval and waits for the process's first steps | 3.6 s | 4.1 s |
| Fetches the whole record view again (the platform does this when a record action in a dialog finishes) | 5.1 s | 4.6 s |
| The new page re-reads itself, because a record action just ran | 1.8 s | 0.3 s |
| One more re-read a few seconds later | 1.2 s | not seen in the 11.8 s recorded |

The third and fourth rows are what this prompt cut: they used to ask the platforms for everything again. The first two are the same work as before. sail makes only the first request, which is why sail always looked faster than your browser on this step.

**The 8.5 seconds (press Approve Plan until the dialog is drawn).** Not found. In the session's browser the dialog opened in 3.6 to 5.1 s on eight readings, the same as through sail. It is one request, 3.4 to 4.6 s on the server, drawn 0.1 to 0.5 s after the answer arrives. About 2.4 s of that request is the record title's query for the ticker; the rest is the form working out the plan. So the 4 s or so that your browser adds is not a request the page makes in this browser. What I could not measure from here is your side: the network path, the browser and its extensions, the machine.

## Before and after

Browser: as `alex.analyst`, 1440 × 800, seconds from the press until the named thing is drawn. sail: as `alex.analyst`, wall time of the command. Every reading; none averaged.

| Step | Before (run 127) | After (runs 128, 129, 130) |
|---|---|---|
| a. Open TRD9DEMO01 from the watchlist, browser | 4.39 / 4.51 | 5.35 / 4.95, 5.41 / 3.98 |
| a. The same, sail | 6.04 / 4.56 / 5.16 | 4.59 / 4.35 / 4.77, 7.78, 4.50 / 4.84 / 4.01 |
| b. Open Add Comment, browser | 3.19 / 2.64 | 3.12 / 3.16 |
| b. The same, sail | 2.78 / 2.71 / 2.71 | 2.72 / 4.77 / 2.43 |
| c. Open Approve Plan, browser | 3.64 / 3.65 | 4.15 / 4.14, 4.64 / 5.13 |
| c. The same, sail | 4.54 / 4.04 / 3.66 | 3.91 / 3.80 / 3.38, 4.05, 3.93 / 3.84 / 4.10 |
| d. Type 80,000 in the dialog, browser | 0.90 | 0.92 |
| **d. "Approve and send both" until "Waiting for Stock Loan Desk", browser** | **10.94** | **9.37** |
| **d. The page's own re-read after it** | **1.77** | **0.34** |
| **e. Each re-read the page makes by itself while it waits** | **1.19 and 1.23** | **0.21 and 0.28** |
| e. The pane turned to the closed state, no reload | 51.1 s into the wait | 49.0 s into the wait |
| d. The submit, sail | not run (`prompts/041`: 4.30) | 5.08 |
| d. A fresh read of the case after it, sail | not run (`prompts/041`: 5.16) | 4.20 |
| SO-36: open the case, browser | 4.36 | 3.84 / 4.38 |
| SO-36: open the case, sail | 6.38 / 5.20 / 4.59, 4.98 | 3.79, 4.56 / 3.76 / 4.62 |

The opens of the case and of the dialog are spread around the readings before. The dialog was not touched by this prompt and moved as much as the page over the same hour, so I read the spread as the site's. Every request of every step: `.work/p43/checks/browser_before.md` and `browser_after.md`.

## Part 2: the title, tested and put back

On SO-36 (TRD026800). The title as it is reads "TRD026800 — ENGI FP  ·  Case SO-36" and gets the ticker from a query of its own. The test title read "TRD026800  ·  Case SO-36" from the case's own fields.

| | Title as it is | Test title, no query |
|---|---|---|
| sail, open the case | 6.38 / 5.20 / 4.59 | 4.31 / 4.22 / 4.21 |
| sail, open Add Comment | 2.42 / 2.68 / 2.73 | 0.18 / 0.17 / 0.17 |
| browser, open the case | 4.36 | 3.92 |
| browser, open Add Comment | 2.61 | 0.22 |

The title was put back exactly and read back equal. The record type went from version 43 to 44 (the test) to 45 (as it was). Its five actions read back as before: Approve Plan's dialog EXTRA_TALL, the other four AUTO, all MEDIUM_PLUS.

## What changed, by object

| Object | Version | Change |
|---|---|---|
| `SO_casePlatformFacts`, new expression rule (`_a-0000f0e2-dcf6-8000-9c71-011c48011c48_651439`) | 1 | Everything the case screen reads from a platform, in one place: the case with its trade, instrument, counterparty and prediction; the usual days late; the onward deliveries; the first onward delivery (only on a case with a short quantity) |
| `SO_caseDetail` | 45 → 46 | Calls that rule once, when the page opens, into a variable that does not run again. The query that re-reads names the case's own 21 fields and no related record. The case every piece reads is the row read once with the fresh fields laid over it |
| `SO_caseScreenFacts` | 7 → 8 → 9 | New input `platform`; given it, runs no platform query. Takes the remediation from `SO_remediationForReason` on what it holds (Part 4). Version 8 was replaced within minutes (Deviations) |
| `SO_planForCase` | 11 → 12 | Two optional inputs, `firstOnwardGiven` and `firstOnward`; given them with `caseRow` and `usual`, runs no platform query |
| `SO_caseMore` | 4 → 5 | The counterparty's recent fails are read once |
| `SO Settlement Case` record type | 43 → 44 → 45 | The title test and its exact restore; nothing else |

`SO_casePlanCard`, `SO_caseEvidence`, `SO_caseStory` and `SO_caseChat` came out of the generator equal to the deployed copies and were not saved. `SO_recordDispositionCaseForm`, `SO_triageCase` and `SO_approvePlanCase` were not touched; no Dev MCP write went to any node of `SO_approvePlanCase`. No copy of platform data is stored: the page holds what it read for as long as it is open.

**How it works.** A page variable set not to refresh keeps the platform read for the life of the page. Everything that changes under an open page (status, approval, messages, notes, events, the clock) is still re-read as before, and the case's own fields from that re-read are laid over the row, so every sentence worked out from them still follows a refresh.

## The proofs that nothing on a screen changed

1. **From the source** (`.work/p43/checks/refresh_queries.md`): the 40 objects the page reaches hold 24 queries. Seven run when the page refreshes: the case's own fields, its events, its notes, its messages, the agent's assessment comment, the seller's reply, the past cases. None is on one of the ten platform record types. The record types are read from the calls by a script; which queries a refresh reaches is my reading of the source, written in the script's table.
2. **Through sail, the same cases before and after on one load:** the escalated case and SO-36 as `alex.analyst`, and the escalated case as `sam.supervisor`, differ in the Cutoff countdown only; a released case, the closed main case and the supervisor's Record Disposition form differ in no line.
3. **In the browser:** 75 s after the approval, with no reload, the page held all 144 lines of a fresh sail read of the same case.
4. **The two rules, before and after their saves** (design account): the whole map `SO_caseScreenFacts` returns is equal on five cases, and `SO_planForCase`'s on four sets of inputs; a control differs.
5. **Part 4:** the old remediation rule against the new call, equal on the main case, an escalated case, a released case, SO-36 and SO-43 (a counterparty default); a control with one wrong expectation fails.

All in `.work/p43/checks/proofs.txt`.

## The seven checks

| # | As | Check | Result |
|---|---|---|---|
| 1 | `alex.analyst`, sail | The main case before approving reads as at the start | Pass. Four lines differ from the earlier load, all the agent's own text for that load (its score, 55 then 60, and its "Why this score" sentence) |
| 2 | `alex.analyst`, sail | The dialog reads as `prompts/042` left it | Pass. Six lines differ, all the agent's wording of its stock-loan note on that load |
| 3 | `alex.analyst`, sail | 80,000: the plan line, subject and "Borrow" line follow, "Why you changed it" shows; approve; "Waiting for Stock Loan Desk…"; the two stored messages are what the dialog showed | Pass, on SO-640. Process 536926207, initiator `alex.analyst`. To, subject and body of both messages equal the dialog's |
| 4 | `alex.analyst`, sail | After 60 s the case closed itself; the note names 80,000 shares | Pass, read 63 to 72 s after the submit |
| 5 | `alex.analyst`, sail | SO-36 and a released case read as before | Pass (countdown only; no line) |
| 6 | `sam.supervisor`, sail | The escalated case reads as before and its Record Disposition form opens with its words | Pass (countdown only; no line) |
| 7 | `alex.analyst`, browser | After the approval, no reload: "Waiting for Stock Loan Desk…", then closed by itself | Pass, on SO-635: waiting at once, closed 49 s into the wait |

Last: Prepare using both. Run 130 read "Ready to present on Snowflake and Databricks. Loaded today at 6:27 PM by Scott Thorn."

## Reported, not built

Every request of a second or more that Parts 3 and 4 did not remove.

1. **Opening the case, 3.8 to 5.0 s.** One request: the whole page worked out on the server, with its live reads from both platforms and the title's query. Cutting it means the title (about 0.4 s) or fewer live reads; a stored copy is ruled out.
2. **Opening the Approve Plan dialog, 3.4 to 4.6 s.** One request: about 2.4 s the title's query, the rest the form's plan rule. A dialog is its own page, so it cannot use what the case page already read.
3. **The submit, 3.6 to 4.1 s.** The process's chained steps were 1.2 s when `prompts/041` timed them. The other 2.5 s or so is not located. It is the size of the title's cost on a dialog open; one approval with the test title would settle it. Not run: it costs a Prepare.
4. **The whole record view fetched again after the submit, 4.6 to 5.1 s.** The platform reloads the record view when a record action in a dialog finishes, so the page is opened a second time, platform reads included. I found no interface setting that stops it. Approving inside the page would, and you ruled that out.
5. **The watchlist, 1.7 to 1.9 s to open and 1.7 s for each 30-second re-read.** Seen twice still running under a case opening. Not looked into.

**What the browser spends that sail does not:** request 4 and the re-reads after it (8.1 s before the change, 4.9 s after); 0.1 to 0.5 s of drawing after each answer; and, on some opens, one more repaint about 2 s after the last answer with no request behind it, when everything named was already drawn. The last is not explained.

## Deviations

- **sail's step d was not run before the change.** One approval uses up a Prepare, and four were allowed: the three approvals went to the browser before, the browser after and sail after. `prompts/041`'s sail figures stand in for it.
- **A second set of opens was taken on the last load,** nothing submitted, so that "did not get faster" rests on more than two readings.
- **`SO_caseScreenFacts` version 8 was wrong in one value and was live for a few minutes.** It showed an empty user where a case has no assignee. The before-and-after digest caught it; version 9 fixed it and the digests are equal. No reading was taken on version 8.
- **18 of the 40 sources behind proof 1 are repo copies,** not read from NY that day. None holds a query and none was changed.
- **The raw browser recordings are not in the repo;** the tables are. Three of the SO-36 readings after the change are from the scripts' own summaries.

## Not verified

- **Your 8.5 s for the dialog:** not reproduced.
- **Whether one more re-read followed about 12 s after the approval in the "after" recording:** the recording had stopped.
- **The Approve Plan dialog, and a submit, with the test title.**
- **Snowflake-only and Databricks-only loads:** every reading is in both mode; the source is the same for all three.
- **A page opened while triage is still running,** where the platform read runs a second time once the case has a short quantity: read from the source, not exercised.
- **Geometry:** no position was measured; nothing a screen shows changed.

## Scott's browser checklist

As `alex.analyst`. Press Prepare first if the console does not read Ready (run 130 stops reading Ready about 7:30 PM ET).

1. **Main case, press Approve Plan:** seconds until the dialog is drawn. It was 8.5 s for you. Here it is 3.6 to 5.1 s, and this prompt did not change it.
2. **Type 80,000 and a reason, press "Approve and send both":** seconds until the pane reads "Waiting for Stock Loan Desk". It was 13 s for you. Here it was 10.9 s before and 9.4 s after.
3. **Leave the page alone:** the pane turns to the closed state by itself in about a minute.
4. **If the dialog is still near 8 s:** your browser's developer tools, Network tab, show the one `actionDialog` request and its time. Near 4 s there means the rest is your machine or network; near 8 s means the server answers you more slowly than it answers this session.

The seven looks after `prompts/042` are still owed (`TODO.md`, "Scott's looks after `prompts/042`").

## Rulings needed

1. **Does the ticker leave the case's record title?** It would take about 2.4 s off every dialog open (Add Comment, Assign, Escalate, Record Disposition, Approve Plan) and about 0.4 s off a page open. The page title and the browser tab would read "TRD9DEMO01  ·  Case SO-645"; the trade strip under it already names the instrument. My recommendation is yes: it is the largest cut left and the only one that changes a screen so little.
2. **Which of the five reported items to pursue,** if any, after your stopwatch readings.

## Promotion candidates

5 found, all staged at gate 1; 4 carried, not exercised; none promoted.

- **Staged:** a record type's title expression is evaluated every time one of its record actions opens in a dialog, so a query in the title is paid on every dialog open. One record type, with a control, two clients.
- **Staged:** one `a!update` given fields and values as two lists stores an empty user in a User field that is null; one call a field keeps the null.
- **Staged:** the null from `if(x, null, <record>)` makes `index(it, field, default)` return null, where the null from `index({}, 1, null)` returns the default.
- **Staged:** `a!update` on a record that carries related-record data keeps that data.
- **Staged:** when a record action in a dialog finishes, the browser fetches the whole record view again and then runs the `RECORD_ACTION` re-read on the new page.
- **Carried:** the card group's column count; the AUTO-height dialog; the content security policy and `eval`; sail naming a shared action once.

## TODO changes

- **Closed:** "Where the rest of the Approve Plan time goes: four reads reported by `prompts/041`"; "What Scott flagged in his browser pass of 2026-12-30" (item 7 was the last one open).
- **Added:** "Scott's ruling: does the ticker leave the case's record title?"; "What still takes a second or more on the case screen: reported by `prompts/043`, not built"; "Scott's two stopwatch readings after `prompts/043`".
- **Changed:** "The case screen takes 3 to 5 seconds to open on the main case" (this session's readings); "Scott's looks after `prompts/042`" (NY's state).

## Other records

- **`BUILD_PLAN.md`:** `prompts/043` marked done with its result; one open line added for the ruling and the reported items.
- **`BUILD_LOG.md`:** session 39, with both recordings, the title's two sets of numbers, and the promotion checkpoint.
- **`.kiro/steering/project.md`,** in place: a new entry under The case screen, "What the page reads once and what it reads on every refresh" (with the title's measurement); the plan rule's two new inputs; the generator pointer (`.work/p43/tpl/`, `.work/gen/p43_build.py`); the Files line for `.work/p43/`.
- **Scope and identity.** Dev MCP 26.9.35 as `scott.thorn@appian.com`, member of `SO Supervisors`, full scope. sail 26.9.35 as `alex.analyst` and as `sam.supervisor`, each named beside its reading. The browser signed in as `alex.analyst`; no password was typed, asked for or stored. The runtime server was not called. No delete. No throwaway object. Four Prepares, the number allowed. Groups read back as the build parameter says.
- **Credits and elapsed time:** the session ran in Claude Code, so `credits.py` was not run and `CREDITS.md` is unchanged.
