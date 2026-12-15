# Closeout — 2026-12-15 — Phase 12 session 7: the agent card, triage half (`prompts/014`)

**Did all three Prepares end Ready?** Yes. Using Snowflake, Databricks and both, each ended "Ready to present on …", with every story in its scripted lane.

**Did every finding match the data?** All but one. Seventeen of the eighteen findings equal the data: the history counts match the counterparty's failed settlements, and the risk drivers match the demo trade's factors. The eighteenth, the hero's counterparty history in the Prepare using both, reads "unavailable". The cause is in the agent `SO_TriageAgentBoth`, not in Snowflake. All three of its runs said they were told about a tool named `snowflake_analyst` that they do not hold. Two of them asked `settlement_risk_agent` instead and got the right counts; the hero's run gave up. Scott fixes that in Agent Studio (below).

NY is left prepared on both: "Ready to present on Snowflake and Databricks. Loaded today at 7:33 PM by Scott Thorn." (evening of 2026-12-14 in New York; dates in this file are UTC).

## Scope and identity

- Every read, write, render, Prepare and process-variable read ran through the Dev MCP as `scott.thorn@appian.com`. That account is in `SO Supervisors` (full scope) and `SO Demo Admins`, not in `SO Analysts`.
- No sail and no persona, by the prompt. The runtime server was not used.
- Snowflake and Databricks were reached only through Appian.
- The session ran in Claude Code. `credits.py` was not run, because it reads Kiro's session store, so this session has no credits line.

## What changed, by object

**Part 1: triage stores what the agents hand back**
- **`SO Settlement Case`** (versions 28 to 31) has four new Text fields of 4000 characters: `decisionReason`, `historyFinding`, `driversFinding`, `triageDataMode`.
- **`SO_dataRef`** version 2 has a new key, `case.prediction.topRiskFactors`, and **`SO_caseContext`** version 7 uses it. In Databricks mode the agent's PREDICTION line ends "| risk factors …".
- **`SO_triageCase`**, versions 64.0 to 74.0:
  - three variables for the new agent outputs;
  - node 18, "Execute SO_TriageAgentBoth", which Scott filled out in Designer (67.0 and 68.0), along with mapping the new outputs on nodes 16 and 17;
  - the variable `triageDataMode`, set once by node 9;
  - gateway 15 now routes on that variable: BOTH to node 18, DATABRICKS to node 16, anything else to node 17;
  - lane writes 20, 30 and 40 store the four new fields.

  Nodes 16, 17 and 18 were read back after every write, and each kept its input and its eight outputs.
- **The `SO_USE_DATABRICKS_AGENT` fix** (Scott: "let's fix the SO_USE_DATABRICKS issue now too"). The new rule **`SO_triageAgentMode`** gives the data mode while the constant is true, and SNOWFLAKE while it is false. Node 9 reads it, so the gateway no longer reads the constant itself. The mode a case stores is therefore always the platform whose agent actually ran.
- **`SO_decisionReason`** (new) gives the one sentence for why the case is in its lane:
  - a breached window: "Confirmation takes <lag>h and <hours>h were left to cutoff.";
  - a counterparty default: the credit-decision sentence;
  - a hold at or above the gate: node 43's reason;
  - any other case: the agent's `scoreReason`.

**Part 2: the card on `SO_caseDetail`** (version 21)
- One full-width card sits under the header row, or under the Resolution card on a resolved case. It holds:
  - "Appian agent", the AI chip, the run time, and the lane tag;
  - the proposed remediation and the auto-release score with its bar;
  - "Why this fix", from the new rule **`SO_fixReason`**;
  - "Why released", "Why escalated" or "Why held";
  - "Read the full assessment", which opens the assessment in place;
  - "Evidence at triage", with panes chosen by the stored `triageDataMode`.
- A standing case shows the card without the "Why" line and without the evidence. Where a fail reason escalated a case whose score cleared the gate, a small line under the score says so.
- Rail card 7a is gone. The rail now holds Timing, Activity, then Ask.
- The header's Fail probability and Predicted reason cells no longer carry a platform mark; their tooltips still name the platform.
- **No Appian logo.** No "SO Appian logo" document is in SO Artifacts, so the card shows the words alone.

**Throwaways.** `zz_p14caseDetailProbe` and `zz_p14caseRead` were deleted on the prompt's yes; each answered 404 afterwards.

## Checks

**Check 1: the Prepares** (time from the press to the last triage write)

| Mode | Status line | Time | Before |
|---|---|---|---|
| Snowflake | "Ready to present on Snowflake. Loaded today at 7:29 PM by Scott Thorn." | 77 s | 48 s |
| Databricks | "Ready to present on Databricks. Loaded today at 7:31 PM by Scott Thorn." | 77 s | 80 s |
| Both | "Ready to present on Snowflake and Databricks. Loaded today at 7:33 PM by Scott Thorn." | 156 s | 70 s |

- Snowflake is slower, as the prompt expected: its agent now waits on Snowflake's own agent, 20 to 40 s an answer.
- Both doubled. In that run, one agent call took 113 s, likely the agent looking for the tool it does not hold.

**Check 2: the findings against the data.** History counts were read through each mode's settlement history record type. Drivers were compared with the factors in `SO_demoFeedRows`.

| Case | Failed settlements in the data | Snowflake | Databricks | Both |
|---|---|---|---|---|
| Hero, Diamond Trust, insufficient securities | 228, 87 for the reason | 228 / 87 ✓ | 228 / 87 ✓ | **"unavailable"** |
| Escalation, Horizon Securities, funding gap | 227, 70 | 227 / 70 ✓ | 227 / 70 ✓ | 227 / 70 ✓ |
| Straight-through, Rosewood Trust, operational error | 49, 13 | 49 / 13 ✓ | 49 / 13 ✓ | 49 / 13 ✓ |

- Every drivers finding matched its trade:
  - hero: "Counterparty risk is the top driver. Trade size is second. Scored Critical at 83%.";
  - escalation: slow confirmation second, Critical at 81%;
  - straight-through: low base risk second, High at 72%.
- Every case stored the mode of its run.
- Every escalation stored "Confirmation takes 26.0h and 2.4h were left to cutoff.".

**Check 5: the "unavailable" finding, word for word** (Prepare using both, case SO-271). Nothing was changed.
- Assessment: "TRD9DEMO01 (BUY, 18,700,500.00 EUR, desk EQ_FLOW, Diamond Trust) is predicted to fail for insufficient securities at 83% fail probability, with cutoff 3 hours away. Broker confirmation lag is 1.15h against 3 hours remaining, so the lag is below the time left and the remediation can complete in time. The trade is matched with 0 onward deliveries, but Diamond Trust is a high-risk-tier counterparty with a 0.1989 historical fail rate, well above the 9.2% dataset average. Cortex: lookup unavailable."
- `decisionReason`: "A high-risk counterparty with a historical fail rate well above the dataset average."
- `historyFinding`: "unavailable"
- `driversFinding`: "Counterparty risk is the top driver. Trade size is second. Scored Critical at 83%."
- `triageDataMode`: "BOTH"
- The run's own summary: "The snowflake_analyst tool isn't available in this run, so I couldn't ask question A."
- The other two runs in the same Prepare substituted instead: "The `snowflake_analyst` tool wasn't available, so I put question A to `settlement_risk_agent` instead."

**Check 3: the hero's card after each Prepare** (version 21, no errors)
- **Snowflake:** one pane, "Snowflake · Cortex Agent", holds both findings. Lineage reads "asked of the Cortex agent", with `SETTLEMENT_HISTORY` linking to Diamond Trust and `TRADE_PREDICTIONS` linking to Prediction TRD9DEMO01. Searching the whole render for "databricks", "genie", the Databricks icon and its colour found nothing.
- **Databricks:** one pane, "Databricks · Genie". Lineage reads "asked of Genie" on `settlement_history` and "read live" on `trade_predictions`. Searching the whole render for "snowflake", "cortex" and the Snowflake icon found nothing.
- **Both:** the Snowflake pane shows "Counterparty history: No answer at triage." in the muted style, with its lineage. The Databricks pane shows the risk drivers.
- **In all three:** "Held for review"; "Accept partial delivery / chase counterparty"; a score of 60 or 65, "releases at 80"; "Why this fix: The seller is short and nothing onward depends on this trade."; "Why held" with the agent's sentence.

**Check 4: standing cases**
- Case 36 (open, held): parts 1 and 2, no "Why" line, no evidence.
- Case 42 (resolved by an analyst): the card sits under RESOLUTION.
- Case 50 (straight-through): "Released without touch".
- Case 40 (escalated for counterparty default at 86): the lane note "Score cleared the gate; the fail reason routes this to a human anyway."
- Case 37 (New): "Not yet scored" and "Triage has not run on this case yet."

**Also verified**
- `SO_decisionReason`: all ten branches.
- `SO_fixReason`: all fourteen rows.
- The hidden full assessment was rendered open in a probe copy.

## Not verified

- **Anything as a persona, and all geometry.** There was no sail; Scott's checks are below.
- **Which Snowflake tool each triage agent holds.** The Dev MCP cannot read an agent: `getAgent` answered HTTP 401.

## Browser checklist (Scott)

Fix `SO_TriageAgentBoth` first (see Rulings and fixes needed), then press Prepare using both.

**As `alex.analyst`, prepared on both, on the hero:**
1. The card sits under the header row and reads "Held for review".
2. "Why this fix" reads "The seller is short and nothing onward depends on this trade."
3. "Why held" names the counterparty's risk. In the session's runs it did not name the trade's size; that sentence is the agent's.
4. The Snowflake pane holds the counterparty history, and "Diamond Trust" opens the counterparty. The Databricks pane holds the risk drivers, and "Prediction TRD9DEMO01" opens the prediction.
5. The rail holds Timing, Activity, then Ask, and Record Disposition still works from the header.

**As `alex.analyst`, prepared on Snowflake, on the hero:**

6. One pane, "Snowflake · Cortex Agent", holds both findings, and Databricks is named nowhere on the page.

**As `sam.supervisor`, prepared on both:**

7. The escalated case reads "Why escalated: Confirmation takes 26.0h and 2.4h were left to cutoff."
8. The straight-through case reads "Why released".
9. A standing case shows the card with no evidence part.

**Geometry:**
- the two panes sit side by side;
- the score, the figures and the proposal are not cut off;
- Activity reads well in the rail;
- "Read the full assessment" opens and closes in place.

## Rulings and fixes needed

- **`SO_TriageAgentBoth` (Scott, Agent Studio).** Find where `snowflake_analyst` is named, either in its instructions or in a tool name or description copied from `SO_TriageAgent`, and make it `settlement_risk_agent`. Check `SO_TriageAgent` too: its Snowflake-mode run said "I asked the analyst tool two questions", though its findings were right.
- **Escalation assessments say "this goes to an analyst"** while the process escalates (Databricks and both runs). This is the agent's text, so the planning chat decides at the next instructions change.

## Deviations from the prompt

- With one onward delivery, "Why this fix" reads "1 onward delivery depends" (singular).
- The lineage labels are lower case after "LINEAGE ·".
- The score bar has 20 cells.
- There is no Appian logo.
- There is a lane note under the score on standing cases whose fail reason overrides the gate.

## Promotion candidates

Promotion candidates: 1 found, staged; none promoted.

The candidate: an agent told about a tool it does not hold neither fails nor behaves consistently. Across runs it either substitutes a tool it holds or reports the lookup unavailable. It is held at gate 1. Trigger: Scott's check of `SO_TriageAgentBoth`.

## TODO changes

TODO changes:
- **Closed:** "Apply `agent/triage-findings.md` in Agent Studio, then run `prompts/014`".
- **Trigger fired:** "Write the chat half of the agent card".
- **Added:**
  - "Browser checks of `prompts/014`";
  - "`SO_TriageAgentBoth` is told about a tool named `snowflake_analyst` that it does not hold";
  - "An escalation assessment says "this goes to an analyst"";
  - "`SO_caseContext` reads the data mode, not the mode of the agent that runs". This one is deferred until the day the constant is set false.

## `BUILD_PLAN.md` changes

- The agent card's triage half is marked done (2026-12-15).
- The chat half is added as an open item for `prompts/015`.

## Records updated

- `BUILD_LOG.md`: this session's entry, with the promotion checkpoint.
- `.kiro/steering/project.md`: the card as built, the three-agent gateway, and the new files.
- `.work/pm_SO_triageCase.md`: the model outline.
- `.work/p12new/`: the deployed sources.
- `.work/gen/`: the generators.
