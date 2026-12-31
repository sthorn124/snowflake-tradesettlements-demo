# SO_intakeRun: outline

Read from NY on 2026-11-11 through the Dev MCP (`getProcessModel`) as `scott.thorn@appian.com`. Published version 4.0, saved 2026-09-22 22:15 UTC by `scott.thorn@appian.com`; no newer draft. UUID `0000f060-f4bd-8000-2419-7f0000014e7a`.

Started asynchronously by `SO_simulateRun` after an "OK run=" load. Every node runs as the initiator (the presenter who pressed Load).

**From 2026-12-16 (`prompts/016`, version 5.0; it was 4.0):** after a case is written and before its triage starts, the model writes the case's messages to `SO Case Message`: the delivery request `SO_deliveryRequestText` composes for the case, if any, and then the seller's reply the story carries in `SO_intakePlan` (`sellerReply`, story 01 only). Rows 8a to 8e below; node 9's "yes" flow goes to node 14 instead of node 10. Each write saves its failure flag and message and never pauses, and a failed request skips the reply. Node 10 moved to (1490,200) and End to (1600,200). Sources of the new nodes: the session's scratchpad, generated in the session; the reply text is in `.work/p16/SO_intakePlan.sail`.

**From 2026-12-31 (`prompts/048`):** node 19 "Start triage watch (SO_triageWatch, async)" sits between node 10 and node 11 (row 9a). It is of type `start-process-6`: the Dev MCP can no longer create `start-process-5`, which nodes 7 and 10 still are. The model's own description does not mention it yet.

Variables: `runName` (Text, parameter, required), `plan` (Map), `idx`, `count`, `curTradeId`, `curFailReason`, `curProb`, `curCutoff`, `curDesk`, `createdCaseId`; from version 5.0 also `curRequest` (Map), `curReply` (Text), `errRequest` (Boolean), `errRequestMsg` (Text), `errReply` (Boolean), `errReplyMsg` (Text).

| Order | Node (id) | Reads | Writes |
|---|---|---|---|
| 1 | Start (1) | | |
| 2 | Script "Plan intake from risk tier (SO_intakePlan)" (3) | `rule!SO_intakePlan(runName)`. The rule reads SO Trade Predictions for the run's 15 packet ids (`TRD9` + run code + `01`..`15`) with tier High or Critical, and SO Settlement Case for trades already cased under this session ID | `pv!plan` (`atRiskTradeIds`, `alreadyCased`, `noStory`, `toCreate`); `pv!idx` = 1 |
| 3 | Script "Count trades to create" (4) | `pv!plan.toCreate` | `pv!count` |
| 4 | XOR "Anything to create?" (12) | `count >= 1` and `idx <= 15` | Routes: yes to 6, otherwise to End |
| 5 | Script "Take next trade (loop target)" (6) | `pv!plan.toCreate[idx]` | `curTradeId`, `curFailReason`, `curProb`, `curDesk`; `curCutoff` = `now()` + the story's `cutoffMinutes`; `createdCaseId` = null |
| 6 | Start Process "Create case (SO_createTriageCase, sync)" (7) | The five `cur*` values and `pv!runName` | Through the subprocess: one SO Settlement Case row (`tradeID`, `sessionID` = run name, `status` "New", `failReason`, `desk`, `cutoffTs`), unless an open case for the same trade and session exists; then a Case Created event (type 1, no user, automation INTEGRATION) |
| 7 | Script "Find the case just written" (8) | SO Settlement Case where `tradeID` = current trade, `sessionID` = run name, `status` = "New"; newest `caseID` | `createdCaseId` |
| 8 | XOR "Case written?" (9) | `createdCaseId` not empty | Routes: yes to 14 (from 5.0; to 10 before), otherwise to 11 |
| 8a | Script "Compose messages (SO_deliveryRequestText)" (14) | `rule!SO_deliveryRequestText(caseId: createdCaseId)`; the current story's `sellerReply` from `pv!plan.toCreate[idx]` | `curRequest` (subject, body, toName, or null), `curReply`; `errRequest` and `errReply` reset to null |
| 8b | XOR "Request to send?" (15) | `curRequest` not empty | Routes: yes to 16, otherwise to 10 |
| 8c | Write Records "Write delivery request (SO Case Message)" (16) | `curRequest` | One SO Case Message: `kind` DELIVERY_REQUEST, `direction` SENT, `fromName` "Settlement Operations", `toName`, `subject` and `body` from the request, `sentOn` `now()`, `sentBy` null. `errRequest`, `errRequestMsg`. Then 17 |
| 8d | XOR "Reply to record?" (17) | `errRequest` not true and `curReply` not empty | Routes: yes to 18, otherwise to 10 |
| 8e | Write Records "Write seller reply" (18) | `curRequest`, `curReply` | One SO Case Message: `kind` SELLER_REPLY, `direction` RECEIVED, `fromName` = the request's `toName`, `toName` "Settlement Operations", `subject` "RE: " & the request's subject, `body` = `curReply`, `sentOn` `now()`. `errReply`, `errReplyMsg`. Then 10 |
| 9 | Start Process "Start triage (SO_triageCase, async)" (10) | `createdCaseId` | Starts `SO_triageCase` asynchronously with `caseId`. `ProcessInfo` is not saved. Then 19 |
| 9a | Start Process "Start triage watch (SO_triageWatch, async)" (19), added 2026-12-31 | `createdCaseId` | Starts `SO_triageWatch` asynchronously with `caseId`; `waitSeconds` is left empty, so 120. Then 11 |
| 10 | Script "Next trade (increment)" (11) | `idx` | `idx` + 1 |
| 11 | XOR "Another trade to create?" (13) | `idx <= count` and `idx <= 15` | Routes: yes back to 6, otherwise to End |
| 12 | End (2) | | |

Notes
- Intake ends when the last triage and its watch have been started, not when they have finished. It writes no run-level state.
- Cases are created one at a time: create (synchronous), then triage (asynchronous). The three triage runs therefore overlap, started about 10 seconds apart.
- **The messages are written before triage starts, so `SO_caseContext` sees the reply** (its SELLER REPLY line). Measured on four Prepares on 2026-12-16: the request and the reply carry the same second, about 30 seconds after the press, and triage's events follow 60 to 90 seconds later.
- Story attributes live in `SO_intakePlan`: sequence 01 `insufficient_securities` 185 minutes to cutoff; 02 `funding_gap` 150; 03 `operational_error` 540.
- Run time in the process history: 32 seconds on 2026-11-05 and on 2026-11-09.
- `SO_createTriageCase` was read for this outline (nodes: check for an open case, XOR, Write New Case, XOR, Write Case Created Event). It has no outline file of its own.
