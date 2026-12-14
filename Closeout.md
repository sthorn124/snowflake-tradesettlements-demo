# Closeout — 2026-12-14 — Phase 12 session 5: the Databricks mark and the Genie Ask panels built; SO_triageCase laid out, with the platform gateway and an empty Databricks agent node for Scott to fill out

**Does every value read from Databricks now carry the Databricks mark, and is Snowflake mode unchanged?** Yes, on the watchlist, the supervisor page and 20 case screens, as the design account. In Snowflake mode the screens match the renders taken before the change, apart from the clock, with the same 144 Snowflake marks and no Databricks mark. In Databricks mode there is no Snowflake mark, and the Databricks marks equal the Snowflake counts screen by screen, the Ask panel aside. In both mode the prediction places carry the Databricks mark and every other place the Snowflake mark, and on every screen the two together equal the Snowflake count.

**Which agent ran in each mode, and how do you know?** `SO_TriageAgent`, in all three modes. The process history of each Prepare (nine triage runs during the checks) shows every case passing through node 10, "Execute SO_TriageAgent". The Databricks agent's node now exists (node 16), but the gateway in front of it keeps every case on node 10 until you have filled it out and the switch `SO_USE_DATABRICKS_AGENT` is set true.

**Did the Databricks agent meet the specimens' pass conditions, with its scores beside version 7's?** It has not run yet, so there are no scores to set beside version 7's 0.87, 0.87, 0.42 and 0.65. It runs after your Designer step on node 16.

**What do the Ask panels render in each mode, and what could not be checked?** In Databricks mode both panels render as a Genie chat on `SO_AskAgentDatabricks`. Each has an orange-red bar, the Databricks mark, the Databricks sentence, the chat titled "Ask Genie" with its welcome line and three questions, and the footer line "Answered by Genie in Databricks over the live book — nothing copied, nothing synced.". The case screen passes its context line and the supervisor page passes an empty one. In Snowflake and both mode the panels are the Snowflake ones, unchanged. Nothing could check whether Genie answers, what it answers, how the chat looks, or whether a persona can use it: a test render stops at 5 seconds and cannot send a message. One oddity for the browser check: the render reports `isChatAgent: false` for the chat.

**Was anything refused or left undone?** Yes:
- The Dev MCP refused the old node type that node 10 uses: "Unsupported node type: 'internal3.execute_ai_agent'. It is not in this site's process node palette". That is also why Designer draws node 10 as a broken image.
- On your ruling, the Databricks node is the newer "Execute AI Agent" shape. The session placed it and the gateway, but its input and outputs come from the agent pick in Designer, which is your step.
- So check 3 (the specimens) and the "the new node ran" halves of checks 2 and 4 are not done.
- "Databricks AI" stays unticked in `BUILD_PLAN.md`.

## Scope and identity

- **Who ran what.**
  - Every read, write, render, Prepare and check ran through the Dev MCP as `scott.thorn@appian.com`, a member of `SO Supervisors` (full scope).
  - Every Databricks write and delete ran as the service principal of `SO Databricks Data Source`, started by processes the design account initiated.
  - No sail and no persona. The runtime server was not used. Databricks was reached only through Appian.
- **Session.** It ran in Claude Code. The `credits.py` step was skipped, so no credits or elapsed-time line comes from Kiro's records.
- **Two rounds.** The first ran `prompts/012`. In the second, after you showed node 10's broken image, you ruled for the newer agent shape and asked for the model to be laid out, the gateway added and the agent node placed for you to fill out.
- **Your part before the session.** The logo and its constant, the connected system, the Genie space and the two agents. The session confirmed each one it can read: the logo (34,061 bytes, in SO Artifacts, `SO Users` viewer), the constant `SO_DATABRICKS_LOGO`, the connected system and both agents. The Genie space cannot be read from Appian.

## What changed, by object (version before → after, read back at close-out)

| Object | Before → after | Change |
|---|---|---|
| `SO_databricksMark` (new interface) | — → 1 | The Databricks mark, built as `SO_snowflakeMark` is: the logo, or the `cubes` icon in `#FF3621` when the logo switch is off |
| `SO_kpiCard` | 4 → 5 | Optional `dbMarked`; the Databricks mark and its tooltip note |
| `SO_watchlistPreviewRail` | 17 → 19 | The Risk profile mark follows the prediction (19 is the input description only) |
| `SO_analystWatchlist` | 27 → 28 | A Databricks mark beside each Snowflake mark |
| `SO_caseDetail` | 17 → 19 | The marks (18); the Ask panel's mode and blurb (19) |
| `SO_supervisorCommand` | 13 → 16 | The marks (14); the Ask panel's mode and blurb (15); the wait-hours sort key typed on every row (16, below) |
| `SO_askPanel` | 6 → 7 | `dataMode` input; the Genie chat in DATABRICKS mode; a Default test case |
| `SO_triageCase` | 27.0 → 53.0 | Gateway 15 "Which platform's agent?" and node 16 "Execute SO_TriageAgentDatabricks" (v2, bound to the agent, not yet filled out); node 8 now flows to 15; every node on a grid. 26 publishes, one per write |
| `SO_USE_DATABRICKS_AGENT` (new constant) | — → 1 | Boolean, false. The gateway's switch: false keeps every case on node 10 |
| `SO_DATABRICKS_LOGO` | 1 → 1 | Not changed |

- **The triage model's new shape.**
  - Main line, left to right at y=300: Start, "Assemble case context", "Context resolved?", "Which platform's agent?", then the two agent nodes one above the other ("Execute SO_TriageAgent" above, "Execute SO_TriageAgentDatabricks" below), then "Case still exists?", "Unpack agent output + derive routing", "Escalation policy: window breached?", "Set status Agent Triage", "Triage write ok?", "Event: Agent Triage Complete", "Route".
  - The three lanes after Route: escalate on top, straight-through in the middle, analyst at the bottom, four nodes each in the same columns; End at the right of the main line.
  - Nodes are 150 apart. Where Designer draws the flows is its own doing: the Dev MCP stores no flow geometry.
- **Throwaways.**
  - `zz_SO_triageAgentProbe` (process model) was refused at create, so nothing was saved.
  - `zz_SO_supervisorV13Probe` (interface) was used to find the supervisor's sort error and deleted; `getInterface` answers 404.
  - No `zz` interface, process model or rule is in the application, and no specimen case was created.
- **Repo.**
  - Sources as deployed: `.work/SO_databricksMark.sail`, `.work/SO_askPanel.sail`, `.work/SO_kpiCard.sail`, and the four screens in `.work/p12new/`.
  - Generators: `.work/gen/p12_marks_patch.py`, `p12_ask_patch.py`, `p12_sup_sortfix.py`.
  - `.work/pm_SO_triageCase.md`: nodes 15 and 16, the layout, the switch.
  - `agent/tools.md`: the Genie tool and the two Databricks agents. `agent/eval.md`: why the Databricks agent has no runs.
  - `.kiro/steering/project.md`: the two marks and where each shows, the Ask panels by mode, the gateway, node 16 and the switch, the connected system's real name.

## How it works

1. **Two marks, one per platform.** Every Snowflake mark call has a `SO_databricksMark` call beside it with the opposite condition, so exactly one shows.
   - Prediction places (fail probability, risk tier, predicted reason, scoring batch, the rail's Risk profile): Snowflake in SNOWFLAKE mode, Databricks in DATABRICKS and BOTH.
   - Trade, instrument, counterparty and history places: Snowflake in SNOWFLAKE and BOTH, Databricks in DATABRICKS.
2. **The Ask panels follow the mode.** Both callers pass the mode to `SO_askPanel` and build the blurb from it.
   - DATABRICKS: the Genie chat on `SO_AskAgentDatabricks`, with the case's context line as its `context` input (the supervisor page passes an empty one).
   - SNOWFLAKE, BOTH or empty: the Snowflake panel, as before.
3. **Triage picks its agent at the gateway.**
   - "Which platform's agent?" sends a case to "Execute SO_TriageAgentDatabricks" when `SO_USE_DATABRICKS_AGENT` is true and the mode is DATABRICKS or BOTH; every other case goes to "Execute SO_TriageAgent". Both continue to "Case still exists?".
   - The switch is false, so today every case goes to the Snowflake agent.
   - Why a switch: an agent node runs with whatever it has been given. Unfilled, node 16 would call the agent with no case and write its empty answer to the case. The switch also gives a one-step fallback to the Snowflake agent before a demo.
   - **No Dev MCP write may touch node 16 once you have filled it out.** The inputs and outputs the agent pick creates are deleted by any Dev MCP write to the node, and nothing over the Dev MCP can put them back.

## Verified (as the design account)

| Check | Run | Pressed (UTC) | Last triage ended | State |
|---|---|---|---|---|
| Part 0 and 1, Snowflake | 25 | 17:42:20 | +58 s | "Ready to present on Snowflake. Loaded today at 12:42 PM by Scott Thorn." |
| 2 Databricks | 26 | 18:04:45 | +66 s | "Ready to present on Databricks. Loaded today at 1:04 PM by Scott Thorn." |
| 4 Both | 27 | 18:09:13 | +68 s | "Ready to present on Snowflake and Databricks. Loaded today at 1:09 PM by Scott Thorn." |
| 5 Snowflake, last | 28 | 18:13:02 | Ready read at 18:14:20 | "Ready to present on Snowflake. Loaded today at 1:13 PM by Scott Thorn." |
| After the triage model was re-wired, Snowflake | 29 | 18:31:15 | +56 s | "Ready to present on Snowflake. Loaded today at 1:31 PM by Scott Thorn." |

In every run the three demo cases landed where the story puts them: hero Pending Analyst, escalation Escalated, straight-through Resolved - Straight Through.

- **Check 1, Snowflake unchanged.** The watchlist, the supervisor page and 20 case screens (17 standing, 3 demo) were compared leaf by leaf with the renders saved before any change. The only differences are the clock:
  - the watchlist's read time and six countdowns;
  - the supervisor's read time, its hourly chart buckets, its oldest-waiting and hours-to-cutoff figures;
  - each case's countdown, its "Remaining to cutoff" bar and the hours in its timing verdict (two standing cases also crossed into the red band).
  - 144 Snowflake marks and no Databricks mark, the same count screen by screen.
  - Node 10 "Execute SO_TriageAgent" ran on all three demo cases.
- **Check 2, Databricks.**
  - No Snowflake mark on any screen.
  - The Databricks marks equal check 1's Snowflake counts screen by screen, the Ask panel aside: its one Snowflake mark becomes two Databricks marks.
  - Both Ask panels render the Genie chat as specified, the case screen with its context line (for the hero: "For context, the case in front of me is trade TRD9DEMO01 (SAP GY), asset class Equity, notional 18.7M EUR, counterparty Diamond Trust, desk EQ_FLOW.") and the supervisor with an empty one. No question buttons and no 20–40 s line.
  - 15 demo trades and 15 predictions in Databricks, none in Snowflake.
  - **Not passed: "the new node ran".** Node 10 ran on all three cases.
- **Check 3, the specimens: not run** (above).
- **Check 4, both.**
  - Every screen's Snowflake and Databricks marks add up to its check 1 count: 99 and 45, 144 in all.
  - The Databricks marks are all on prediction places, the Snowflake marks all on trade, counterparty and history places. The agent card's grounding line keeps the Snowflake mark; it names both platforms.
  - The Ask panels are the Snowflake ones.
  - **Not passed: "the new node ran"**, as in check 2.
- **Check 5, the end state.** Prepare using Snowflake last: Ready. Databricks held no demo trade and no demo prediction; Snowflake held 15 of each.
- **The re-wired triage model.**
  - Versions 28.0 to 53.0 are this round's 26 writes. No Designer save had happened since the last Dev MCP publish of 2026-12-12.
  - Nodes 15 and 16 read back as created; node 8's "context resolved" flow and condition point to 15, condition text unchanged; every move echoed its coordinates and the flows the node had before.
  - The switch reads back Boolean false, and the gateway's condition evaluates false.
  - No triage process started between the first and last write (every instance before run 29 is on version 27.0 or earlier).
- **Run 29, on the re-wired model (version 53.0).** Ready on Snowflake; cases 229 Pending Analyst, 230 Escalated, 231 Resolved - Straight Through. The triage runs are on version 53.0. The escalation and straight-through outcomes need the agent's outputs in `pv!agentOutputs`, which only node 10 fills, so the cases went through the new gateway to node 10. NY is left prepared on Snowflake from this run.

## Not verified, and why

- **How Designer draws the flows** after the move. The Dev MCP stores no flow geometry; you see the canvas.
- **Node 16 and the Databricks agent.** Not filled out, and held off by the switch.
- **The chat itself.** A test render stops at 5 seconds and cannot send a message. Whether Genie answers and what it says, whether the welcome line's line breaks show, and what `isChatAgent: false` means are browser checks.
- **Personas.** No sail. Whether `alex.analyst` sees the Databricks logo and can use the chat agent (whose security the Dev MCP cannot read) is a browser check.
- **Geometry.** The logo's size and line position beside each label; the chat's height.
- **Whether Managed MCP Servers is on in the workspace.** The first chat answer shows it.

## Your Designer step: fill out node 16

1. If `SO_triageCase` was open in Designer before 18:28 UTC, close it without saving, then reopen it. Saving the old copy would put the old layout back and remove the gateway and node 16.
2. Open node 16, "Execute SO_TriageAgentDatabricks" (below "Execute SO_TriageAgent"). Pick `SO_TriageAgentDatabricks` again, so its input and outputs appear.
3. Input `caseContext`: `pv!caseContext`.
4. Outputs: node 11 reads one map, `pv!agentOutputs`, with the keys `assessment`, `urgency`, `confidence` and `escalate`. Add a custom output `a!map(assessment: …, urgency: …, confidence: …, escalate: …)`, each value the matching agent output, saved into `pv!agentOutputs`. Not checked that Designer accepts it; if it does not, say what it offers.
5. Leave Run Summary (`pv!runSummary`) and Run Id (`pv!runId`) as they are, and the flow to "Case still exists?".
6. Save and publish. Then tell the session; it reads node 16 back without writing to it, sets the switch true, and runs the specimens in Databricks mode.

## Browser checklist (Scott)

1. Open `SO_triageCase`: the flows can be followed, the gateway "Which platform's agent?" sits between "Context resolved?" and the two agent nodes, and both agent nodes flow into "Case still exists?". Nudge anything that still overlaps.
2. Demo Admin: press "Prepare the demo using Databricks" and wait for "Ready to present on Databricks."
3. Open the hero (SAP GY / Diamond Trust). Its Ask card has:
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
- **`SO_supervisorCommand` version 16 changes a line the prompt did not name.** After the Ask change (version 15) the page failed to render: "The sort field must be a consistent type. Found two different types: 198 and 2, for sort expression waitHrs." The empty-value branch of the escalation rows' wait-hours key (a decimal literal) came out as a different type from the computed rows, only on a process-written case with no modified date, and only once the Ask call changed. A copy of version 13 rendered clean on the same data. The fix gives the key one type on every row. Version 16 renders in all three modes.
- **The Databricks node is the v2 shape**, which `prompts/012` ruled out; you ruled for it in the session.
- **`SO_USE_DATABRICKS_AGENT` was not asked for.** It keeps node 16 from running before you fill it out, without a Dev MCP write to the model after your save.
- **Two of the 23 moves ran together** (nodes 43 and End), not one after the other as the subagent was told; both read back where they were sent.

## Rulings needed

None open. The v2 question is settled by your ruling.

## Promotion candidates

Promotion candidates: 3 new, staged in `BUILD_LOG.md`; none promoted.
- The v1 "Execute AI Agent" node cannot be created over the Dev MCP; existing v1 nodes keep running, and Designer draws them as a broken image.
- Under `testInterface`, a decimal literal in one branch of an `if` can take a different type from the computed branch, and a `todatasubset` sort on it then fails; the cure is one conversion around the whole key.
- `a!agentChatField` renders `isChatAgent: false` for an agent the validator accepted as a chat agent.

## TODO changes

TODO changes: closed "Build the two Databricks agents in Agent Studio" (both exist, read by `listAgents`) and "Create the Genie MCP connected system in Designer" (it exists as `SO Databricks MCP`); marked "Run `prompts/012`" done in part; added "Browser checks of `prompts/012`"; added, then rewrote on your ruling, "Fill out node 16 'Execute SO_TriageAgentDatabricks' in `SO_triageCase` in Designer".

## BUILD_PLAN changes

- "Databricks AI" stays unticked. Its text says what session 5 built and checked, the gateway and empty node 16 behind the switch, and what is next: your Designer step, then the switch and the specimens, and the browser checks.

## Credits and time

The session ran in Claude Code, so `credits.py` was skipped and Kiro's records hold no credits or elapsed time for it. The Prepares ran between 17:42 and 18:32 UTC; the triage model writes between 18:28:26 and 18:30:11 UTC.
