#!/usr/bin/env python3
"""prompts/048 check 6: lifts the NO_ANSWER lines out of .work/p48/SO_demoRunState.sail and
feeds them the live run's stories (the deployed rule's own output), altered in memory. Prints
an expression for validateExpression; no case is touched."""
import re
s=open('.work/p48/SO_demoRunState.sail').read()
new=s[s.index('  local!mainNoPlan:'):s.index('  local!hasStamp:')]
hero=re.search(r'  local!heroStories:.*\n',s).group(0)
oop=re.search(r'  local!outOfPlace:.*\n',s).group(0); fo=re.search(r'  local!firstOut:.*\n',s).group(0)
state=re.search(r'      (if\(local!noAnswer, "NO_ANSWER".*\)),\n',s).group(1)
line=re.search(r'equals: "NO_ANSWER", then: (if\(local!mainNoPlan,.*?\n      \)),',s,re.S).group(1)
M='Not ready. The main case has no plan to approve. Prepare the demo again.'
A='Not ready. The agent gave no answer on a case. Prepare the demo again.'
# name, story changed (0 = none), score, short quantity, in place, expected state, expected line
T=[('live run',0,'null','null','true','READY',''),
 ('main, no short quantity',1,'0.4','null','true','NO_ANSWER',M),
 ('main, short quantity 0',1,'0.4','0','true','NO_ANSWER',M),
 ('main, no score either',1,'null','null','true','NO_ANSWER',M),
 ('main, plan but no score',1,'null','100000','true','NO_ANSWER',A),
 ('story 11, no score',11,'null','null','true','NO_ANSWER',A),
 ('story 3, no score, out of place',3,'null','null','false','NO_ANSWER',A),
 ('story 3, scored, out of place',3,'0.5','null','false','STORY_OUT_OF_PLACE',''),
 ('CONTROL wrong on purpose',0,'null','null','true','NO_ANSWER',M)]
sc=', '.join('a!map(n: "%s", q: %d, s: %s, h: %s, p: %s, w: "%s", l: "%s")'%t for t in T)
x='index({"ok"}, a!localVariables(local!live: rule!SO_demoRunState(runName: cons!SO_DEMO_RUN_NAME, asOf: null, dataMode: null).stories, local!heroLabel: "hero", joinarray(a!forEach_26r10({'+sc+'}, a!localVariables(local!t: fv!item, local!storyStates: a!forEach_26r10(items: local!live, expression: a!localVariables(local!hit: tointeger(fv!item.seq) = local!t.q, a!map(label: fv!item.label, status: fv!item.status, decided: fv!item.decided, inPlace: if(local!hit, local!t.p, fv!item.inPlace), score: if(local!hit, local!t.s, fv!item.score), shortQuantity: if(local!hit, local!t.h, fv!item.shortQuantity)))),\n'+oop+fo+hero+new+'local!heroInsideMargin: false, local!state: '+state+', local!line: if(local!state = "NO_ANSWER", '+line+', ""), local!t.n & ": " & local!state & " " & local!line & if(and(local!state = local!t.w, local!line = local!t.l), " PASS", " FAIL"))), "; ")))'
x=re.sub(r'/\*.*?\*/','',x,flags=re.S); print(re.sub(r'\s+',' ',x))
