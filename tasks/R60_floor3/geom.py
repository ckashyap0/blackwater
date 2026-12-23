"""R60 offline geometry from the dump: invisible blockers, floating props, heavy overlaps. python geom.py <dir>"""
import json,sys,collections,re
import numpy as np
S=sys.argv[1]; R=[json.loads(l) for l in open(S+"/parts.jsonl",encoding="utf-8")]; P=[r for r in R if r["t"]=="P"]
def box(r):
    m=np.abs(np.array(r["cf"][3:]).reshape(3,3)); e=m@np.array(r["s"])/2; c=np.array(r["cf"][:3]); return c-e,c+e
for r in P: r["lo"],r["hi"]=box(r)
V=[r for r in P if r["tr"]<.9]; vlo=np.array([r["lo"] for r in V]); vhi=np.array([r["hi"] for r in V])
print("== invisible collidable parts, share of box filled by visible boxes < 15%")
sk=("Vent","05_","12_","07_BlackWater","L3TalkBarrier")
for r in P:
    if r["tr"]>=.9 and r.get("cc") and not r["p"].startswith(("Ventilation","05_","12_","MartyMarkers")):
        lo,hi=np.maximum(vlo,r["lo"]),np.minimum(vhi,r["hi"]); d=np.clip(hi-lo,0,None); vol=np.prod(np.clip(d,.0,None)+.02*(d>0),1).max(); a=np.prod(r["hi"]-r["lo"]+.02)
        if vol/a<.15 and np.prod(r["s"])>1: print(f"{vol/a:.2f}",r["p"][-80:],np.round(r["cf"][:3],1),r["s"])
def group(p):
    q=p.split("."); return ".".join(q[:3]) if q[0]=="06_Props" and q[1]!="BigPlant" else ".".join(q[:4])
G=collections.defaultdict(list)
for r in V:
    if r["p"].startswith(("06_Props","15_R45","04_")):
        # same-named siblings share a path: split by position cluster
        G[group(r["p"])].append(r)
def cluster(L):
    L=sorted(L,key=lambda r:-np.prod(r["s"])); out=[]
    for r in L:
        for c in out:
            if np.all(r["lo"]<=c[1]+.3) and np.all(r["hi"]>=c[0]-.3): c[0]=np.minimum(c[0],r["lo"]); c[1]=np.maximum(c[1],r["hi"]); c[2].append(r); break
        else: out.append([r["lo"].copy(),r["hi"].copy(),[r]])
    return out
items=[(k,*c) for k,L in G.items() for c in cluster(L)]
print("items",len(items))
floor=[-280,-292.5,-280.8]
print("== floating: gap to the nearest thing below, .08 to 3 studs, for props near a floor")
for k,lo,hi,L in items:
    if re.search("Pipe|Tray|Sign|Lamp|Light|Riser|Link|Outlet|Duct|Run|HB|Gauge|Phone|Junction|Louvre|Hook|Reel|Eyewash|Ext|Plate|Lane|Roof|Services|Switch|Trolley",k): continue
    ids={id(r) for r in L}; ov=(vlo[:,0]<hi[0]-.05)&(vhi[:,0]>lo[0]+.05)&(vlo[:,2]<hi[2]-.05)&(vhi[:,2]>lo[2]+.05)&(vhi[:,1]<=lo[1]+.4)
    t=[V[i]["hi"][1] for i in np.where(ov)[0] if id(V[i]) not in ids]
    g=lo[1]-max(t) if t else 99
    if g>.08 or g<-.3: print(f"{g:.2f}",k,np.round((lo+hi)/2,1),np.round(hi-lo,1))
print("== overlaps between props (>12% of the smaller, depth>.25)")
n=0
for i in range(len(items)):
    a=items[i]
    for j in range(i+1,len(items)):
        b=items[j]; d=np.minimum(a[2],b[2])-np.maximum(a[1],b[1])
        if d.min()>.25:
            s=min(np.prod(a[2]-a[1]),np.prod(b[2]-b[1])); f=np.prod(d)/s
            if f>.12 and not re.search("Pipe|Tray|Run|Link|Outlet|Duct|Riser|Services|Lane|HB|Dressing",a[0]+b[0]): n+=1; print(f"{f:.2f}",a[0],"|",b[0],np.round((np.maximum(a[1],b[1])+np.minimum(a[2],b[2]))/2,1),np.round(d,1))
print("overlaps",n)
