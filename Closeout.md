# Closeout — 2026-12-11 — Phase 12 session 1: Appian reads Databricks, a field can come from a rule, and the read across both platforms is timed (`prompts/008`)

- **Does Appian read Databricks from NY?** Yes: the new record type `SO Databricks Trade Prediction` reads all 50,000 rows of `trade_predictions` through `SO Databricks Data Source`, and its values match Snowflake's. Scott had to create it in Designer, because the Dev MCP cannot list or create on that connected system.
- **Can a screen take its field from a rule?** Yes: every way the four objects use a record field reference gave the same values when a rule returned the reference. One rule that returns either the Snowflake path or the Databricks path gave the same 17 rows on both.
- **How long does the read across both platforms take, beside the Snowflake-only read?** About the same. One query over the 17 standing cases read the case from Appian, the Snowflake prediction through `trade` and the Databricks prediction through `databricksPrediction` in 913, 668 and 551 ms. The Snowflake-only read took 1,126, 626 and 859 ms. Whether Appian sent Databricks the 17 trade ids or fetched the whole table cannot be told from Appian; `databricks/appian-query-history.sql` will show it.

The session ran in Claude Code. The `credits.py` step was skipped, because `CREDITS.md` is built from Kiro's own records.

## Scope and identity

- **Prompt:** `prompts/008-phase12-databricks-first-checks.md`, one session, about 19:50 to 21:15 UTC.
- **Account:** every Appian call went through the Dev MCP (server `appian`) as `scott.thorn@appian.com`. `loggedInUser()` read that name, and the account is a direct member of `SO Supervisors`, so every read below is full scope.
- **Groups read back:**
  - `SO Users` holds `SO Administrators`, `SO Analysts` and `SO Supervisors`; `SO Analysts` and `SO Supervisors` are siblings.
  - `SO Analysts` has one member, `alex.analyst`.
  - `SO Supervisors` has 12 users, among them `sam.supervisor` and the design account.
- **No sail**, by the prompt. Nothing was read as `alex.analyst` or `sam.supervisor`.
- **Databricks was reached only through Appian.** No CLI, SDK, REST call or plugin touched it. Two scripts for Scott are in `databricks/`.
- **The runtime server** was not loaded and not called.
- **Docs-search** was consulted before Part 1, on two questions:
  - **Databricks-backed record types:** they are read live, not synced, and relationships to them are allowed.
  - **Queries across two sources:** Appian pushes the join down when it can. Otherwise it runs the query "unbounded", reading the rows first, and the Query Performance Monitor shows such queries.
- **Per-session ritual:** `SO_redateStandingCases` ran through `testProcessModel` (process 536924132) before any screen was rendered. It returned "OK standing cases re-dated: 17 cases, 12 comments, 14 events. Clock 2026-12-11 20:00 UTC."
- **Preflight flags (none is a gate):**
  - The pin in `reference/toolchain.md` §1 (`20260930-110421`) describes an older build. That file is owned by the template.
  - sail's version could not be read cleanly.
  - Every persona sail session is expired or errors.
  - The default `~/.sail` holds a session (`fraud.specialist`), and it should be empty.

### The Dev MCP was updated during the session, on the machine only

- **Why:**
  - NY's plugin is now 26.9.35 (build `20261207-185142`), and the local server was the 2026-11-16 build.
  - The server refused every tool: "Refused: this MCP server and the DevMCP plugin on https://ny.appiancloud.com come from different builds. The plugin (version 26.9.35, built 20261207-185142) expects MCP bundle a549b18f2f672ef2; this server is bundle c7381857c984617b, built 20261116-162817. …"
- **What was done, on Scott's instruction:** a separate install, so that two demos can run at once.
  - `~/appian-dev-mcp-server` now holds the toolkit from `~/Downloads/appian-dev-toolkit.tar.gz` (build `20261207-185142`, bundle `a549b18f2f672ef2`).
  - `uv sync` was run, and `import lcp_mcp_server` works.
  - **Rollback:** the old install is at `~/appian-dev-mcp-server-rollback-20261116-162817`. It needs `uv sync` before it runs again, because its folder moved.
  - The Kiro install in `~/appian-sc-workspace` was not used and not changed.
- **`~/.claude.json`:**
  - Its `appian` entry is as it was before the session; it was compared with the backup of 2026-12-11.
  - For a few minutes it pointed at the sc-workspace server. Scott said no, and the change was reverted.
- **After Scott reconnected:** `getDevMcpVersionInfo` read plugin 26.9.35, both halves `20261207-185142`, "No action needed".
- **Skills:**
  - `~/.claude/skills/appian-supplemental` was replaced with the Kiro workspace copy (version 2026-12-08, with its `references/`).
  - `~/.claude/skills/appian` was updated to the bundle's skills (composer `09f2e13`).
  - The old copies are in `~/appian-skill-rollback/`.
  - The repo's `skills/appian-supplemental/` now equals the Kiro workspace copy.
- **Not done:**
  - `setup-mac.sh` was not run, so `sail` and `appian-dev` still point where they did.
  - `~/.kiro` was not touched. Its `mcp.json` points at `~/appian-dev-mcp-server`, so a Kiro session that uses that entry now runs the new build too.

## What changed on NY, by object (versions from readback)

| Object | UUID | Change | Version |
|---|---|---|---|
| `SO Databricks Trade Prediction` (new record type) | `28621f4b-00ec-47c8-ae83-eabd37396cca` | Created by Scott in Designer, from the steps the session wrote after the Dev MCP refused | 2 |
| `SO Settlement Case` | `09405a10-06c7-4368-9d5e-41a148dffd15` | One new relationship, `databricksPrediction` (`4d2f0c6b-c438-4b0a-8394-1dcb97042bbf`): MANY_TO_ONE, `tradeID` → `tradeId`, NON_CASCADING | 24 → 25 |
| Standing cases, comments and events | — | Times moved by the per-session re-date | — |

### `SO Databricks Trade Prediction`

**Source:**
- `SO Databricks Data Source` (`_a-0000f0d8-4312-8000-9c6b-011c48011c48_641121`, a Databricks connected system).
- Table `trade_predictions`, schema `trade_settlement`.
- Read live, not synced.
- `getRecordType` reports `sourceType: DATABASE` for it, where the Snowflake types read `SNOWFLAKE`.

**Fields:**

| Field | UUID | Appian type | Column, as Appian reads it |
|---|---|---|---|
| `tradeId` (key) | `77c0ab75-0ed3-487b-be46-79dad1b6fc39` | Text | `TRADE_ID` VARCHAR(255) |
| `failProbability` | `56778571-1863-4777-b1e8-9b0950fb2581` | Decimal | `FAIL_PROBABILITY` DOUBLE |
| `riskTier` | `3c588950-7f36-4322-8407-4719fb9fa2e5` | Text | `RISK_TIER` VARCHAR(255) |
| `topRiskFactors` | `ea7fe561-cc6a-42d0-bcdd-6678c028762b` | Text | `TOP_RISK_FACTORS` VARCHAR(255) |
| `scoredAt` | `95f05ed0-1f78-4e58-b7d3-67a67dfd673b` | Date and Time | `SCORED_AT` TIMESTAMP |

**Security:**
- Administrator `SO Administrators`, viewer `SO Users`, default no access. That is the same as `SO Trade Predictions`, as read back from it.
- No record-level rule, as the prompt says; the TODO item is added.

**Two details to tidy in Designer:**
- The description ends with a stray `"`, which came from the brief.
- The record title is the risk tier.

### `SO Settlement Case`, read back after the change

- **Same as before:** the 16 fields, the 7 relationships it had (same UUIDs, types and update behaviour), and both record-level rules (`SO Supervisors`; `SO Analysts` with desk `EQ_FLOW`).
- **Also unchanged:**
  - the 4 actions: Record Disposition, Assign, Escalate, Add Comment (same UUIDs and visibility);
  - the object security: administrator `SO Administrators`, viewer `SO Users`, default no access;
  - record events on, the Related Actions view hidden, the title expression.
- **Only difference:** the new relationship.
- **Screens:** `SO_analystWatchlist` and `SO_caseDetail` (case 46) rendered with `diagnostics.error: null` afterwards.

## Part 1: the connection and one record type

- **The connected system:**
  - `SO Databricks Data Source`, the name the prompt expected. Found with `listConnectedSystems` in the application.
  - Its hostname, HTTP path, client ID and secret were never read or printed.
- **Listing the tables was refused.**
  - `listDatabaseTables(dataSourceName: "_a-0000f0d8-4312-8000-9c6b-011c48011c48_641121")` returned: "API error (HTTP 400): Data source not found or not available for record types: '_a-0000f0d8-4312-8000-9c6b-011c48011c48_641121'. Valid values are: '_a-0000ebae-dc00-8000-9bb5-011c48011c48_10766' (AW MariaDB Connected System), 'jdbc/adventureworks' (jdbc/adventureworks), 'jdbc/AW_DFI' (jdbc/AW_DFI), 'jdbc/Appian' (jdbc/Appian)".
  - The same call on `SO Snowflake Data Source` is refused the same way.
  - So the session could not list what Appian sees in `capital_markets.trade_settlement`.
- **Creating the record type was refused.**
  - `createRecordType(sourceType: DATABASE, dataSourceName: <the Databricks connected system>, createTable: false, tableName: trade_predictions, schema: trade_settlement, …)` returned: "API error (HTTP 400): Requested data source not found or not available for record types: '_a-0000f0d8-4312-8000-9c6b-011c48011c48_641121'. Valid values for 'dataSourceName' are: '_a-0000ebae-dc00-8000-9bb5-011c48011c48_10766' (AW MariaDB Connected System), 'jdbc/adventureworks' (jdbc/adventureworks), 'jdbc/AW_DFI' (jdbc/AW_DFI), 'jdbc/Appian' (jdbc/Appian). GET /data-sources lists them with their database types."
  - The tool's `sourceType` offers DATABASE, WEB_SERVICE, PROCESS and SALESFORCE only.
  - The session wrote Designer steps for Scott and did Part 2 while it waited. Scott created the record type.
- **Pass conditions,** read through `SO Databricks Trade Prediction` as `scott.thorn@appian.com`:
  - 50,000 rows, 0 trade ids starting `TRD9`. **PASS.**
  - Critical 1,824, High 10,637, Medium 16,995, Low 20,544. **PASS.**
  - Five trades, equal on both record types, with no hour offset in scored-at. **PASS.**

    | Trade | Fail probability | Risk tier | Scored at (UTC), both platforms |
    |---|---|---|---|
    | TRD000001 | 0.1443 | Low | 2026-08-26 08:31:18 |
    | TRD012727 | 0.7595 | Critical | 2026-08-26 08:31:18 |
    | TRD026800 | 0.7913 | Critical | 2026-08-26 08:31:18 |
    | TRD045027 | 0.1195 | Low | 2026-08-26 08:31:18 |
    | TRD050000 | 0.7175 | High | 2026-08-26 08:31:18 |

- **What `topRiskFactors` holds:**
  - One line of text per trade, 66 to 74 characters on the five read: factor=contribution pairs separated by "; ".
  - TRD000001 reads "Counterparty Risk=0.10425; Low Base Risk=0.02; Normal Operations=0.01".
  - TRD045027 reads "Counterparty Risk=0.0695; Large Notional=0.02; Large Notional=0.05", with the same factor twice. Reported as read.
  - Nothing reads the field.

### The five Databricks tables against the Snowflake record types

Appian could not list the Databricks columns, so the Databricks types of four tables are not read. `databricks/columns-against-snowflake.sql` lists every column with its Databricks type beside the Appian field and Snowflake type below, and marks each one PASS or FAIL. Until Scott runs it, the differences below are the only ones known.

**`trade_predictions`** (Databricks types as Appian reads them through the new record type)

| Column | Databricks (as Appian reads it) | `SO Trade Predictions` field | Appian type | Snowflake type | Difference |
|---|---|---|---|---|---|
| TRADE_ID | VARCHAR(255) | tradeId | Text | VARCHAR(20) | **Length: 255 against 20.** Display name "Trade ID" against "Trade Id" |
| FAIL_PROBABILITY | DOUBLE | failProbability | Decimal | DOUBLE | none |
| RISK_TIER | VARCHAR(255) | riskTier | Text | VARCHAR(10) | **Length: 255 against 10** |
| SCORED_AT | TIMESTAMP | scoredAt | Date and Time | TIMESTAMP | none; values equal, no offset |
| TOP_RISK_FACTORS | VARCHAR(255) | not mapped | Text on the new type | VARIANT | **One line of text in Databricks; a VARIANT array in Snowflake, not mapped there** |

The record type names differ too: `SO Trade Predictions` (plural, Snowflake) against `SO Databricks Trade Prediction`.

**`trades`** (`SO Trade`)

| Column | Field | Appian type | Snowflake type | Databricks type |
|---|---|---|---|---|
| TRADE_ID | tradeId (key) | Text | VARCHAR(20) | not read |
| TRADE_DATE | tradeDate | Date | DATE | not read |
| EXPECTED_SETTLEMENT_DATE | expectedSettlementDate | Date | DATE | not read |
| INSTRUMENT_ID | instrumentId | Text | VARCHAR(10) | not read |
| COUNTERPARTY_ID | counterpartyId | Text | VARCHAR(10) | not read |
| DIRECTION | direction | Text | VARCHAR(4) | not read |
| NOTIONAL | notional | Decimal | DOUBLE | not read |
| CURRENCY | currency | Text | VARCHAR(3) | not read |
| BROKER_CONFIRMATION_LAG_HRS | brokerConfirmationLagHrs | Decimal | DOUBLE | not read |
| TRADER_ID | traderId | Text | VARCHAR(10) | not read |
| DESK | desk | Text | VARCHAR(20) | not read |
| QUANTITY | quantity | Decimal | DECIMAL | not read |
| IS_MATCHED | isMatched | Boolean | BOOLEAN | not read |
| MATCHED_AT | matchedAt | Date and Time | TIMESTAMP | not read |

**`counterparties`** (`SO Counterparty`)

| Column | Field | Appian type | Snowflake type | Databricks type |
|---|---|---|---|---|
| COUNTERPARTY_ID | counterpartyId (key) | Text | VARCHAR(10) | not read |
| NAME | name | Text | VARCHAR(100) | not read |
| TYPE | type | Text | VARCHAR(20) | not read |
| REGION | region | Text | VARCHAR(30) | not read |
| RISK_TIER | riskTier | Text | VARCHAR(10) | not read |
| HISTORICAL_FAIL_RATE | historicalFailRate | Decimal | DOUBLE | not read |
| OPS_CONTACT_NAME | opsContactName | Text | VARCHAR(120) | not read |
| OPS_CONTACT_PHONE | opsContactPhone | Text | VARCHAR(30) | not read |

**`instruments`** (`SO Instrument`)

| Column | Field | Appian type | Snowflake type | Databricks type |
|---|---|---|---|---|
| INSTRUMENT_ID | instrumentId (key) | Text | VARCHAR(10) | not read |
| TICKER | ticker | Text | VARCHAR(20) | not read |
| NAME | name | Text | VARCHAR(100) | not read |
| ASSET_CLASS | assetClass | Text | VARCHAR(20) | not read |
| CURRENCY | currency | Text | VARCHAR(3) | not read |
| AVG_VOLATILITY | avgVolatility | Decimal | DOUBLE | not read |
| MARKET_CAP_TIER | marketCapTier | Text | VARCHAR(10) | not read |
| ISIN | isin | Text | VARCHAR(12) | not read |
| CSD | csd | Text | VARCHAR(40) | not read |

**`settlement_history`** (`SO Settlement History`)

| Column | Field | Appian type | Snowflake type | Databricks type |
|---|---|---|---|---|
| TRADE_ID | tradeId (key) | Text | VARCHAR(20) | not read |
| STATUS | status | Text | VARCHAR(10) | not read |
| ACTUAL_SETTLEMENT_DATE | actualSettlementDate | Date | DATE | not read |
| FAIL_REASON | failReason | Text | VARCHAR(50) | not read |
| DAYS_LATE | daysLate | Integer | BIGINT | not read |
| COUNTERPARTY_ID | counterpartyId | Text | VARCHAR(10) | not read |

## Part 2: can a screen take its record field from a rule?

**Uses found.** The deployed sources were read and every record field reference in them was catalogued:

| Object | Version | References | How they are used |
|---|---|---|---|
| `SO_caseDetail` | 16 | 155 | 81 reads from a returned row (50 through a relationship, 31 own); 54 in a query's fields; 8 in filters; 5 as the record type; 4 in sorts; 3 record links (one to `SO Instrument`) |
| `SO_analystWatchlist` | 26 | 127 | 45 in fields; about 60 reads from a row into maps, rules, locals, `if`, `text` and `user()`; 6 in filters; 4 as the record type; 3 in sorts; 3 record links |
| `SO_supervisorCommand` | 12 | 57 | 29 reads from a row; 22 in fields; 2 as the record type; 2 in sorts; 1 filter (on `SO Settlement History`); 1 record link |
| `SO_caseContext` | 5 | 28 | 27 references held in locals, used as `a!queryRecordByIdentifier` fields and read as `local!c[local!fX]` |

The four objects use no aggregations, measures or record grids. Every filter and sort is on a field of the queried record type itself.

**Method:**
- Each way was tested with the reference written in place and with the reference returned by `zzSO_p12Ref`. That rule takes a key and returns a field reference, own or through `trade` → `tradePredictions`.
- Every comparison ran on the 17 standing cases, and each had a control that had to differ.
- Every `zz` object was accepted by the object validator, and every run returned `diagnostics.error: null`.

| Way | Result by rule | Control | Verdict |
|---|---|---|---|
| In a query's fields (`a!queryRecordType` and `a!queryRecordByIdentifier`), own field and a two-hop relationship field | 17 of 17 rows equal; by-identifier equal | without the relationship fields: unequal | **works** |
| In a filter | case 46: 1 row, equal; session filter: 17 rows, equal | unfiltered: 20 rows | **works** |
| In a sort | descending order equal (52, 46, 42, 41, 50, 47, 40, 48, 43, 38, 49, 36, 51, 44, 45, 37, 39) | ascending and unsorted differ | **works** |
| Reading a value from a returned row, `index()` and `[]`, own field and through a relationship, the reference held in a local | all equal | false where it should be | **works** |
| A rule returning the record type, as `a!queryRecordType`'s `recordType` | 17 of 17 equal | — | **works**, although the function's docs say the record type must be referenced directly |
| The same in `a!queryRecordByIdentifier` | equal | — | **works** |
| A rule returning the record type in `a!recordLink` (zz interface, `testInterface`) | same record type, identifier 52, same record reference | — | **works** |
| One rule (`zzSO_p12PredRef`) returning either the Snowflake path or the Databricks path, built after Part 3's relationship existed | Snowflake by rule equals in place; Databricks by rule equals Snowflake by rule; 17 rows | — | **works** |

## Part 3: one timed read across both platforms

**Pass conditions,** all as `scott.thorn@appian.com`:

- **a, b and c return the same fail probability and risk tier for all 17 cases.** **PASS.**
  - a reads through `trade` to `SO Trade Predictions`.
  - b reads through `databricksPrediction`.
  - c takes the 17 trade ids, then queries `SO Databricks Trade Prediction` with an "in" filter.
  - A fourth read, in one query, returned both platforms' values side by side and they agreed on 17 of 17 rows.

  | Case | Trade | p(fail) | Tier |
  |---|---|---|---|
  | 36 | TRD026800 | 0.7913 | Critical |
  | 37 | TRD030639 | 0.7523 | Critical |
  | 38 | TRD021300 | 0.7653 | Critical |
  | 39 | TRD001089 | 0.8295 | Critical |
  | 40 | TRD010391 | 0.8023 | Critical |
  | 41 | TRD040157 | 0.8213 | Critical |
  | 42 | TRD012727 | 0.7595 | Critical |
  | 43 | TRD000136 | 0.8733 | Critical |
  | 44 | TRD026551 | 0.8533 | Critical |
  | 45 | TRD005533 | 0.8063 | Critical |
  | 46 | TRD040366 | 0.9233 | Critical |
  | 47 | TRD006739 | 0.7433 | High |
  | 48 | TRD032042 | 0.7008 | High |
  | 49 | TRD046440 | 0.4798 | Medium |
  | 50 | TRD049072 | 0.3628 | Medium |
  | 51 | TRD023894 | 0.2063 | Low |
  | 52 | TRD045027 | 0.1195 | Low |

- **The counts by tier over the whole table are equal, apart from demo trades.** **PASS.**
  - Databricks: Critical 1,824, High 10,637, Medium 16,995, Low 20,544, and 0 `TRD9` trades.
  - Snowflake: Critical 1,826, High 10,638, Medium 17,000, Low 20,551, and 15 `TRD9` trades.
  - **A run is loaded:** its 15 demo trades are the whole difference (2 + 1 + 5 + 7), and 3 cases on NY are outside `P4-VERIFY`.

**How the reads were timed:**
- Each read is one `zz` expression rule, run with `testRule`.
- The time is the `diagnostics.durationMs` the Dev MCP reports for the evaluation on the server, not the round trip to this machine.
- Each rule's first run is its warm-up.
- a, b, c and the two counts ran in four passes (the warm-ups, then three rounds), in that order, from 21:00:01 to 21:00:49 UTC. The read of both platforms ran afterwards, from 21:03:27 to 21:03:38, its warm-up and three runs back to back.
- Read a was not run again beside it, because its rule had already been deleted.

| Read | What it reads | Warm-up | Run 1 | Run 2 | Run 3 |
|---|---|---|---|---|---|
| a | 17 cases (Appian) → `trade` → prediction (Snowflake) | 605 | 1,126 | 626 | 859 |
| b | 17 cases (Appian) → `databricksPrediction` (Databricks) | 274 | 361 | 298 | 417 |
| c | 17 cases (Appian), then Databricks filtered to the 17 ids | 414 | 263 | 407 | 187 |
| both | one query: 17 cases → Snowflake prediction through `trade`, and Databricks prediction | 1,745 | 913 | 668 | 551 |
| tiers, Snowflake | count by tier and a `TRD9` count, whole table | 402 | 314 | 351 | 261 |
| tiers, Databricks | the same | 268 | 254 | 272 | 253 |

Times are in milliseconds. Every source table has 50,000 rows; the Snowflake predictions and trades have 50,015 with the loaded run.

**Did Appian join inside Databricks, or fetch the whole table?** It cannot be told from Appian.
- The case lives in Appian's own database. So the most Appian can do is send Databricks the trade ids it needs. It cannot join inside Databricks.
- b took 298 to 417 ms. c took 187 to 414 ms, and it sends Databricks an explicit filter of 17 ids. A count over the whole table took 253 to 272 ms.
- Times of that size do not rule out a fetch of the whole table.
- `databricks/appian-query-history.sql` reads Databricks' query history for 2026-12-11 19:00 to 24:00 UTC. It lists every statement on `trade_predictions` with the rows it returned. More than 100 rows is a FAIL, meaning the whole table was fetched.
- Docs-search says Appian's Query Performance Monitor also marks queries it ran unbounded.

## Throwaway objects

Seventeen `zz` objects were created this session and deleted under the prompt's yes:
- **Interface:** `zzSO_p12LinkProbe`.
- **Rules:** `zzSO_p12Ref`, `zzSO_p12RefRecordType`, `zzSO_p12WayFields`, `zzSO_p12WayFilter`, `zzSO_p12WaySort`, `zzSO_p12WayRead`, `zzSO_p12WayRecordType`, `zzSO_p12WayRecordTypeById`, `zzSO_p12ReadA`, `zzSO_p12ReadB`, `zzSO_p12ReadC`, `zzSO_p12TierSF`, `zzSO_p12TierDB`, `zzSO_p12PredRef`, `zzSO_p12WaySwitch` and `zzSO_p12ReadBoth`.

How the deletes were checked:
- `getObjectDependents` on the three rules others called listed only this session's `zz` objects and the application.
- Leaves were deleted first.
- Afterwards `listExpressionRules` and `listInterfaces` for "zz" in the application return 0 items, and a get on `zzSO_p12Ref` returns HTTP 404.

The record type and the relationship are kept.

## Not verified

- **What `alex.analyst` and `sam.supervisor` see.** No sail.
- **Which tables Appian's service account can see in Databricks.** The Dev MCP cannot list them, and Designer's table picker was not reported. Only `trade_predictions` was read.
- **The Databricks column types of the other four tables.** Waiting for `columns-against-snowflake.sql`.
- **Whether read b fetched the whole Databricks table.** Waiting for `appian-query-history.sql`.
- **The supervisor screen after the relationship.** The prompt names the watchlist and the case screen; `SO_supervisorCommand` was not rendered.
- **Geometry.** Nothing on a screen changed.

## Browser checklist (Scott)

1. Open the Watchlist. It loads as before.
2. Open any case from it. It loads as before.
3. Open the Supervisor page. It loads as before.
4. As `alex.analyst` and as `sam.supervisor`: nothing changes on any page.

## For Scott to run in Databricks

- `databricks/columns-against-snowflake.sql`: one grid, a row per column of the five tables, PASS or FAIL against the Appian field type.
- `databricks/appian-query-history.sql`: one grid, a row per statement Appian sent for `trade_predictions` today. It needs SELECT on `system.query.history`; if that is refused, the error is the answer for now. Query history keeps statements for a limited time, so run it soon.

## Rulings needed

- **The Phase 12 approach** in `BUILD_PLAN.md` is still proposed. It is Scott's to rule on, now that the three gates have answers.
- **The promotion candidates below** go into the supplemental through the Kiro workspace copy, which Scott named the source of truth this session. They are staged here, not promoted.

## Promotion candidates

Promotion candidates: 5 found; none promoted; 5 listed (staged in `BUILD_LOG.md`).

1. A record type returned by a rule works as `a!queryRecordType`'s and `a!queryRecordByIdentifier`'s `recordType`, and in `a!recordLink`. This contradicts the function's docs.
2. A record field reference returned by a rule, including a path through two relationships, works in a query's fields, a filter, a sort and a read from a returned row.
3. `[limit]` The Dev MCP's `listDatabaseTables` and `createRecordType` refuse a Snowflake or Databricks connected system. The refusal lists only relational sources: three JDBC data sources and one MariaDB connected system.
4. A record type on a Databricks connected system reads back as `sourceType: DATABASE`, and a Databricks string column reads back as VARCHAR(255).
5. `testRule` honours `maxResponseSizeBytes`, seen again on 26.9.35 (`truncated: true` at 120 and 260 bytes). This was already staged.

## TODO changes

- **Closed:** "Run `prompts/008`".
- **Added in the Phase 12 block:**
  - Scott runs the two Databricks scripts.
  - The record-level rule for `SO Databricks Trade Prediction` arrives with the other four record types.
  - The record type's description and title.
  - Which tables Designer's picker listed.
  - Scott's ruling on the approach.
  - The browser and persona checks of `prompts/008`.
- **Added under Before demo:**
  - The default `~/.sail` holds a session.
  - Kiro's user-level `appian` entry now runs the new Dev MCP build.
  - `reference/toolchain.md`'s pin is behind.

## `BUILD_PLAN.md` changes

- The three open gates are ticked, each with its answer.
- The line saying the gates are prompted and "not yet run" now says they ran 2026-12-11.
- "Five Databricks record types" stays open, noting that one exists without desk security.
- A new open item: Scott rules on the approach.
