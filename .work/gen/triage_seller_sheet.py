"""Writes agent/triage-seller-reply.md: the three triage agents' instructions for the
short-delivery story (prompts/016).

  python3 triage_seller_sheet.py <repo root>

Each agent's text is built from the text Scott applied before prompts/014, as agent/triage-findings.md
holds it (SO_TriageAgent version 8, SO_TriageAgentDatabricks version 3, SO_TriageAgentBoth version 1),
by exact replacement, so nothing else in it can drift. The Dev MCP cannot read an agent, so "deployed"
here means the text the repo holds.
"""
import sys, re

Q_A_OLD = '"How many settlement fails has <counterparty name> had in total, and how many for each fail reason?"'
Q_A_NEW = '"How many settlement fails has <counterparty name> had in total, and for each fail reason how many fails and the average days late?"'

HIST_OLD = ('write the historyFinding output as two sentences in exactly this shape: "<total> settlement fails. '
            '<count> for <this case\'s fail reason in plain words>." When that reason has the highest count of the four, '
            'end the second sentence with ", <counterparty name>\'s most common reason." in place of the full stop. '
            'Give counts, not percentages, exactly as the tool returned them.')
HIST_NEW = ('write the historyFinding output as three sentences in exactly this shape: "<total> settlement fails. '
            '<count> for <this case\'s fail reason in plain words>. Those ran <average> days late on average." When '
            'that reason has the highest count of the four, end the second sentence with ", <counterparty name>\'s most '
            'common reason." in place of the full stop. The average is the one for this case\'s fail reason, to one '
            'decimal place. If the answer gives no average, leave the third sentence out. Give counts, not percentages, '
            'exactly as the tool returned them.')

STEP6_OLD_TAIL = 'If no fact lowered it, write "Nothing in the case facts counted against this fix."'
STEP6_NEW_TAIL = STEP6_OLD_TAIL + ' For sellerFinding, shortQuantity and stockLoanNote, follow "The seller\'s reply" below.'

GROUND_OLD = "Report numbers exactly as the tools return them; do not round, recompute, or estimate."
GROUND_NEW = (GROUND_OLD + ' There are two exceptions: the average days late in step 4 is given to one decimal place, '
              'and shortQuantity may be the one subtraction "The seller\'s reply" allows.')

SELLER = '''### The seller's reply
Some cases carry a SELLER REPLY line in the caseContext. It quotes, in full, a message that a person on the selling counterparty's settlements desk wrote to us. The same line gives the trade's quantity and settlement date and, where we have sold the shares on, the quantity and date of our onward delivery.

If there is no SELLER REPLY line, return sellerFinding as "none", shortQuantity as 0 and stockLoanNote as "none", and do nothing else in this section.

If there is one, read the message and return the three outputs below. They are evidence and a draft for the analyst. They never change confidence, the remediation, or the escalate flag.

- shortQuantity: the number of shares the seller says it will not deliver on the settlement date, as a whole number with no separators. Read shorthand as a person would: 100k is 100000. If the seller gives only the quantity it will deliver, subtract that from the trade quantity on the SELLER REPLY line. If the message reports no shortfall, or you cannot tell the quantity, return 0.

- sellerFinding: what the seller said, in exactly this shape: "<quantity the seller will deliver> of <trade quantity> shares will be delivered. <short quantity> short: <the cause in a few plain words>. <When the seller expects the rest, and whether that date is firm>. <What the seller asks us to do>." Write quantities with thousands separators. For example: "150,000 of 200,000 shares will be delivered. 50,000 short: held up in a corporate action. Expected tomorrow, confirmed. The seller asks us to hold our instruction open." If the seller asks for nothing, leave the last sentence out. If shortQuantity is 0, write one sentence saying what the message says.

- stockLoanNote: a note to our stock-loan desk asking it to borrow the short quantity. Plain text, no formatting marks, exactly four lines, each beginning with its label:
  Borrow: <short quantity> shares of <instrument name> (<ticker>, ISIN <ISIN>), <settlement venue>.
  Why: <the seller's name, what it will and will not deliver on this trade, and the cause>. <Our onward delivery: its quantity and date, from the SELLER REPLY line>.
  Needed by: <the date of our onward delivery>.
  Term: <when the seller expects to deliver the rest, in its own terms>. <From step 4's answer on the counterparty's settlement fails: the count for this case's fail reason and their average days late, in one sentence>.
  Write dates as the caseContext writes them. Do not advise how long to borrow for: state the two facts on the Term line and stop. If historyFinding is "unavailable" or has no average, leave that sentence out. If shortQuantity is 0, or the SELLER REPLY line gives no onward delivery, return stockLoanNote as "none".

Also put one sentence in your assessment that begins "Seller:" and says how many shares the seller will deliver and how many it will not.

'''

def swap(text, old, new):
    assert text.count(old) == 1, (text.count(old), old[:80])
    return text.replace(old, new)

def blocks(sheet):
    found = re.findall(r"^## (\d)\. `(SO_TriageAgent\w*)`.*?```text\n(.*?)\n```", sheet, re.S | re.M)
    assert [n for n, _, _ in found] == ["1", "2", "3"], found and [f[:2] for f in found]
    return {name: text + "\n" for _, name, text in found}

def main(root):
    src = open(f"{root}/agent/triage-findings.md", encoding="utf-8").read()
    old = blocks(src)
    assert list(old) == ["SO_TriageAgent", "SO_TriageAgentDatabricks", "SO_TriageAgentBoth"]
    new = {}
    for name, t in old.items():
        t = swap(t, Q_A_OLD, Q_A_NEW)
        t = swap(t, HIST_OLD, HIST_NEW)
        t = swap(t, STEP6_OLD_TAIL, STEP6_NEW_TAIL)
        t = swap(t, GROUND_OLD, GROUND_NEW)
        t = swap(t, "### Grounding\n", SELLER + "### Grounding\n")
        assert t.count("\n4. ") == 1 and t.count("\n5. Call propose_remediation with three inputs") == 1 and t.count("\n6. Return the outputs specified.") == 1, name
        assert t.count("sellerFinding") == 3 and t.count("### ") == 5 and "```" not in t, (name, t.count("sellerFinding"), t.count("### "))
        new[name] = t
    # the tools each agent calls are untouched
    sf, db, bo = new["SO_TriageAgent"], new["SO_TriageAgentDatabricks"], new["SO_TriageAgentBoth"]
    assert "Genie" not in sf and "settlement_risk_agent" in sf and "settlement_risk_agent" not in db and "Genie" in db
    assert "Genie" in bo and "settlement_risk_agent" in bo
    for name in new:
        o, n = old[name], new[name]
        # every line of the old text is still there, apart from the four lines the swaps touched
        gone = [l for l in o.splitlines() if l.strip() and l not in n.splitlines()]
        assert len(gone) == 4, (name, len(gone), [g[:60] for g in gone])

    block = lambda t: "```text\n" + t.rstrip("\n") + "\n```"
    sheet = f'''# The triage agents read the seller's reply: build sheet

For the short-delivery story (`prompts/016`; `BUILD_PLAN.md`, Phase 12). Written 2026-12-16 by the planning chat. **NOT applied yet.** Until Scott applies it, the three agents hold the texts in `agent/triage-findings.md`. Generated by `.work/gen/triage_seller_sheet.py` from those texts by exact replacement, so every other word is unchanged.

## What Scott does, on each of the three agents

1. Add the three outputs below. Names are case-sensitive; the process reads them by name.
2. Replace the whole instructions text with the agent's text from this sheet.
3. Change no tool, no input and no existing output.

| Name | Type | Description |
|---|---|---|
| `sellerFinding` | Text | What the seller's reply says, in the shape "The seller's reply" gives, or the word none. |
| `shortQuantity` | Number (Integer) | The shares the seller will not deliver on the settlement date, or 0. |
| `stockLoanNote` | Text | The draft note to the stock-loan desk, in the four lines "The seller's reply" gives, or the word none. |

Then, after `prompts/016` has created the process variables and stopped: in Designer, on each of the three agent steps of `SO_triageCase`, map the three new outputs to the variables of the same name.

## What changes in the text

- **A new section, "The seller's reply".** When the case carries a SELLER REPLY line, the agent returns what the seller said, the short quantity, and a draft note to the stock-loan desk. With no such line it returns "none", 0 and "none".
- **The reply never changes the score, the remediation or the escalate flag.** A rule holds a plan that includes a borrow for a person (`prompts/016`), whatever the score.
- **The question about the counterparty's fails now asks for days late.** It reads: {Q_A_NEW} It is still one question. The history finding gains a third sentence, "Those ran <average> days late on average.", and the note's Term line quotes the same figure beside the seller's own estimate.
- **No agent asks a tool anything more.** Snowflake mode still asks Snowflake's agent two questions, Databricks mode asks Genie one, and both mode asks one of each.
- **Two numbers may differ from a tool's:** the average is given to one decimal place, and the short quantity may be one subtraction.

## 1. `SO_TriageAgent` (Snowflake mode): version 9

{block(sf)}

## 2. `SO_TriageAgentDatabricks` (Databricks mode): version 4

{block(db)}

## 3. `SO_TriageAgentBoth` (both mode): version 2

{block(bo)}
'''
    open(f"{root}/agent/triage-seller-reply.md", "w", encoding="utf-8").write(sheet)
    print("sheet bytes", len(sheet.encode()), "| instruction chars sf/db/both", len(sf), len(db), len(bo))

if __name__ == "__main__":
    main(sys.argv[1])
