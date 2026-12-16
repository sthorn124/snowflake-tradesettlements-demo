"""prompts/016 Part 3 steps 6 and 7: SO_triageCase's lane writes (nodes 20, 30, 40) with the
three fields the agent reads from a seller's reply, and node 43's entry with the borrow reason.

Nodes 20, 30, 40: the Records expression of triage_lane_findings.py (prompts/014, as read
back on 2026-12-16), plus sellerFinding, shortQuantity and stockLoanNote, each taken from
rule!SO_sellerReplyReading, which checks the agent's reading first (one call per write,
held in a local variable).

Node 43: the "Held for analyst review" entry as read back on 2026-12-16, with the borrow
reason tested first: a case whose straight-through code is "Settled - Borrow Executed" ends
"; held because the plan includes a borrow, which a person approves." whatever its score.

  python3 p16_lane_seller.py           JSON map node id -> new Records expression
  python3 p16_lane_seller.py --old43   node 43 as it was, for a byte comparison
"""
import json, sys, os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import triage_lane_findings as t

SELLER = [
    (t.f("2218b05e-02a9-4826-8b83-5c3ce3aed319", "sellerFinding"), 'index(local!seller, "sellerFinding", null)'),
    (t.f("3f49a389-9a44-4240-8abd-c42447c59c3c", "shortQuantity"), 'index(local!seller, "shortQuantity", null)'),
    (t.f("635d665d-72ef-4f5b-9e67-35e6b188b7e4", "stockLoanNote"), 'index(local!seller, "stockLoanNote", null)'),
]
CALL = ("rule!SO_sellerReplyReading(caseId: pv!caseId, sellerFinding: pv!sellerFinding, "
        "shortQuantity: pv!shortQuantity, stockLoanNote: pv!stockLoanNote)")

def lane(pairs):
    pairs = pairs[:-1] + t.NEW + SELLER + pairs[-1:]
    rec = "{'%s'(%s)}" % (t.RT, ",".join("%s: %s" % p for p in pairs))
    return "=a!localVariables(local!seller: %s, %s)" % (CALL, rec)

EH = "recordType!{eede988b-5576-4daa-a49c-fa962d90b16b}SO Settlement Case Event History"
def ef(uuid, name):
    return "'%s.fields.{%s}%s'" % (EH, uuid, name)

def node43(new=True):
    held = ('if(local!conf < cons!SO_CONFIDENCE_THRESHOLD, \\".\\", if(a!isNullOrEmpty(pv!stDisposition), '
            '\\"; held because this fail reason has no straight-through disposition.\\", '
            '\\"; held because the cutoff has already passed.\\"))')
    if new:
        held = ('if(a!defaultValue(pv!stDisposition, \\"\\") = \\"Settled - Borrow Executed\\", '
                '\\"; held because the plan includes a borrow, which a person approves.\\", ' + held + ')')
    comment = ('a!localVariables(local!conf: a!defaultValue(pv!confidence, 0), '
               'local!score: tointeger(round(100 * local!conf, 0)), '
               'local!gate: tointeger(round(100 * todecimal_26r9(cons!SO_CONFIDENCE_THRESHOLD), 0)), '
               'left(\\"Held for analyst review: auto-release score \\" & local!score & \\", releases at \\" & local!gate '
               '& \\" — proposed \\" & a!defaultValue(pv!remediation, \\"none\\") & ' + held + ', 4000))')
    pairs = [
        (ef("2997cf09-138c-489d-a6ff-221de2e77243", "timestamp"), "now()"),
        (ef("c4acbfe1-23ab-4f68-9874-464b794d360b", "user"), "null"),
        (ef("4b704e07-732c-4152-9906-ee8107cb8c1b", "eventTypeId"), "2"),
        (ef("523e83ec-1a63-42a5-a5c0-e9bb3f76d085", "automationTypeId"), 'a!automationId(\\"AI_AGENT\\")'),
        (ef("6862ba51-9181-470c-8798-9bfd1cabc8bb", "comment"), comment),
        (ef("6c3a39d8-6dc6-425d-ab58-1d72fb487426", "recordId"), "pv!caseId"),
    ]
    # JSON-escaped form (as the read-back shows it); unescaped before use
    s = "={'%s'(%s)}" % (EH, ",".join("%s: %s" % p for p in pairs))
    return s.replace('\\"', '"')

if __name__ == "__main__":
    if "--old43" in sys.argv:
        print(node43(False))
    else:
        out = {n: lane(p) for n, p in t.LANES.items()}
        out[43] = node43(True)
        print(json.dumps(out, indent=1))
