"""prompts/034 Part 1: SO_triageCase's lane writes (nodes 20, 30, 40) with the case's new
field scoreReason, the agent's own sentence on its score.

Each Records expression is p16_lane_seller.py's (as read back on 2026-12-28, compared field
by field before this change) plus one pair, placed before status: scoreReason, the agent's
scoreReason output trimmed, null when it is empty.

  python3 p34_lane_score.py          JSON map node id -> new Records expression
  python3 p34_lane_score.py --old    the expressions as they were, for a comparison
"""
import json, sys, os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import triage_lane_findings as t
import p16_lane_seller as s

SCORE = [(t.f("7c14134d-7d76-470d-844a-b2f469172166", "scoreReason"),
          'if(a!isNullOrEmpty(trim(a!defaultValue(pv!scoreReason, ""))), null, trim(pv!scoreReason))')]

def lane(pairs):
    pairs = pairs[:-1] + t.NEW + s.SELLER + SCORE + pairs[-1:]
    rec = "{'%s'(%s)}" % (t.RT, ",".join("%s: %s" % p for p in pairs))
    return "=a!localVariables(local!seller: %s, %s)" % (s.CALL, rec)

if __name__ == "__main__":
    if "--old" in sys.argv:
        print(json.dumps({n: s.lane(p) for n, p in t.LANES.items()}, indent=1))
    else:
        print(json.dumps({n: lane(p) for n, p in t.LANES.items()}, indent=1))
