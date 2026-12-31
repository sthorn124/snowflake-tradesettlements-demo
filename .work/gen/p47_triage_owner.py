#!/usr/bin/env python3
"""prompts/047: a case that needs a person gets an owner when SO_triageCase routes it.

Writes .work/p47/nodes/<id>.json, the `data` block to send for each node:
  19  "Who gets this case?" (new script node): pv!assignTo from SO_assigneeForCase
  20, 40  the case write also sets `assignee`, only when pv!assignTo has a value
  23, 43  the event write also writes an "Assigned" event (type 4), same condition
It starts from the model as read from NY (.work/p47/checks/model_before.json), so
every other input and output of a node goes back as it was. A node's `data` is a full
replacement over the Dev MCP.

  p47_triage_owner.py            write the data blocks
  p47_triage_owner.py --agents F compare nodes 16, 17 and 18 of a saved getProcessModel
                                 reply F with model_before.json
"""
import json, os, sys, copy
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
BEFORE = os.path.join(ROOT, 'p47/checks/model_before.json')
def model(p):
    m = json.load(open(p))
    return m, {n['id']: n for n in m['nodes']}
M, N = model(BEFORE)

if len(sys.argv) > 2 and sys.argv[1] == '--agents':
    m2, n2 = model(sys.argv[2])
    ok = True
    for i in (16, 17, 18):
        same = N[i] == n2.get(i)
        ok = ok and same
        outs = [o['name'] for o in n2[i]['data']['outputs'] if o['name'].startswith('_agentOutput_') and o.get('saveInto')]
        print('node %d %s: %s; caseContext=%s; %d agent outputs mapped' % (i, n2[i]['name']['en_US'], 'EQUAL' if same else 'DIFFERENT',
              [x['expression'] for x in n2[i]['data']['inputs'] if x['name'] == '_agentInput_caseContext'], len(outs)))
    others = [i for i in n2 if i not in (16, 17, 18) and n2[i] != N.get(i)]
    print('other nodes that differ from before:', others, '| nodes gone:', [i for i in N if i not in n2], '| variables:', len(m2['processVariables']))
    sys.exit(0 if ok else 1)

CASE = 'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case'
EV = 'recordType!{eede988b-5576-4daa-a49c-fa962d90b16b}SO Settlement Case Event History'
ASSIGNEE = "'%s.fields.{9b25abd4-5dde-4c5b-805d-b9968401cf9c}assignee'" % CASE
ef = lambda f: "'%s.fields.%s'" % (EV, f)

def data_with(i, expr):
    d = copy.deepcopy(N[i]['data'])
    [x for x in d['inputs'] if x['name'] == 'Records'][0]['expression'] = expr
    return d
def records(i):
    return [x for x in N[i]['data']['inputs'] if x['name'] == 'Records'][0]['expression']

out = {}
LANE = ('rule!SO_triageLane(windowBreached: pv!windowBreached, failReason: pv!failReason, agentEscalate: pv!escalate, '
        'confidence: pv!confidence, stDisposition: pv!stDisposition, cutoffFuture: pv!cutoffFuture)')
for g in (4, 12):   # the same six variables, as both gateways pass them
    assert LANE in N[g]['decision']['conditions'][0]['expression']
out[19] = {'inputs': [], 'customInputs': [], 'outputs': [], 'customOutputs': [
    {'expression': '=rule!SO_assigneeForCase(caseId: pv!caseId, lane: %s)' % LANE, 'saveInto': 'pv!assignTo'}]}

# 20 and 40: {RT(...)} becomes {if(nobody, RT(...), a!update(RT(...), assignee, person))}
for i in (20, 40):
    e = records(i)
    head = "=a!localVariables(local!seller: "
    cut = ", {'%s'(" % CASE
    assert e.startswith(head) and e.count(cut) == 1 and e.endswith(')})')
    pre, row = e.split(cut)
    row = "'%s'(%s" % (CASE, row[:-2])          # drop the closing "})"
    out[i] = data_with(i, pre + ', local!row: ' + row
        + ', {if(a!isNullOrEmpty(pv!assignTo), local!row, a!update(local!row, ' + ASSIGNEE + ', pv!assignTo))})')

# 23 and 43: the second event, "Assigned", composed as SO_assignCase composes it
ASSIGNED = ("'%s'(" % EV
    + ef('{2997cf09-138c-489d-a6ff-221de2e77243}timestamp') + ': now(),'
    + ef('{c4acbfe1-23ab-4f68-9874-464b794d360b}user') + ': null,'
    + ef('{4b704e07-732c-4152-9906-ee8107cb8c1b}eventTypeId') + ': 4,'
    + ef('{523e83ec-1a63-42a5-a5c0-e9bb3f76d085}automationTypeId') + ': a!automationId("INTEGRATION"),'
    + ef('{6862ba51-9181-470c-8798-9bfd1cabc8bb}comment')
    + ': a!localVariables(local!name: trim(user(pv!assignTo, "firstName") & " " & user(pv!assignTo, "lastName")), '
      'left("Assigned to " & if(local!name = "", tostring(pv!assignTo), local!name), 4000)),'
    + ef('{6c3a39d8-6dc6-425d-ab58-1d72fb487426}recordId') + ': pv!caseId)')
for i in (23, 43):
    e = records(i)
    body = e[1:] if e.startswith('=') else e
    assert body.startswith("{'%s'(" % EV) and body.endswith('pv!caseId)}')
    first = body[1:-1]
    out[i] = data_with(i, '=a!localVariables(local!event: ' + first
        + ', if(a!isNullOrEmpty(pv!assignTo), {local!event}, {local!event, ' + ASSIGNED + '}))')

d = os.path.join(ROOT, 'p47/nodes')
os.makedirs(d, exist_ok=True)
for i, v in out.items():
    json.dump(v, open(os.path.join(d, '%d.json' % i), 'w'), ensure_ascii=False)
    print(i, len(json.dumps(v, ensure_ascii=False)))
json.dump(M['processVariables'] + [{'name': 'assignTo', 'type': 'User', 'isParameter': False, 'isRequired': False, 'multiple': False}],
          open(os.path.join(d, 'variables.json'), 'w'))
