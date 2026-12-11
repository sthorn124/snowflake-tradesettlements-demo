# Phase 12, session 2: the other four Databricks record types, their relationships and desk security

Session 1 (`prompts/008`) left one Databricks record type, `SO Databricks Trade Prediction`, and a `databricksPrediction` relationship on `SO Settlement Case`. This session adds the other four, wires all five together the way the Snowflake ones are wired, and gives them the same security. It changes no screen, rule or process model.

Ruled by Scott on 2026-12-11:

- The approach in the Phase 12 block of `BUILD_PLAN.md`: Databricks record types beside the Snowflake ones.
- "Prepare the demo" will become three buttons: using Snowflake, using Databricks, using both. That is a later session. Build none of it here.

Rules for this session:

- Read Databricks only through Appian. Do not reach Databricks any other way (a CLI, an SDK, REST or a Databricks plugin), even if a tool for it is present.
- The repo is public. Never print or record the connected system's secret, client ID, server hostname or HTTP path.
- No sail. Every check runs through the Dev MCP as the design account, and says so.
- Consult docs-search on relationships and record-level security for Databricks-backed record types before Part 2.
- The only change to an existing object is one new relationship on `SO Settlement Case` (Part 2).
- If a call is refused or a capability is missing, stop that part and report the call and the error word for word. Do not work around it. Where the Dev MCP cannot do a step, write Scott numbered Designer steps for it and wait.
- Scott's yes, given here: delete the `zz` design objects this session creates. Nothing else.

## Part 1: Four record types, created by Scott in Designer

The Dev MCP cannot create a record type on `SO Databricks Data Source` (measured 2026-12-11). So Scott creates each one in Designer from steps you write.

1. Read back the four Snowflake record types: `SO Trade`, `SO Counterparty`, `SO Instrument`, `SO Settlement History`. Take each one's fields, key, object security and record-level rules.
2. Write Scott one set of numbered Designer steps, click by click, for these four:

   | New record type | Databricks table | Snowflake twin |
   |---|---|---|
   | `SO Databricks Trade` | `trades` | `SO Trade` |
   | `SO Databricks Counterparty` | `counterparties` | `SO Counterparty` |
   | `SO Databricks Instrument` | `instruments` | `SO Instrument` |
   | `SO Databricks Settlement History` | `settlement_history` | `SO Settlement History` |

   For each one the steps give: the connected system, the table, direct data access (never sync), the key field, and every field name and type, equal to the twin's. They also give a description with no stray characters, and the key field as the record title.
3. Stop and wait for Scott to say the four exist.

Pass conditions, read through each new record type once it exists:

- Row counts: `SO Databricks Trade` 50,000, `SO Databricks Counterparty` 50, `SO Databricks Instrument` 200, `SO Databricks Settlement History` 50,000.
- No trade id starts `TRD9`. `SO Databricks Settlement History` has 6,416 rows with status `FAILED`.
- Each record type has the same field names and Appian types as its twin. List every difference.
- For five rows you name on each record type, every field equals the twin's value for the same key.

## Part 2: Relationships

1. Read back every relationship the five Snowflake record types have with each other.
2. Give the five Databricks record types the same relationships with each other: same names, same types, same key fields.
3. Add one relationship on `SO Settlement Case`: many-to-one to `SO Databricks Trade` on the trade id, named `databricksTrade`. It sits beside `trade` and `databricksPrediction`, which stay as they are.
4. Read `SO Settlement Case` back: its fields, its other relationships, its actions and its security are as they were. `SO_analystWatchlist`, `SO_caseDetail` and `SO_supervisorCommand` still evaluate with no error.

Pass condition: for the 17 standing cases (session `P4-VERIFY`), read these fields twice, once through `trade` and once through `databricksTrade`: desk, direction, notional, ticker, instrument name, counterparty name, counterparty risk tier, fail probability and risk tier. Every value is equal on all 17. Leave the demo run's cases out: their trades are not in Databricks.

## Part 3: Security

1. Give each Databricks record type the same object security as its twin.
2. Give each Databricks record type the same record-level rules as its twin. `SO Databricks Trade` gets what `SO Trade` has: supervisors see every row, and analysts see desk `EQ_FLOW`. `SO Databricks Trade Prediction` gets what `SO Trade Predictions` has.
3. Read each one back and show it beside its twin's.

What this session cannot check: what `alex.analyst` sees. No screen reads these record types yet, and there is no sail. Say so, and add a `TODO.md` item: the desk rule is checked as a persona in the session that switches the screens.

## Part 4: Timing

Time the two reads from Part 2's pass condition, the Snowflake path and the Databricks path. Make one warm-up read of each, then run each three times. Time them the same way and say how. Report every time, not an average. Times are reported, not judged.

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

Core §10. Put the answers first, right under the header, one plain sentence each:

- Do all five Databricks record types return the same data as their Snowflake twins?
- Are they related and secured the same way?
- What could the Dev MCP not do, so that Scott did it in Designer?

In `BUILD_PLAN.md`, tick "Five Databricks record types with their relationships and desk security" if every part passed, or say what is left. In `.kiro/steering/project.md`, record the four record types, the relationships and the security.
