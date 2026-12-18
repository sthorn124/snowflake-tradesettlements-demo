# Closeout — 2026-12-18 — prompts/026: the case's next step, and the close on Stock Loan Desk's confirmation

**The case closed itself 66.8 seconds after the approval:** `alex.analyst` pressed "Approve and send" at 05:13:21 UTC, and the subprocess finished the close at 05:14:27.80. Stock Loan Desk's one-minute timer was 60.71 s of that. **Whether an open page caught the close without a refresh was not observed.** sail fetches the page and does not wait, so the session saw "Waiting for Stock Loan Desk…" on a fresh read 10 s after the press and "Closed" on a fresh read 83 s after it. The page re-reads itself every 30 seconds while it waits (read in the source); seeing it change by itself is Scott's browser check 2.

## Scope and identity
- **Dev MCP:** every read, write, render, process run and Prepare went through it as `scott.thorn@appian.com`, a member of `SO Users` and `SO Supervisors` and not of `SO Analysts`, so its reads are full scope.
- **sail:**
  - `~/.sail-alex.analyst` (`alex.analyst`, `SO Analysts`, desk EQ_FLOW): four Approve Plan submits (SO-385, 390, 395, 400), one Escalate (SO-390), one Record Disposition (SO-395, a demo case). He also read Record Disposition on SO-395 and on standing SO-40 and backed out of both.
  - `~/.sail-sam.supervisor` (`sam.supervisor`, `SO Supervisors`): the Supervisor page and SO-406.
  - Both live. The default `~/.sail` holds another account's session (`fraud.specialist`); it was reported and not touched.
- **No disposition was submitted on a standing case.** The runtime server, Designer and Agent Studio were not used.
- **The session ran in Claude Code,** so `credits.py` was not run and there is no credits line. NY was down for maintenance briefly at the start. The context was summarized once mid-session.
- **Preflight:** plan real; design surface present; plugin 26.9.35, build `20261207-185142`, up to date. The drift was as in the last sessions and was not acted on. The per-session ritual ran inside each Prepare.

## What changed, by object
Sources are in `.work/p26/`. Each deployed object was read and compared with its repo copy before the save.

| Object | Version | Change |
|---|---|---|
| `SO_caseNextStep` `_a-0000f0e1-8be8-8000-9c6f-011c48011c48_645719` | new, 1 | The strip's one definition: steps, active step, tag and colours, sentence, detail, action. Given `facts` from the screen it runs no query; given `caseId` alone it reads them. |
| `SO_caseDetail` `_…_564319` | 28 → 29 | The strip card under the header row on every case: chevron milestone, tag, sentence, and Approve Plan or Record Disposition. The Approve Plan button left the plan block. The case row, events, notes and messages re-read every 30 s while a plan waits, and for 2 min after such a case closes. Part 4's mute colours. |
| `SO_planForCase` `_…_642504` | 3 → 4 | Input `withCloseNote`, output `closeNote`: "Closed automatically when Stock Loan Desk confirmed the borrow of 100,000 shares, under the plan approved at 00:13." |
| `SO_approvePlanCase` `0001f0df-…` | 9.0 | Node 13, the guard: still In Remediation, reply stored, a straight-through code. Node 14: `SO_recordDispositionCase` as a synchronous subprocess, so the close is that action's own writes under the approver. Not chained, as the timer's flows are. |
| `SO_recordDispositionCaseForm` `_…_561524` | 1 → 2 | Opens on the straight-through code with "Carried out as the agent proposed: <remediation>." and "Filled in from the agent's proposal. Change either if the outcome was different."; empty for a counterparty default. |

- **Not changed:** `SO_triageCase` (no write to it), the agents, `SO_caseContext`, the standing cases' data, the header's shortcuts.
- **Throwaway objects:** none created; a search for "zz" returned none.
- **Repo:** `project.md` (the close under the Approve Plan action, a Working style section on the strip with its state table, the form, the Supervisor figures now read, files); `.work/pm_SO_approvePlanCase.md`; generators `.work/gen/p26_screen_patch.py`, `p26_plan_patch.py`, `p26_stripRead.py`, `p26_nextStepTable.sailt`; `.work/rule_SO_remediationForCase.v2.sail` (the deployed rule).

## Checks
1. **The close: PASS.** On SO-385 (run 78), as `alex.analyst` through sail.
   - Before the reply: In Remediation, no disposition.
   - After: Resolved - Analyst, "Settled - Borrow Executed", `resolvedOn` set. One note by `alex.analyst` with Part 1's words. One "Disposition Recorded" event under `alex.analyst`.
   - Process initiator `alex.analyst`, and no Record Disposition form was opened.
   - 66.8 s from the press to the close.
2. **The guard, each on a fresh main case: PASS ×3.**
   - **Escalated during the wait** (SO-390): stays Escalated, with no disposition and no close note.
   - **"Settled - Partial Release" recorded by hand during the wait** (SO-395): not overwritten, and one disposition event.
   - **Prepare during the wait** (SO-400): the process ended at "Case still there?", and nothing more was written.
3. **`SO_caseNextStep`: PASS.** Nine table rows were stated before the run: "ALL 9 ROWS PASS". The control, with one expectation wrong, failed.
4. **The strip on screen: PASS.**
   - The main case in its three states (SO-385, SO-400 while waiting, SO-385 closed).
   - Escalated SO-386 and SO-39 (as a supervisor: "Decide this escalation."); released SO-387 and SO-50.
   - Standing New 37, Pending Analyst 36, In Remediation 38, and resolved 41.
5. **Before against after: PASS.** On the main case and standing 36, only these changed: the strip, the Approve Plan action's place, and the clock. Part 4: amber `#96590A` before approval; `#6E7885` while waiting, after the close, and on resolved 41's lane tag.
6. **The form: PASS.** On SO-395 before approval it opens on "Settled - Borrow Executed" with the note filled in. On SO-40 (Escalated, counterparty default) it opens empty. Both were read and backed out of.
7. **The Supervisor page, as `sam.supervisor`: PASS.** "136 of 215 resolved · gate at 80" and "230.7K USD eq.".
8. **Case screen server time:** 4,158 / 3,461 / 2,610 ms before; 3,503 / 3,171 / 3,789 ms after.
- **As `sam.supervisor`:** SO-406's strip reads "Needs you" and "Decide this escalation.".
- **End state:** NY prepared on both, run 82: "Ready to present on Snowflake and Databricks. Loaded today at 12:27 AM by Scott Thorn." Main case SO-405.

## Not verified
- The page turning "Closed" by itself (sail cannot wait).
- The chat surviving the self-refresh (its variables are not refreshed, read in the source).
- Geometry of the chevrons.

These are browser checks 1 to 3 below.

## Browser checklist (Scott; NY is on run 82, main case SO-405)
As `alex.analyst`, on the main case (TRD9…01):
1. The strip under the header shows seven chevrons on one row at your width, with no step's words cut off. Then the red "Needs you" tag, "Approve the plan. It accepts the 240,000 shares and borrows the other 100,000.", and the Approve Plan button at the right. The agent card's plan block has no button.
2. Approve from the strip and leave the page alone. It reads "Waiting for Stock Loan Desk to confirm the borrow. This page updates itself.", and within about 90 s it turns by itself to "Stock Loan Desk confirmed the borrow, so the case closed itself as Settled - Borrow Executed.". The RESOLUTION card then shows "Resolved by Alex Analyst" and "Accepted as proposed.".
3. Before approving, ask the chat one question and let it answer. After approving, the conversation should still be there across the page's self-refreshes.

Then press Prepare the demo again.

## Deviations and findings
- **An extra state, CONFIRMED_OPEN:** approved, reply stored, still open. It reads "Needs you", "Record the disposition." and Record Disposition, so the strip never says "Waiting" for ever. NY did not produce it.
- **The escalated line has no button for a supervisor** (the table gives none), and "Analyst decided" is the step's word whoever decided.
- **The close note's time is in the process's time zone** (the approver's, America/New_York). It equals what the approver sees.
- **`SO_approvePlanCase`'s own description was not rewritten;** nodes 13 and 14 carry theirs. Lint: "Subprocess can be converted to Start Process" (MEDIUM), left.
- **Finding:** a Sub-Process node can be added over the Dev MCP as type `internal.38`. The type name "Sub-Process" answers 403.

## Promotion candidates
Promotion candidates: 1 new (staged); 1 trigger fired and ruled; none promoted.
- **Staged:** the Sub-Process node over the Dev MCP is type `internal.38`, not its name. Trigger: the next subprocess added over the Dev MCP.
- **Ruled:** "sail's listing prints nothing for a tag field's text" reproduced on tags and a milestone. Not promoted: core §4 already says to read the YAML, not just the listing.
- Checkpoint current through session 19.

## TODO changes
TODO changes: added "Browser checks of `prompts/026`"; updated "Scott's click-through, 2026-12-17" with what `prompts/026` built.

## BUILD_PLAN.md changes
- `prompts/026` marked ✅ 2026-12-18, with a sub-item for Scott's browser checks.
- `prompts/027` and `prompts/028` are untouched and not started.
