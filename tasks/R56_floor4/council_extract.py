"""python council_extract.py label=agentid ... : pulls each agent's last text message into council_<label>.md"""
import json,os,sys
T=os.path.expanduser("~/.claude/projects/C--Users-chinm-blackwater/fd536b2a-7f40-4d56-8a5b-654bded6fc00/subagents/agent-")
for a in sys.argv[1:]:
    k,i=a.split('='); txt=''
    for l in open(T+i+".jsonl",encoding='utf-8'):
        try: m=json.loads(l).get('message',{})
        except Exception: continue
        if m.get('role')=='assistant' and isinstance(m.get('content'),list):
            t=''.join(c.get('text','') for c in m['content'] if c.get('type')=='text')
            if t.strip(): txt=t
    open(f'council_{k}.md','w',encoding='utf-8').write(txt.strip()+'\n'); print(k,len(txt.split()))
