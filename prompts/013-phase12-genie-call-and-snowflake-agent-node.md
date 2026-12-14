# Phase 12, session 6: the Databricks agent calls Genie; the Snowflake agent node is replaced

Scott, 2026-12-14: "we need to fix the agent because it should absolutely call genie. and fix the snowflake agent node". Two small jobs on `SO_triageCase`. `project.md` holds the rules for its agent nodes; follow them.

Before this session Scott changed `SO_TriageAgentDatabricks`'s instructions in Agent Studio to version 2 (`agent/instructions-databricks.md`). The agent now calls Genie once per run and writes one sentence beginning "Genie:" into its assessment, with the counterparty's total settlement fails and the count for the case's fail reason.

## Part 1: Check the Genie call

1. Prepare using Databricks. It must end "Ready to present on Databricks.", which means the three cases landed in their lanes. Report how long it took beside 2026-12-14's 63 to 67 seconds.
2. Read the three cases' assessments. Each should hold one "Genie:" sentence.
3. Compare each sentence's counts with the same counterparty's failed settlements, read through `SO Databricks Settlement History`. The agent is given no fail counts, so matching counts prove the call. Report each sentence beside its counts.
4. If a sentence is missing, wrong, or says "lookup unavailable", change nothing and report the assessment word for word. Go on to Part 2 either way.

## Part 2: Replace node 10

Node 10, "Execute SO_TriageAgent", is a node type the site no longer offers, so Designer draws it as a broken image. Replace it with a node of node 16's type.

1. Create node 17, "Execute SO_TriageAgent", the way node 16 was created: same type, bound to `SO_TriageAgent`, flowing to "Case still exists?", in its final position. No case may reach it yet.
2. Stop. Ask Scott to fill it out in Designer as he did node 16, and list node 16's settings for him from a readback.
3. When he says it is done, read node 17 back. Then send SNOWFLAKE cases to it by writing the gateway only.
4. Prepare using Snowflake. It must end "Ready to present on Snowflake.", with the three triage runs going through node 17.
5. If so, remove node 10. This cannot be undone. If not, send cases back to node 10 and report.

Never write node 16, and never write node 17 once Scott has filled it: a Dev MCP write deletes what his Designer step created. Read both back after every write to the model. If either has lost its settings, stop and say which write did it.

## Rules

- Change only `SO_triageCase`. Do not change an agent or node 11.
- Scott's yes, given here: remove node 10 after step 4 passes, and delete any `zz` object this session creates. Nothing else.
- End with NY prepared on Snowflake.

## Verification

No sail, so these are Scott's browser checks:

1. Designer: `SO_triageCase` has no broken-image node.
2. As `alex.analyst`, after Prepare using Databricks: the hero's agent card shows the "Genie:" sentence, and the case is still "Held for review".
3. As `sam.supervisor`, same mode: the escalated case's assessment shows the "Genie:" sentence.
4. Agent Studio, `SO_TriageAgentDatabricks`, Monitor: one run shows a Genie call.
5. Prepare using Snowflake: the hero's assessment has no "Genie:" sentence.

Close out as core §10 says. Say first whether every run called Genie and whether node 10 is gone.
