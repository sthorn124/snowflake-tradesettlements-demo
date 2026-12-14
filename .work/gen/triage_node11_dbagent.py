#!/usr/bin/env python3
"""SO_triageCase node 11 ("Unpack agent output + derive routing"), 2026-12-14.

Reads triage_node11_v53.json (node 11's ten outputs as read back from NY at
published 54.0, Scott's Designer save of node 16) and changes the four outputs
that read the agent's answer. Node 10 (SO_TriageAgent, v1) returns one map into
pv!agentOutputs; node 16 (SO_TriageAgentDatabricks, v2) writes each answer
straight into pv!assessment, pv!urgency, pv!confidence and pv!escalate, and leaves
pv!agentOutputs empty. Each of the four now takes the key from pv!agentOutputs when it is
there, as before, and otherwise keeps what node 16 wrote.
The other six outputs are sent exactly as read back.

Prints the `data` block for updateProcessModelNode.
"""
import json, pathlib

here = pathlib.Path(__file__).parent
live = json.loads((here / "triage_node11_v53.json").read_text())["customOutputs"]

# Per key, not "is the map empty": a!isNullOrEmpty(a!map()) is false (measured
# 2026-12-14 through validateExpression), so an unassigned Map variable holding an
# empty map would have read as node 10's answer. With the key in the map, the map
# wins, as before; without it, the variable node 16 wrote; without either, "", 0
# or false, as before. Checked on a null map, an empty map, node 10's map and no
# values at all, with a negative control.
NEW = {
    "pv!assessment": '=tostring(a!defaultValue(index(pv!agentOutputs, "assessment", null), pv!assessment))',
    "pv!urgency": '=tostring(a!defaultValue(index(pv!agentOutputs, "urgency", null), pv!urgency))',
    "pv!confidence": '=todecimal_26r9(a!defaultValue(index(pv!agentOutputs, "confidence", null), a!defaultValue(pv!confidence, 0)))',
    "pv!escalate": '=a!defaultValue(index(pv!agentOutputs, "escalate", null), a!defaultValue(pv!escalate, false()))',
}
out = [{"expression": NEW.get(o["saveInto"], o["expression"]), "saveInto": o["saveInto"]} for o in live]
assert len(out) == 10 and sum(o["expression"] != l["expression"] for o, l in zip(out, live)) == 4
print(json.dumps({"customOutputs": out}, ensure_ascii=False))
