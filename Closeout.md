# Closeout — 2026-12-14 — Phase 12 session 6: the Databricks triage agent calls Genie on every run; node 10 replaced by node 17 and removed

**Did every run call Genie?** Yes. In the Prepare using Databricks, all three triage runs wrote one "Genie:" sentence, and every count in each sentence equals that counterparty's failed settlements in `SO Databricks Settlement History`. The agent's context holds no fail counts, so the matching counts are the evidence of the call.

**Is node 10 gone?** Yes. Node 17 "Execute SO_TriageAgent", of node 16's type, answers Snowflake mode. Node 10 was removed in version 62.0. A Prepare using Snowflake on the final version, 63.0, ran node 17 for all three stories.

NY is left prepared on Snowflake: "Ready to present on Snowflake. Loaded today at 3:56 PM by Scott Thorn."

## Scope and identity

- Every read, write, Prepare and process-variable read ran through the Dev MCP as `scott.thorn@appian.com`, a member of `SO Supervisors` (full scope) and of `SO Demo Admins`, not of `SO Analysts` (read at session start).
- Databricks was reached only through Appian. The demo rows written to and deleted from Databricks went as the service principal of `SO Databricks Data Source`, started by processes the design account initiated.
- No sail and no persona, by the prompt. The runtime server was not used.
- Preflight: Dev MCP plugin 26.9.35, build `20261207-185142` on both halves, App Market up to date. The pins in `reference/toolchain.md` are older (logged as drift before). Every persona sail session on this machine is expired.
- The session ran in Claude Code. `credits.py` was not run, because it reads Kiro's session store; this session has no credits line.

## Part 1: the Genie call

**Run 35, Prepare using Databricks**, pressed at 20:48:11 UTC. It ended "Ready to present on Databricks. Loaded today at 3:48 PM by Scott Thorn." The last triage write was at 20:49:31: **about 80 seconds**, against 63 to 67 seconds for the Databricks Prepares before the Genie call.

| Case, lane, score | Counterparty | The "Genie:" sentence, word for word | Failed settlements in the history |
|---|---|---|---|
| Hero, TRD9DEMO01, Pending Analyst, 0.65 | Diamond Trust | "Genie: Diamond Trust has 228 settlement fails in total, 87 for insufficient securities, which is its most common reason." | 228 in total: insufficient securities 87, funding gap 67, operational error 37, counterparty default 37 |
| TRD9DEMO02, Escalated, 0.30 | Horizon Securities | "Genie: Horizon Securities has 227 settlement fails in total, 70 of them for funding gap, and funding gap is not its most common reason (insufficient securities, 80, is)." | 227: insufficient securities 80, funding gap 70, operational error 46, counterparty default 31 |
| TRD9DEMO03, Resolved - Straight Through, 0.90 | Rosewood Trust | "Genie: Rosewood Trust has 49 settlement fails in total, 13 of them for operational error, and operational error is not its most common reason (insufficient securities is, with 15)." | 49: insufficient securities 15, operational error 13, counterparty default 12, funding gap 9 |

- Each story landed in its scripted lane, which is what "Ready" means.
- Diamond Trust's counts also equal the Genie space's benchmark recorded in `databricks/genie-space-setup.md`.
- The read is `.work/gen/p13_genieCheck.sail`, run through `validateExpression`. It created no object.

## Part 2: node 10 replaced

What changed in `SO_triageCase` (each Dev MCP write publishes a version):

| Version | Time (UTC) | Change |
|---|---|---|
| 57.0 | 20:50:48 | Node 10 moved to the top of the canvas, so that node 17 could take its place. Not asked for. |
| 58.0 | 20:51:01 | Node 17 "Execute SO_TriageAgent" created: the v2 "Execute AI Agent" type, bound to `SO_TriageAgent`, `RunSummary` and `RunId` wired, run as the initiator, flowing to "Case still exists?", in node 10's old place. |
| 59.0 | 20:51:07 | The gateway "Which platform's agent?" given a flow to node 17 with the condition `false()`, so no case could reach it. Node 17 was without an incoming flow for 6 seconds; no Prepare ran then. |
| 60.0 | 20:53:24 | Scott filled node 17 out in Designer, as node 16. |
| 61.0 | 20:53:46 | The gateway only: its default goes to node 17; node 10 kept behind `false()` until removal. |
| 62.0 | 20:55:40 | Node 10 removed, on your yes in the prompt, after the check below passed. A read of node 10 then answered 403. |
| 63.0 | 20:56:01 | The gateway's leftover `false()` condition to node 10 removed. The gateway now has one condition (Databricks and Both mode, while `SO_USE_DATABRICKS_AGENT` is true, to node 16) and its default to node 17. |

- **Nodes 16 and 17 were read back after every write** (node 17 from its fill onwards). Their agent input, five outputs, `RunSummary`, `RunId`, run-as and flow did not change.
- The object validator passes 63.0 with no errors. The two lint findings (cleanup action, no terminating end event) were there before.
- No agent and no other node was changed. Node 11 was read, not written.

**Run 36, Prepare using Snowflake, on 61.0** (pressed 20:53:55 UTC): "Ready to present on Snowflake. Loaded today at 3:54 PM by Scott Thorn." All three triage runs left `pv!agentOutputs` empty and wrote an agent run id and a full assessment, so node 17 answered: node 10 would have filled the map, and node 16 cannot be reached in Snowflake mode. Hero 0.62, held for review; escalation 0.25, window breached; straight-through 0.90. No "Genie:" sentence in any of them.

**Run 37, Prepare using Snowflake, on 63.0, after the removal** (pressed 20:56:37 UTC): "Ready to present on Snowflake. Loaded today at 3:56 PM by Scott Thorn.", about 56 seconds to the last triage write. Each of the three runs went through "Which platform's agent?", then "Execute SO_TriageAgent", then "Case still exists?" (read from its event list); on 63.0 node 17 is the only node of that name. Scores 0.62, 0.30 and 0.90, each in its lane, no error flag, no "Genie:" sentence.

**End state:** NY prepared on Snowflake (run 37). Snowflake holds the 15 demo trades and 15 predictions; Databricks holds none.

No `zz` object was created, so nothing was deleted except node 10.

## Not verified

- **Anything as a persona or in a browser.** No sail, by the prompt. Your five checks are below.
- **The Genie call itself, as a tool call.** It is read from the counts only. Agent Studio's monitor would show the call (check 4).
- **That Designer no longer draws a broken image** (check 1).
- **A presenter's Prepare running node 17.** Every Prepare here was pressed by the design account.
- **Whether 62.0 validated.** The object validator ran on 63.0, after the leftover condition was removed.
- **The three specimens in Snowflake mode on node 17.** The prompt asked for a Prepare, and two Prepares ran node 17 with each story in its lane.

## Browser checklist (Scott)

1. Designer: open `SO_triageCase` (version 63.0 or later). No node is drawn as a broken image. "Execute SO_TriageAgent" sits above "Execute SO_TriageAgentDatabricks", both after "Which platform's agent?".
2. Demo Admin: press "Prepare the demo using Databricks" and wait for "Ready to present on Databricks." As `alex.analyst`, open the hero (SAP GY / Diamond Trust). The agent card shows a "Genie:" sentence with 228 and 87 (the wording varies run to run; the numbers should not), and the case still reads "Held for review".
3. Same mode, as `sam.supervisor`: open the escalated case (BATS LN / Horizon Securities). Its assessment has a "Genie:" sentence with 227 and 70.
4. Agent Studio, `SO_TriageAgentDatabricks`, Monitor: one of those runs shows a Genie tool call before `propose_remediation`.
5. Press "Prepare the demo using Snowflake". The hero's assessment has no "Genie:" sentence. Leave NY prepared on Snowflake.

## Findings

- **`deleteProcessModelNode` left the gateway's decision condition pointing at the deleted node.** It removed the gateway's connection to node 10 but kept the `false()` condition targeting it; the next write removed it. The tool's own description says it cleans up all connections. One observation, staged.
- **Seven Dev MCP writes left both Designer-filled agent nodes whole:** updates to other nodes, a node create and a node delete. This fires the trigger of the candidate staged earlier today.
- Scores on node 17 (Snowflake agent): hero 0.62 twice, against 0.60 and 0.65 on node 10 earlier today. Within the spread the agent showed today on the same node.

## Promotion candidates

Promotion candidates: 1 new, staged; 1 earlier trigger fired (it passes all five gates and is listed for promotion in the workspace copy); none promoted here. The skill's source of truth is the Kiro workspace.

- **Listed for promotion** into the workspace copy's `references/ai-agents.md`: a Dev MCP write to another node of a process model leaves a Designer-picked v2 agent node's agent inputs and outputs in place (measured on 26.9.35). It narrows the scope of `agents/node-outputs-unreachable-over-mcp`.
- **New, staged at gate 1:** `deleteProcessModelNode` and a gateway's leftover decision condition (above). Trigger: the next node delete that a gateway routes to by condition.

## Files changed

- `BUILD_LOG.md`: the session's entry (2026-12-14, the fifth entry), and the fired-trigger marker on the candidate staged in the third entry.
- `TODO.md`: see the TODO changes line.
- `BUILD_PLAN.md`: the `prompts/013` item ticked.
- `.kiro/steering/project.md`: the agent-node paragraph now describes nodes 16 and 17, the Genie call is recorded as applied and checked, and node 10's replacement as done.
- `.work/pm_SO_triageCase.md`: the gateway, node 17 in node 10's row, node 11's reading, and a note for the day.
- `.work/gen/p13_genieCheck.sail`: new, the Part 1 reader.

## TODO changes

Closed "Make the three edits to `SO_TriageAgentDatabricks`'s instructions" (applied by you before the session; every run wrote the "Genie:" sentence), "Run `prompts/013`" and "Node 10, the Snowflake agent node, is a node type the site no longer offers". Added "Browser checks of `prompts/013`" and "Retire `pv!agentOutputs` and node 11's map branch" (nothing fills that map now; the prompt ruled out changing node 11).

## BUILD_PLAN.md changes

Ticked: "The Databricks triage agent calls Genie on every run, and the Snowflake agent node moves to the current node type (`prompts/013`)".
