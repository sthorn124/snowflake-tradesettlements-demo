# SO_prepareRunSteps: outline

Built on NY on 2026-11-12 through the Dev MCP as `scott.thorn@appian.com` (Phase 11). UUID `0000f0b2-3930-8000-2c97-7f0000014e7a`. Constant `cons!SO_PM_PREPARE_RUN_STEPS`.

**The background half of Prepare.** Started asynchronously by `SO_prepareRun`. Every node runs as the initiator (the presenter who pressed the button). Security: the same role map as `SO_simulateRun`.

Variables: `runName` (Text, parameter, required), `runId` (Integer, parameter, required: the SO Demo Run row to close), `dataMode` (Text, parameter, not required, from 2026-12-12: SNOWFLAKE, DATABRICKS or BOTH; empty reads as SNOWFLAKE), `ok`, `status`, `message`, and for each step a message and a timed-out flag (`resetMessage`, `resetTimedOut`, `dbResetMessage`, `dbResetTimedOut`, `redateMessage`, `redateTimedOut`, `simulateMessage`, `simulateTimedOut`, `dbLoadMessage`, `dbLoadTimedOut`), `errRecord`, `errRecordMsg`.

**From 2026-12-12 (`prompts/011`, version 3.0; it was 2.0).** The model clears the last run from Appian and both platforms whatever the mode, re-dates the standing cases, loads the mode's platforms, and starts intake once after every load for the mode succeeded. Nodes 12 to 18 are new.

| Order | Node (id) | Reads | Writes |
|---|---|---|---|
| 1 | Start (1) | | |
| 2 | Start Process, synchronous, "Clear the last run (SO_resetRun, sync)" (6) | `cons!SO_PM_RESET_RUN`, `runName` | `resetMessage` = the child's `pv!message`; `resetTimedOut` |
| 3 | XOR "Last run cleared?" (7) | `resetMessage` starts "OK run=" | Routes: yes to 12, otherwise to 20 |
| 4 | Start Process, synchronous, "Clear the last run from Databricks" (12) | `cons!SO_PM_RESET_SESSION_DATABRICKS`, `upper(runName)` | `dbResetMessage`, `dbResetTimedOut` |
| 5 | XOR "Cleared from Databricks?" (13) | `dbResetMessage` starts "OK run=" | Routes: yes to 8, otherwise to 20 |
| 6 | Start Process, synchronous, "Re-date the standing cases" (8) | `cons!SO_PM_REDATE_STANDING_CASES` | `redateMessage`, `redateTimedOut` |
| 7 | XOR "Standing cases re-dated?" (9) | `redateMessage` starts "OK " | Routes: yes to 14, otherwise to 20 |
| 8 | XOR "Load Snowflake?" (14) | `dataMode` | DATABRICKS to 16; otherwise to 10 |
| 9 | Start Process, synchronous, "Load a fresh run (SO_simulateRun, sync)" (10) | `cons!SO_PM_SIMULATE_RUN`, `upper(runName)`, `startIntake: false()` | `simulateMessage`, `simulateTimedOut`. With `startIntake` false, `SO_simulateRun` does not start intake |
| 10 | XOR "Snowflake loaded?" (15) | `simulateMessage`, `dataMode` | Not "OK run=" to 20; BOTH to 16; otherwise to 18 |
| 11 | Start Process, synchronous, "Load the demo trades into Databricks" (16) | `cons!SO_PM_SIMULATE_FEED_DATABRICKS`, `upper(runName)` | `dbLoadMessage`, `dbLoadTimedOut` |
| 12 | XOR "Databricks loaded?" (17) | `dbLoadMessage` starts "OK run=" | Routes: yes to 18, otherwise to 20 |
| 13 | Start Process, asynchronous, "Start intake" (18) | `cons!SO_PM_INTAKE_RUN`, `upper(runName)` | Starts `SO_intakeRun` once, in the background |
| 14 | Script "Report the load" (11) | the load messages, `dataMode` | `ok` true; `status` "LOADED"; `message` = the Snowflake load's message (SNOWFLAKE), the Databricks load's (DATABRICKS), or "Snowflake: <message> \| Databricks: <message>" (BOTH) |
| — | Script "Stop at the failed step" (20) | the step messages | `ok` false; `status` "FAILED"; `message` = the failed step's own message, word for word, or a sentence naming a step that returned none. Checked in order: reset, Databricks reset, re-date, Snowflake load, Databricks load |
| 15 | XOR "Run record known?" (29) | `runId` | Routes: present to 30, otherwise to End |
| 16 | Write Records "Close the run record" (30) | `runId`, `status`, `message` | The SO Demo Run row by `id`: `status`, `message` (first 4,000 characters), `updatedOn` |
| 17 | End (2) | | |

Notes
- `SO_resetRun`, `SO_resetSessionDatabricks`, `SO_simulateFeedDatabricks` and `SO_simulateRun` (with `startIntake` false since 2026-12-12) are called through Start Process. Their `message` is not a process parameter, so a Sub-Process node cannot map it out; the Start Process smart service (`appian.system.smart-services.start-process-6`) returns it in `ProcessInfo`, read with `ac!ProcessInfo.pv.message`. The initiator needs viewer on the child model for that.
- A step that fails or refuses stops the chain: nothing after it runs. `SO_demoRunState` hands the recorded message to the console, which shows it until the next press.
- Run time before 2026-12-12: about 32 seconds (reset 9, re-date 8, load 8, the rest between steps). Times per mode from 2026-12-12 are in BUILD_LOG.
