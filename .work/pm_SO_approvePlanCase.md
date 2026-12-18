# SO_approvePlanCase — outline (as deployed 2026-12-18, version 10.0)

Version 1.0 was built 2026-12-16 (`prompts/017`). 2026-12-17 (`prompts/020` Part 3): nodes 10, 11 and 12 after node 9, the wait for Stock Loan Desk's reply. 2026-12-18 (`prompts/026` Part 1): nodes 13 and 14 after node 12, so Stock Loan Desk's confirmation closes the case. 2026-12-18 (`prompts/027` Part 0, version 10.0): node 10 waits 45 seconds, so the close lands between the case screen's re-reads.

Process model `0001f0df-c244-8000-3159-7f0000014e7a` (Designer id 8865), built for `prompts/017` as `SO_recordDispositionCase` is: the same folder (`5f7c8683-5e88-4782-b217-7978c6321f0e`), alert group (`SO Administrators`) and security. Start form `SO_approvePlanCaseForm` (`_a-0000f0dd-89f9-8000-9c6d-011c48011c48_642510`). Started by the record action "Approve Plan" (`eaa1f446-5db9-4d24-9199-a0bb713629f2`, key `approvePlanCase`) on `SO Settlement Case`.

Security, read back: administrator `SO Administrators`; viewer `SO Users`, `SO Supervisors`, `SO Analysts`.

## Process variables
- `caseId` (Integer, parameter)
- `plan` (Map): `SO_planForCase(caseId)`
- `caseStatus` (Text): the case's stored status, read in node 3
- `errMsgs`, `errMsgsMsg`, `errCase`, `errCaseMsg`: each write's error flag and message

## Nodes (every connection activity-chained through node 9; from node 9 on, deliberately not chained)
| # | Type | Name | What it does |
|---|---|---|---|
| 1 | Start | Start | |
| 3 | Script task | Read the case and its plan | `pv!plan` from `SO_planForCase`; `pv!caseStatus` from a query of the case |
| 4 | XOR | Plan to approve? | Status "Pending Analyst" and the plan not empty → 5; otherwise → End. Nothing is written on the No path |
| 5 | Write Records (`SO Case Message`) | Write the two messages | `STOCK_LOAN_NOTE` and `SELLER_CONFIRMATION`, `SENT`, from "Settlement Operations", to / subject / body from the plan, `sentOn` now(), `sentBy` pp!initiator |
| 6 | XOR | Sent, and case still there? | The write succeeded and the case still exists → 7; otherwise → End |
| 7 | Write Records (`SO Settlement Case`) | Set status In Remediation | The case id and `status` only; nothing else on the case changes |
| 8 | XOR | Writes succeeded? | → 9, otherwise → End |
| 9 | Write Records (event) | Write Plan Approved Event | Event type 8 "Plan Approved", user pp!initiator, comment = the plan's `eventText`. Its flow to node 10 is **not** chained (label "then wait for the desk's reply"), so the page returns once the event is written |
| 10 | Timer (`event.timer`, reads back "Intermediate Consuming Event") | Wait for Stock Loan Desk | From `prompts/027` (2026-12-18): Delay until `now() + intervalds(0, 0, 45)`, 45 seconds; the timer docs give Delay until with that expression for a delay under a minute. Until then: Delay for 1 minute, measured 60.81, 60.79 and 60.05 s from its start to its completion (2026-12-17). Only this node changed in `prompts/027`. Measured on process 536925100 (2026-12-18, initiator `alex.analyst`, SO-420): timer 06:11:49.51 to 06:12:34.54, 45.03 s |
| 11 | XOR | Case still there? | A query of the case by `pv!caseId` finds it → 12; otherwise → End. A Prepare during the wait deletes the demo case, and Write Records would re-create a blank row under the id |
| 12 | Write Records (`SO Case Message`) | Write Stock Loan Desk's reply | `STOCK_LOAN_REPLY`, `RECEIVED`, from / to / subject / body from `pv!plan.stockLoanReply` ("Stock Loan Desk" to "Settlement Operations", "Re: " and the note's subject, the body from `SO_planForCase`, fee from `SO_BORROW_FEE_BPS`), `sentOn` now(), no `sentBy`. Runs as the initiator. From 2026-12-18 its flow goes to node 13 (not chained) |
| 13 | XOR (`63e17b1b-0461-43ef-a7c1-667489891b0e`) | Still in remediation, reply stored? | Read from the record, not from `pv!caseStatus`: the case's status is still "In Remediation", a `STOCK_LOAN_REPLY` message exists for it, and `SO_remediationForCase` gives a straight-through code → 14 ("close the case"); otherwise → End ("changed or gone - write nothing"). Escalated, closed by hand or deleted during the wait all take the default |
| 14 | Sub-Process (`internal.38`, `a7ba663a-3807-4d6e-b11a-a77d78be2cdd`) | Close the case (SO_recordDispositionCase) | Synchronous, not transparent, runs as the initiator. `pmUUID` `0000f04e-7fcc-8000-233d-7f0000014e7a`; `caseId` = `pv!caseId`; `disposition` = `SO_remediationForCase(caseId).stDisposition`; `resolutionNote` = `SO_planForCase(caseId, withCloseNote: true).closeNote`. So the close is Record Disposition's own writes in its order (case, note, Disposition Recorded event), all under the approver. Flow → End (not chained) |
| 2 | End | End | Terminate event (`createProcessModel` refuses a model whose end node does not terminate) |

## Measured
- 2026-12-18 (`prompts/027`), as `alex.analyst` through sail on SO-420 (process 536925100, initiator `alex.analyst`, model 10.0, America/New_York): process start 06:11:48.25 UTC; Plan Approved event done 06:11:49.50; timer 06:11:49.51 → 06:12:34.54 (45.03 s); reply written 06:12:35.59 (47.3 s after the start); node 13 06:12:36.29; node 14 06:12:36.42 → 06:12:39.13, process complete (50.9 s). A fresh read at 06:12:18 (30 s) read "Waiting for Stock Loan Desk to confirm the borrow."; one at 06:12:55 (67 s) read "Stock Loan Desk confirmed the borrow, so the case closed itself as Settled - Borrow Executed."
- 2026-12-18 (`prompts/026`), as `alex.analyst` through sail on SO-385 (process 268491855, initiator `alex.analyst`, model 9.0, time zone America/New_York): Plan Approved event 05:13:22.48 UTC; timer 05:13:22.49 → 05:14:23.20 (60.71 s); reply 05:14:23.90; node 13 05:14:24.55; node 14 05:14:24.75 → 05:14:27.80. Press to close 66.8 s. The case: Resolved - Analyst, "Settled - Borrow Executed", `resolvedOn` 00:14:27 EST; one note by `alex.analyst` "Closed automatically when Stock Loan Desk confirmed the borrow of 100,000 shares, under the plan approved at 00:13."; one Disposition Recorded event under `alex.analyst` at 00:14:28.
- Guard, 2026-12-18: escalated during the wait (SO-390, 268491864): node 13 → End, the case stayed Escalated with no disposition and no close note. Disposition recorded by hand during the wait (SO-395, 536925060, "Settled - Partial Release"): node 13 → End, not overwritten, one Disposition Recorded event. Prepare during the wait (SO-400, 268491874): node 11 → End, nodes 12, 13 and 14 never started.
- 2026-12-17, as `alex.analyst` through sail on SO-343 (process 53223): the page came back reading "Awaiting Stock Loan Desk."; at 42 s no reply was stored; the timer ran 22:59:21.240 to 23:00:22.050 UTC (60.81 s) and message 38 (STOCK_LOAN_REPLY) was written at 23:00:23; the page then read "Stock Loan Desk confirmed the borrow · 17 Dec 18:00". Second, SO-346 (53231): 23:06:58.78 to 23:07:59.57 (60.79 s). Guard, SO-349 (268491785): a Prepare started 3 s after the approval deleted the case; node 11 went to End at 23:19:16 and node 12 never started.
- `getProcessInstance` read ACTIVE 86 s after the start, when the history already showed the process complete; and a history read about 14 s after the reply showed nothing yet. Read the history, and read it again.
- Guard: on escalated case SO-311 (process 536924598) and standing case 36 (268491360) `pv!plan` was null and nothing was written (messages, events and status read before and after).
- Design account on SO-310 (268491361): two messages, status In Remediation, event 8 with the rule's text.
- As `alex.analyst` through sail on SO-319 (536924671): initiator `alex.analyst`, 879 ms, four tasks completed; the case read In remediation with "Approved by Alex Analyst".
