import sys, json, os, time
sys.path.insert(0, r"C:/Users/chinm/blackwater/.claude/worktrees/r65-arrival-aec296/tools/studio")
from studio_bridge import Bridge
out=sys.argv[1]; paths=sys.argv[2:]
b=Bridge(60)
try:
    sid=b.studio_id("Game")
    for p in paths:
        name=p.split(".")[-1]
        parts=[];i=1;n=None
        while n is None or i<=n:
            code='local o=game for _,s in string.split("%s",".") do o=o:WaitForChild(s,3) end local t=o.Source return "<<"..#t..">>"..string.sub(t,%d,%d).."<<END>>"'%(p,i,i+19999)
            r=b.tool("execute_luau",{"studio_id":sid,"datamodel_type":"Edit","code":code})
            t=r if isinstance(r,str) else json.dumps(r)
            if isinstance(r,dict): t="".join(c.get("text","") for c in r.get("content",[]))
            a=t.index("<<");e=t.index(">>",a);n=int(t[a+2:e]);z=t.rindex("<<END>>")
            parts.append(t[e+2:z]);i+=20000
        s="".join(parts)
        if "\n" not in s: s=json.loads("\""+s+"\"")
        open(os.path.join(out,name+".luau"),"w",encoding="utf-8",newline="").write(s)
        print(name,n,len(s.encode("utf-8")))
finally: b.close()
