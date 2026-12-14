# Phase 12, session 6: the Databricks triage agent calls Genie on every run, and the Snowflake agent node moves to the current node type

Session 5 (`prompts/012`) gave `SO_triageCase` two agents: `SO_TriageAgent` in SNOWFLAKE mode, and `SO_TriageAgentDatabricks` in DATABRICKS and BOTH mode. Two things were left wrong, and Scott ruled on both on 2026-12-14: "we need to fix the agent because it should absolutely call genie. and fix the snowflake agent node".

- **The Databricks agent did not call Genie.** Genie is Databricks' tool for answering plain-English questions about tables by writing and running SQL. The agent has it as a lookup tool, and its instructions made the lookup optional. Three of its own run summaries said it did not call it.
- **The Snowflake agent's node is a retired node type.** Node 10 of `SO_triageCase`, "Execute SO_TriageAgent", is of type `internal3.execute_ai_agent`. The site's palette no longer holds that type, so Designer draws the node as a broken image, and the Dev MCP cannot create one. Node 16, the Databricks agent's node, is the current type, `internal3.execute_ai_agent_v2`.

This session proves the first fix and builds the second.

## What Scott did before this session (2026-12-14)

Confirm what can be read. If something is missing, do the parts that do not need it and say which is missing.

- **The agent's instructions.** In Agent Studio he changed `SO_TriageAgentDatabricks` to version 2 of its instructions: three passages, in `agent/instructions-databricks.md`. The Dev MCP cannot read an agent, so the sheet is the record. What version 2 asks of the agent:
  - Every run calls the Genie tool exactly once, then `propose_remediation` exactly once.
  - The Genie question is "How many settlement fails has <counterparty name> had in total, and how many for each fail reason?", with the name from the case context's COUNTERPARTY line.
  - The assessment holds one sentence that begins "Genie:". It gives the counterparty's total settlement fails, the count for the case's fail reason, and whether that reason is the counterparty's most common one, as counts.
  - That sentence never changes the score.
  - If Genie fails, the sentence is "Genie: lookup unavailable." and the score is not changed.
- **The Genie space.** He added an example query for that question, so Genie answers it the same way each time.
- **`SO_TriageAgent` is not changed.** It stays on version 7 of its instructions.

## Part 0: Before changing anything

1. Run Prepare using Snowflake, through `testProcessModel` as the design account, as `prompts/012` did. It also re-dates the standing cases.
2. Read `SO_triageCase` back and keep the readback: its published version (56.0 is expected), and nodes 8, 10, 11, 14, 15 and 16 in full. Node 16's readback is the reference for Part 2.
3. Read `cons!SO_USE_DATABRICKS_AGENT`. It should be true.

## Part 1: Does the Databricks agent call Genie on every run?

No object changes in this part.

**Why the figures prove the call.** The counts in the "Genie:" sentence are in no input the agent has. The case context carries the counterparty's stored fail rate and no count of fails. So a sentence whose counts equal the settlement history can only have come from the tool.

1. **Reference counts, read before any agent run.** For each counterparty in step 2's list, read through `SO Databricks Settlement History` as the design account: its total failed settlements (status `FAILED`), and the count for each fail reason. Use the record type's own path to the counterparty. Keep the figures.
2. **The counterparties:** the three demo stories' (hero, escalation, straight-through), and the two specimens' (clean `TRD016924`, concerning `TRD044567`). Read each name from its trade; do not take it from this prompt.
3. **Prepare using Databricks.** Time it from the press to "Ready to present on Databricks.", and read each of the three triage runs' time from the process history. Report both beside 2026-12-14's (63 to 67 seconds from press to Ready).
4. **Read the three demo cases' assessments** (each case's newest comment with no author), word for word.
5. **Run the specimens in DATABRICKS mode**, as `agent/eval.md` records the 2026-12-14 runs: clean twice, concerning once, under session `ZZ-P013`, one after another. Leave a minute between the Prepare and the first specimen, and between specimens. Genie answers a limited number of questions a minute for the whole workspace (Databricks' own integration notes say five), and three triage runs ask at once on every Prepare.
6. **Prepare using both**, a minute or more after the last specimen, and read its three assessments.

**Pass conditions, stated before the run:**

- Each of the nine assessments (three from step 4, three from step 5, three from step 6) has exactly one sentence that begins "Genie:".
- In each, the total and the count for the case's fail reason equal the reference counts for that case's counterparty, and what it says about the most common reason is true by the reference counts.
- "Genie: lookup unavailable." is a failed call. Report how many of the nine carry it. A specimen that carries it is run once more before anything is concluded (core §3). A demo case that carries it is reported, not re-run.
- If a count differs from the reference, check the other path first (history to trade to counterparty) and report both figures before calling it a failure. Genie joins that way.
- The lanes are as they were: clean resolved straight through both times; concerning escalated, with the confirmation lag against the hours remaining stated number against number; hero held for analyst review with a score below 80; the escalation story escalated and the straight-through story resolved, in both Prepares.
- No assessment holds a fail-reason code with an underscore. Every case stores the remediation the rule returns for its trade.
- Report each score beside 2026-12-14's: specimens 0.90 and 0.90, 0.30; stories 0.60, 0.25, 0.90 (run 30).

If the agent fails a condition, change nothing. Report the runs and the assessments word for word. The instructions are Scott's to change in Agent Studio. Part 2 does not depend on Part 1: go on to it either way.

## Part 2: Move the Snowflake agent to the current node type

The new node is built the way node 16 was on 2026-12-14: the session places an empty node, Scott fills it out in Designer, and only then does any case reach it. Read `.work/pm_SO_triageCase.md` and the 2026-12-14 build log entries first; they hold how node 16 was created and what Scott's Designer step produced.

**The rule that shapes every step:** a Dev MCP write to a v2 agent node deletes the agent input and outputs that the Designer pick created. So node 16 is never written, and the new node is never written after Scott has filled it. Its position, name and outgoing flow are final when it is created.

### Round 1: place the empty node

1. Move node 10 up out of its grid slot, to (610, 80). Node 10 is the old type and takes Dev MCP writes.
2. Create node 17, "Execute SO_TriageAgent", in node 10's old slot, (610, 190):
   - type `internal3.execute_ai_agent_v2`, bound to `SO_TriageAgent` (`126a096b-787c-400c-ba21-6498d3ba0a0e`), created as node 16 was;
   - `RunSummary` to `pv!runSummary` and `RunId` to `pv!runId`, as node 16;
   - one flow out, to node 14, "Case still exists?";
   - run as the initiator, if the create call takes it. If it does not, put it on Scott's list in step 5.
3. Give gateway 15, "Which platform's agent?", a third way out, so that node 17 is connected and no case can reach it yet. In order:
   - `=and(cons!SO_USE_DATABRICKS_AGENT, rule!SO_dataMode() <> "SNOWFLAKE")` to node 16, as now;
   - `=false()` to node 17, labelled "Snowflake agent (new node)";
   - default to node 10, as now.
4. Read back nodes 10, 15, 16 and 17. Node 16's agent input and five outputs must read as they did in Part 0.
5. **Stop and ask Scott to fill out node 17 in Designer.** Give him the exact settings, taken from node 16's readback and not from memory:
   - the agent input `caseContext` set to `pv!caseContext`;
   - the five agent outputs saved to `pv!assessment`, `pv!remediation`, `pv!urgency`, `pv!confidence` and `pv!escalate`;
   - run as the initiator, if step 2 could not set it;
   - save and publish.
   Say that he should change nothing else in the model. Wait for his word.

### Round 2: after Scott says node 17 is filled out

6. Read node 17 back. It needs the agent input, all five outputs, and run as the initiator. If one is missing, say exactly which and stop.
7. Send Snowflake cases to node 17 with one write, to gateway 15 only. In order: the Databricks condition to node 16; `=false()` to node 10; default to node 17, labelled "Snowflake agent". Then read nodes 16 and 17 back: both must be as they were.
8. **Check node 17 in SNOWFLAKE mode.** Pass conditions, stated before the run:
   - Prepare using Snowflake reads "Ready to present on Snowflake.";
   - each of its three triage runs went through node 17 and not node 10, read from the process history;
   - the three stories land in their lanes, with their scores beside 2026-12-14's Snowflake runs (0.60, 0.30, 0.90 on run 29);
   - the specimens in SNOWFLAKE mode, clean twice and concerning once, meet version 7's conditions in `agent/eval.md` (0.87 and 0.87 straight through; 0.42 escalated, with the arithmetic);
   - no assessment has a "Genie:" sentence, because this is `SO_TriageAgent` on version 7.
9. **If step 8 passes, remove node 10.** This cannot be undone: the site can no longer create a node of its type.
   - First write gateway 15 down to two ways out: the Databricks condition to node 16, default to node 17.
   - Then remove node 10 with the Dev MCP's own tool for removing a node. Before the call, say in the reply that node 10 of `SO_triageCase` is being removed and why.
   - If there is no such tool, or the call is refused, stop there and say so. Scott removes it in Designer.
   - Read the model back: no node 10; nodes 16 and 17 with their agent inputs and outputs intact; every other node as in Part 0.
10. **If step 8 fails,** put gateway 15 back to step 3's order, so Snowflake cases go to node 10 again. Leave node 17 in place and node 10 where it is. Report the runs word for word.
11. **After every write in this part, read nodes 16 and 17 back.** If either has lost its agent input or outputs, stop and say which write did it. Then keep cases away from the damaged node: set `SO_USE_DATABRICKS_AGENT` false for node 16; send the default back to node 10 for node 17, if node 10 still exists. Scott refills the node in Designer.
12. Do not change node 11. It already reads either form of answer. `pv!agentOutputs` stays declared.

### Final state

13. One Prepare in each mode after the last write, a minute apart: Databricks, then both, then Snowflake last. For each: the Ready line, which agent node each triage run went through, the three lanes, and for Databricks and both, the "Genie:" sentences.
14. NY ends "Ready to present on Snowflake." No Databricks row holds a demo trade. No `zz` object and no specimen case is left.

## Rules for this session

- Change only `SO_triageCase`: node 10's position, node 17 (create only), gateway 15, and node 10's removal. Record the published version before and after each write.
- Never write node 16. Never write node 17 after Scott has filled it out.
- Do not create or change an agent. If a run shows an agent's input or output name does not match its sheet, stop that part and say which name.
- Before the first write to the process model, read the supplemental skill's process-model and agent reference files and the pack's file for process models, and list them on the build log entry's `Read:` line.
- The repo is public. Never print or record a secret, a client ID, a server hostname, a connected system's Server URL or the Genie space's id. A Databricks error quoted into the repo has the principal's name replaced by `<service principal>`.
- Reach Databricks only through Appian. Do not use a CLI, an SDK, REST or a Databricks plugin, even if a tool for one is present.
- No sail. Every check runs through the Dev MCP as the design account, and says so.
- Whether a run called a tool cannot be read from a process run, and a run summary is not evidence. The only evidence this session offers for a Genie call is the figures in the "Genie:" sentence against the reference counts.
- If a call is refused or a capability is missing, stop that part and report the call and the error word for word. Do not work around it.
- Scott's yes, given here: delete the `zz` design objects and the specimen cases this session creates; and remove node 10 of `SO_triageCase`, only after step 8 has passed. Nothing else.

## Verification

No sail in this session, so each persona's part is Scott's, in the browser checklist below. What each should see after the build:

- **`alex.analyst`, in DATABRICKS mode:** on the hero case, the agent card's assessment holds one sentence beginning "Genie:" with the counterparty's fail counts. The score, the lane and every other part of the case are as before. In SNOWFLAKE mode the assessment has no such sentence.
- **`sam.supervisor`, in DATABRICKS mode:** the escalated case's assessment holds the "Genie:" sentence. The Supervisor page is as before.
- **The presenter:** each of the three Prepare buttons ends on its Ready line. In Designer, `SO_triageCase` shows no broken-image node, and both agent nodes are the same shape.

## Operator's browser checklist (Scott)

1. **Designer.** Open `SO_triageCase`. No node is drawn as a broken image. "Which platform's agent?" has two ways out, to the two agent nodes, and both flow into "Case still exists?".
2. **Prepare using Databricks.** Open the hero as `alex.analyst`. The agent card's assessment holds a sentence beginning "Genie:" with a total and a count for insufficient securities. "Held for review", score about 60.
3. **Ask the same thing yourself.** In the hero's Ask chat, type "How many settlement fails has Diamond Trust had in total, and how many for each fail reason?" The counts match the sentence on the agent card.
4. **Agent Studio.** Open `SO_TriageAgentDatabricks`, Monitor, and one run from step 2's Prepare. It shows one Genie call and one `propose_remediation` call.
5. **Prepare using Snowflake.** The hero's assessment has no "Genie:" sentence. "Held for review", score about 60. Finish here.

## Close-out

Core §10. Put the answers first, right under the header, one plain sentence each:

- Did every Databricks-agent run call Genie, and how do you know?
- How long does a Databricks Prepare take now, beside 2026-12-14's?
- Is node 10 gone, and does SNOWFLAKE mode triage through node 17 with the same lanes?
- Did any write cost node 16 or node 17 its agent input or outputs?
- Was anything refused or left undone?

Also:

- In `agent/eval.md`, add the version 2 runs of `SO_TriageAgentDatabricks`, with each "Genie:" sentence beside its reference counts, and `SO_TriageAgent`'s runs through node 17.
- In `.work/pm_SO_triageCase.md` and `.kiro/steering/project.md`, record node 17, the gateway as it stands, node 10's removal, and that the Databricks agent calls Genie on every run. Replace what is no longer true; do not add history to `project.md`.
- In `agent/tools.md`, say that the Databricks agent's Genie call is required.
- In `BUILD_PLAN.md`, tick this session's line under Phase 12 if every check passed, or say what is left.
- In `TODO.md`, close "Node 10, the Snowflake agent node, is a node type the site no longer offers" if node 10 is gone, and update check 3 of "Four more checks for `prompts/012`" with what Part 1 found.
