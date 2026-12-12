# Phase 12, session 4: every read of trade data follows one data mode

Sessions 1 to 3 (`prompts/008` to `prompts/010`) built five Databricks record types, the twins of the five Snowflake ones, and two process models that load and clear a run's 15 demo trades in Databricks. Every screen, rule and process still reads Snowflake. This session makes every read of trade, instrument, counterparty, prediction and settlement-history data follow one setting, the data mode. Nothing anyone sees changes: the mode stays Snowflake until the three Prepare buttons set it, in the next session.

Ruled by Scott on 2026-12-11: the approach in `BUILD_PLAN.md` Phase 12, and three Prepare buttons (using Snowflake, using Databricks, using both). "Both" reads predictions from Databricks and everything else from Snowflake (`BUILD_PLAN.md`, Phase 12).

## The data mode

- **Where it is kept:** a new Text field `dataMode` on `SO Demo Run`, holding SNOWFLAKE, DATABRICKS or BOTH. Existing rows stay empty. Nothing writes it in this session.
- **The current mode:** one rule returns the mode of the newest `SO Demo Run` row, and SNOWFLAKE when that row has none or there is no row. The run being prepared decides the mode, because its data is the data being loaded.
- **One rule hands out the record type and field references for a mode.** `prompts/008` Part 2 measured that a reference returned by a rule works everywhere these objects use one. Under SNOWFLAKE every reference is the one used today. Under DATABRICKS it is the Databricks twin's (`.work/gen/p12_fieldmap.json` pairs every field). Under BOTH, prediction fields are Databricks' and the rest Snowflake's. Through the case, the Databricks paths are `databricksTrade` and `databricksPrediction`.
- **The mode is read once at the top** of a screen or process and passed down. A nested rule that reads trade data takes the mode as an optional input, and reads the current mode when the input is empty.
- **Every changed top-level object takes an optional `dataMode` input** that overrides the current mode, so a check can render it in any mode without changing the live mode. In production it arrives empty.

## Part 1: The census

Find every object in the application that reads `SO Trade`, `SO Trade Predictions`, `SO Counterparty`, `SO Instrument` or `SO Settlement History`, directly or through `SO Settlement Case`'s `trade` relationship. Look in interfaces, expression rules, process model node expressions, and record type lists, views and action visibility. `.work/` already shows nine: `SO_analystWatchlist`, `SO_caseDetail`, `SO_supervisorCommand`, `SO_caseContext`, `SO_intakePlan`, `SO_remediationForCase`, `SO_onwardDeliveries`, `SO_demoRunState` and `SO_demoAdminConsole`. Read NY for the rest, because `.work/` does not hold every object. List each object with its count of references.

Leave these as they are, and say so in the close-out:
- `SO_demoAdminConsole`, which the buttons session changes;
- the Snowflake integrations (`SO_simulateFeed`, `SO_resetSession`, and the Ask panel's Cortex calls);
- the SO Triage Agent's Snowflake MCP tool.

## Part 2: The change

1. Before changing anything, save each object's current output as the "before": renders of the Watchlist, the Supervisor page and the case screen for all 20 cases (the 17 standing cases and the 3 of the `DEMO` run), and each rule's result for the same cases.
2. Add the field and the two rules. Then change every object in the census to read through them.
3. If the session runs short, stop after a whole object and list what is left. A partial change is safe, because with the mode unset every reference is today's.

## Part 3: Checks

Load the `DEMO` run into Databricks first with `SO_simulateFeedDatabricks` (run name `DEMO`), so that all 20 cases have their data on both platforms. Snowflake already holds it.

Pass conditions, as the design account:

1. **The census is complete.** A search after the change finds no reference to the five Snowflake record types, or to `trade`, outside the reference rule and the three exclusions above. Show the search.
2. **With the mode unset, nothing changed.** Every changed object gives the same output as its "before", compared leaf by leaf (`.work/gen/render_leafdiff.py`). Allowed differences are only text computed from the clock, such as countdowns and "last read". List each one.
3. **DATABRICKS gives the same results.** Render and evaluate everything again with the mode passed as DATABRICKS, in the same pass as a SNOWFLAKE render. The 17 standing cases match exactly. The 3 `DEMO` cases differ only in values that come from the two loads' times (scored-at, matched-at, trade and settlement dates). List each.
4. **BOTH gives the same results** on the 17 standing cases. On the 3 `DEMO` cases, prediction values come from Databricks and trade values from Snowflake.
5. **The mode really switches the source.** Use the load times as the proof. Under DATABRICKS, the `DEMO` cases' scored-at and matched-at equal the Databricks load's. Under BOTH, scored-at is Databricks' and matched-at Snowflake's. Under SNOWFLAKE, both are Snowflake's.
6. **The agent's view is the same.** `SO_caseContext` returns the same text for all 20 cases under SNOWFLAKE and DATABRICKS, apart from the load-time values of check 3.
7. **Intake is the same.** `SO_intakePlan` for `DEMO` returns the same three stories under SNOWFLAKE, DATABRICKS and BOTH.
8. **Missing data does not break anything.** Clear `DEMO` from Databricks (`SO_resetSessionDatabricks`). Under DATABRICKS, every screen and rule still evaluates with no error. Report what the 3 `DEMO` cases show, what `SO_caseContext` says for them, and that `SO_intakePlan` returns no story.
9. **Timing.** Render the Watchlist and one case under SNOWFLAKE and under DATABRICKS: one warm-up, then three times each. Report every time.
10. **End state.** No `SO Demo Run` row holds a mode. `DEMO` is absent from Databricks. Snowflake's rows and every case are as at the start. No `zz` object is left.

## Rules for this session

- Change only the objects in the census and `SO Demo Run`. Give each changed object a new version, and record before and after versions.
- Do not run Prepare, `SO_resetRun`, `SO_simulateRun`, `SO_intakeRun` or `SO_triageCase`. Write no case, and start no agent run.
- Databricks writes go only through `SO_simulateFeedDatabricks` and `SO_resetSessionDatabricks`, with run name `DEMO`. Nothing is written to Snowflake.
- Read Databricks only through Appian. Do not reach Databricks any other way (a CLI, an SDK, REST or a Databricks plugin), even if a tool for it is present.
- The repo is public. Never print or record a secret, client ID, server hostname, HTTP path or warehouse id.
- No sail. Every check runs through the Dev MCP as the design account, and says so.
- Consult docs-search before the first change, on record field references returned by a rule, and on optional rule inputs on a record view's interface.
- If a call is refused or a capability is missing, stop that part and report the call and the error word for word. Do not work around it.
- Scott's yes, given here: delete the `zz` design objects this session creates. Nothing else.

## Verification

As the design account: every pass condition above, with the account stated on each read.

What each persona should see. A session cannot check these without sail, so they are Scott's:
- `alex.analyst`: nothing changes on any page. The Watchlist shows EQ_FLOW cases as before.
- `sam.supervisor`: nothing changes on any page.

## Operator's browser checklist (Scott)

1. Open the Watchlist, one case from it, and the Supervisor page. Each loads as before, with the same figures.
2. Open the Demo Admin console. It looks as before, with its one Prepare button and the same status line.

## Close-out

Core §10. Put the answers first, right under the header, one plain sentence each:
- Which objects now follow the data mode, and is anything that reads trade data left out?
- With the mode unset, is everything exactly as before?
- Under DATABRICKS and BOTH, do the screens, the agent's case context and intake give the same results, and do they really read Databricks?
- What shows when a case's data is missing on the platform?

In `BUILD_PLAN.md`, tick "Every read of trade data follows one data mode" if every check passed, or say what is left. In `.kiro/steering/project.md`, record the data mode, the two rules, and the objects that follow it.
