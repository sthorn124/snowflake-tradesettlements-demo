#!/usr/bin/env python3
"""prompts/048: compare a saved getProcessModel reply of SO_triageCase with the read
before the change (.work/p48/checks/model_before.json), node by node.
usage: p48_triageCompare.py <saved reply> [label]"""
import json,sys
B=json.load(open('.work/p48/checks/model_before.json')); A=json.load(open(sys.argv[1]))
g=lambda m:{n['id']:n for n in m['nodes']}
b,a=g(B),g(A)
line='%s: agent nodes %s | changed %s | new %s | gone %s | variables %s'%(sys.argv[2] if len(sys.argv)>2 else '',
 ', '.join('%d %s'%(i,'equal' if a.get(i)==b[i] else 'DIFFERENT') for i in (16,17,18)),
 [i for i in b if i in a and a[i]!=b[i]],[i for i in a if i not in b],[i for i in b if i not in a],'equal' if A['processVariables']==B['processVariables'] else 'DIFFERENT')
print(line); open('.work/p48/checks/agent_nodes_after_each_write.txt','a').write(line+'\n')
