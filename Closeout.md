# Closeout — 2026-12-14 — Phase 12 session 5: the Databricks mark, the Genie Ask panels and the Databricks triage agent, built and checked as the design account; both agent nodes run as the initiator

**Does every value read from Databricks now carry the Databricks mark, and is Snowflake mode unchanged?** Yes, on the watchlist, the supervisor page and 20 case screens, as the design account.
- **Snowflake mode** matches the renders taken before the change, apart from the clock: the same 144 Snowflake marks and no Databricks mark.
- **Databricks mode** has no Snowflake mark, and the Databricks marks equal the Snowflake counts screen by screen, the Ask panel aside.
- **Both mode** puts the Databricks mark on prediction places and the Snowflake mark everywhere else. On every screen the two together equal the Snowflake count.

**Which agent ran in each mode, and how do you know?**
- **Databricks and both mode run `SO_TriageAgentDatabricks`.** The nine triage runs of three Prepares in those modes (runs 30, 31 and 33) have no Snowflake-agent output map and do have a Databricks agent run id and assessment, so node 16, "Execute SO_TriageAgentDatabricks", answered.
- **Snowflake mode runs `SO_TriageAgent`.** One triage run from each of the two Snowflake Prepares after the switch (runs 32 and 34) holds the Snowflake agent's output map, so node 10 answered.
- The gateway "Which platform's agent?" picks between them, from the data mode and the switch `SO_USE_DATABRICKS_AGENT`, which is now true.
- Both agent nodes now run as the process initiator. You changed node 16 in Designer (version 56.0), and a Databricks Prepare after the change ran it.

**Did the Databricks agent meet the specimens' pass conditions, with its scores beside version 7's?** Yes, on the first run of each:

| Specimen | Databricks agent | Version 7 (Snowflake agent) | Lane |
|---|---|---|---|
| Clean TRD016924, first run | 0.90 | 0.87 | Resolved - Straight Through |
| Clean TRD016924, second run | 0.90 | 0.87 | Resolved - Straight Through |
| Concerning TRD044567 | 0.30 | 0.42 | Escalated |
| Hero | 0.60 | 0.65 | Held for analyst review |

- The concerning assessment states the arithmetic: "Broker confirmation lag is 26.07h versus 22 hours to cutoff".
- Every case stored the remediation the rule returns.
- No assessment holds a fail-reason code.

**What do the Ask panels render in each mode, and what could not be checked?**
- **Databricks mode:** both panels render as a Genie chat on `SO_AskAgentDatabricks`. Each has an orange-red bar, the Databricks mark, the Databricks sentence, the chat titled "Ask Genie" with its welcome line and three questions, and the footer "Answered by Genie in Databricks over the live book — nothing copied, nothing synced.".
- **Snowflake and both mode:** the Snowflake panels, unchanged.
- **Not checked:** whether Genie answers, what it answers, how the chat looks, and whether a persona can use it. A test render stops at 5 seconds and cannot send a message. One oddity for the browser check: the render reports `isChatAgent: false` for the chat.

**Was anything refused or left undone?**
- **One refusal.** The Dev MCP refused the old agent node type that node 10 uses: "Unsupported node type: 'internal3.execute_ai_agent'. It is not in this site's process node palette". On your ruling the Databricks node is the newer "Execute AI Agent" shape. I placed it and you filled it out.
- **Left for you:** the browser and persona checks, below.

## Scope and identity

- **Who ran what.**
  - Every read, write, render, Prepare, specimen run and delete ran through the Dev MCP as `scott.thorn@appian.com`, a member of `SO Supervisors` (full scope).
  - Every Databricks write and delete ran as the service principal of `SO Databricks Data Source`, started by processes the design account initiated.
  - No sail and no persona. The runtime server was not used. Databricks was reached only through Appian.
- **Session.** It ran in Claude Code. The `credits.py` step was skipped, so no credits or elapsed-time line comes from Kiro's records.
- **Four rounds.**
  1. The first ran `prompts/012`: the marks, the Ask panels, and the agent node, which the Dev MCP refused.
  2. In the second, after you showed node 10 drawn as a broken image, you ruled for the newer agent shape. I laid `SO_triageCase` out on a grid, added the gateway and placed an empty node 16 behind a switch that was off.
  3. In the third, you filled node 16 out. I made node 11 read it, turned the switch on and ran the checks.
  4. In the fourth, you set node 16 to run as the initiator. I read it back and ran a Prepare in Databricks mode, then one in Snowflake mode.
- **Your part before the session.** The logo and its constant, the connected system, the Genie space and the two agents. The session confirmed each one it can read: the logo (34,061 bytes, in SO Artifacts, `SO Users` viewer), the constant `SO_DATABRICKS_LOGO`, the connected system and both agents. The Genie space cannot be read from Appian.

## What changed, by object (version before → after, read back)

| Object | Before → after | Change |
|---|---|---|
| `SO_databricksMark` (new interface) | — → 1 | The Databricks mark, built as `SO_snowflakeMark` is: the logo, or the `cubes` icon in `#FF3621` when the logo switch is off |
| `SO_kpiCard` | 4 → 5 | Optional `dbMarked`; the Databricks mark and its tooltip note |
| `SO_watchlistPreviewRail` | 17 → 19 | The Risk profile mark follows the prediction (19 is the input description only) |
| `SO_analystWatchlist` | 27 → 28 | A Databricks mark beside each Snowflake mark |
| `SO_caseDetail` | 17 → 19 | The marks (18); the Ask panel's mode and blurb (19) |
| `SO_supervisorCommand` | 13 → 16 | The marks (14); the Ask panel's mode and blurb (15); the wait-hours sort key typed on every row (16, below) |
| `SO_askPanel` | 6 → 7 | `dataMode` input; the Genie chat in DATABRICKS mode; a Default test case |
| `SO_triageCase` | 27.0 → 56.0 | 28.0–53.0: gateway 15, empty node 16, node 8 to 15, every node on a grid. 54.0: your Designer save of node 16. 55.0: node 11 reads node 16's outputs. 56.0: your change of node 16 to run as the initiator |
| `SO_USE_DATABRICKS_AGENT` (new constant) | — → 2 | Boolean. Created false (1), set true (2) after node 16 was read back |
| `SO_DATABRICKS_LOGO` | 1 → 1 | Not changed |

- **Node 16 as it stands (read back from 56.0).**
  - The input `caseContext` = `pv!caseContext`.
  - The agent's five outputs go straight into `pv!assessment`, `pv!remediation`, `pv!urgency`, `pv!confidence` and `pv!escalate`.
  - It runs as the process initiator.
- **Why node 11 changed (55.0).**
  - Node 11 read four of those values from `pv!agentOutputs`, the one map node 10 returns. After node 16 that map is empty, so node 11 would have overwritten node 16's answer with an empty assessment and a score of 0.
  - Now each of the four reads takes the key from the map when it is there (node 10, as before) and the variable node 16 wrote otherwise.
  - The test had to be per key: "is the map empty" does not work, because `a!isNullOrEmpty(a!map())` is false.
  - Node 16 read back unchanged after this write to node 11.
- **The triage model's layout (28.0–53.0).**
  - Main line, left to right at y=300: Start, "Assemble case context", "Context resolved?", "Which platform's agent?", then the two agent nodes one above the other ("Execute SO_TriageAgent" above, "Execute SO_TriageAgentDatabricks" below), then "Case still exists?", "Unpack agent output + derive routing", "Escalation policy: window breached?", "Set status Agent Triage", "Triage write ok?", "Event: Agent Triage Complete", "Route".
  - The three lanes after Route: escalate on top, straight-through in the middle, analyst at the bottom; End at the right of the main line. The Dev MCP stores no flow geometry, so where Designer draws the flows is its own doing.
- **Throwaways.**
  - `zz_SO_triageAgentProbe` (process model) was refused at create, so nothing was saved.
  - `zz_SO_supervisorV13Probe` (interface) was used to find the supervisor's sort error and deleted; `getInterface` answers 404.
  - The three specimen cases (232, 234, 237, session `ZZ-P012`) were deleted with their 3 comments and 9 events. The comments and events read absent while the cases still existed; then the cases read absent.
- **Repo.**
  - Sources as deployed: `.work/SO_databricksMark.sail`, `.work/SO_askPanel.sail`, `.work/SO_kpiCard.sail`, and the four screens in `.work/p12new/`.
  - Generators: `.work/gen/p12_marks_patch.py`, `p12_ask_patch.py`, `p12_sup_sortfix.py`; node 11's `.work/gen/triage_node11_dbagent.py` with its input `triage_node11_v53.json` (node 11 as read back on 54.0).
  - `.work/pm_SO_triageCase.md`: nodes 15 and 16, the layout, the switch, node 11's change, node 16's run-as setting.
  - `agent/tools.md`: the Genie tool and the two Databricks agents. `agent/eval.md`: the Databricks agent's first runs.
  - `.kiro/steering/project.md`: the two marks, the Ask panels by mode, which agent runs in which mode and how the two nodes hand back their answer, the connected system's real name.

## How it works

1. **Two marks, one per platform.** Every Snowflake mark call has a `SO_databricksMark` call beside it with the opposite condition, so exactly one shows.
   - Prediction places (fail probability, risk tier, predicted reason, scoring batch, the rail's Risk profile): Snowflake in SNOWFLAKE mode, Databricks in DATABRICKS and BOTH.
   - Trade, instrument, counterparty and history places: Snowflake in SNOWFLAKE and BOTH, Databricks in DATABRICKS.
2. **The Ask panels follow the mode.** Both callers pass the mode to `SO_askPanel` and build the blurb from it.
   - DATABRICKS: the Genie chat on `SO_AskAgentDatabricks`, with the case's context line as its `context` input (the supervisor page passes an empty one).
   - SNOWFLAKE, BOTH or empty: the Snowflake panel, as before.
3. **Triage picks its agent at the gateway.**
   - "Which platform's agent?" sends a DATABRICKS or BOTH case to "Execute SO_TriageAgentDatabricks" while `SO_USE_DATABRICKS_AGENT` is true. Every other case goes to "Execute SO_TriageAgent". Both run as the account that started the process, and both continue to "Case still exists?", then node 11.
   - Setting the switch false puts every mode back on the Snowflake agent, with no change to the model.
   - **No Dev MCP write may touch node 16.** The inputs and outputs your agent pick created are deleted by any Dev MCP write to that node. A write to another node left them in place (measured once).

## Verified (as the design account)

| Run | Mode | Pressed (UTC) | State read | Agent node | Scores: hero / escalation / straight-through |
|---|---|---|---|---|---|
| 25 | Snowflake | 17:42:20 | "Ready to present on Snowflake. Loaded today at 12:42 PM by Scott Thorn." | 10 | not read |
| 26 | Databricks | 18:04:45 | "Ready to present on Databricks. Loaded today at 1:04 PM by Scott Thorn." | 10 (switch not built yet) | not read |
| 27 | Both | 18:09:13 | "Ready to present on Snowflake and Databricks. Loaded today at 1:09 PM by Scott Thorn." | 10 (switch not built yet) | not read |
| 28 | Snowflake | 18:13:02 | "Ready to present on Snowflake. Loaded today at 1:13 PM by Scott Thorn." | 10 | not read |
| 29 | Snowflake | 18:31:15 | "Ready to present on Snowflake. Loaded today at 1:31 PM by Scott Thorn." | 10 (new layout, switch off) | 0.60 / 0.30 / 0.90 |
| 30 | Databricks | 18:42:38 | "Ready to present on Databricks. Loaded today at 1:42 PM by Scott Thorn." | **16** | 0.60 / 0.25 / 0.90 |
| 31 | Both | 18:45:27 | "Ready to present on Snowflake and Databricks. Loaded today at 1:45 PM by Scott Thorn." | **16** | 0.60 / 0.30 / 0.92 |
| 32 | Snowflake | 18:46:58 | "Ready to present on Snowflake. Loaded today at 1:47 PM by Scott Thorn." | 10 | 0.60 / 0.30 / 0.92 |
| 33 | Databricks, after the run-as change | 19:15:05 | "Ready to present on Databricks. Loaded today at 2:15 PM by Scott Thorn." | **16** (56.0) | 0.60 / 0.20 / 0.90 |
| 34 | Snowflake, last | 19:16:25 | "Ready to present on Snowflake. Loaded today at 2:16 PM by Scott Thorn." | 10 (56.0) | escalation 0.30; others not read |

In every run the three demo cases landed where the story puts them: hero Pending Analyst, escalation Escalated, straight-through Resolved - Straight Through.

- **Check 1, Snowflake unchanged.** The watchlist, the supervisor page and 20 case screens (17 standing, 3 demo) were compared leaf by leaf with the renders saved before any change.
  - The only differences are the clock:
    - the watchlist's read time and six countdowns;
    - the supervisor's read time, its hourly chart buckets, its oldest-waiting and hours-to-cutoff figures;
    - each case's countdown, its "Remaining to cutoff" bar and the hours in its timing verdict (two standing cases also crossed into the red band).
  - 144 Snowflake marks and no Databricks mark, the same count screen by screen.
- **Check 2, Databricks.**
  - No Snowflake mark on any screen.
  - The Databricks marks equal check 1's Snowflake counts screen by screen, the Ask panel aside: its one Snowflake mark becomes two Databricks marks.
  - Both Ask panels render the Genie chat as specified. The case screen carries its context line (for the hero: "For context, the case in front of me is trade TRD9DEMO01 (SAP GY), asset class Equity, notional 18.7M EUR, counterparty Diamond Trust, desk EQ_FLOW."); the supervisor page carries an empty one.
  - 15 demo trades and 15 predictions in Databricks, none in Snowflake.
  - **"The new node ran": passed** on runs 30 and 33, all three cases each.
- **Check 3, the specimens: passed** (table at the top). They ran in Databricks mode on cases created as version 7's were, with a cutoff 23 hours out.
  - The three stories, Snowflake agent beside Databricks agent: run 29 scored 0.60 / 0.30 / 0.90 and run 30 scored 0.60 / 0.25 / 0.90. Run 29 stands in for check 1's run 25, whose scores were not read before its cases were cleared.
  - The "9.2% dataset average" every assessment quotes is in the agent's own instructions.
- **Check 4, both.**
  - Every screen's Snowflake and Databricks marks add up to its check 1 count: 99 and 45, 144 in all.
  - The Databricks marks are all on prediction places, and the Snowflake marks all on trade, counterparty and history places.
  - The Ask panels are the Snowflake ones.
  - **"The new node ran": passed on run 31**, all three cases.
- **Check 5, the end state.**
  - NY is left prepared on Snowflake (run 34).
  - Databricks holds no demo trade and no demo prediction; Snowflake holds 15 of each.
  - No `zz` object and no specimen case is left.
- **The triage model's writes, read back.**
  - 28.0–53.0: nodes 15 and 16 read back as created, node 8's flow points to 15 with its condition unchanged, every move echoed its coordinates.
  - 54.0: node 16 filled out.
  - 55.0: node 11's ten outputs, four changed, and node 16 unchanged.
  - 56.0: node 16 runs as the initiator, its input and five outputs unchanged; node 11 unchanged.
  - The switch reads back Boolean true. The gateway's condition evaluates true for DATABRICKS and BOTH, false for SNOWFLAKE.

## Not verified, and why

- **That the run-as change matters for a persona.** Every Prepare here was pressed by the design account, which also published the model, so the initiator and the designer were the same account before and after the change. A Prepare pressed by another presenter is what would show it.
- **The chat itself.** A test render stops at 5 seconds and cannot send a message. Whether Genie answers and what it says, whether the welcome line's line breaks show, and what `isChatAgent: false` means are browser checks.
- **Personas.** No sail. Whether `alex.analyst` sees the Databricks logo and can use the chat agent (whose security the Dev MCP cannot read) is a browser check.
- **Geometry.** The logo's size and line position beside each label; the chat's height; how Designer draws the triage model's flows.
- **Whether the triage agent called Genie.** A process run does not show it. The agent's own run summaries say it did not; that is its word only.
- **Which node answered every Snowflake-mode run after the switch.** One run each from runs 32 and 34 was read; the other cases' lanes need the agent's score.

## Browser checklist (Scott)

1. Open `SO_triageCase`: the flows can be followed, and both agent nodes flow into "Case still exists?". Nudge anything that still overlaps.
2. Demo Admin: press "Prepare the demo using Databricks" and wait for "Ready to present on Databricks."
3. Open the hero (SAP GY / Diamond Trust). The agent card shows an assessment, and Auto-release reads "Held for review" with score 60. Its Ask card has:
   - an orange-red bar;
   - the Databricks logo beside "ASK ABOUT THIS CASE";
   - "Answers computed in Databricks over all 50,000 trades — nothing copied, nothing synced.";
   - a chat titled "Ask Genie", whose welcome reads "Ask your own question, or try one of these:" with the three questions on three lines;
   - under it, the logo and "Answered by Genie in Databricks over the live book — nothing copied, nothing synced.";
   - no question buttons and no "20–40 seconds" line.
4. Ask "How does this trade's 18.7M EUR notional compare with typical Equity trades?". Pass: two to four plain sentences comparing with EUR Equity trades only.
5. Supervisor page: the same card in Genie form. Ask "What is the overall settlement fail rate?". Pass: 12.83 percent, 6,416 of 50,000. A denominator of 50,015 means the open demo trades were counted.
6. If the chat does not answer, or behaves like a process agent, say so: the render reported `isChatAgent: false`, and that is the first thing to look at.
7. Geometry: the Databricks logo is icon-sized and sits on the line as the Snowflake logo does (KPI cards, grid legends, the rail's Risk profile, the case's cards); the chat's height leaves the welcome and an answer readable.
8. As `alex.analyst`, in Databricks mode: the logo shows on the watchlist and a case (no broken image, no page error), and the Ask chat answers.
9. Prepare using Snowflake, then using both: the Ask cards are the Snowflake ones (blue bar, question buttons, the 20–40 seconds line). Finish on Snowflake.

## Deviations

- **The connected system is named `SO Databricks MCP`** on NY, not `SO Databricks Genie MCP`. `SO Users` already held Viewer on it.
- **The agent is referenced by UUID and name** (`'agent!{be5142b0-…}SO_AskAgentDatabricks'`); by name alone the validator could not resolve it.
- **`SO_kpiCard`'s tooltip gets a Databricks note**, as it has a Snowflake one, so a marked card keeps its explanation.
- **The case screen's Databricks grounding line gained a leading space**, so it does not touch the new mark.
- **`SO_askPanel` got a Default test case**; it had none.
- **`SO_supervisorCommand` version 16 changes a line the prompt did not name.**
  - After the Ask change (version 15) the page failed to render: "The sort field must be a consistent type. Found two different types: 198 and 2, for sort expression waitHrs."
  - The empty-value branch of the escalation rows' wait-hours key (a decimal literal) came out as a different type from the computed rows. It happened only on a process-written case with no modified date, and only once the Ask call changed. A copy of version 13 rendered clean on the same data.
  - The fix gives the key one type on every row. Version 16 renders in all three modes.
- **The Databricks node is the v2 shape**, which `prompts/012` ruled out. You ruled for it in the session.
- **`SO_USE_DATABRICKS_AGENT` was not asked for.** It kept node 16 from running before you filled it out, and it is the fallback to the Snowflake agent.
- **Node 11 was changed, which no prompt named.** Without the change, node 16's answer would have been lost (above).
- **A Dev MCP write followed your Designer save of node 16,** which the second round's notes said would not happen. It was to node 11, made while the switch was still off, with node 16 read back straight after.
- **Two of the 23 layout moves ran together** (nodes 43 and End), not one after the other as the subagent was told. Both read back where they were sent.

## Rulings needed

None open. Node 16's run-as setting was settled by your change.

## Findings worth knowing

- **The Snowflake agent's RunSummary was blocked twice** by a content filter: "This message was blocked because it contains language that violates our anti-harassment policy." (runs 32 and 34). The outputs were whole both times and the cases landed in their lanes. No Databricks agent summary was blocked in nine runs. RunSummary is shown nowhere; it is in `TODO.md` for the next change to that agent's instructions.

## Promotion candidates

Promotion candidates: 5 new, staged in `BUILD_LOG.md`; none promoted.
- The v1 "Execute AI Agent" node cannot be created over the Dev MCP. Existing v1 nodes keep running, and Designer draws them as a broken image.
- Under `testInterface`, a decimal literal in one branch of an `if` can take a different type from the computed branch, and a `todatasubset` sort on it then fails. The cure is one conversion around the whole key.
- `a!agentChatField` renders `isChatAgent: false` for an agent the validator accepted as a chat agent.
- A Dev MCP data write to another node of a model left a Designer-picked v2 agent node's inputs and outputs in place.
- `a!isNullOrEmpty(a!map())` is false, so a map is tested per key.

## TODO changes

TODO changes:
- **Closed:**
  - "Build the two Databricks agents in Agent Studio" (both exist, read by `listAgents`);
  - "Create the Genie MCP connected system in Designer" (it exists as `SO Databricks MCP`);
  - "Fill out node 16 'Execute SO_TriageAgentDatabricks' in `SO_triageCase` in Designer" (done by you, read back, switched on, checked);
  - "Run `prompts/012`" (done in full);
  - "Node 16 runs as the process designer; node 10 runs as the initiator" (added this session, then done by you, read back, run).
- **Added:** "Browser checks of `prompts/012`"; "The Snowflake triage agent's RunSummary is sometimes blocked by a content filter".

## BUILD_PLAN changes

- "Databricks AI" is ticked ✅ 2026-12-14, with the browser and persona checks owed in `TODO.md`. Its text says what was built and checked, that Databricks and both mode triage with `SO_TriageAgentDatabricks`, and that node 16 runs as the initiator.

## Credits and time

The session ran in Claude Code, so `credits.py` was skipped and Kiro's records hold no credits or elapsed time for it.
- **Prepares:** between 17:42 and 19:17 UTC.
- **Triage model writes:** 18:28 to 18:30 and 18:41 UTC.
- **Your Designer saves:** 18:37 and 19:13 UTC.
