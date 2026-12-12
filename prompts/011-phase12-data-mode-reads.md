# Phase 12, session 4: the data mode and the three Prepare buttons

Sessions 1 to 3 (`prompts/008` to `prompts/010`) built five Databricks record types beside the Snowflake ones, and two process models that load and clear a run's 15 demo trades in Databricks. This session adds a data mode and three Prepare buttons. Each button loads the 15 trades into the platform or platforms it names, and the screens, intake and the agent's case context read from there.

## The design (ruled by Scott, 2026-12-11 and 2026-12-12)

- **Where the mode is stored:** a new Text field `dataMode` on `SO Demo Run`, holding SNOWFLAKE, DATABRICKS or BOTH. The Prepare button writes it on the run row it already creates. The current mode is the newest row's value, and an empty value means SNOWFLAKE.
- **One lookup rule** takes the mode and a field, and returns the Snowflake or the Databricks reference. `prompts/008` Part 2 measured that a returned reference works everywhere these objects use one.
  - SNOWFLAKE: today's references.
  - DATABRICKS: the Databricks twins. `.work/gen/p12_fieldmap.json` pairs every field, and through the case the paths are `databricksTrade` and `databricksPrediction`.
  - BOTH: prediction fields from Databricks, everything else from Snowflake.
- **What reads through it:**
  - the Watchlist, the case screen and the Supervisor page;
  - five rules: `SO_intakePlan`, which picks the trades that get cases; `SO_caseContext`, which writes the agent's input; `SO_remediationForCase`; `SO_onwardDeliveries`; and `SO_demoRunState`, whose load time comes from the predictions;
  - anything else on NY that reads `SO Trade`, `SO Trade Predictions`, `SO Counterparty`, `SO Instrument` or `SO Settlement History`, or reads through the case's `trade` link. Search NY, because `.work/` does not hold every object.
  - Each object reads the mode once and passes it down.
- **Left as they are:** the Snowflake integrations, the Ask panel, and the SO Triage Agent with its Snowflake lookup tool. The agent's input follows the mode through `SO_caseContext`. Its tools change in the AI session.

## Part 1: The data mode and the reads

1. Before changing anything, save the current renders of the Watchlist, the Supervisor page and the case screen for the 17 standing cases. Save `SO_caseContext` for the same 17.
2. Add the field and the lookup rule, then change every object above to read through them.

## Part 2: The three buttons

- **The console:** the one Prepare button becomes three, labelled in Scott's words and order: "Prepare the demo using Databricks", "Prepare the demo using Snowflake", "Prepare the demo using both". All three are disabled while a run is in progress, as the one button is today. The caption, budgets and quiet healthy view of the console rules in `project.md` still hold.
- **`SO_prepareRun`** takes the mode and writes it on the run row.
- **`SO_prepareRunSteps`** clears the last run from Appian and from both platforms, whatever the mode: `SO_resetRun` for Appian and Snowflake, `SO_resetSessionDatabricks` for Databricks. It then re-dates the standing cases and loads the run:
  - SNOWFLAKE: Snowflake only;
  - DATABRICKS: Databricks only, with `SO_simulateFeedDatabricks`;
  - BOTH: both platforms.
  - Intake starts once, after every load for the mode has succeeded. Today `SO_simulateRun` starts intake itself, so rewire that as needed.
  - A failed step stops the chain and closes the run row FAILED, with that step's message word for word.
- **Constants:** give the two Databricks models `cons!` constants for the Start Process node, as `SO_resetRun` and `SO_simulateRun` have.
- **The Ready line names the platform:** "Ready to present on Snowflake.", "Ready to present on Databricks." or "Ready to present on Snowflake and Databricks.", followed by the "Loaded today at <time> by <name>." it has today. No other status line changes.
- **The environment check** counts the baseline on each platform the mode reads. A failure names the platform.
- **Provenance:**
  - The Snowflake mark shows only on values read from Snowflake. There is no Databricks logo yet, so values read from Databricks carry no mark.
  - Find where the "Appian + Snowflake" header badge is set. If its text can follow the mode, make it "Appian + Databricks" in DATABRICKS mode and "Appian + Snowflake + Databricks" in BOTH. If it is fixed site configuration, say where it is set and leave it.

## Part 3: Checks

Run each Prepare as the design account through `testProcessModel`, the same models the buttons start. Wait for each to finish, then read the console's state.

1. **Snowflake, unchanged.** Prepare using Snowflake. The console reads "Ready to present on Snowflake." The 17 standing cases render and give a `SO_caseContext` the same as the saved "before", compared leaf by leaf (`.work/gen/render_leafdiff.py`). Text computed from the clock may differ; list each difference.
2. **Databricks.** Prepare using Databricks. Then check all of these:
   - the console reads "Ready to present on Databricks.", so the three stories routed as scripted;
   - the 15 trades are in Databricks and not in Snowflake;
   - the 17 standing cases render, and give a case context, the same as in check 1;
   - the 3 demo cases' trade and prediction values, read through the screens' references, equal Databricks' rows;
   - the demo cases' scored-at equals the Databricks load time, which proves the reads came from Databricks.
3. **Both.** Prepare using both. Then check all of these:
   - the console reads "Ready to present on Snowflake and Databricks.";
   - the 15 trades are on both platforms;
   - the demo cases' scored-at comes from Databricks and their matched-at from Snowflake;
   - the 17 standing cases are as in check 1.
4. **A failed Databricks write.** Stop and ask Scott to run this in the Databricks SQL editor:
   ```sql
   REVOKE MODIFY ON TABLE capital_markets.trade_settlement.trade_predictions FROM `<CLIENT_ID>`;
   ```
   - Prepare using Databricks. The run must close FAILED. The console must show the message starting "Databricks write failed:" word for word, and must not read Ready.
   - Ask Scott to restore the permission:
   ```sql
   GRANT MODIFY ON TABLE capital_markets.trade_settlement.trade_predictions TO `<CLIENT_ID>`;
   ```
   - Prepare using Databricks again. It must reach Ready.
5. **The search.** No reference to the five Snowflake record types, or to `trade`, remains outside the lookup rule and the parts left as they are. Show the search.
6. **End state.** Prepare using Snowflake last, so NY ends as it is today: "Ready to present on Snowflake." No Databricks row holds a demo trade, and no `zz` object is left.

Time each Prepare, from start to Ready.

## Rules for this session

- Change only the objects named above, `SO Demo Run`, and any reader the search finds. Record each changed object's before and after version.
- Databricks writes go only through `SO_simulateFeedDatabricks` and `SO_resetSessionDatabricks`. Read Databricks only through Appian. Do not reach Databricks any other way (a CLI, an SDK, REST or a Databricks plugin), even if a tool for it is present.
- The repo is public. Never print or record a secret, client ID, server hostname, HTTP path or warehouse id. Scott puts the client ID into the two SQL lines himself.
- No sail. Every check runs through the Dev MCP as the design account, and says so.
- Consult docs-search before the first change, on record field references returned by a rule.
- If a call is refused or a capability is missing, stop that part and report the call and the error word for word. Do not work around it.
- Scott's yes, given here: delete the `zz` design objects this session creates. Nothing else.

## Verification

As the design account: every check above, with the account stated on each read.

What each persona should see. A session cannot check these without sail, so they are Scott's:
- `alex.analyst`, in Snowflake mode: the Watchlist as before. In Databricks mode: the same EQ_FLOW cases and figures. This also checks the desk rule on `SO Databricks Trade`.
- `sam.supervisor`, in each mode: every desk, the same figures.

## Operator's browser checklist (Scott)

1. Open the console. Check the three buttons in Scott's order, the Ready line naming the platform, and a healthy view that is still quiet.
2. After Prepare using Databricks: open the Watchlist, the hero case and the Supervisor page. The figures are as in Snowflake mode, and no Snowflake mark sits on a Databricks value.
3. Check the header badge in each mode.
4. As `alex.analyst` in Databricks mode: only EQ_FLOW cases.

## Close-out

Core §10. Put the answers first, right under the header, one plain sentence each:
- Where is the mode stored, and what reads it?
- Does each button load the right platform and reach Ready?
- Do the screens and the agent's case context show the same figures in every mode, and do they really read the chosen platform?
- Does a failed Databricks write stop Prepare and show its message?
- What happened with the header badge?

In `BUILD_PLAN.md`, tick the data mode and the three buttons if every check passed, or say what is left. In `.kiro/steering/project.md`, record the mode, the lookup rule, the readers, the buttons and the new Ready wording.
