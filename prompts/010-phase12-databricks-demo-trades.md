# Phase 12, session 3: load and clear the 15 demo trades in Databricks

Sessions 1 and 2 (`prompts/008`, `prompts/009`) built five Databricks record types that return the same data as the Snowflake ones. Databricks holds the 50,000 baseline trades and none of the 15 demo trades, whose ids start `TRD9`. This session builds two process models: one puts a run's 15 demo trades into Databricks, the other takes them out. It wires them to nothing. The three Prepare buttons are a later session.

Ruled by Scott on 2026-12-11: each Prepare button loads the 15 demo trades into the platform it names. So Appian now writes to Databricks. `.kiro/steering/project.md` records that exception under "Databricks deliverables".

Before this session Scott gave Appian's Databricks login (a service principal) write permission on the tables `trades` and `trade_predictions` (`databricks/grant-demo-feed-write.sql`). If a write is refused for lack of permission, stop and report the error word for word.

Rules for this session:

- Every write to Databricks goes through an Appian object in this application, run through the Dev MCP. Do not reach Databricks any other way (a CLI, an SDK, REST or a Databricks plugin), even if a tool for it is present. Reads still go through the record types.
- Write only to `trades` and `trade_predictions`, and only rows whose trade id is one of a run's fifteen: `TRD9` + the run code + `01` to `15`. Every delete names those exact ids. Never `LIKE`, never a range, never a statement without the id list. No DDL.
- Use one run name for every test: `ZZP010`. Its ids are `TRD9ZZP01001` to `TRD9ZZP01015`.
- The baseline is the 50,000 rows in each table whose id does not start `TRD9`, in tiers 1,824 / 10,637 / 16,995 / 20,544. Read it through the Databricks record types before the first write and after every write. If it is ever different, stop and report. Do not try to repair it: Scott can restore a table from its Databricks history.
- Change no existing object. Do not run Prepare, `SO_simulateRun`, `SO_resetRun` or `SO_intakeRun`. This session creates no case and starts no agent run.
- The repo is public. Never print or record a secret, client ID, server hostname, HTTP path or warehouse id.
- No sail. Every check runs through the Dev MCP as the design account, and says so. Say also which account writes to Databricks: it is the connected system's service principal, not the design account.
- Consult docs-search before Part 1, on Write Records and Delete Records for a record type on direct data access.
- If a call is refused or a capability is missing, stop that part and report the call and the error word for word. Do not work around it, except as Part 1 step 3 says.
- Scott's yes, given here: delete the `zz` design objects this session creates. Nothing else.

## Part 1: Find how Appian writes to Databricks

Appian's docs do not say whether Write Records works on a Databricks record type. Find out with one row.

1. In a `zz` process model, write one `SO Databricks Trade` row with id `TRD9ZZP01001` using Write Records. Read it back through the record type. Delete it with Delete Records. Read that it is gone, and that the baseline is unchanged. Do the same for one `SO Databricks Trade Prediction` row.
2. If both work, Part 2 uses Write Records and Delete Records. Skip step 3.
3. If Appian or Databricks refuses, report the error word for word. Then use SQL instead:
   - Appian sends SQL to Databricks' SQL Statement Execution API (`POST /api/2.0/sql/statements` on the workspace host) through an integration. Scott's terminal check on 2026-12-11 reached the warehouse that way. It signed in as the service principal at `/oidc/v1/token` with scope `all-apis`.
   - Two things are Scott's to make in Designer, because they hold the secret and the warehouse id: an HTTP connected system named `SO Databricks API` (OAuth 2.0 Client Credentials Grant), and a Text constant named `SO_DATABRICKS_WAREHOUSE_ID`. Write him numbered steps, click by click, and wait. Consult docs-search first. `SO Snowflake SQL API` and `SO_simulateFeed` are the model.
   - No object takes SQL text as an input. The run name is the only thing a caller can vary, and it reaches Databricks as a statement parameter, not pasted into the SQL.
   - Ask Databricks to cancel a statement that has not finished within the wait, so that nothing completes later unseen.

## Part 2: The two process models

- Name them `SO_simulateFeedDatabricks` and `SO_resetSessionDatabricks`. They are the Databricks counterparts of the Snowflake procedures `SIMULATE_FEED` and `RESET_SESSION` in `snowflake/simulate-reset-procedures.sql`. That file is the contract. Read it first.
- Each takes `runName` and ends with `message`, which a parent process can read the way `SO_prepareRunSteps` reads `SO_simulateRun`'s. Security as `SO_simulateRun`.
- Same run-name rule, same run code, same `REFUSED:` sentences and same `OK run=…` messages as the procedures. The counts in a message come from what was written or deleted, never assumed.
- Both refuse `P4-VERIFY` by name with the sentences `SO_simulateRun` and `SO_resetRun` use, saying Databricks where those say Snowflake. Nothing is sent to Databricks.
- The load writes the same 15 trades and 15 predictions as `SIMULATE_FEED`: the same values for each row number, trade date yesterday and settlement date today on the UTC date, matched at 18:mm UTC on the trade date with that row's minute, and scored-at the time of the load. Loading a run twice leaves 15 and 15.
- `topRiskFactors` is one line of text in the shape the Databricks baseline uses. Read a few baseline rows for the exact shape. First comes Counterparty Risk at 2.5 × the counterparty's historical fail rate, read from `SO Databricks Counterparty`. Then come that row's two factors from the procedure.
- The 15 rows are defined once in Appian, in one expression rule.
- A write that fails ends with a message that starts `Databricks write failed:` and carries the error word for word.
- Neither model touches a case, starts intake or calls Snowflake.

## Part 3: Checks

Pass conditions, read through the Databricks record types as the design account:

1. Load `ZZP010`. The message is `OK run=ZZP010 trades=15 predictions=15 high_or_critical=3`. Exactly 15 trades and 15 predictions hold the run's ids.
2. Every value of the 15 equals what `SIMULATE_FEED` writes for that row number: on the trade the instrument, counterparty, direction, notional, currency, confirmation lag, trader, desk, quantity and matched = true; on the prediction the fail probability and the risk tier. Where Snowflake holds a loaded run now, also compare the 15 with it through `SO Trade` and `SO Trade Predictions`, row number by row number, leaving the dates and times out. Where it holds none, say so.
3. Dates and times as Appian reads them back: trade date yesterday (UTC), settlement date today (UTC), matched-at yesterday at 18:mm UTC with the row's minute, scored-at within two minutes of the load.
4. `topRiskFactors` on all 15 has the baseline's shape and the values Part 2 gives.
5. All 15 trades reach their prediction, counterparty and instrument through the relationships. Eight of the 15 are on desk EQ_FLOW.
6. Load `ZZP010` again: still 15 and 15, and the same message.
7. Reset `ZZP010`. The message is `OK run=ZZP010 trades_deleted=15 predictions_deleted=15`, and no row holds the run's ids. Reset it again: both counts are 0 and nothing fails.
8. `P4-VERIFY` and a run name of 14 characters are each refused by both models with the right sentence, and nothing is written.
9. The baseline is unchanged after every step above.
10. At the end Databricks holds no `ZZP010` row, Snowflake's rows and every case are as they were at the start, and no `zz` object is left.

Time one load and one reset, and report both times.

## Verification

As the design account: every pass condition above, with the account stated on each read.

What each persona should see. A session cannot check these without sail, so they are Scott's:

- `alex.analyst`: nothing changes on any page.
- `sam.supervisor`: nothing changes on any page.

## Operator's browser checklist (Scott)

1. Open the Watchlist, one case and the Supervisor page. They load as before.
2. Open the Demo Admin console. It looks as before, with its one Prepare button.

## Close-out

Core §10. Put the answers first, right under the header, one plain sentence each:

- How does Appian write to Databricks: Write Records, or SQL through an integration?
- Do the load and the reset work, and do the 15 rows equal the Snowflake packet?
- Is the 50,000-row baseline untouched?
- What did Scott do in Designer, if anything?

In `BUILD_PLAN.md`, tick "Load and clear the 15 demo trades in Databricks from Appian" if every check passed, or say what is left. In `.kiro/steering/project.md`, record how Appian writes to Databricks, the two process models and the rule that holds the 15 rows. Add a `TODO.md` item: the 15 rows are now defined in two places, the Snowflake procedure and that rule, and a change to one is a change to the other.
