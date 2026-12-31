# SO_triageWatch: outline

Created on NY on 2026-12-31 (`prompts/048`) through the Dev MCP as `scott.thorn@appian.com` and read back the same day. Version 1.0. UUID `0003f0f3-6df6-8000-3272-7f0000014e7a`, constant `SO_PM_TRIAGE_WATCH` (`_a-0000f0e2-dcf6-8000-9c71-011c48011c48_651851`). Security equals `SO_triageCase`'s. Node definitions as sent: `.work/p48/nodes/SO_triageWatch.json`, written by `.work/gen/p48_watch_model.py`.

What it is for: a case the agent gave no answer on is tried once more, and then goes to a person. Started asynchronously by `SO_intakeRun` node 19, once per new case, straight after that case's triage. Every node runs as the initiator.

Variables: `caseId` (Integer, parameter, required), `waitSeconds` (Integer, parameter; empty is 120), `handoff` (Map), `errCase`, `errCaseMsg`, `errEvent`, `errEventMsg`.

| Order | Node (id) | Reads | Writes |
|---|---|---|---|
| 1 | Start (1) | | |
| 2 | Timer "Wait for the first try" (3) | `waitSeconds` | |
| 3 | XOR "No answer yet? (first try)" (4) | The case by id with status New | Still New to 5; answered or gone to End |
| 4 | Start Process "Ask the agent again (SO_triageCase, async)" (5) | `caseId` | Starts `SO_triageCase` a second time |
| 5 | Timer "Wait for the second try" (6) | `waitSeconds` | |
| 6 | Script "Work out the hand-off (SO_noAnswerHandoff)" (7) | `rule!SO_noAnswerHandoff(caseId)` | `handoff`: lane, status, assignee, decisionReason, events; null when the case is gone |
| 7 | XOR "No answer yet? (second try)" (8) | `handoff` present, and the case by id with status New | Still New to 9; otherwise to End |
| 8 | Write Records, the case (9) | `handoff` | `status`, `decisionReason` and, when there is one, `assignee`. No score, remediation or comment. `errCase`, `errCaseMsg` |
| 9 | XOR, write ok? (10) | `errCase` | Written to 11; failed to End |
| 10 | Write Records, the events (11) | `handoff.events` | One Event History row each, no user, automation INTEGRATION: "Assigned" (4) for a held case; "Escalated" (7) then "Assigned" (4) for an escalated one. `errEvent`, `errEventMsg` |
| 11 | End (2) | | Terminating |

Notes
- `handoff` is worked out on every run that reaches node 7, so a finished instance can hold one that was not written. `errCase` is null when nothing was written and false when it was.
- The first timer starts when the case's triage does, so the first try has the whole wait. `SO_triageCase` writes only a case that is still New, so a late first answer and the second one cannot both write.
- The hand-off lands about four and a half minutes after the load, inside the console's five-minute limit for a run in progress.
- Measured 2026-12-31. On two Prepares every watch ended after its first wait, about 122 seconds, with nothing written. With 5 seconds, on two cases whose triage had not been started: each was handed off about 14 seconds after the start, and the triage answer that arrived later was dropped on both. With 90 seconds and no first try: the second try was started at 91 seconds and stored normally (released at 92), and the watch ended at 184 seconds without writing.
- If triage gets slower than about 100 seconds, raise the wait (120, in nodes 3 and 6).
