import sys,re
sys.path.insert(0,r"C:/Users/chinm/blackwater/.claude/worktrees/r65-arrival-aec296/tools/studio")
from studio_bridge import Bridge
b=Bridge(100)
try:
    sid=b.studio_id("Game")
    for a in sys.argv[1:]:
        dm,f=a.split("=",1)
        code=open(f,encoding="utf-8").read()
        r=b.tool("execute_luau",{"studio_id":sid,"datamodel_type":dm,"code":code})
        print(r[1] if isinstance(r,tuple) else r)
finally: b.close()
