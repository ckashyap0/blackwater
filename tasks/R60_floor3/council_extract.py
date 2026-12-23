"""python council_extract.py label=agentid ... : each agent's LAST full answer (a late correction may have made it speak twice) -> council_<label>.md"""
import json,os,sys
T=os.path.expanduser("~/.claude/projects/C--Users-chinm-blackwater/4fe3f488-2816-4285-95f2-9a48470c44c2/subagents/agent-")
for a in sys.argv[1:]:
    k,i=a.split('='); best='';n=[]
    for l in open(T+i+".jsonl",encoding='utf-8'):
        try: m=json.loads(l).get('message',{})
        except Exception: continue
        if m.get('role')=='assistant' and isinstance(m.get('content'),list):
            t=''.join(c.get('text','') for c in m['content'] if c.get('type')=='text').strip()
            if t: n.append(len(t.split()))
            if len(t.split())>(80 if k.startswith("Review") else 400): best=t  # the last full answer
    open(f'council_{k}.md','w',encoding='utf-8').write(best+'\n'); print(k,n[-4:],len(best.split()))
