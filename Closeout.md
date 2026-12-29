# Closeout — 2026-12-29 — prompts/037: the open persona checks, through sail

All 14 checks of `prompts/037` ran. **Thirteen passed in full. Check 11 passed except one step: Assign is not offered on an escalated case, so the assignment could not be made.** The session built nothing and changed no Appian object.

**NY is prepared on both: run 115, loaded 11:53 AM ET (16:53 UTC), read Ready at 11:55 AM ET.** The console stops reading Ready about 65 minutes after a load, so at about 12:58 PM ET. Scott's walkthrough starts with a Prepare of its own (A3).

The session ran in Claude Code. `credits.py` was not run, so there is no credits or elapsed-time line.

## The checks, one line each

Each was read through sail as the persona named, unless it says otherwise. Checks 1 to 11 ran on run 112 (both mode).

| # | Check | Result |
|---|---|---|
| 1 | The watchlist, `alex.analyst` | **Passed.** Opened on the top row with the panel filled. Held row's panel: "Confidence 55 of 100, releases on its own at 80". The 14:00 block: "NEEDS YOUR ACTION (3 of 9) · cutoff in the 14:00 hour", "Clear", three rows; picked again, the whole queue. Both tooltips read from sail's stored page data; the Value at risk tile names Snowflake |
| 2 | The main case before approval, `alex.analyst` | **Passed.** The exposure card's three items word for word, "paid by the seller" in plain ink. No "past fails" line. Both evidence links opened their record. One comment added: the audit trail shows "Note … Alex Analyst" with the text and no "Comment Added" |
| 3 | The released case (TRD9DEMO03), `alex.analyst` | **Passed.** "CLOSED / The agent released it at 11:39. / No analyst touched it.", no button; "Released with no analyst", "A score of 80 or more releases on its own.", "The fix"; resolved by Fail Prevention AI Agent, "Released by the agent without analyst review."; "paid by us" in `#96590A` |
| 4 | The escalated case (TRD9DEMO02), `alex.analyst` | **Passed.** "NOTHING NEEDED FROM YOU / With the supervisor.", no button in the pane |
| 5 | Standing case SO-37, `alex.analyst` | **Passed.** "The agent is assessing this case."; "Not yet scored / Triage has not run on this case yet." |
| 6 | The main case, `sam.supervisor` | **Passed.** "Diamond Trust's 87 past fails for this reason accrued about 214.8K USD eq. in penalties." |
| 7 | Standing case SO-44, `sam.supervisor` | **Passed.** "Record how this was settled." with the Record Disposition button in the pane; "Held for your review" with nothing under it, no "Why this score", "The agent's proposal", no evidence row; the assessment opened; Record Disposition opened filled in, with its top line. Closed without submitting |
| 8 | The Supervisor page's four tooltips, `sam.supervisor` | **Passed,** each word for word |
| 9 | Approve Plan unchanged, `alex.analyst` | **Passed.** A fresh read 71 s after the submit: closed, "Accepted as proposed." |
| 10 | The Supervisor page after that close, `sam.supervisor` | **Passed.** "$230.7K", "57% of the ~$403.8K this book loses to fails in a month"; "190", "of 215 cases closed · 25 settled late"; "63%", "136 of 215 cases closed with no analyst"; 58, 61, 65, 68; "▲ 10 points in four weeks · gate held at 80 throughout" |
| 11 | The escalated case, `sam.supervisor` | **Passed except the assignment.** "NEEDS YOU / Decide this escalation.", no button in the pane. **The header lists Record Disposition and Add Comment; Assign is not there.** Record Disposition opened empty; "Settled - Funding Received" and a note were submitted. Fresh read: resolved by Sam Supervisor, "Accepted as proposed.", the note; Cutoff "Resolved / cutoff 29 Dec 14:08"; no priority chip |
| 12 | Snowflake only (run 113) | **Passed.** Main case with the detail and assessment open (`alex.analyst`): no "Databricks", no "Genie"; "4 answers"; no "Genie:" sentence. Watchlist (`alex.analyst`) and Supervisor page (`sam.supervisor`): no "Databricks". Design-account render: five logos, all "Live from Snowflake" |
| 13 | Databricks only (run 114) | **Passed.** `alex.analyst`'s 12 rows are all EQ_FLOW; `sam.supervisor`'s 16 add FX_DESK, CREDIT and ETF_MM. Main case (`alex.analyst`): no "Snowflake", no "Cortex"; "Genie: … 228 settlement fails in total, 87 for insufficient securities". Escalated case (`sam.supervisor`): "Genie: … 227 settlement fails in total, 70 for funding gap". Supervisor page: no "Snowflake". Design-account render: five logos, all "Live from Databricks" |
| 14 | Prepare using both | **Passed.** Run 115: "Ready to present on Snowflake and Databricks. Loaded today at 11:53 AM by Scott Thorn." |

No check was skipped, and none moved to the walkthrough because a tooltip could not be read: sail's stored page data held all six.

## The one failure

**Check 11, the assignment.** The prompt says: "Assign it to `alex.analyst`: the audit trail gains "Assigned to Alex Analyst"". As `sam.supervisor` on the escalated case SO-556 the header offered Record Disposition and Add Comment only. The action's tooltip, read on the watchlist's panel: "Assign - Assign this case to an analyst. Offered while the case is still awaiting a person: New, in triage, or awaiting review." So the screen does not offer Assign on an escalated case, and nothing was fixed.

Nothing else of the run could take the assignment (the main case was closed, three were released), and the prompt forbids a write on a standing case.

## Scope and identity

- **Dev MCP,** as `scott.thorn@appian.com`: four Prepares, the run-state reads (through `validateExpression`, no object created), three `getProcessInstance` reads, two `testInterface` renders of `SO_caseDetail`. Group readback at preflight: `SO Users` holds the groups `SO Administrators`, `SO Analysts` and `SO Supervisors`; `SO Analysts` holds `alex.analyst` alone; `SO Supervisors` holds 12 users, `sam.supervisor` and the design account among them; `SO Demo Admins` holds 10 users. Its reads are full scope.
- **sail, as `alex.analyst`** (`~/.sail-alex.analyst`, live; `SO Analysts`, desk EQ_FLOW): checks 1 to 5 and 9, and his halves of 12 and 13.
- **sail, as `sam.supervisor`** (`~/.sail-sam.supervisor`, live; `SO Supervisors`): checks 6, 7, 8, 10 and 11, and his halves of 12 and 13.
- **Not used:** the runtime server, Designer, Agent Studio, any Snowflake or Databricks path but Appian record types, any delete, any throwaway object, any subagent.
- **Preflight:** plan real; 20 record types listed; plugin and server 26.9.35, build `20261207-185142` against the pin `20260930-110421` (drift, reported and not acted on; the App Market has 26.9.40); sail 26.9.35; the repo's `appian-supplemental` equals the copy installed for Claude Code (2026-12-08). The start-up report's own sail check failed as before (standing TODO item); both personas were checked by hand. The default `~/.sail` holds an expired session for another account, not touched.
- **`git pull origin main`** at the start: fast-forward `a271f1e..a5a4694`.

## What changed

**No design object was created, changed or deleted.**

**Three writes by the personas, all on run 112's demo cases, which run 113's Prepare deleted:**

| Write | Case | Process | `initiator`, read through the Dev MCP |
|---|---|---|---|
| Add Comment | SO-555 (main) | 54114 | `alex.analyst` |
| Approve Plan, unchanged | SO-555 (main) | 54116 (`SO_approvePlanCase` 15.0; 50.9 s from start to the close) | `alex.analyst` |
| Record Disposition | SO-556 (escalated) | 268492750 | `sam.supervisor` |

The assignment was not made. No standing case was written: on SO-44 the form was opened and left with `sail back`.

**Four Prepares** (`SO_prepareRun`, run name DEMO), each state read through `SO_demoRunState`, not the console page:

| Run | Mode | Pressed (UTC) | Read | Cases |
|---|---|---|---|---|
| 112 | BOTH | 16:37:44 | RUNNING once, with four of five cases triaged; the watchlist 30 s later showed all five in their lanes | SO-555 to SO-559 |
| 113 | SNOWFLAKE | 16:47:02 | READY, "Ready to present on Snowflake. …" | SO-560 to SO-564 |
| 114 | DATABRICKS | 16:49:48 | READY, "Ready to present on Databricks. …" | SO-565 to SO-569 |
| 115 | BOTH | 16:53:15 | READY at 11:55:20 AM ET | SO-570 Pending Analyst (main), SO-571 Escalated, SO-572 to SO-574 Resolved - Straight Through |

**Repo:** `.work/p37/checks/` holds the printed sail outputs (the renders were not kept).

## Findings

- **Assign is not offered on an escalated case** (above). Not read: standing case SO-45, which is In Remediation and held by Sam Supervisor. `project.md` calls it "a ready-made reason to open the Assign action from the supervisor's own screen"; by the tooltip's words Assign is not offered on it either.
- **The two record pages behind the evidence links.** "Diamond Trust" and "Prediction TRD9DEMO01" each opened a record view. sail listed its title and the tabs Summary and Related Actions, and nothing else. Whether the pages are empty or sail did not read their content is not known: walkthrough step I1.
- **The Value at risk tile's tooltip in both mode:** "Live from Snowflake — computed in Snowflake over the trade and prediction data, not copied here." The figure is Snowflake notional, so the check passed. In both mode the predictions are read from Databricks.
- **`alex.analyst` is offered Record Disposition on an escalated case.** The action's tooltip says an escalated case is one "which a supervisor closes out". Not pressed.
- **sail, four things:** a second row's handle on a grid that opens with a row selected answers "Nothing changed" until the selected row is deselected first; after one interaction on a record view the header's actions are no longer navigation targets until `reload --fresh`; two navigation targets of the same name print once in its list; its stored page data holds tooltips, which the printed list does not show.

## Not verified

- The assignment and "Assigned to Alex Analyst".
- What the two record pages show under their titles (I1).
- Run 112 read as Ready.
- The console page itself.
- Everything in `browser-walkthrough.md`: layout, logos as drawn, a page changing by itself, the chat. sail's list of the main case's page holds no chat field.

## Deviations

- Check 11: the disposition was recorded with no assignment before it.
- Check 2: the comment was added after a fresh reload and before the detail was reopened, because the header's actions had left sail's list.
- Check 13: "every row is on EQ_FLOW" was read from the trade ids against `.work/standing-cases.md`; the grid has no desk column.
- Checks 12 and 13 also searched for "Genie" and "Cortex" on every page read.
- Three sail interactions after check 14, on run 115 as `alex.analyst`: the 14:00 block picked and cleared, to read its third row's cutoff (14:58, 14:30, 14:15). No write.

## Scott's browser checklist

`browser-walkthrough.md`, Parts A to H, and one step this session added:

- **I1.** As `alex.analyst`, on the main case with "Show the detail" open (C8): press "Diamond Trust" on the Snowflake card, go back, then press "Prediction TRD9DEMO01" on the Databricks card. Say what each record page shows under its title.

## Rulings needed

1. **Assign on an escalated case:** leave it as it is and change the talk track for SO-45, or offer Assign on Escalated and In Remediation cases.
2. **The Value at risk tooltip's words in both mode:** "over the trade and prediction data".

## Promotion candidates

3 new, all staged at gate 1: sail dropping the header's actions after an interaction; sail printing same-named navigation targets once; sail's stored page data holding tooltips. 3 carried candidates' triggers fired: the sail grid selection (the failing form tried first, then the working form: measured, re-staged at gate 5); same-text links and the chat field (seen again, re-staged). 10 staged carried with no trigger fired. None promoted: the skill's source of truth is the Kiro workspace.

## TODO changes

- **Closed:** "Run `prompts/037`: the open persona checks, through sail".
- **Added:** "Assign is not offered on an escalated case"; "The Value at risk tile's tooltip in both mode says the prediction data is Snowflake's"; "What the counterparty and prediction record pages show".
- **Changed:** "Scott's browser walkthrough": 66 steps with I1, and the load it starts from.

## BUILD_PLAN changes

`prompts/037` ticked (2026-12-29), with two open lines under it: the walkthrough, and the three items the checks left.

## Other records

- `BUILD_LOG.md`: session 31 appended; promotion checkpoint current through it.
- `browser-walkthrough.md`: I1 added under Part I; nothing else changed.
- `project.md`, Files in this repo: one line for `browser-walkthrough.md`, with the fact about Assign.
