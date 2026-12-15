/* SO_triageAgentMode: which platform's triage agent runs a case.
   SNOWFLAKE  -> SO_TriageAgent (Cortex agent), SO_triageCase node 17
   DATABRICKS -> SO_TriageAgentDatabricks (Genie), node 16
   BOTH       -> SO_TriageAgentBoth (Cortex agent for the history, Genie for the drivers), node 18
   It is the data mode (rule!SO_dataMode), except that while SO_USE_DATABRICKS_AGENT is
   false every mode runs the Snowflake agent, so it returns SNOWFLAKE.
   SO_triageCase evaluates it ONCE, at node 9, into pv!triageDataMode. Gateway 15 routes on
   that variable and the lane writes (20, 30, 40) store it on the case as triageDataMode, so
   the agent that ran and the panes the case screen draws can never disagree. */
if(
  a!defaultValue(cons!SO_USE_DATABRICKS_AGENT, false),
  rule!SO_dataMode(),
  "SNOWFLAKE"
)
