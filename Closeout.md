# Closeout — 2026-12-11 — Phase 12 session 2: the other four Databricks record types, related and secured as their Snowflake twins

**Do all five Databricks record types return the same data as their Snowflake twins?** Yes: the row counts match, no `TRD9` demo trade is in Databricks, 6,416 settlements are `FAILED` on both, five named rows per type are equal field by field, and the 17 standing cases read the same nine fields through `trade` and through `databricksTrade` (187 of 187 cells).

**Are they related and secured the same way?** Yes: the eight relationships among the five have the twins' names, types, keys and update behaviour; all five have the twins' object security; `SO Databricks Trade` has `SO Trade`'s two desk rules and the other four have none, like their twins. This was read as the design account only, not as `alex.analyst`.

**What could the Dev MCP not do, so that Scott did it in Designer?** Create the four record types: the Dev MCP cannot create a record type on the Databricks connected system (or list its tables), so Scott created them from the session's steps. The relationships, the security, every read and every check went through the Dev MCP.

## Scope and identity

- `prompts/009-phase12-databricks-record-types.md`, pasted whole (it equals the banked file). One session, **run in Claude Code**, about 21:28 to 22:10 UTC. The `credits.py` step was skipped: credits come from Kiro's records.
- Every Appian call: the Dev MCP (server `appian`, plugin 26.9.35, both halves build `20261207-185142`, "No action needed", 232 tools) as `scott.thorn@appian.com`, a member of `SO Supervisors` and not of `SO Analysts`, so every read is full scope.
- Groups read back: `SO Users` > `SO Administrators`, `SO Analysts` (1 member, `alex.analyst`), `SO Supervisors` (12 users, among them `sam.supervisor`); `SO Demo Admins` outside the tree.
- No sail, by the prompt. Databricks only through Appian. The runtime server was not loaded or called. A Claude Code hook suggested Databricks skills; not followed, by the prompt.
- Ritual: `SO_redateStandingCases`, "OK standing cases re-dated: 17 cases, 12 comments, 14 events. Clock 2026-12-11 21:00 UTC."
- Preflight flags: the `reference/toolchain.md` §1 pin is behind NY's build; sail's version could not be read; every persona sail session is expired or errors, and the default `~/.sail` holds a `fraud.specialist` session; the Kiro copies of the skills differ from the Claude Code copies (which match the repo and the plugin).
- Read: appian-supplemental `SKILL.md` and `references/record-types.md`; the pack's `SKILL.md`, `relationship-patterns.md`, `security.md`, `security-patterns.md`; docs-search on relationships and record-level security for Databricks-backed record types (before Part 2).

## What changed on NY, by object (versions from readback)

| Object | Change | Version |
|---|---|---|
| `SO Databricks Trade` `48d7ffe3-2dc6-4eef-927e-b6ba4483eb6a` | Completed by Scott in Designer (it existed as an empty shell, version 1); three relationships; two record-level rules | 8 |
| `SO Databricks Counterparty` `3880dd51-7c1f-4087-90fd-40624aa94bef` | New, by Scott in Designer; one relationship | 3 |
| `SO Databricks Instrument` `1a3a6ac3-4564-4d41-8bbb-b48e685953b7` | New, by Scott in Designer; one relationship | 3 |
| `SO Databricks Settlement History` `b04f7f2e-80a5-4cbb-b47e-450fdcd8eb13` | New, by Scott in Designer; two relationships | 4 |
| `SO Databricks Trade Prediction` `28621f4b-00ec-47c8-ae83-eabd37396cca` | One relationship (title set to the trade id by Scott earlier) | 4 |
| `SO Settlement Case` `09405a10-06c7-4368-9d5e-41a148dffd15` | New relationship `databricksTrade` `22080c0c-bbed-4f50-9d92-d7d3e27e7709`, many-to-one on the trade id, non-cascading | 25 → 26 |

All Databricks types: `sourceType: DATABASE`, source `SO Databricks Data Source`, read live. Field UUIDs: `.work/gen/p12_fieldmap.json`. Relationship UUIDs on both platforms: `BUILD_LOG.md`, 2026-12-11 session 2.

`SO Settlement Case` read against its before-state: 16 fields, its other 8 relationships, its two record-level rules, its 4 actions (same UUIDs and visibility expressions), object security, record events and the hidden Related Actions view, all unchanged. Nothing else existing changed: no screen, rule or process model.

## Part 1: the four record types

**Pass conditions, as `scott.thorn@appian.com`:**

| Check | Databricks | Snowflake | Result |
|---|---|---|---|
| Trade rows | 50,000 | 50,015 (15 are the loaded run's `TRD9`) | PASS |
| Counterparty rows | 50 | 50 | PASS |
| Instrument rows | 200 | 200 | PASS |
| Settlement History rows | 50,000 | 50,000 | PASS |
| `TRD9` on trade / history | 0 / 0 | 15 / 0 | PASS |
| History `FAILED` | 6,416 | 6,416 | PASS |
| Trade, 5 rows × 14 fields (TRD000001, TRD012727, TRD026800, TRD045027, TRD050000) | 70 of 70 equal | | PASS (control differs 12/14) |
| Counterparty, 5 × 8 (CP0001, CP0013, CP0025, CP0037, CP0050) | 40 of 40 | | PASS (control 8/8) |
| Instrument, 5 × 9 (INS0001, INS0050, INS0100, INS0150, INS0200) | 45 of 45 | | PASS (control 8/9) |
| Settlement History, 5 × 6 (the five trade ids; 3 FAILED, 2 SETTLED) | 30 of 30 | | PASS (control 6/6) |

The control compares row 1 of one side with row 2 of the other, so a check that could not fail would show.

**Every difference from the twins:**
- `SO Databricks Instrument` has two extra fields, `tickerOrig` and `nameOrig` (Databricks columns `TICKER_ORIG`, `NAME_ORIG`: the generator's original names, e.g. "MUN000", "MUN000 Bond 0"). Snowflake's `INSTRUMENTS` has the same two columns, added on 2026-09-02 to hold the ticker and name from before the rewrite, and `SO Instrument` leaves them out on purpose. **Kept, by Scott's ruling ("Keep them").**
- `SO Databricks Trade Prediction` has `topRiskFactors`, which the twin does not map (session 1, deliberate).
- Titles: Counterparty, Instrument and Settlement History take the twin's title (`name`, `ticker`, `status`), not the key the prompt asked for. Trade and Trade Prediction take the key. **Kept, by Scott's ruling ("Keep twins' titles").**
- Display names: Trade "Instrument ID" / "Counterparty ID" (twin "…Id"); Counterparty "Ops Contact Name" / "Ops Contact Phone" (twin "Contact Name" / "Contact Phone Number"); Settlement History "Counterparty Id" (twin "Counterparty ID").
- Source types: Databricks strings VARCHAR(255), decimals DOUBLE (Snowflake `quantity` DECIMAL). Appian types are equal everywhere.

## Part 2: relationships

- **The eight among the five,** copied from the twins with `addRecordTypeRelationship` and read back with `listRecordTypeRelationships`: Trade → `tradePredictions` (1:1), `counterparty` (N:1), `instrument` (N:1); Trade Prediction → `trade` (1:1); Counterparty → `trade` (1:N, CASCADING as the twin); Instrument → `trade` (1:N); Settlement History → `trade` (1:1), `counterparty` (N:1).
- **Each exercised on both platforms, all equal:** TRD012727 → tier Critical, counterparty Liberty Trust, instrument TOKYO 4.32 11/31; prediction → trade desk EQ_FLOW; history → trade desk EQ_FLOW and counterparty Liberty Trust; CP0013 → 1,027 trades through the relationship (1,027 direct); INS0100 → 256 (256).
- **`databricksTrade`** added on `SO Settlement Case` (above).
- **Pass condition, the 17 standing cases (`P4-VERIFY`, SO-36 to SO-52):** desk, direction, notional, ticker, instrument name, counterparty name, counterparty risk tier, fail probability and risk tier, read once through `trade` and once through `databricksTrade`: 17 rows each, 187 of 187 cells equal (with case and trade id), no empty value, control differs 6/9. PASS.
- **The screens, as the design account after the change:** `SO_analystWatchlist`, `SO_caseDetail` (case 42) and `SO_supervisorCommand` all `diagnostics.error: null` (2,761, 2,600, 2,337 ms).
- Not copied: `SO Trade.settlementCase` (to `SO Settlement Case`), which is not among the five; the prompt allowed one change on the case side.

## Part 3: security

| | Administrator | Viewer | Record-level rules |
|---|---|---|---|
| `SO Trade` | `SO Administrators` | `SO Users` | `SO Supervisors` all rows; `SO Analysts` desk = EQ_FLOW |
| `SO Databricks Trade` | `SO Administrators` | `SO Users` | `SO Supervisors` all rows (`60ed06e9-…`); `SO Analysts` desk = EQ_FLOW (`37dfb6ea-…`) |
| the other four twins | `SO Administrators` | `SO Users` | none |
| the other four Databricks types | `SO Administrators` | `SO Users` | none |

- Default "no access" on all ten. The four new types already had the twins' object security; the one write was the two rules on `SO Databricks Trade`.
- As the design account after the write: 50,000 Databricks trades; desk EQ_FLOW 9,939 on Databricks and 9,947 on Snowflake (8 of them `TRD9`).
- **What `alex.analyst` sees cannot be checked here:** no screen reads these types yet, and this session had no sail. He should see 9,939 Databricks trades. A TODO item puts the check in the session that switches the screens.

## Part 4: timing

- **Method:** `testRule`'s `diagnostics.durationMs` on two wrapper rules that each ran one reader and returned only the row count. First run of each wrapper as its warm-up, then three runs each, alternating Snowflake and Databricks, one call at a time, about 21:50 UTC.
- **Times in ms (warm-up; runs 1, 2, 3):**
  - through `trade` (Snowflake): 777; 1,083, 868, 801.
  - through `databricksTrade` (Databricks): 1,528; 691, 720, 944.
- A direct run of the Snowflake reader before the wrappers: 1,011 ms (not counted).

## Throwaway objects

`zzSO_p12CaseReadSF` (`_a-0000f0d8-4312-8000-9c6b-011c48011c48_641340`), `zzSO_p12CaseReadDB` (`_641346`), `zzSO_p12TimeSF` (`_641352`) and `zzSO_p12TimeDB` (`_641358`): created and deleted this session under the prompt's yes, wrappers first after `getObjectDependents`. The "zz" listings of rules and interfaces in the application are empty, and all four UUIDs return HTTP 404. The readers' sources are kept in `.work/gen/`.

## Not verified

- Anything as `alex.analyst` or `sam.supervisor` (no sail), including the desk rule on `SO Databricks Trade`.
- The geometry of the three screens (browser).
- `SO Settlement Case`'s `listColumns` after the write (not among the prompt's checks).

## Checklist for Scott (browser and personas)

1. Open the Watchlist: it loads as before.
2. Open any case from it: it loads as before.
3. Open the Supervisor page: it loads as before.
4. As `alex.analyst` and as `sam.supervisor`: nothing changes on any page.

## Rulings

- **Given:** `SO Databricks Instrument` keeps `tickerOrig` and `nameOrig` (Scott: "Keep them"). No Designer change.
- **Given:** Counterparty, Instrument and Settlement History keep their twins' titles (`name`, `ticker`, `status`), where the prompt asked for the key (Scott: "Keep twins' titles"). No Designer change.
- None needed.

## Promotion candidates

Promotion candidates: 0 new; 3 triggers fired and ruled; none promoted (promotion happens in the Kiro workspace copy of the supplemental).
- The Dev MCP's limit on Snowflake and Databricks record types: re-staged, not re-tried (same build). Next trigger: the next Dev MCP build.
- "A Databricks string column reads back VARCHAR(255)": measured again on four more record types; held at gate 3 (it contradicts no doc and cost no time).
- "`testRule` honours `maxResponseSizeBytes`": contradicted in part. 300 bytes asked on a List of Map result and the whole 5 KB came back, `truncated: false`; re-staged as "cuts a Text result, not a List of Map".

## TODO changes

Closed: run `prompts/009`; which tables the picker lists (all five at least); record-level rule for `SO Databricks Trade Prediction` (none, as its twin). Updated: the prediction tidy (only the description is left); the browser and persona checks now cover `prompts/009`. Added and closed: ruling on `tickerOrig` / `nameOrig` (kept); ruling on the three titles (twins' titles kept). Added: the desk rule on `SO Databricks Trade` checked as a persona in the session that switches the screens.

## BUILD_PLAN.md changes

"Five Databricks record types with their relationships and desk security" is ticked (✅ 2026-12-11): every part passed, and both differences Part 1 listed are ruled. The persona check of the desk rule belongs to the screen-switch session (`TODO.md`).

## Files

- `BUILD_LOG.md`: the session-2 entry, and two short entries for the rulings; the first also corrects the session-2 entry's "not read" note on Snowflake's two columns. `.kiro/steering/project.md`: the five Databricks record types, their relationships and security, the extra instrument columns, the timing. `BUILD_PLAN.md`, `TODO.md`, this file.
- New in `.work/gen/`: `p12_fieldmap.json` (every twin field's UUID on both platforms), `p12_twin_compare.py`, `p12_relcheck.py`, `p12_caseread.py`, and the two reader rules it writes.
