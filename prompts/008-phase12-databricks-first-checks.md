# Phase 12, session 1: the Databricks connection, the first Databricks record type, and three checks

This session starts Phase 12 (Databricks). It builds one record type and one relationship, and it answers the three open questions under "Gates" in the Phase 12 block of `BUILD_PLAN.md`. It changes no screen, rule or process model.

Before this session, Scott:

- Copied the five baseline tables into Databricks (2026-12-07): catalog `capital_markets`, schema `trade_settlement`, tables `counterparties`, `instruments`, `trades`, `settlement_history`, `trade_predictions`. The 15 demo trades, whose ids start `TRD9`, are left out on purpose. His check `databricks/verify-baseline-copy.sql` returned PASS on all eight rows.
- Created the Databricks connected system in Designer (2026-12-11). Its Test Connection passed. Appian signs in to Databricks as a service account, which has been given access to the catalog, the schema and the SQL warehouse.

Rules for this session:

- Read Databricks only through Appian. Do not reach Databricks any other way (a CLI, an SDK, REST or a Databricks plugin), even if a tool for it is present. Anything that has to run inside Databricks is written to `databricks/` as a script for Scott, ending in one statement that returns one PASS/FAIL grid.
- The repo is public. Never print or record the connected system's secret, client ID, server hostname or HTTP path. Record its name and UUID only.
- No sail. Every check runs through the Dev MCP as the design account, and says so.
- Consult docs-search on Databricks-backed record types, and on queries that span two sources, before Part 1.
- The only change to an existing object is one new relationship on `SO Settlement Case` (Part 3).
- If a call is refused or a capability is missing, stop that part and report the call and the error word for word. Do not work around it. Go on to the next part that does not depend on it.
- Scott's yes, given here: delete the `zz` design objects this session created. Nothing else. The record type and the relationship are kept.

## Part 1: The connection and one record type

1. Find the Databricks connected system in the Settlement Operations application. Its expected name is `SO Databricks Data Source`. If it has another name, use the one that exists, report its name, and do not rename it.
2. List what Appian can see in `capital_markets.trade_settlement`: the tables, and each table's columns and types. All five tables must be there.
3. If a read from Databricks times out, the SQL warehouse may be starting. Wait a minute and try once more before you report a failure.
4. If the connected system is missing, or a table cannot be seen, say exactly what is missing. A table that cannot be seen means the service account lacks a Databricks permission. Then do Part 2 only and close out.
5. Create the record type `SO Databricks Trade Prediction` on the table `trade_predictions`.
   - Direct data access. Never sync.
   - Primary key: the trade id.
   - The same field names and types as `SO Trade Prediction`, read back from that record type.
   - One more field, `topRiskFactors`, for the column `TOP_RISK_FACTORS`. In Databricks that column is expected to hold one line of text per trade. Report what it holds. Nothing reads it yet.
   - Object security: the same as `SO Trade Prediction`, read back from it. No record-level rule yet. Add a `TODO.md` item saying the rule arrives with the other four record types.
   - If the Dev MCP cannot create a record type on this source, write the Designer steps for Scott to create this one record type. Do Part 2 while Parts 1 and 3 wait for him.
6. Build nothing for the other four tables. In the close-out give one table per Databricks table: each column, its Databricks type, and the field and type it matches on the Snowflake record type (`SO Trade`, `SO Counterparty`, `SO Instrument`, `SO Settlement History`). Mark every difference.

Pass conditions, read through the new record type:

- 50,000 rows, and no trade id starts `TRD9`.
- By risk tier: Critical 1,824, High 10,637, Medium 16,995, Low 20,544.
- For five baseline trades you name, `TRD000001` and `TRD050000` among them: fail probability, risk tier and scored-at are equal on `SO Databricks Trade Prediction` and `SO Trade Prediction`. If scored-at differs by a fixed number of hours, report the number and change nothing.

## Part 2: Can a screen take its record field from a rule?

Why it matters: to switch platforms, a screen would ask a rule which field to read, for example the fail probability on Snowflake or the one on Databricks. If Appian allows that, the four objects that read trade data change once. If it does not, they need a deeper rewrite.

This part needs no Databricks. Use the Snowflake record types, on throwaway `zz` rules and one `zz` interface.

1. Read `SO_caseDetail`, `SO_analystWatchlist`, `SO_supervisorCommand` and `SO_caseContext`. List every way they use a record field reference: in a query's fields, in a filter, in a sort, to read a value out of a returned row, to reach a field through a relationship, and any other you find.
2. For each way, test the same expression twice: once with the reference written in place, once with the reference returned by a rule.
3. Test one more: a rule that returns the record type itself, used as a query's record type.

Pass condition for each way: the object validator accepts it, it evaluates, and it returns the same values as the reference written in place. For each one that fails, give the error word for word. End with one line per way: works, or does not.

## Part 3: One timed read across both platforms

Why it matters: with predictions on Databricks and trades on Snowflake, one query reads a case from Appian, its trade from Snowflake and its prediction from Databricks. Appian's documentation says it joins inside the source when it can, and otherwise fetches the whole table first. Each source table has 50,000 rows.

1. Add one relationship on `SO Settlement Case`: many-to-one to `SO Databricks Trade Prediction` on the trade id, named `databricksPrediction`. Read the record type back: its other relationships, fields, actions and security are as they were. `SO_analystWatchlist` and `SO_caseDetail` still evaluate with no error.
2. Read fail probability and risk tier for the 17 standing cases (session `P4-VERIFY`) three ways. Leave the demo run's cases out: their trades are not in Databricks.
   - a. As today: through `trade` to the Snowflake prediction.
   - b. Through `databricksPrediction`.
   - c. With no relationship: take the 17 trade ids, then query `SO Databricks Trade Prediction` filtered to those ids.
3. Read the count by risk tier over the whole table, once on `SO Trade Prediction` and once on `SO Databricks Trade Prediction`.
4. Before timing, make one warm-up read on each platform, so a warehouse that is starting does not count. Then run each read three times. Time them all the same way and say how. Report every time, not an average.

Pass conditions:

- a, b and c return the same fail probability and risk tier for all 17 cases.
- The two counts by tier are equal, apart from demo trades on the Snowflake side if a run is loaded. Say whether one is.
- Times are reported, not judged. For b, say whether Appian joined inside Databricks or fetched the whole table, with your evidence. If you cannot tell, say so.

## Verification

As the design account: every pass condition above, with the account stated on each read.

What each persona should see. A session cannot check these without sail, so they are Scott's:

- `alex.analyst`: nothing changes on any page.
- `sam.supervisor`: nothing changes on any page.

## Operator's browser checklist (Scott)

1. Open the Watchlist. It loads as before.
2. Open any case from it. It loads as before.
3. Open the Supervisor page. It loads as before.

## Close-out

Core §10. Put the three answers first, right under the header, one plain sentence each:

- Does Appian read Databricks from NY?
- Can a screen take its field from a rule?
- How long does the read across both platforms take, beside the Snowflake-only read?

In `BUILD_PLAN.md`, tick each Phase 12 gate with its answer, or leave it open with what blocked it. In `.kiro/steering/project.md`, record the new record type, the new relationship, what was measured about Databricks (no hostname, client ID or secret), and the rule for Databricks scripts. Do not write the Phase 12 approach as decided. Scott rules on it after he reads the close-out.
