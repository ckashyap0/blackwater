"""R56: per prop kind: meshes, triangles, texture sizes, lowest and area-weighted px/stud. Reads texel.csv."""
import csv, re, collections, os
H=os.path.dirname(os.path.abspath(__file__)); g=collections.OrderedDict(); tot=0
for r in csv.DictReader(open(os.path.join(H,"texel.csv"),encoding="utf-8"),delimiter="|"):
    p=r["example"].split("."); k=None
    for q in reversed(p[:-1]): k=re.sub(r"[_ ]?\d+$","",q); break
    e=g.setdefault(k,dict(m=0,t=0,px=[],tx=set(),fin=set(),err=0,ex=".".join(p[:-1])))
    if r["tris"].startswith("ERR"): e["err"]+=1; continue
    t=int(r["tris"]); tot+=t*int(r["count"]); e["m"]+=1; e["t"]+=t; e["fin"].add(r["finish"] if r["finish"].startswith(("SA","V:")) else r["finish"])
    if r["px_per_stud"]: e["px"].append((float(r["px_per_stud"]),float(r["surface"]))); e["tx"].add(r["colormap"].split("x")[0])
print("total rendered triangles",tot,"kinds",len(g))
for k,e in g.items():
    lo=min((p for p,_ in e["px"]),default=0); w=sum(p*s for p,s in e["px"])/max(sum(s for _,s in e["px"]),.01) if e["px"] else 0
    print(f"{k}|m{e['m']}|t{e['t']}|lo{lo:.0f} avg{w:.0f}|{'/'.join(sorted(e['tx']))}|{','.join(sorted(e['fin']))[:70]}|err{e['err']}|{e['ex'][:60]}")
