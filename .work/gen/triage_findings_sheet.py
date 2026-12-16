"""Writes agent/triage-findings.md: the three triage agents' instructions for the agent card's triage half.

  python3 triage_findings_sheet.py <repo root>

Each agent's text is built from the deployed text in the repo (agent/instructions.md version 7,
agent/instructions-databricks.md version 2) by exact replacements, so nothing else in it can drift.
"""
import sys, re

Q_A = '"How many settlement fails has <counterparty name> had in total, and how many for each fail reason?"'
Q_B = '"What are the top risk factors on the prediction for trade <trade id>?"'
POLL = ("If the Genie tool replies that the query is still processing, call the poll tool it names, with the "
        "conversation id and message id it returned, and repeat until the answer is complete. That is part of the same question.")

def hist(label):
    return ('write the historyFinding output as two sentences in exactly this shape: "<total> settlement fails. '
            '<count> for <this case\'s fail reason in plain words>." When that reason has the highest count of the four, '
            'end the second sentence with ", <counterparty name>\'s most common reason." in place of the full stop. '
            'Give counts, not percentages, exactly as the tool returned them. Also put one sentence in your assessment '
            f'that begins "{label}:" and gives the counterparty\'s total settlement fails, the count for this case\'s '
            'fail reason, and whether that reason is the counterparty\'s most common one.')

DRIVERS_SHAPE = ('in exactly this shape: "<First factor> is the top driver. <Next different factor> is second. '
                 'Scored <risk tier> at <fail probability as a whole percent>." For example: "Month-end pressure is the '
                 'top driver. Slow confirmation is second. Scored High at 61%." The first factor is the first one listed. '
                 'Name each factor once: a prediction can list the same factor twice, which is how the model stores it and '
                 'not an error, so never mention the repeat. If there is no second different factor, leave the second '
                 'sentence out. Write the factors in plain words, lower case except at the start of a sentence, and write '
                 'Large Notional as "trade size". The risk tier and the fail probability come from the PREDICTION line; a '
                 'fail probability of 0.83 is 83%.')

EVIDENCE = ("The two findings are evidence for the analyst and never change confidence: step 3 alone decides the score.")

STEP4 = {
"snowflake": f'''4. Ask settlement_risk_agent, Snowflake's own agent, two questions. Ask both in this step, each once. Copy the counterparty's name from the COUNTERPARTY line and the trade id from the TRADE line. It answers in sentences: take only the counts and the factor names from its answer, and none of its remarks.

   Question A: {Q_A}

   Question B: {Q_B}

   From the answer to A, {hist("Cortex")}

   From the answer to B, write the driversFinding output {DRIVERS_SHAPE}

   {EVIDENCE} If a question returns an error or no data, write exactly "unavailable" as that finding, change nothing else, and go on to step 5. If it was question A, the assessment sentence is "Cortex: lookup unavailable."''',

"databricks": f'''4. Ask the Genie tool one question, once, with the counterparty's name copied from the COUNTERPARTY line: {Q_A} {POLL}

   From the answer, {hist("Genie")}

   Write the driversFinding output from the risk factors on the PREDICTION line, with no tool call, {DRIVERS_SHAPE} If the PREDICTION line has no risk factors, write exactly "unavailable" as driversFinding.

   {EVIDENCE} If the Genie tool returns an error or no data, write exactly "unavailable" as historyFinding and "Genie: lookup unavailable." as the assessment sentence, change nothing else, and go on to step 5.''',

"both": f'''4. Ask two questions. Ask both in this step, each once: question A of settlement_risk_agent, Snowflake's own agent, and question B of the Genie tool. Copy the counterparty's name from the COUNTERPARTY line and the trade id from the TRADE line. Each answers in sentences: take only the counts and the factor names from its answer, and none of its remarks.

   Question A, to settlement_risk_agent: {Q_A}

   Question B, to the Genie tool: {Q_B} {POLL}

   From the answer to A, {hist("Cortex")}

   From the answer to B, write the driversFinding output {DRIVERS_SHAPE}

   {EVIDENCE} If a question returns an error or no data, write exactly "unavailable" as that finding, change nothing else, and go on to step 5. If it was question A, the assessment sentence is "Cortex: lookup unavailable."''',
}

DISCIPLINE = {
"snowflake": "Every run asks settlement_risk_agent two questions (step 4), each once, and then calls propose_remediation once (step 5). Never ask a third question and never call propose_remediation a second time. Never call one tool to verify, corroborate, or restate another's answer. The Snowflake agent's numbers are final.",
"databricks": "Every run asks Genie one question (step 4) and then calls propose_remediation once (step 5). Never ask Genie a second question and never call propose_remediation a second time. Fetching a slow Genie answer with the poll tool, as step 4 says, is part of the same question. Never call one tool to verify, corroborate, or restate the other's answer. The Genie tool's numbers are final.",
"both": "Every run asks two questions (step 4), each once: question A of settlement_risk_agent and question B of the Genie tool. Then it calls propose_remediation once (step 5). Never ask a third question and never call propose_remediation a second time. Fetching a slow Genie answer with the poll tool, as step 4 says, is part of the same question. Never ask one tool to verify, corroborate, or restate another's answer. Each tool's numbers are final.",
}

STEP6 = ('6. Return the outputs specified. For scoreReason, write one sentence that names the concerning facts from step 3 '
         'that lowered your confidence, in plain words and with no numbers, such as "A tight window and a trade that is not '
         'matched." If no fact lowered it, write "Nothing in the case facts counted against this fix."')

FAILED_Q = "A question in step 4 that fails is handled as step 4 says and never changes confidence."

def swap(text, old, new):
    assert text.count(old) == 1, (text.count(old), old[:80])
    return text.replace(old, new)

def step4_of(text):
    m = re.search(r"^4\. .*?(?=^5\. )", text, re.S | re.M)
    assert m, "step 4 not found"
    return m.group(0)

def main(root):
    sf_file = open(f"{root}/agent/instructions.md", encoding="utf-8").read()
    v7 = sf_file.split("## Instructions (verbatim)\n", 1)[1].split("\n---\n", 1)[0].strip() + "\n"
    db_file = open(f"{root}/agent/instructions-databricks.md", encoding="utf-8").read()
    start = db_file.index("You are a settlement operations triage agent.")
    v2 = db_file[start:db_file.index("## The three changed passages (version 2)")].strip() + "\n"
    for t in (v7, v2):
        assert t.startswith("You are a settlement operations triage agent.") and "### Run summary" in t and "```" not in t

    # SO_TriageAgent: version 7 -> 8
    sf = swap(v7, "One tool call is normally sufficient. NEVER invoke a second tool to verify, corroborate, or restate another tool's answer. The analyst tool's number is final. Call snowflake_analyst at most once, and only when counterparty- or market-level context beyond the caseContext materially changes the remediation choice — not for facts already in the case context.", DISCIPLINE["snowflake"])
    sf = swap(sf, "4. Optionally call snowflake_analyst once, subject to the tool discipline above.", STEP4["snowflake"])
    sf = swap(sf, "6. Return the outputs specified.", STEP6)
    sf = swap(sf, "If a tool returns an error or no data, say so plainly in the assessment and set confidence to 0.0.",
              "If propose_remediation returns an error or no data, say so plainly in the assessment and set confidence to 0.0. " + FAILED_Q)

    # SO_TriageAgentDatabricks: version 2 -> 3
    old_disc = "Every run makes exactly two tool calls, in this order: the Genie tool once (step 4), then propose_remediation once (step 5). Never call either tool a second time. Never call one tool to verify, corroborate, or restate the other's answer. The Genie tool's numbers are final."
    db = swap(v2, old_disc, DISCIPLINE["databricks"])
    db = swap(db, step4_of(db).rstrip("\n"), STEP4["databricks"])
    db = swap(db, "6. Return the outputs specified.", STEP6)

    # SO_TriageAgentBoth: new, from version 2
    bo = swap(v2, old_disc, DISCIPLINE["both"])
    bo = swap(bo, step4_of(bo).rstrip("\n"), STEP4["both"])
    bo = swap(bo, "6. Return the outputs specified.", STEP6)
    bo = swap(bo, "A Genie error or empty result is handled as step 4 says and never changes confidence.", FAILED_Q)

    for name, t in (("sf", sf), ("db", db), ("bo", bo)):
        assert t.count("\n5. Call propose_remediation with three inputs") == 1 and t.count("\n4. ") == 1 and t.count("scoreReason") == 1, name
    assert "Genie" not in sf and "settlement_risk_agent" in sf and "Genie" in bo and "settlement_risk_agent" in bo
    assert all("snowflake_analyst" not in t for t in (sf, db, bo)) and "settlement_risk_agent" not in db

    outputs = '''| Name | Type | Description |
|---|---|---|
| `scoreReason` | Text | One sentence naming the facts that lowered confidence, or saying that none did. No numbers. |
| `historyFinding` | Text | The counterparty's settlement-fail history, in the two-sentence shape step 4 gives, or the word unavailable. |
| `driversFinding` | Text | The prediction's risk drivers, in the shape step 4 gives, or the word unavailable. |'''

    block = lambda t: "```text\n" + t.rstrip("\n") + "\n```"
    sheet = f'''# The triage agents hand back their reason and two findings: build sheet

For the agent card's triage half (`prompts/014`; `project.md`, Working style, "The agent card"). Written 2026-12-14 by the planning chat. **Applied by Scott on 2026-12-14, before `prompts/014` ran** (his words: "changes made"; the Dev MCP cannot read an agent, so this sheet is the record of the text). `agent/instructions.md` (version 7) and `agent/instructions-databricks.md` (version 2) hold the texts from before it. Superseded on 2026-12-16 by `agent/triage-seller-reply.md`, once that is applied. Generated by `.work/gen/triage_findings_sheet.py` from those two texts by exact replacement, so every other word is the deployed one.

## What changes

- **Three new outputs on every triage agent.** Names are case-sensitive; the process reads them by name.

{outputs}

- **What each agent asks at triage.**

| Agent | Mode | Counterparty history | Risk drivers |
|---|---|---|---|
| `SO_TriageAgent` | Snowflake | asks Snowflake's agent | asks Snowflake's agent |
| `SO_TriageAgentDatabricks` | Databricks | asks Genie, as today | reads the PREDICTION line, no call |
| `SO_TriageAgentBoth` (new) | both | asks Snowflake's agent | asks Genie |

- **On the Snowflake side the triage agent asks Snowflake's own agent,** the tool `settlement_risk_agent` of `SO Snowflake MCP`, and no longer the analyst tool beside it. Ruled by Scott on 2026-12-14: "isn't the whole fucking point of doing this is that appian's agent asked snowflake's agent?" An agent holds one Snowflake tool, never both: with both, the Phase 1 agent asked the analyst twice and then the risk agent to check an answer that was already right (`BUILD_LOG.md`). Snowflake's agent takes 20 to 40 seconds an answer and adds remarks of its own, so the instructions take only its figures.
- **Why the Databricks agent does not ask Genie twice.** Databricks' documentation gives Genie's API about five questions a minute for a whole workspace, best effort. Three cases triage at once, so two questions each would be six. `prompts/014` puts the risk factors on the PREDICTION line in Databricks mode, read live from the prediction record.
- **A finding never moves the score,** and a failed question never sinks a case: the finding reads "unavailable".
- **A slow Genie answer is fetched with the poll tool** (the version 3 draft in `agent/instructions-databricks.md`, folded in here).
- **A factor listed twice is named once.** On 2026-12-14 Snowflake's own agent called such a repeat "a data issue"; the hero lists Large Notional twice by `packet-spec.md`.

## 1. `SO_TriageAgent` (Snowflake mode): version 8

1. Tools: remove `trade_settlement_analyst` and add `settlement_risk_agent`, both from `SO Snowflake MCP`. The remediation rule stays.
2. Add the three outputs above.
3. Replace the whole instructions text with this:

{block(sf)}

## 2. `SO_TriageAgentDatabricks` (Databricks mode): version 3

1. Add the three outputs above.
2. Check that its tools include both of the Genie connected system's tools: the one beginning `query_space` and the one beginning `poll_response`. Add the second if it is missing.
3. Replace the whole instructions text with this:

{block(db)}

## 3. `SO_TriageAgentBoth` (both mode): new

1. Create it as a copy of `SO_TriageAgentDatabricks`: process agent, the same model and security, the input `caseContext`, the five outputs `assessment`, `remediation`, `urgency`, `confidence` and `escalate` with their descriptions, and the three new outputs above.
2. Tools, four of them. Give each the name and description it has on the agent it is copied from, because the instructions call the tools by those names.
   - **The remediation rule.** The expression rule `SO_remediationForReason`, added as a tool, as on the other two triage agents. The instructions call it `propose_remediation`. It returns the fix, its urgency and the straight-through code.
   - **From `SO Snowflake MCP`: `settlement_risk_agent` only.** It is Snowflake's own agent. Leave `trade_settlement_analyst` off: an agent holds one Snowflake tool.
   - **From `SO Databricks MCP`: both Genie tools,** the one beginning `query_space` and the one beginning `poll_response`.
3. Its instructions are this text:

{block(bo)}

## After applying

`prompts/014` creates the process variables and the third agent step, then stops for the Designer step: mapping the three new outputs on the two existing agent steps, and filling out the third. Its checks compare every stored finding with the data, in all three modes.
'''
    open(f"{root}/agent/triage-findings.md", "w", encoding="utf-8").write(sheet)
    print("sheet bytes", len(sheet.encode()), "| instruction chars sf/db/both", len(sf), len(db), len(bo))
    print("--- Databricks step 4 as written:\n" + STEP4["databricks"][:700])

if __name__ == "__main__":
    main(sys.argv[1])
