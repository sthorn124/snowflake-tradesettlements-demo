#!/usr/bin/env python3
"""prompts/048: the node definitions sent to NY (2026-12-31).
Writes to .work/p48/nodes/: SO_triageWatch.json (the new model's nodes),
triage_14.json and triage_24.json (SO_triageCase's changed gateway and its new
one), intake_19.json (SO_intakeRun's new node). Nodes 16, 17 and 18 of
SO_triageCase are in none of them. Start Process is type 6 on this site from Dev
MCP 26.9.40 (type 5, which the older nodes hold, can no longer be created).
"""
import json,os
OUT=os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','p48','nodes')
SC="recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case"
EV="recordType!{eede988b-5576-4daa-a49c-fa962d90b16b}SO Settlement Case Event History"
q=lambda t,u,n:"'%s.fields.{%s}%s'"%(t,u,n)
ID=q(SC,'4712df58-1d47-4398-b6f8-16d0f00531b3','caseID'); ST=q(SC,'b45a436e-95b4-4c9e-9808-65e017cb446b','status')
DR=q(SC,'bd6d3dd4-2c0b-4aaf-936a-4a38da1ffa9a','decisionReason'); AS=q(SC,'9b25abd4-5dde-4c5b-805d-b9968401cf9c','assignee')
# the case is there and its status is New
STILL_NEW=("if(a!isNullOrEmpty(pv!caseId), false(), not(a!isNullOrEmpty(a!queryRecordType(recordType: '%s', fields: {%s}, "
 "filters: a!queryLogicalExpression(operator: \"AND\", filters: {a!queryFilter(field: %s, operator: \"=\", value: pv!caseId), "
 "a!queryFilter(field: %s, operator: \"=\", value: \"New\")}), pagingInfo: a!pagingInfo(startIndex: 1, batchSize: 1)).data)))")%(SC,ID,ID,ST)
conn=lambda t,l=None:dict({"targetNodeId":t,"activityChained":False},**({"label":l} if l else {}))
RUN={"attended":False,"runAs":"INITIATOR"}
def xor(i,name,desc,expr,yes,yl,nl):
    return {"id":i,"type":"core.4","name":name,"description":desc,"connections":[conn(yes,yl),conn(2,nl)],
            "decision":{"conditions":[{"expression":"="+expr,"targetNodeId":yes,"label":yl}],"defaultPath":2}}
def timer(i,name,desc,to):
    return {"id":i,"type":"event.timer","name":name,"description":desc,"connections":[conn(to)],
            "data":{"inputs":[{"name":"delayUntil","expression":"now() + intervalds(0, 0, a!defaultValue(pv!waitSeconds, 120))"}]}}
def start(i,name,desc,const,to):
    return {"id":i,"type":"appian.system.smart-services.start-process-6","name":name,"description":desc,"connections":[conn(to)],
            "data":{"inputs":[{"name":"ProcessModel","expression":"=cons!%s"%const},
              {"name":"ProcessParameters","expression":"=a!map(caseId: pv!%s)"%("caseId" if i==5 else "createdCaseId")},
              {"name":"IsSynchronous","value":0},{"name":"ChainIntoChild","value":0}]},"assignment":RUN}
def write(i,name,desc,rec,to,e,m):
    return {"id":i,"type":"internal3.write_records_to_source_23r3","name":name,"description":desc,"connections":[conn(to)],
            "data":{"inputs":[{"name":"Records","expression":"="+rec},{"name":"PauseOnError","value":0},{"name":"CaptureEvents","value":0}],
                    "outputs":[{"name":"ErrorOccurred","saveInto":"pv!"+e},{"name":"Error","saveInto":"pv!"+m}]},"assignment":RUN}
ROW=("a!localVariables(local!row: '%s'(%s: pv!caseId, %s: index(pv!handoff, \"status\", null), %s: index(pv!handoff, \"decisionReason\", null)), "
     "{if(a!isNullOrEmpty(index(pv!handoff, \"assignee\", null)), local!row, a!update(local!row, %s, index(pv!handoff, \"assignee\", null)))})")%(SC,ID,ST,DR,AS)
EVS=("a!forEach(items: index(pv!handoff, \"events\", {}), expression: '%s'(%s: now(), %s: null, %s: tointeger(index(fv!item, \"eventTypeId\", null)), "
     "%s: a!automationId(\"INTEGRATION\"), %s: left(tostring(index(fv!item, \"text\", \"\")), 4000), %s: pv!caseId))")%(EV,
     q(EV,'2997cf09-138c-489d-a6ff-221de2e77243','timestamp'),q(EV,'c4acbfe1-23ab-4f68-9874-464b794d360b','user'),
     q(EV,'4b704e07-732c-4152-9906-ee8107cb8c1b','eventTypeId'),q(EV,'523e83ec-1a63-42a5-a5c0-e9bb3f76d085','automationTypeId'),
     q(EV,'6862ba51-9181-470c-8798-9bfd1cabc8bb','comment'),q(EV,'6c3a39d8-6dc6-425d-ab58-1d72fb487426','recordId'))
watch=[
 {"id":1,"type":"core.0","name":"Start","connections":[conn(3)]},
 timer(3,"Wait for the first try","waitSeconds, 120 when empty. The longest of the ten triage runs before 2026-12-31 took 59 seconds.",4),
 xor(4,"No answer yet? (first try)","Yes when the case is there and still New. A case triage has moved on, or one that was deleted, needs nothing.",STILL_NEW,5,"still New - try again","answered or gone"),
 start(5,"Ask the agent again (SO_triageCase, async)","The second try. SO_triageCase writes only when the case is still New, so of two tries only the first to finish writes.","SO_PM_TRIAGE_CASE",6),
 timer(6,"Wait for the second try","The same wait again.",7),
 {"id":7,"type":"internal.16","name":"Work out the hand-off (SO_noAnswerHandoff)","description":"The lane, status, owner, reason and audit entries for a case with no agent answer. Null when the case is gone.",
  "connections":[conn(8)],"data":{"customOutputs":[{"expression":"=rule!SO_noAnswerHandoff(caseId: pv!caseId)","saveInto":"pv!handoff"}]},"assignment":RUN},
 xor(8,"No answer yet? (second try)","Asked straight before the write: the case is there and still New, and there is a hand-off to write.","and(a!isNotNullOrEmpty(pv!handoff), "+STILL_NEW+")",9,"still New - hand to a person","answered or gone"),
 write(9,"Hand the case to a person","Status, decision reason and, when there is one, the owner. No score, no remediation and no comment: the agent gave none.",ROW,10,"errCase","errCaseMsg"),
 xor(10,"Case write ok?","No audit entry without the case write.","not(a!defaultValue(pv!errCase, true()))",11,"written","failed - no event"),
 write(11,"Audit entries","SO_noAnswerHandoff's entries: Escalated then Assigned, or one Assigned. No user, automation INTEGRATION.",EVS,2,"errEvent","errEventMsg"),
 {"id":2,"type":"core.1","name":"End","connections":[],"eventProducers":[{"type":"TERMINATE"}]}]
json.dump(watch,open(OUT+'/SO_triageWatch.json','w'),indent=1)
json.dump({"connections":[conn(24,"case is still New"),conn(2,"gone or already handled - write nothing")],
 "decision":{"conditions":[{"expression":STILL_NEW,"targetNodeId":24,"label":"case is still New"}],"defaultPath":2}},open(OUT+'/triage_14.json','w'),indent=1)
json.dump(xor(24,"Did the agent answer?","prompts/048: an answer has an assessment and a score. With no answer nothing is written and the case stays New for SO_triageWatch.",
 "and(a!isNotNullOrEmpty(trim(a!defaultValue(pv!assessment, \"\"))), a!isNotNullOrEmpty(pv!confidence))",11,"answered","no answer - write nothing"),open(OUT+'/triage_24.json','w'),indent=1)
json.dump(start(19,"Start triage watch (SO_triageWatch, async)","prompts/048: tries the agent again if the case is still New after two minutes, then hands it to a person.","SO_PM_TRIAGE_WATCH",11),open(OUT+'/intake_19.json','w'),indent=1)
