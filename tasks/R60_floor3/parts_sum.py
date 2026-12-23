import json,sys,collections
R=[json.loads(l) for l in open(sys.argv[1]+"/parts.jsonl",encoding="utf-8")]
print(collections.Counter(r['t'] for r in R))
P=[r for r in R if r['t']=='P']; V=[r for r in P if r['tr']<.9]
print('parts',len(P),'visible',len(V), collections.Counter(r['c'] for r in V))
M=[r for r in V if r.get('m')]; print('mesh parts',len(M),'distinct',len({r['m'] for r in M}))
t=set()
for r in M:
  for k in('sac','san','sar','sam','tx'):
    if r.get(k): t.add((k,r[k]))
print(collections.Counter(k for k,_ in t)); print('sa no colour', sum(1 for r in M if 'sac' in r and not r['sac']),'of',sum(1 for r in M if 'sac' in r))
print('variants',len({r.get('mv') for r in V}), 'no variant/SA/tex', sum(1 for r in V if not r.get('mv') and 'sac' not in r and not r.get('tx')))
