"""Run python tasks/R53_pipe_test.py. No Studio connection or network required."""
from pathlib import Path
import json, subprocess, sys, tempfile
from R53_pipe_clearance import Pipe, witnesses
from R53_pipe_validate import AREAS
import numpy as np

def part(name,x,y,z,kind="run",r=1,h=4,axis=(1,0,0)):
    return dict(path=name,c=[x,y,z],x=axis,y=[0,1,0],r=r,h=h,kind=kind)

run=part("run",0,0,0)
def hit(other):
    return witnesses(Pipe(run),Pipe(other))
assert not hit(part("touch",0,2,0))
assert not hit(part("flat ends",8.1,0,0))
assert hit(part("concentric",0,0,0,"flange",1.5,.1))["classification"]=="expected joint"
assert not hit(part("near",0,2.2,0))
flange=part("wide",0,2.2,0,"flange",1.5,.1)
assert hit(flange)["axis_overlap_studs"]==.3
assert hit(part("cross",0,0,0,axis=(0,0,1)))
bend=Pipe(part("elbow",0,0,0,"bend",1,2))
assert witnesses(bend,Pipe(part("inside",0,0,0,axis=(0,0,1))))
assert witnesses(bend,Pipe(part("socket",6,-1,0)))["classification"]=="expected joint"
assert not witnesses(bend,Pipe(part("clear",0,0,3,axis=(1,0,0))))
print("9 geometry checks passed")
tee=part("tee",4.5,0,0,axis=(0,0,1))
assert hit(tee)["interior_margin_studs"]==.25
assert not hit(part("short",5.001,0,0,axis=(0,0,1)))
assert hit(part("collar",4,0,0,"collar",1.5,.2))["classification"]=="expected joint"
assert hit(part("next",8,0,0))["classification"]=="expected joint"
assert witnesses(bend,Pipe(part("flange",2,-1,0,"flange",1.6,.1)))["classification"]=="expected joint"
assert witnesses(bend,Pipe(part("end",0,0,4.5,axis=(0,0,1))))["classification"]=="inspect"
rng=np.random.default_rng(5311)
rot=np.linalg.qr(rng.normal(size=(3,3)))[0]
def rotated(row):
    return Pipe({**row,"c":rot@row["c"],"x":rot@row["x"]})
assert witnesses(rotated(run),rotated(tee))["interior_margin_studs"]==.25
print("7 new geometry checks passed")
found=0
grid=np.indices((25,25,25)).reshape(3,-1).T/24
for i in range(80):
    def random_pipe():
        return Pipe(part(str(i),*rng.uniform(-2,2,3),r=rng.uniform(.2,1.5),
                         h=rng.uniform(.1,3),axis=rng.normal(size=3)))
    a,b=random_pipe(),random_pipe()
    lo,hi=np.maximum(a.lo,b.lo),np.minimum(a.hi,b.hi)
    if np.any(hi<=lo):
        continue
    points=lo+grid*(hi-lo)
    margin=np.minimum(a.margin(points),b.margin(points)).max()
    if margin>.001:
        found+=1
        result=witnesses(a,b)
        assert result and result["interior_margin_studs"]>=margin-.001,(i,margin,result)
assert found>0
print("Detected all",found,"sampled overlaps in 80 pairs")
with tempfile.TemporaryDirectory() as tmp:
    p=Path(tmp)/"mock.json"
    snap=dict(place=96605018559143,version=1,areas={**dict.fromkeys(AREAS,0),"HallRack":2},lighting={},duplicates={},sharedNormal=[],
              expected=dict(pipes=2,groups=1,sharedNormal=0),capturedUTC="mock",
              skipped={k:dict(total=0,RailMitre90__Galv=0) for k in AREAS},
              groups=[dict(area="HallRack",variant="BW5_P_PaintGrey",material="Plastic",count=2)],
              pipes=[{**r,"path":"HallRack."+r["path"]} for r in (run,flange)],
              status={"rbxassetid://125483026191785":"Failure","rbxassetid://114753993522269":"None"},
              variants={"BW5_P_PaintGrey":dict(base="Metal",tile=6,maps=dict(
                  NormalMap="rbxassetid://125483026191785",ColorMap="rbxassetid://114753993522269",
                  RoughnessMap="",MetalnessMap=""))})
    p.write_text(json.dumps(snap),encoding="utf-8-sig")
    def run_script(name):
        return subprocess.check_output([sys.executable,Path(__file__).with_name(name),p],text=True)
    output=run_script("R53_pipe_manifest.py")
    for expected in ("GROUP mismatch","1 0 0 0 None True","0 0 1 1 Failure False","missing or ambiguous"):
        assert expected in output,output
    assert json.loads(run_script("R53_pipe_clearance.py"))["intersections"][0]["second"]=="HallRack.wide"
    for bad,reason in [({**snap,"pipes":snap["pipes"][:1]},"count mismatch"),
                       ({**snap,"areas":{**snap["areas"],"Entry.Services":-1}},"Missing area")]:
        p.write_text(json.dumps(bad),encoding="utf-8")
        for script in ("R53_pipe_clearance.py","R53_pipe_manifest.py"):
            r=subprocess.run([sys.executable,Path(__file__).with_name(script),p],capture_output=True,text=True)
            assert r.returncode and reason in r.stderr,r.stderr
    print("Snapshot tests passed")
