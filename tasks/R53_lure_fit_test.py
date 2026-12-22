from copy import deepcopy
from R53_lure_fit import inspect, KEYS, label

def part(i, x=0, dims=(.5,.24,.2)):
    return dict(path="Shared.Name",id=i,size=list(dims),query=True,
                frame=[x,0,0,1,0,0,0,1,0,0,0,1], **{"class":"Part"})

def grid(n):
    return dict(out=n,origin=[3*i for i in n],runs=[[1089,0,0,0,0,0]],samples=1089,count=1)

d=dict(place='96605018559143',version=1,utc=1,parts=[part(i) for i in range(1,9)],
       lights=[dict(owner=1)],labels=[dict(owner=2,face='Right')],attachments=[dict(owner=1)],
       refs={k:[dict(id=i+1)] for i,k in enumerate(KEYS)},bay=[-88,-275.6,-30.9],
       grids=[grid(n) for n in ([1,0,0],[-1,0,0],[0,0,1],[0,0,-1])])
d["parts"] += [part(9,5,(10,.1,.1)),part(10,-88,(1,1,1)),part(11,2)]
d["parts"][-2]["frame"][1:3]=[-275.6,-30.9]
d["parts"][-1].update({"class":"MeshPart","collision":"Hull"})
d["expected"]={k:len(d[k]) for k in ("parts","lights","labels","attachments","grids")}
d["expected"]["refs"]={k:1 for k in KEYS}
g=d["grids"][0]
# A single MeshPart with two narrow panels separated by a gap.
g["runs"]=[[10,11,2,1,0,0],[13,0,0,0,0,0],[10,11,2,1,0,0]]*33
g["count"]=99
assert not inspect(d)["panelCandidates"]
g.update(runs=[[1089,11,2,.98,.199,0]],count=1)
assert not inspect(d)["panelCandidates"]
g.update(runs=[[1089,11,.04,1,0,0]])
assert not inspect(d)["panelCandidates"]
g.update(runs=[[1089,11,2,1,0,0]])
r=inspect(d)
assert len(r["panelCandidates"])==1 and r["panelCandidates"][0]["status"]=="unproven"
d["parts"][-1]["query"]=False
face=inspect(d)["panelCandidates"][0]
assert not face["query"] and face["status"]=="unproven" and "candidate has CanQuery off" in face["reasons"]
d["parts"][-1]["query"]=True
rows={o["id"]:o for o in r["fixtures"]["DosingLure1"]["nearby"]}
assert rows[9]["distance"]==0 and "possibleOverlap" in rows[9]
assert rows[1]["lights"] and rows[1]["attachments"] and not rows[1]["labels"]
assert not rows[2]["lights"] and rows[2]["labels"][0]["size"]==[.2,.24]
assert r["fixtures"]["PlannedDosingBay"]["nearby"][0]["id"]==10
for width,ok in ((.5,True),(.683,True),(.684,False)):
    obj=label("Front",[width,.282,1])
    assert obj["fits"]==ok and obj["spare"][1]==0
assert label("Top",[.683,4,.282])["fits"]
for key in ("parts","lights","labels","attachments","grids","runs","refs"):
    case=deepcopy(d)
    if key=="runs": case["grids"][0]["runs"].pop()
    elif key=="refs": case["refs"]["DosePump"].append(dict(id=4))
    else: case[key].pop()
    try: inspect(case)
    except ValueError: continue
    raise AssertionError(key)
print("PASS gaps, tilt, clearance, unproven mesh, query off, duplicate paths, long conduit, bay, labels, truncation")
import subprocess
import json
import numpy as np
capture=json.loads(subprocess.check_output(["texlua","tasks/R53_lure_fit_test.lua","json"]))
report=inspect(capture)
assert report["scan"][0]["skipped"][0]["rays"]==1089
assert not report["scan"][0]["skipped"][0]["collide"]
assert abs(report["panelCandidates"][0]["center"][0]-2.87654)<1e-6
g.update(runs=[[12,11,2,1,0,0],[9,0,0,0,0,0],[12,11,2,1,0,0]]*11+
              [[12,11,3,1,0,0],[9,0,0,0,0,0],[12,11,3,1,0,0]]*22,count=99)
assert len(inspect(d)["panelCandidates"])==3
g.update(runs=[[1089,-2,0,0,0,0]],count=1,blocked=1089)
assert "Blocked" in inspect(d)["warning"]
d["parts"].append(part(12,0,(12,10,8)))
d["expected"]["parts"]+=1
d["parts"][0]["frame"][3:]=[0,-1,0,1,0,0,0,0,1]
fixture=inspect(d)["fixtures"]["DosingLure1"]
assert fixture["tiltDeg"]==90 and fixture["facing"]==[0,0,-1] and "unproven" in fixture["gaps"]
assert np.allclose(fixture["outlineCenter"],[-.079167,0,.018334])
rows={o["id"]:o for o in fixture["nearby"]}
assert rows[12]["distance"]==4 and rows[12]["warning"]=="inside bounds, check by eye"
assert rows[9]["axisGaps"]==[-.505,-.72,-.43] and rows[9]["possibleOverlap"]
assert rows[9]["backToNearFace"]==-.46667
print("PASS transparency skip to real analyser, blocked rays, separate regions, deep bounds, rotated gaps")

