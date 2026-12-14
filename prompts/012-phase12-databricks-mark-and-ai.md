# Phase 12, session 5: the Databricks mark, the Databricks triage agent, and the Ask panels on Genie

Session 4 (`prompts/011`) built the data mode: SNOWFLAKE, DATABRICKS or BOTH, stored on the newest `SO Demo Run` row and read through `SO_dataMode`. The screens, intake and the agent's case context now read the platform the mode names. Three things still ignore the mode, and this session fixes them:

- A value read from Databricks carries no logo, because there was no Databricks logo.
- `SO_triageCase` always runs `SO_TriageAgent`, whose lookup tool asks Snowflake.
- The two Ask panels (the case screen's and the Supervisor page's, both `SO_askPanel`) always ask Snowflake.

## What Scott did before this session (2026-12-14)

Confirm each of these first. If one is missing, do the parts that do not need it and say which is missing.

- **The logo.** He uploaded a Databricks logo PNG into the SO Artifacts folder (`8d00e6d4-c983-4df9-ab3b-7f8e998b211f`), and Designer created a constant for it. Its name is not recorded: find the document and the constant by reading the folder.
- **The connection.** The connected system `SO Databricks Genie MCP` (type MCP) points at a Genie space over the five Databricks tables. Genie is Databricks' tool for answering plain-English questions about tables by writing and running SQL. The connection signs in as the service principal that `SO Databricks Data Source` uses, and its Test Connection read "Connection successful".
- **The Genie space.** Filled in from `databricks/genie-space-setup.md`.
- **Two agents, built in Agent Studio** (the Dev MCP cannot create or read an agent):
  - `SO_TriageAgentDatabricks`, a process agent: `SO_TriageAgent` with the Genie tool in place of the Snowflake tool. Its sheet is `agent/instructions-databricks.md`.
  - `SO_AskAgentDatabricks`, a chat agent with the Genie tool and one optional Text input, `context`. Its sheet is `agent/ask-databricks.md`.
  - Find both with `listAgents` scoped to the application.

## The design

Scott ruled on 2026-12-14: "we will do 2 agents and the right one will be called based on the datamode". The BOTH row is the planning chat's recommendation, which he let stand the same day.

| Mode | `SO_triageCase` runs | The Ask panels ask |
|---|---|---|
| SNOWFLAKE | `SO_TriageAgent` | Snowflake, as today |
| DATABRICKS | `SO_TriageAgentDatabricks` | Genie, through `SO_AskAgentDatabricks` |
| BOTH | `SO_TriageAgentDatabricks` | Snowflake, as today |

The process picks the agent. An agent never picks the platform.

## Part 0: Before changing anything

1. Run Prepare using Snowflake.
2. Save the renders of the Watchlist, the Supervisor page, and the case screen for the 17 standing cases. They are the "before" for check 1.
3. Read `SO_triageCase` node 10 back and keep the readback.

## Part 1: The Databricks mark

1. **A new rule, `SO_databricksMark`.** Build it as `SO_snowflakeMark` is built (`.work/SO_snowflakeMark.sail`):
   - a fragment rule with one input, `showWhen`;
   - the logo document through its constant, with altText and caption "Live from Databricks";
   - the same `cons!SO_MARK_USE_LOGO` switch, falling back to a platform icon the object validator accepts (try `cubes`) in `#FF3621`. One switch then still recovers every screen.
2. **The constant.** Use the one Designer created. If it is not named `SO_DATABRICKS_LOGO`, rename it if the Dev MCP can. Otherwise use it under its own name and record the name.
3. **The document's security.** Read it. `SO Users` must hold Viewer, inherited from the folder. If it does not, stop Part 1 and tell Scott: a persona who cannot read the document takes the whole page down (measured 2026-09-03 with the Snowflake logo).
4. **Where it goes.** Everywhere `SO_snowflakeMark` is called, the Databricks mark goes in the same place, and shows when that value is read from Databricks. Exactly one of the two marks then shows at each place, in every mode.
   - Prediction places (`local!snowPred` today): the Databricks mark in DATABRICKS and BOTH.
   - Trade, counterparty, instrument and history places (`local!snowTrade` today): the Databricks mark in DATABRICKS only.
   - `SO_kpiCard`: a new optional input `dbMarked`, beside `snowMarked`.
   - `SO_watchlistPreviewRail`, the Risk profile panel: it holds the prediction and the counterparty's history, and today it shows no mark in BOTH. From this session the mark follows the prediction, because the mark means intelligence and not residence (`project.md`, Working style). So it shows the Databricks mark in DATABRICKS and BOTH. Its tooltip already says which half comes from where.
   - `SO_askPanel`: Part 3.
5. Tooltips, legend lines and labels that already name the platform keep their words. No screen builds a mark inline.

## Part 2: The Databricks triage agent in `SO_triageCase`

Today node 8 ("Context resolved?") sends a case to node 10 ("Execute SO_TriageAgent"), which flows to node 14. Outline: `.work/pm_SO_triageCase.md`.

1. **Prove the agent in a throwaway model first.** Build `zz_SO_triageAgentProbe` with one Execute AI Agent node:
   - the same node type and the same inputs and outputs as node 10, read from the Part 0 readback. Node 10 is the older node type: inputs `AgentUuid`, `AgentInputs` and `Async`, outputs `AgentOutputs`, `RunSummary` and `RunId`;
   - bound to `SO_TriageAgentDatabricks`. Compare the stored UUID with `listAgents`, character by character;
   - its `caseContext` from `rule!SO_caseContext` for one standing case.
   - Run it. The output map must hold `assessment`, `remediation`, `urgency`, `confidence` and `escalate`, as `SO_TriageAgent`'s does.
2. **If the Dev MCP cannot create that node type any more,** stop Part 2 and leave `SO_triageCase` as it is. Report the call and the error word for word, and say what a Designer step would need. Do not switch to the newer node type yourself: it needs a Designer pick, and a later write over the Dev MCP destroys its outputs (`skills/appian-supplemental/references/ai-agents.md`).
3. **Then change `SO_triageCase`.**
   - A new node, "Execute SO_TriageAgentDatabricks": node 10's configuration with the Databricks agent's UUID. Its one flow goes to node 14.
   - A new XOR gateway, "Which platform's agent?", between node 8's yes branch and the two agent nodes. It reads `rule!SO_dataMode()`. DATABRICKS or BOTH goes to the new node; anything else goes to node 10.
   - Every node write publishes at once. Order the writes so that no state in between can misroute a case: the new agent node first, then the gateway with every case going to node 10, then the real condition. Node 14 was added that way on 2026-11-12.
   - Nothing from node 14 on changes.
4. No screen text changes. The AI chip still reads "SO Triage Agent", and the agent card's grounding line already names the platform.

## Part 3: The Ask panels in DATABRICKS mode

1. `SO_askPanel` takes a new input, `dataMode`. Both callers pass the mode they already read.
2. **SNOWFLAKE, BOTH or empty:** the panel renders exactly as today.
3. **DATABRICKS:** the same card, with the bar in `#FF3621`, holding in this order:
   - the header line: the Databricks mark, then the title the caller passes;
   - the blurb. Both callers build it from the mode: "Answers computed in Databricks over all 50,000 trades — nothing copied, nothing synced." in DATABRICKS, and today's Snowflake sentence otherwise;
   - Appian's agent chat component, `a!agentChatField`:
     - `agent`: `SO_AskAgentDatabricks`;
     - `inputs`: `context`, holding the caller's `contextLine`. The case screen passes its sentence about the case, and the Supervisor page passes nothing;
     - `title`: "Ask Genie";
     - `placeholder`: the caller's;
     - `welcomeMessage`: "Ask your own question, or try one of these:" and then the caller's three full questions, one per line;
     - `showSessionPicker`: false;
     - a height that shows a question and a four-sentence answer without the card scrolling. Start at MEDIUM and say what you chose;
   - under it, the Databricks mark and "Answered by Genie in Databricks over the live book — nothing copied, nothing synced."
   - No chips and no "20–40 seconds" line in this mode. The chat component takes no starter buttons (Appian 26.10 docs, read 2026-12-14), so the three questions are text in the welcome message.
4. Consult docs-search on `a!agentChatField` and on how an expression refers to an agent, before writing. The object validator decides.
   - If it refuses one of the parameters named above, leave that parameter out and say so.
   - If no documented form of the agent reference passes it, stop Part 3 and report the forms tried and each error.
5. Do not change `SO_askSnowflake`, `SO_askAnswerText` or anything in Snowflake.

## Part 4: Checks

Run each Prepare as the design account through `testProcessModel`, as `prompts/011` did. Wait for each to finish, then read the console's state. Time each Prepare.

1. **Snowflake, unchanged.** Prepare using Snowflake.
   - The console reads "Ready to present on Snowflake."
   - The three screens and the 17 case screens render the same as the Part 0 renders, leaf by leaf (`.work/gen/render_leafdiff.py`). Text computed from the clock may differ; list each difference. No Databricks mark renders anywhere.
   - Each of the three demo cases' triage ran node 10 and not the new node, read from the process history.
2. **Databricks.** Prepare using Databricks.
   - The console reads "Ready to present on Databricks.", so the three stories routed as scripted with the Databricks agent.
   - Each demo case's triage ran the new node and not node 10.
   - Marks: no Snowflake mark on the Watchlist, the case screen or the Supervisor page. On each screen, the count of Databricks marks equals the count of Snowflake marks that screen had in check 1, the Ask panel aside.
   - Ask panels: both screens render the chat component bound to `SO_AskAgentDatabricks`. The case screen passes its context sentence, and the Supervisor page passes none.
3. **The agent's specimens, still in DATABRICKS mode.** Run them as `agent/eval.md` records version 7's runs. Pass conditions, stated before the run:
   - clean (`TRD016924`), twice: resolved straight through both times;
   - concerning (`TRD044567`): escalated, and its assessment states the confirmation lag against the hours remaining, number against number;
   - hero, from check 2's Prepare: held for analyst review with a score below 80;
   - no assessment holds a fail-reason code with an underscore, and every case stores the remediation the rule returns for its trade.
   - Report each score beside version 7's (0.87 and 0.87, 0.42, 0.65), and the three stories' scores from check 1 beside check 2's.
   - A single result on the wrong side is run again before anything is concluded (core §3). If the agent fails a condition, change nothing: report the runs and the assessments word for word. The instructions are Scott's to change in Agent Studio.
   - Whether a run called the Genie tool cannot be read from a process run. Do not claim it either way.
4. **Both.** Prepare using both.
   - The console reads "Ready to present on Snowflake and Databricks."
   - Each demo case's triage ran the new node.
   - Marks: prediction places carry the Databricks mark, and every other place the Snowflake mark. On each screen, the two counts together equal check 1's count.
   - Ask panels render as in check 1.
5. **End state.** Prepare using Snowflake last, so NY ends "Ready to present on Snowflake." No Databricks row holds a demo trade. No `zz` object and no specimen case is left.

## Rules for this session

- Change only: `SO_databricksMark` (new), the logo constant, `SO_analystWatchlist`, `SO_caseDetail`, `SO_supervisorCommand`, `SO_watchlistPreviewRail`, `SO_kpiCard`, `SO_askPanel` and `SO_triageCase`. Record each changed object's version before and after.
- Do not create or change an agent. `listAgents` gives each agent's name and UUID; `getAgent` does not work on NY. If a run shows an agent's input or output name does not match its sheet, stop that part and say which name.
- Security: read `SO Databricks Genie MCP`'s security. `SO Users` must hold Viewer on it, because a persona's chat calls its tool. Add that role if it is missing, and say so. This build created the connected system, so that is routine.
- The repo is public. Never print or record a secret, a client ID, a server hostname, the connected system's Server URL or the Genie space's id.
- Reach Databricks only through Appian. Do not use a CLI, an SDK, REST or a Databricks plugin, even if a tool for one is present.
- No sail. Every check runs through the Dev MCP as the design account, and says so.
- `testRule` and `testInterface` stop at 5 seconds (measured 2026-09-24), so a session cannot hold a chat with the agent. Verify what renders, and leave the conversation to Scott's browser checklist.
- If a call is refused or a capability is missing, stop that part and report the call and the error word for word. Do not work around it.
- Scott's yes, given here: delete the `zz` design objects and the specimen cases this session creates. Nothing else.

## Verification

As the design account: every check above, with the account stated on each read.

What each persona should see. A session cannot check these without sail, so they are Scott's:
- `alex.analyst`, in DATABRICKS mode: the Watchlist and the hero case open, with the Databricks logo where the Snowflake logo sits in SNOWFLAKE mode. On the hero case, "Ask about this case" is a chat, and a question typed into it gets an answer about that case.
- `sam.supervisor`, in DATABRICKS mode: the Supervisor page opens with the Databricks logo, "Ask across the book" is a chat, and "Which counterparties have the highest settlement fail rates?" gets an answer.
- Both, in SNOWFLAKE mode: every screen as before this session.

## Operator's browser checklist (Scott)

1. **Prepare using Databricks.** Open the Watchlist, the hero case and the Supervisor page.
   - The Databricks logo sits where the Snowflake logo sits in Snowflake mode, and it is legible at that size.
   - No Snowflake logo shows anywhere.
2. **Hero case, "Ask about this case".** Type "How does this counterparty's settlement fail rate compare with the rest of the book?"
   - The answer names the case's counterparty and gives a rate with its numerator and denominator, in plain text.
   - Note how long it takes, and whether the chat fits the card without scrolling.
3. **Supervisor page, "Ask across the book".** Type "Which counterparties have the highest settlement fail rates?" Check the chat fits the narrow column.
4. **As `alex.analyst`, then as `sam.supervisor`,** still in Databricks mode: the pages open, and the chat answers.
5. **Prepare using both.** Predictions carry the Databricks logo, and trade and history values the Snowflake logo. The Ask panels are the Snowflake ones.
6. **Prepare using Snowflake.** Every screen is as it was before this session.
7. **Agent Studio.** Open `SO_TriageAgentDatabricks`'s Monitor tab: the runs of this session are there. Open one to see whether it called Genie.

## Close-out

Core §10. Put the answers first, right under the header, one plain sentence each:
- Does every value read from Databricks now carry the Databricks mark, and is Snowflake mode unchanged?
- Which agent ran in each mode, and how do you know?
- Did the Databricks agent meet the specimens' pass conditions, with its scores beside version 7's?
- What do the Ask panels render in each mode, and what could not be checked?
- Was anything refused or left undone?

Also:
- In `BUILD_PLAN.md`, tick "Databricks AI" if every check passed, or say what is left.
- In `.kiro/steering/project.md`, record: the two marks and where each shows; the two triage agents and the gateway; the Ask panels by mode; and that `SO_snowflakeMark` is no longer the only mark.
- In `agent/tools.md`, add the Genie tool and the two new agents. In `agent/eval.md`, add the Databricks agent's runs.
- Update `.work/pm_SO_triageCase.md` and the saved sources of every changed object.
