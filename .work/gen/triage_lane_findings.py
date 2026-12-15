"""prompts/014 Part 1 step 7: the Records expression of SO_triageCase's three lane writes
(nodes 20, 30, 40), each as read back on 2026-12-15 plus four fields: decisionReason
(rule!SO_decisionReason on the routing variables), historyFinding, driversFinding and
triageDataMode (pv!triageDataMode, set once at node 9 from SO_triageAgentMode).
Prints a JSON map node id -> expression."""
import json

RT = "recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case"
def f(uuid, name):
    return "'%s.fields.{%s}%s'" % (RT, uuid, name)

CASE_ID = f("4712df58-1d47-4398-b6f8-16d0f00531b3", "caseID")
REM = f("e88be2f5-7e27-4912-b941-278f50414fc7", "proposedRemediation")
CONF = f("fe73bdaa-5959-4ca5-97e9-82ccf8d7ade1", "confidenceScore")
DISP = f("c01cfb58-c4ed-4c25-82b2-d819b8bc8952", "disposition")
RESOLVED = f("a0a31026-e28d-4526-9c51-19b314a2fb33", "resolvedOn")
STATUS = f("b45a436e-95b4-4c9e-9808-65e017cb446b", "status")
NEW = [
    (f("bd6d3dd4-2c0b-4aaf-936a-4a38da1ffa9a", "decisionReason"),
     "rule!SO_decisionReason(windowBreached: pv!windowBreached, failReason: pv!failReason, "
     "agentEscalate: pv!escalate, confidence: pv!confidence, stDisposition: pv!stDisposition, "
     "cutoffFuture: pv!cutoffFuture, lagHrs: pv!lagHrs, hoursRemaining: pv!hoursRemaining, "
     "scoreReason: pv!scoreReason)"),
    (f("1b2c8724-7a1b-4516-8cec-716baa88fdbd", "historyFinding"), "pv!historyFinding"),
    (f("af1587cb-ef3e-40a6-a1fb-be105c97900f", "driversFinding"), "pv!driversFinding"),
    (f("97d6c853-c020-4d86-9d49-d8c637b34db3", "triageDataMode"), "pv!triageDataMode"),
]

LANES = {
    20: [(CASE_ID, "pv!caseId"), (REM, "pv!remediation"), (CONF, "pv!confidence"), (STATUS, '"Escalated"')],
    30: [(CASE_ID, "pv!caseId"), (REM, "pv!remediation"), (CONF, "pv!confidence"), (DISP, "pv!stDisposition"),
         (RESOLVED, "now()"), (STATUS, '"Resolved - Straight Through"')],
    40: [(CASE_ID, "pv!caseId"), (REM, "pv!remediation"), (CONF, "pv!confidence"), (STATUS, '"Pending Analyst"')],
}

def records(pairs, with_new=True):
    pairs = pairs[:-1] + (NEW if with_new else []) + pairs[-1:]
    return "={'%s'(%s)}" % (RT, ",".join("%s: %s" % p for p in pairs))

if __name__ == "__main__":
    import sys
    if "--check-old" in sys.argv:
        # the expressions as read back before the change, for a byte comparison
        print(json.dumps({n: records(p, False) for n, p in LANES.items()}, indent=1))
    else:
        print(json.dumps({n: records(p) for n, p in LANES.items()}, indent=1))
