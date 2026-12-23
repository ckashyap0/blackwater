"""R60 offline: texture px per stud and triangles per distinct mesh copy size. python texel.py <dir> -> texel.csv"""
import json,sys,re,collections,os
import numpy as np
S=sys.argv[1]; H=os.path.dirname(os.path.abspath(__file__))
SZ=dict(x.split("=") for x in open(S+"/mapsize.txt").read().split() if "=" in x)
R=[json.loads(l) for l in open(S+"/parts.jsonl",encoding="utf-8")]
VAR={v["n"]:v for v in json.load(open(S+"/variants.json"))}
M=collections.OrderedDict(); tri_all=0
for r in R:
    if r["t"]=="P" and r["tr"]<.9 and r.get("m"): M.setdefault((r["m"],r.get("sac"),r.get("mv")),[]).append(r)
rows=[]
for (m,c,mv),L in M.items():
    z=np.load(S+"/meshes/%s.npz"%m); r=max(L,key=lambda r:np.prod(r["s"])); p,f,u=z["pos"],z["f"],z["uv"]
    k=np.array(r["s"])/np.maximum(p.max(0)-p.min(0),1e-5); q=p*k; a,b,d=q[f[:,0]],q[f[:,1]],q[f[:,2]]
    sa=np.linalg.norm(np.cross(b-a,d-a),axis=1).sum()/2; e1,e2=u[:,1]-u[:,0],u[:,2]-u[:,0]; uv=np.abs(e1[:,0]*e2[:,1]-e1[:,1]*e2[:,0]).sum()/2
    px=float(SZ[c])*(uv/sa)**.5 if c and SZ.get(c,"x")!="x" and sa>0 else 0
    tri_all+=len(f)*len(L); rows.append((m,len(L),len(f),sa,round(px),"SA "+SZ.get(c,"?") if c else "V:"+(mv or r["mat"]),"x".join("%.1f"%v for v in r["s"]),r["p"]))
rows.sort(key=lambda r:r[4])
open(H+"/texel.csv","w",encoding="utf-8").write("mesh|copies|tris|surface|px_per_stud|finish|size|example\n"+"\n".join("|".join(str(round(v,1)) if isinstance(v,float) else str(v) for v in r) for r in rows))
A=[r for r in rows if r[4]]; n=sum(r[1] for r in A); print("meshes",len(rows),"with own map",len(A),"triangles drawn",tri_all)
for lo,hi in((0,32),(32,64),(64,128),(128,256),(256,9999)): print(lo,hi,sum(1 for r in A if lo<=r[4]<hi),"meshes",sum(r[1] for r in A if lo<=r[4]<hi),"copies")
K=collections.defaultdict(list)
for r in A:
    q=r[7].split("."); n_=next((x for x in q if re.match("F3|R45|BW|Bed|Marty|Sample|Bypass|Emerg|Fire",x)),q[-2]); K[re.sub(r"\d+$","",n_)].append(r[4])
print(" ".join(f"{k}:{min(v)}-{max(v)}" for k,v in sorted(K.items(),key=lambda t:min(t[1]))))
big=sorted(rows,key=lambda r:-r[1]*r[2])[:14]; print("heaviest:",[(r[7].split('.')[-2]+'.'+r[7].split('.')[-1],r[1],r[2],r[1]*r[2]) for r in big])
