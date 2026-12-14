# Closeout — 2026-12-14 — Phase 12 session 5: the Databricks mark and the Genie Ask panels built; the Databricks triage agent node refused

**Does every value read from Databricks now carry the Databricks mark, and is Snowflake mode unchanged?** Yes, on the watchlist, the supervisor page and 20 case screens, as the design account. In Snowflake mode the screens match the renders taken before the change, apart from the clock, with the same 144 Snowflake marks and no Databricks mark. In Databricks mode there is no Snowflake mark, and the Databricks marks equal the Snowflake counts screen by screen, the Ask panel aside. In both mode the prediction places carry the Databricks mark and every other place the Snowflake mark, and on every screen the two together equal the Snowflake count.

**Which agent ran in each mode, and how do you know?** `SO_TriageAgent` ran in all three modes, because the Databricks agent's node could not be built. The process history of each Prepare (nine triage runs) shows every case passing through node 10, "Execute SO_TriageAgent", and none through any other agent node.

**Did the Databricks agent meet the specimens' pass conditions, with its scores beside version 7's?** It was not run. Nothing in `SO_triageCase` calls it, and a session has no other way to run an agent. There are no scores to set beside version 7's 0.87, 0.87, 0.42 and 0.65.

**What do the Ask panels render in each mode, and what could not be checked?** In Databricks mode both panels render as a Genie chat on `SO_AskAgentDatabricks`. Each has an orange-red bar, the Databricks mark, the Databricks sentence, the chat titled "Ask Genie" with its welcome line and three questions, and the footer line "Answered by Genie in Databricks over the live book — nothing copied, nothing synced.". The case screen passes its context line and the supervisor page passes an empty one. In Snowflake and both mode the panels are the Snowflake ones, unchanged. Nothing could check whether Genie answers, what it answers, how the chat looks, or whether a persona can use it: a test render stops at 5 seconds and cannot send a message. One oddity for the browser check: the render reports `isChatAgent: false` for the chat.

**Was anything refused or left undone?** Yes. The Dev MCP refused the node type `SO_triageCase` uses to run an agent: "Unsupported node type: 'internal3.execute_ai_agent'. It is not in this site's process node palette". Only the newer v2 node is offered, and the prompt ruled it out. So the Databricks agent node, the gateway on the mode, and the specimen check (check 3) are not done. The steps that "the new node ran" in checks 2 and 4 did not pass. The next step is a Designer copy of node 10 (`TODO.md`). "Databricks AI" stays unticked in `BUILD_PLAN.md`.

## Scope and identity

- **Who ran what.**
  - Every read, render, Prepare and check ran through the Dev MCP as `scott.thorn@appian.com`, a member of `SO Supervisors` (full scope).
  - Every Databricks write and delete ran as the service principal of `SO Databricks Data Source`, started by processes the design account initiated.
  - No sail and no persona, by the prompt. The runtime server was not used. Databricks was reached only through Appian.
- **Session.** It ran in Claude Code. The `credits.py` step was skipped, so no credits or elapsed-time line comes from Kiro's records.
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
| `SO_triageCase` | 27.0 → 27.0 | Not changed (Part 2 refused) |
| `SO_DATABRICKS_LOGO` | 1 → 1 | Not changed (no rename needed) |

- **Throwaways.**
  - `zz_SO_triageAgentProbe` (process model) was refused at create, so nothing was saved; a search for "zz" lists no process model.
  - `zz_SO_supervisorV13Probe` (interface) was used to find the supervisor's sort error and deleted; `getInterface` answers 404.
  - No specimen case was created.
- **Repo.**
  - Sources as deployed: `.work/SO_databricksMark.sail`, `.work/SO_askPanel.sail`, `.work/SO_kpiCard.sail`, and the four screens in `.work/p12new/`.
  - Generators: `.work/gen/p12_marks_patch.py`, `p12_ask_patch.py`, `p12_sup_sortfix.py`.
  - `.work/pm_SO_triageCase.md`: why the model is unchanged and the Designer step.
  - `agent/tools.md`: the Genie tool and the two Databricks agents. `agent/eval.md`: why the Databricks agent has no runs.
  - `.kiro/steering/project.md`: the two marks and where each shows, the Ask panels by mode, the unbuilt agent node, the connected system's real name.

## How it works

1. **Two marks, one per platform.** Every Snowflake mark call has a `SO_databricksMark` call beside it with the opposite condition, so exactly one shows.
   - Prediction places (fail probability, risk tier, predicted reason, scoring batch, the rail's Risk profile): Snowflake in SNOWFLAKE mode, Databricks in DATABRICKS and BOTH.
   - Trade, instrument, counterparty and history places: Snowflake in SNOWFLAKE and BOTH, Databricks in DATABRICKS.
2. **The Ask panels follow the mode.** Both callers pass the mode to `SO_askPanel` and build the blurb from it.
   - DATABRICKS: the Genie chat on `SO_AskAgentDatabricks`, with the case's context line as its `context` input (the supervisor page passes an empty one).
   - SNOWFLAKE, BOTH or empty: the Snowflake panel, as before.
3. **Triage is unchanged.** `SO_triageCase` still runs `SO_TriageAgent` in every mode. The agent's input already follows the mode through `SO_caseContext`.

## Verified (as the design account)

| Check | Run | Pressed (UTC) | Last triage ended | State |
|---|---|---|---|---|
| Part 0 and 1, Snowflake | 25 | 17:42:20 | +58 s | "Ready to present on Snowflake. Loaded today at 12:42 PM by Scott Thorn." |
| 2 Databricks | 26 | 18:04:45 | +66 s | "Ready to present on Databricks. Loaded today at 1:04 PM by Scott Thorn." |
| 4 Both | 27 | 18:09:13 | +68 s | "Ready to present on Snowflake and Databricks. Loaded today at 1:09 PM by Scott Thorn." |
| 5 Snowflake, last | 28 | 18:13:02 | Ready read at 18:14:20 | "Ready to present on Snowflake. Loaded today at 1:13 PM by Scott Thorn." |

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
  - **Failed: "the new node ran".** Node 10 ran on all three cases.
- **Check 3, the specimens: not run** (above).
- **Check 4, both.**
  - Every screen's Snowflake and Databricks marks add up to its check 1 count: 99 and 45, 144 in all.
  - The Databricks marks are all on prediction places, the Snowflake marks all on trade, counterparty and history places. The agent card's grounding line keeps the Snowflake mark; it names both platforms.
  - The Ask panels are the Snowflake ones.
  - **Failed: "the new node ran"**, as in check 2.
- **Check 5, the end state.**
  - NY is left prepared on Snowflake.
  - Databricks holds no demo trade and no demo prediction; Snowflake holds 15 of each.
  - No `zz` interface, process model or rule is left in the application. No specimen case was created.

## Not verified, and why

- **The chat itself.** A test render stops at 5 seconds and cannot send a message. Whether Genie answers and what it says, whether the welcome line's line breaks show, and what `isChatAgent: false` means are browser checks.
- **Personas.** No sail, by the prompt. Whether `alex.analyst` sees the Databricks logo and can use the chat agent (whose security the Dev MCP cannot read) is a browser check.
- **Geometry.** The logo's size and line position beside each label; the chat's height.
- **The Databricks agent.** Never ran (check 3).
- **Whether Managed MCP Servers is on in the workspace.** The first chat answer shows it.

## Browser checklist (Scott)

1. Demo Admin: press "Prepare the demo using Databricks" and wait for "Ready to present on Databricks."
2. Open the hero (SAP GY / Diamond Trust). Its Ask card has:
   - an orange-red bar;
   - the Databricks logo beside "ASK ABOUT THIS CASE";
   - "Answers computed in Databricks over all 50,000 trades — nothing copied, nothing synced.";
   - a chat titled "Ask Genie", whose welcome reads "Ask your own question, or try one of these:" with the three questions on three lines;
   - under it, the logo and "Answered by Genie in Databricks over the live book — nothing copied, nothing synced.";
   - no question buttons and no "20–40 seconds" line.
3. Ask "How does this trade's 18.7M EUR notional compare with typical Equity trades?". Pass: two to four plain sentences comparing with EUR Equity trades only.
4. Supervisor page: the same card in Genie form. Ask "What is the overall settlement fail rate?". Pass: 12.83 percent, 6,416 of 50,000. A denominator of 50,015 means the open demo trades were counted.
5. If the chat does not answer, or behaves like a process agent, say so: the render reported `isChatAgent: false`, and that is the first thing to look at.
6. Geometry: the Databricks logo is icon-sized and sits on the line as the Snowflake logo does (KPI cards, grid legends, the rail's Risk profile, the case's cards); the chat's height leaves the welcome and an answer readable.
7. As `alex.analyst`, in Databricks mode: the logo shows on the watchlist and a case (no broken image, no page error), and the Ask chat answers.
8. Prepare using Snowflake, then using both: the Ask cards are the Snowflake ones (blue bar, question buttons, the 20–40 seconds line).

## Deviations from the prompt

- **The connected system is named `SO Databricks MCP`** on NY, not `SO Databricks Genie MCP`. `SO Users` already held Viewer on it.
- **The agent is referenced by UUID and name** (`'agent!{be5142b0-…}SO_AskAgentDatabricks'`); by name alone the validator could not resolve it.
- **`SO_kpiCard`'s tooltip gets a Databricks note**, as it has a Snowflake one, so a marked card keeps its explanation.
- **The case screen's Databricks grounding line gained a leading space**, so it does not touch the new mark.
- **`SO_askPanel` got a Default test case**; it had none.
- **`SO_supervisorCommand` version 16 changes a line the prompt did not name.** After the Ask change (version 15) the page failed to render: "The sort field must be a consistent type. Found two different types: 198 and 2, for sort expression waitHrs." The empty-value branch of the escalation rows' wait-hours key (a decimal literal) came out as a different type from the computed rows, only on a process-written case with no modified date, and only once the Ask call changed. A copy of version 13 rendered clean on the same data. The fix gives the key one type on every row. Version 16 renders in all three modes.
- **Part 2 and check 3 are not done.** The v1 agent node type is not in the palette and the prompt forbade v2.

## Rulings needed

- **If Designer offers only the new "Execute AI Agent" (v2) node** when you copy node 10: use it or not. On v2 the outputs are picked in Designer, and a later Dev MCP write to that node loses them, so a session could add the gateway around it but never edit the node itself.

## Promotion candidates

Promotion candidates: 3 new, staged in `BUILD_LOG.md`; none promoted.
- The v1 "Execute AI Agent" node cannot be created over the Dev MCP; existing v1 nodes keep running.
- Under `testInterface`, a decimal literal in one branch of an `if` can take a different type from the computed branch, and a `todatasubset` sort on it then fails; the cure is one conversion around the whole key.
- `a!agentChatField` renders `isChatAgent: false` for an agent the validator accepted as a chat agent.

## TODO changes

TODO changes: closed "Build the two Databricks agents in Agent Studio" (both exist, read by `listAgents`) and "Create the Genie MCP connected system in Designer" (it exists as `SO Databricks MCP`); marked "Run `prompts/012`" done in part; added "Add the Databricks agent node to `SO_triageCase` in Designer" and "Browser checks of `prompts/012`".

## BUILD_PLAN changes

- "Databricks AI" stays unticked. Its text now says what session 5 built and checked, what is left (the Designer copy of node 10, then the gateway and the specimens, and the browser checks), and what is next.

## Credits and time

The session ran in Claude Code, so `credits.py` was skipped and Kiro's records hold no credits or elapsed time for it. The Prepares ran between 17:42 and 18:14 UTC.

