# Closeout — 2026-12-11 — Phase 12 session 3: the 15 demo trades load into and clear from Databricks

**How does Appian write to Databricks?** With Write Records and Delete Records on the Databricks record types. These run as the service principal of `SO Databricks Data Source`, and Databricks accepts them only because `trades` and `trade_predictions` now have the `catalogManaged` table feature, which Scott turned on during the session by his own ruling.

**Do the load and reset work, and do the 15 rows equal the Snowflake packet?** Yes. A load gives `OK run=ZZP010 trades=15 predictions=15 high_or_critical=3`, a reset gives `trades_deleted=15 predictions_deleted=15` and then `0` and `0`, and all 15 rows equal Snowflake's `DEMO` run row by row on every value except dates and times.

**Is the 50,000-row baseline untouched?** Yes. It was read before the first write and after every write and delete, and stayed at 50,000 rows per table with the same tiers and column sums; the last read is byte-identical to the first.

**What did Scott do in Designer, if anything?** Nothing. He ran two Databricks scripts instead: the MODIFY grant before the session, and `databricks/enable-catalog-commits.sql` during it.

## Scope and identity

- **The session ran in Claude Code.** The `credits.py` step was skipped (CLAUDE.md).
- **Reads:** every read and design call was made through the Dev MCP as `scott.thorn@appian.com`, a member of `SO Supervisors` (full scope).
- **Writes:** every write and delete in Databricks ran as the service principal of `SO Databricks Data Source`, in processes the design account started.
- **Not used:** sail, personas and the runtime server.
- **Run name:** every test used `ZZP010`, whose ids are `TRD9ZZP01001` to `TRD9ZZP01015`. No other id was written.

## What happened, in order

1. **Part 1: Write Records refused.**
   - Write Records on both Databricks tables was refused by Databricks: `TRANSACTION_NOT_SUPPORTED.WRITE_NON_CATALOG_MANAGED_TABLE`.
   - The cause: Appian sends a MERGE inside a transaction, and Databricks writes in a transaction only to tables that have the `catalogManaged` feature.
   - Delete Records on an absent id gave 0, with no error.
2. **Scott's ruling.** The prompt's fallback was SQL through an integration. Scott replaced it: "no we should just enable the table features instead of doing all this".
3. **The script.** The session wrote `databricks/enable-catalog-commits.sql`. Scott ran it: "Ran it, all PASS".
4. **The probe again.** The write probe wrote and deleted one trade and one prediction. Deleting the prediction left its trade intact.
5. **Part 2: the build.** Three rules and two process models.
6. **Part 3: the checks.** All ten passed, and a negative control of the comparison check failed where it should.
7. **Cleanup.** The three `zz` objects were deleted, and their absence was read back.

## What changed, by object (NY, application Settlement Operations)

| Object | UUID | Version | What it is |
|---|---|---|---|
| `SO_demoFeedRows` | `_a-0000f0d8-4312-8000-9c6b-011c48011c48_641379` | 1 | The 15 demo rows, defined once in Appian. They equal `SIMULATE_FEED`'s two VALUES lists on all 17 values of all 15 rows. |
| `SO_demoRunIds` | `_a-0000f0d8-4312-8000-9c6b-011c48011c48_641385` | 1 | The procedures' run-name rule, returning the refusal sentence, the run code and the fifteen ids. |
| `SO_demoFeedDatabricksRecords` | `_a-0000f0d8-4312-8000-9c6b-011c48011c48_641391` | 1 | The 15 trade and 15 prediction record values for a run code and load time. |
| `SO_simulateFeedDatabricks` | `0001f0d9-8ebe-8000-3104-7f0000014e7a` | created | Loads a run into Databricks. Counterpart of `SIMULATE_FEED`. |
| `SO_resetSessionDatabricks` | `0001f0d9-8ee5-8000-3106-7f0000014e7a` | created | Clears a run from Databricks. Counterpart of `RESET_SESSION`. |

- **Security on the two models:** `SO_simulateRun`'s role map, read back the same: administrator `SO Administrators`, viewer the same three groups, initiator the same one group.
- **The rules:** they sit in "SO Rules & Constants" and inherit its security.
- **Repo files:**
  - Databricks: `databricks/enable-catalog-commits.sql` (committed earlier in the session).
  - Outlines: `.work/pm_SO_simulateFeedDatabricks.md` and `.work/pm_SO_resetSessionDatabricks.md`.
  - Generators and checks, in `.work/gen/`: `p12_feed_models.py`, `p12_feed_check.py` with `p12_feed_check.sailt`, the three rule sources, `zz_p12dbState.sailt`, and the Phase 12 additions to `expand.py`.
- **Throwaways:** `zz_p12dbState` (rule), `zz_p12WriteProbe` (process model) and `zz_p12FeedCheck` (rule) were created and deleted.
  - Before deletion, each had the application as its only dependent.
  - After deletion, each read back as not found.
  - No `zz` rule or process model is left in the application.
- **Nothing else changed:**
  - no existing object was changed;
  - no case was written and no agent ran;
  - Prepare, `SO_simulateRun`, `SO_resetRun` and `SO_intakeRun` were not run.

## How the two models work

**Both models refuse first, then act.**
- **First check:** `P4-VERIFY`, matched by name and case-insensitively.
  - The load model says "REFUSED: P4-VERIFY is the built-in test data, not a demo run. Nothing was sent to Databricks."
  - The reset model says "… Nothing was deleted."
- **Second check:** a run name that breaks the rule. The message is the procedures' own REFUSED sentence.

**Load (`SO_simulateFeedDatabricks`).**
- Writes the 15 trades, then the 15 predictions, with Write Records.
- Stops at a failed write with "Databricks write failed: " followed by the error word for word.
- Ends by counting the run's ids in both record types, and the High or Critical tiers among the predictions.
- **Values:**
  - the trade date is the day before the load's UTC date, and the trade settles on that date;
  - matched-at is 18:mm UTC on the trade date;
  - scored-at is the load time;
  - `topRiskFactors` reads "Counterparty Risk=<2.5 × the counterparty's historical fail rate>; <factor>=<n>; <factor>=<n>". The rate is read from `SO Databricks Counterparty`.
- **Loading twice** updates the same 15 rows, because the write is a MERGE on the trade id.

**Reset (`SO_resetSessionDatabricks`).**
- Deletes the 15 predictions, then the 15 trades, with Delete Records. Each is given exactly the fifteen ids.
- **Its counts are Delete Records' own output:** the rows actually deleted, not the ids sent.

**Shared.** Neither model touches a case, starts intake or calls Snowflake. Neither is wired to anything yet.

## Verified (all through the Dev MCP as the design account)

| Check | Result |
|---|---|
| 1. Load `ZZP010` | `OK run=ZZP010 trades=15 predictions=15 high_or_critical=3`. Exactly 15 trades and 15 predictions carry the run's ids, and there are no other `TRD9` rows. |
| 2. Values | 15 of 15 rows equal `SO_demoFeedRows` and Snowflake's `DEMO` run, row number by row number, on: instrument, counterparty, direction, notional, currency, lag, trader, desk, quantity, matched, fail probability and tier. |
| 3. Dates and times | 15 of 15 rows are correct (load on 12 December UTC): trade date 2026-12-11, settlement date 2026-12-12, matched-at 18:mm UTC with the row's minute, scored-at 03:07:53 UTC (the load ran at 03:07:52.660). |
| 4. `topRiskFactors` | 15 of 15 are as built. Each has three "name=value" parts, and its Counterparty Risk text equals, character for character, that of a baseline row of the same counterparty. |
| 5. Relationships | 15 of 15 trades reach their prediction, counterparty and instrument. 8 are on EQ_FLOW. |
| 6. Second load | Same message, still 15 and 15. Checks 2 to 5 pass again, with scored-at updated to the second load (03:10:48 UTC). |
| 7. Reset | `OK run=ZZP010 trades_deleted=15 predictions_deleted=15`. A second reset gives `trades_deleted=0 predictions_deleted=0`, with no error. |
| 8. Refusals | `P4-VERIFY` and a 14-character name were refused by both models with the exact sentences. No write node ran. This check ran first. |
| 9. Baseline | After every step: 50,000 base rows per table; tiers 1,824 / 10,637 / 16,995 / 20,544; the same column sums. |
| 10. End state | No `ZZP010` row. Snowflake's 15 `DEMO` rows and all 20 cases are as at the start. The final state read is byte-identical to the first. No `zz` object is left. |
| Timing | Load: 14.9 s and 16.4 s. Reset: 7.0 s, and 3.8 s when there was nothing to delete. |

**Negative control.** The check behind 2 to 5 was run once with the expected rows reversed and the load date moved a day. Results: values 1 of 15, dates 0 of 15, factor shape 1 of 15. The check can fail.

**One fix to the check, not the data.** For CP0037 and CP0028, the lowest baseline trade id leads with Extended Settlement, not Counterparty Risk. The check now compares against a baseline row of the same counterparty that leads with Counterparty Risk.

## Not verified

- **The models' failed-write branch was not run.**
  - It reads Write Records' `ErrorOccurred` output. When Databricks refused, the probe showed that output as true, with the error text.
  - No write failed once the models existed.
  - The break-test is written into the TODO item for re-creating a table, the one moment the feature is naturally absent.
- **No page was rendered and no persona read anything.** Nothing user-facing changed: no screen, no record type, and no rule a screen reads.
- **Not tried:** whether restoring a table from Databricks history keeps the feature.

## Browser and persona checklist (Scott)

1. Open the Watchlist, one case from it, and the Supervisor page. Each loads as before.
2. Open the Demo Admin console. It looks as before, with its one Prepare button.
3. As `alex.analyst` and as `sam.supervisor`: nothing changes on any page.

## Rulings

- **Made this session.** Scott: "no we should just enable the table features instead of doing all this".
  - This replaced the prompt's SQL route.
  - No HTTP connected system, warehouse constant or integration was built.
- **Needed.** None.

## Promotion candidates

**1 found; listed.**

**The trap.** Write Records on a Databricks record type with direct data access sends a transactional MERGE. Databricks refuses it unless the table has `catalogManaged`.

**The working form.** Once the feature is on:
- Write Records and Delete Records both work;
- writing the same key again updates the row;
- Delete Records counts the rows it actually deleted.

**The gates.** All five pass. The evidence was measured before and after the feature, on both tables. It supplements the 26.10 data-sync docs page, which lists Databricks as writable and names no table requirement.

**Why it is not promoted.** The skill's source of truth is the Kiro workspace, which this session does not edit. Trigger: Scott's next promotion pass there.

## TODO changes

- **Closed:**
  - "Give Appian's Databricks login write permission on two tables";
  - "Run `prompts/010`".
- **Added, done:** "Turn on `catalogManaged`".
- **Added, open:**
  - the 15 demo rows are defined in two places (`SO_demoFeedRows` and `SIMULATE_FEED`), so a change to one is a change to the other;
  - re-run `databricks/enable-catalog-commits.sql` if either table is re-created, with the failed-write break-test before it;
  - the browser and persona checks of `prompts/010`.

## BUILD_PLAN changes

- **Phase 12 "Load and clear the 15 demo trades in Databricks from Appian":** ticked ✅ 2026-12-11.
- **The three-buttons item:** now notes that the two Databricks models need `cons!` constants for the Start Process node.

## project.md changes

- **Databricks deliverables:**
  - the exception now names the two models;
  - a new entry covers how Appian writes to Databricks: what it sends, the refusal, the ruling, re-creating a table, and the docs.
- **Appian application:** a new entry lists the two models and three rules, with their UUIDs, the factor format, the Snowflake equality and the timings.
- **Files in this repo:** the new `.work/gen` generators.

## Next

The three Prepare buttons (BUILD_PLAN Phase 12), which will start these two models for the Databricks and Both modes.
