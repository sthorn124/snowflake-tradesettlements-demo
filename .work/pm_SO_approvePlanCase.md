# SO_approvePlanCase — outline (as deployed 2026-12-16, version 1.0)

Process model `0001f0df-c244-8000-3159-7f0000014e7a` (Designer id 8865), built for `prompts/017` as `SO_recordDispositionCase` is: the same folder (`5f7c8683-5e88-4782-b217-7978c6321f0e`), alert group (`SO Administrators`) and security. Start form `SO_approvePlanCaseForm` (`_a-0000f0dd-89f9-8000-9c6d-011c48011c48_642510`). Started by the record action "Approve Plan" (`eaa1f446-5db9-4d24-9199-a0bb713629f2`, key `approvePlanCase`) on `SO Settlement Case`.

Security, read back: administrator `SO Administrators`; viewer `SO Users`, `SO Supervisors`, `SO Analysts`.

## Process variables
- `caseId` (Integer, parameter)
- `plan` (Map): `SO_planForCase(caseId)`
- `caseStatus` (Text): the case's stored status, read in node 3
- `errMsgs`, `errMsgsMsg`, `errCase`, `errCaseMsg`: each write's error flag and message

## Nodes (every connection activity-chained, through to End)
| # | Type | Name | What it does |
|---|---|---|---|
| 1 | Start | Start | |
| 3 | Script task | Read the case and its plan | `pv!plan` from `SO_planForCase`; `pv!caseStatus` from a query of the case |
| 4 | XOR | Plan to approve? | Status "Pending Analyst" and the plan not empty → 5; otherwise → End. Nothing is written on the No path |
| 5 | Write Records (`SO Case Message`) | Write the two messages | `STOCK_LOAN_NOTE` and `SELLER_CONFIRMATION`, `SENT`, from "Settlement Operations", to / subject / body from the plan, `sentOn` now(), `sentBy` pp!initiator |
| 6 | XOR | Sent, and case still there? | The write succeeded and the case still exists → 7; otherwise → End |
| 7 | Write Records (`SO Settlement Case`) | Set status In Remediation | The case id and `status` only; nothing else on the case changes |
| 8 | XOR | Writes succeeded? | → 9, otherwise → End |
| 9 | Write Records (event) | Write Plan Approved Event | Event type 8 "Plan Approved", user pp!initiator, comment = the plan's `eventText` |
| 2 | End | End | Terminate event (`createProcessModel` refuses a model whose end node does not terminate) |

## Measured
- Guard: on escalated case SO-311 (process 536924598) and standing case 36 (268491360) `pv!plan` was null and nothing was written (messages, events and status read before and after).
- Design account on SO-310 (268491361): two messages, status In Remediation, event 8 with the rule's text.
- As `alex.analyst` through sail on SO-319 (536924671): initiator `alex.analyst`, 879 ms, four tasks completed; the case read In remediation with "Approved by Alex Analyst".
