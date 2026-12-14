# Phase 12, session 7: the agent card, triage half

Scott approved the agent card on 2026-12-14 (`mockups/case_ask_area.html`; `project.md`, Working style, "The agent card") and ruled it be built in two prompts. This is the first. The triage agents hand back a reason and two findings, the case stores them, and the case screen shows parts 1 to 3 of the card. Part 4, the chat, is the next prompt. The notes at the top of the mockup file are the layout authority for parts 1 to 3.

Before this session Scott changed the agents in Agent Studio from `agent/triage-findings.md`. Each triage agent has three new Text outputs, `scoreReason`, `historyFinding` and `driversFinding`, and there is a third agent, `SO_TriageAgentBoth`. Check with `listAgents` that it exists; if not, stop and say so.

## Part 1: triage stores what the agents hand back

1. `SO_caseContext`: in DATABRICKS mode only, the PREDICTION line ends ` | risk factors <topRiskFactors>`, through a new `SO_dataRef` key. Genie's API takes about five questions a minute for the whole workspace and three cases triage at once, so in that mode the agent asks Genie one question and reads the factors from the record.
2. Four Text fields on `SO Settlement Case`: `decisionReason`, `historyFinding`, `driversFinding`, `triageDataMode`.
3. `SO_triageCase`: three variables named as the new outputs. Create node 18, "Execute SO_TriageAgentBoth", the way node 16 was created. No case may reach it yet.
4. Stop. Ask Scott to do this in Designer, and list node 16's settings for him from a readback: on nodes 16 and 17, map the three new outputs to the three variables; fill node 18 out as node 16, with all eight outputs.
5. When he says it is done, read 16, 17 and 18 back. Then write the gateway only: BOTH to 18, DATABRICKS to 16, anything else to 17. `SO_USE_DATABRICKS_AGENT` false still sends every mode to 17.
6. New rule `SO_decisionReason`, one sentence for why the case is in its lane:
   - escalated for a breached window: "Confirmation takes <lag>h and <hours>h were left to cutoff.", the figures as node 23 states them;
   - escalated for `counterparty_default`: "A counterparty default is a credit decision and is never auto-released.";
   - held with a score at or above the gate: the reason node 43 already gives;
   - every other case: the agent's `scoreReason`.
7. The lane writes (20, 30, 40) also store `decisionReason`, the two findings, and `triageDataMode`, the mode this run read.

## Part 2: the card on `SO_caseDetail`

One full-width card directly under the header row; on a resolved case, under the Resolution card.

1. **Who and when.** "Appian agent", the AI chip, "SO Triage Agent · <run time>", and the lane as a tag from the stored status, in `SO_autoReleaseDisplay`'s words.
2. **The decision.** "Proposed remediation". "Auto-release score" N, "releases at G", with a bar and a mark at the gate. "Why this fix", from the rule below. Then `decisionReason`, labelled by the stored status: "Why released" on Resolved - Straight Through, "Why escalated" on Escalated, "Why held" on any other. Then "Read the full assessment", which opens the stored assessment in place.
3. **Evidence at triage.** Panes follow the stored `triageDataMode`, never the current mode:

| Stored mode | Pane | Finding | Lineage label | Table, then record link |
|---|---|---|---|---|
| SNOWFLAKE | Snowflake · Cortex Agent | Counterparty history | Asked of the Cortex agent | `SETTLEMENT_HISTORY` → the counterparty |
| SNOWFLAKE | same pane | Risk drivers | Asked of the Cortex agent | `TRADE_PREDICTIONS` → the prediction |
| DATABRICKS | Databricks · Genie | Counterparty history | Asked of Genie | `settlement_history` → the counterparty |
| DATABRICKS | same pane | Risk drivers | Read live | `trade_predictions` → the prediction |
| BOTH | Snowflake · Cortex Agent | Counterparty history | Asked of the Cortex agent | `SETTLEMENT_HISTORY` → the counterparty |
| BOTH | Databricks · Genie | Risk drivers | Asked of Genie | `trade_predictions` → the prediction |

- A finding's first sentence is its headline. Its figure is the leading number, or the words before " is the top driver", and is larger than the rest of the line. What follows the first sentence is the detail line.
- A finding that reads "unavailable" shows "No answer at triage." in the muted style.
- The prediction link opens the prediction record if it opens for `SO Users`. If not, show "Prediction <trade id>" as plain text.
- A case with none of the four fields, which is every standing case, shows parts 1 and 2 without the "Why held" line, and no part 3.

"Why this fix" is a new rule, `SO_fixReason`, on the inputs of `SO_remediationForReason`. No line when `SO_remediationForCase` no longer returns the text the case stores.

| Fail reason | Direction | Onward deliveries | Sentence |
|---|---|---|---|
| `insufficient_securities` | SELL | any | We are short the securities to deliver. |
| `insufficient_securities` | BUY | 1 or more | The seller is short and N onward deliveries depend on this trade. |
| `insufficient_securities` | BUY | 0 | The seller is short and nothing onward depends on this trade. |
| `funding_gap` | BUY | any | We are short the cash to pay for this trade. |
| `funding_gap` | SELL | any | The buyer is short the cash to pay. |
| `counterparty_default` | any | any | The counterparty may not perform at all, which is a credit decision. |
| `operational_error` | any | any | The instruction has an error on our side. |

Also on the screen:

- Remove rail card 7a. Move Activity into the rail under Timing. The Ask card stays, last in the rail, until the next prompt.
- Remove the platform marks from the header row's values.
- If a document named "SO Appian logo" is in SO Artifacts, show it in part 1 through a constant. If not, leave the logo out and say so.

## Rules

- Never write node 16, 17 or 18 once Scott has filled them. Read all three back after every write to the model.
- Do not change an agent, `SO_askPanel`, the watchlist or the supervisor page. The 17 standing cases are not edited.
- Scott's yes, given here: delete any `zz` object this session creates. Nothing else.
- End with NY prepared on both.

## Checks

1. Prepare using Snowflake, then Databricks, then both. Each must end "Ready to present on …". Report each time beside 48, 80 and 70 seconds; the Snowflake and both runs now wait on Snowflake's agent, 20 to 40 seconds an answer.
2. After each Prepare, read the three demo cases' four fields. Compare each history finding's counts with the counterparty's FAILED rows, read through that mode's settlement history record type. Compare each drivers finding with the trade's factors in `SO_demoFeedRows`. Report them side by side.
3. After each Prepare, render the hero's case screen and list the card's words. In SNOWFLAKE and DATABRICKS mode the other platform's name must appear nowhere on the page.
4. Render one open and one resolved standing case.
5. If a story lands in the wrong lane, or a finding reads "unavailable", change nothing and report the assessment and the four fields word for word.

## Verification

No sail, so these are Scott's browser checks.

As `alex.analyst`, prepared on both, the hero:
1. The card sits under the header row and reads "Held for review".
2. "Why this fix" reads "The seller is short and nothing onward depends on this trade."
3. "Why held" names the counterparty's risk and the size of the trade.
4. The Snowflake pane holds the counterparty history, and its link opens Diamond Trust. The Databricks pane holds the risk drivers.
5. The rail holds Timing, Activity, then Ask. Record Disposition still works from the header.

As `alex.analyst`, prepared on Snowflake, the hero:
6. One pane, "Snowflake · Cortex Agent", holds both findings. Databricks is named nowhere on the page.

As `sam.supervisor`, prepared on both:
7. The escalated case reads "Why escalated" with the confirmation sentence.
8. The straight-through case reads "Why released".
9. A standing case shows the card with no evidence part.

Geometry, for Scott's eye: the two panes sit side by side, the figures and the proposal are not cut off, Activity reads well in the rail, and the logos show for both personas.

Close out as core §10 says. Say first whether all three Prepares ended Ready and whether every finding matched the data.
