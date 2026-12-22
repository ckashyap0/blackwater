"""Analyse a read-only lure snapshot. Distances are studs. No Studio access."""
import json
import sys
from pathlib import Path
import numpy as np

KEYS = "DosingLure1 DosingLure2 SumpLure HatchLure DosingLampSwitch SumpLampSwitch HatchLampSwitch DosePump DosingSkid".split()


def transform(part):
    v = np.asarray(part["frame"], float)
    r = v[3:].reshape(3, 3)
    if not np.isfinite(v).all() or not np.allclose(r.T @ r, np.eye(3), atol=1e-4):
        raise ValueError(part["path"])
    return v[:3], r


def surface(point, part):
    c, r = transform(part)
    half = np.asarray(part["size"])/2
    local = r.T @ (point-c)
    near = np.clip(local, -half, half)
    if np.all(abs(local) < half):
        i = np.argmin(half-abs(local))
        near[i] = np.copysign(half[i],local[i])
    return c+r@near


def label(face, size):
    i,j = {"Front":(0,1),"Back":(0,1),"Top":(0,2),"Bottom":(0,2),
           "Left":(2,1),"Right":(2,1)}[face]
    wh = np.array([size[i],size[j]])
    spare = np.array([.683,.282])-wh
    return dict(size=wh.tolist(),spare=spare.round(5).tolist(),fits=bool(min(spare)>=-1e-7))


def panels(data, parts, pump):
    # Distances recover the first non-skipped world hit along each pixel ray.
    seen=set()
    out=[]
    hidden=[i for i,o in parts.items() if not o["query"] and
            np.linalg.norm(surface(pump,o)-pump)<5]
    for g in data["grids"]:
        normal=np.array(g["out"],float)
        origin=np.array(g["origin"],float)
        if tuple(normal) not in {(1,0,0),(-1,0,0),(0,0,1),(0,0,-1)} or tuple(normal) in seen:
            raise ValueError("invalid ray directions")
        seen.add(tuple(normal))
        if not np.allclose(origin,pump+3*normal,rtol=0,atol=.00003):
            raise ValueError("ray origin")
        if len(g["runs"])!=g["count"] or g["samples"]!=1089:
            raise ValueError("truncated grid")
        values=[]
        for count,idx,depth,x,y,z in g["runs"]:
            if not 1<=count<=1089-len(values) or (idx not in parts and idx not in (0,-1,-2)):
                raise ValueError("bad ray run")
            values.extend([(idx,depth,x,y,z)]*count)
        if len(values)!=1089 or not np.isfinite(values).all():
            raise ValueError("bad ray count")
        if sum(v[0]==-2 for v in values)!=g.get("blocked",0):
            raise ValueError("blocked sample count")
        pix=np.array(values).reshape(33,33,5)
        right=np.cross([0,1,0],normal)
        best={}
        # 12 x 11 samples span 1.375 x 1.25. Require the whole rectangle on one part.
        for y in range(23):
            for x in range(22):
                patch=pix[y:y+11,x:x+12]
                idx=int(patch[0,0,0])
                if idx<=0 or not np.all(patch[:,:,0]==idx):
                    continue
                dist=patch[:,:,1]
                if dist.min()<.055 or dist.max()>6 or np.ptp(dist)>.001:
                    continue
                if np.max(abs(patch[:,:,2:]-normal))>.001:
                    continue
                o=parts[idx]
                if o.get("transparency",0)>=.95:
                    continue
                center=origin-normal*dist.mean()+right*((x+5.5-16)/8)+np.array([0,(y+5-16)/8,0])
                cost=np.linalg.norm(center-pump)

                # Never convert collision geometry into placement approval.
                reasons=["sample spacing and visible surface require inspection"]
                if o["class"]!="Part":
                    reasons.append("collision only: "+str(o.get("collision","unknown")))
                if not o["query"]:
                    reasons.append("candidate has CanQuery off")
                if hidden:
                    reasons.append("non-query parts nearby")
                row=dict(id=idx,query=o["query"],collide=o.get("collide"),part=o["path"],center=center.tolist(),normal=normal.tolist(),
                         status="unproven",reasons=reasons,queryOff=hidden,
                         straight=(center+normal*2.5).tolist(),
                         angled=(center+normal*2.3+right*1.35+[0,.3,0]).tolist())
                best.setdefault(idx,{})[x,y]=(cost,row)
        # Adjacent valid windows share samples. Keep one representative per region.
        for windows in best.values():
            regions=[]
            while windows:
                seed=next(iter(windows))
                stack=[seed]
                closest=windows.pop(seed)
                while stack:
                    x,y=stack.pop()
                    for point in ((x-1,y),(x+1,y),(x,y-1),(x,y+1)):
                        if point in windows:
                            stack.append(point)
                            trial=windows.pop(point)
                            if trial[0]<closest[0]:
                                closest=trial
                regions.append(closest)
            out.extend(row for _,row in sorted(regions,key=lambda v:v[0])[:3])
    if len(seen)!=4:
        raise ValueError("missing ray grid")
    return out


def inspect(data):
    if str(data["place"])!="96605018559143":
        raise ValueError("wrong place")
    for key in ("parts","lights","labels","attachments","grids"):
        if len(data[key])!=data["expected"][key]:
            raise ValueError("truncated "+key)
    parts={o["id"]:o for o in data["parts"]}
    if len(parts)!=len(data["parts"]):
        raise ValueError("duplicate index")
    for k in ("labels","attachments","lights"):
        if any(obj["owner"] not in parts for obj in data[k]):
            raise ValueError("unknown owner")
    fixtures={}
    for key in KEYS:
        rows=data["refs"][key]
        if len(rows)!=1 or data["expected"]["refs"][key]!=1:
            raise ValueError("missing or duplicate "+key)
        if key!="DosingSkid":
            fixtures[key]=parts[rows[0]["id"]]
    pump=transform(fixtures["DosePump"])[0]
    results=dict(version=data["version"],utc=data["utc"],fixtures={},
                 panelCandidates=panels(data,parts,pump))
    results["scan"]=[dict(out=g["out"],skipped=g.get("skipped",[]),
                          blocked=g.get("blocked",0)) for g in data["grids"]]
    if any(g["blocked"] for g in results["scan"]):
        results["warning"]="Blocked rays at transparency skip limit. Coverage unproven."
    fixtures["PlannedDosingBay"]=None
    for key,target in fixtures.items():
        if target:
            p,r=transform(target)
        else:
            p,r=np.array(data["bay"]),np.eye(3)
        is_switch=key.endswith("Switch") or not target
        size=np.array([.743333,1.39,.83] if is_switch else [.91,1.598333,.796667])
        # Lamp is anchored by lens centre. Switch assumes existing rear plane.
        shift=np.array([0,.079167,.416667-.398333])
        if is_switch:
            back=target["size"][2]/2 if target else 0
            shift=np.array([0,.131667,back-size[2]/2])
        center=p+r@shift
        report=dict(anchor=p.tolist(),rotation=r.tolist(),nearby=[],
                    tiltDeg=round(float(np.degrees(np.arccos(np.clip(r[1,1],-1,1)))),4),
                    facing=(-r[:,2]).tolist(),gaps="unproven until wall direction confirmed")
        if key!="DosePump":
            report.update(outlineSize=size.tolist(),outlineCenter=center.tolist())
        if not target:
            report["assumption"]="position only, trial local -Z front at wall"
        for idx,o in parts.items():
            q=surface(p,o)
            distance=np.linalg.norm(q-p)
            pos,rot=transform(o)
            inside=np.all(abs(rot.T@(p-pos))<=np.array(o["size"])/2+2e-5)
            if distance>3.00002 and o is not target and not inside:
                continue
            item=dict(id=idx,path=o["path"],distance=round(float(distance),5),nearest=q.tolist(),
                      size=o["size"],localCenter=(r.T@(pos-p)).tolist(),
                      lights=[v for v in data["lights"] if v["owner"]==idx],
                      attachments=[v for v in data["attachments"] if v["owner"]==idx],
                      labels=[dict(g,**label(g["face"],o["size"])) for g in data["labels"] if g["owner"]==idx])
            if inside:
                item["warning"]="inside bounds, check by eye"
            if key!="DosePump":
                extent=abs(r.T@rot)@(np.array(o["size"])/2)
                rel=r.T@(pos-center)
                gaps=abs(rel)-extent-size/2
                item["axisGaps"]=gaps.round(5).tolist()
                item["possibleOverlap"]=bool(max(gaps)<0)
                item["backToNearFace"]=round(float(rel[2]-extent[2]-size[2]/2),5)
            report["nearby"].append(item)
        results["fixtures"][key]=report
    return results


if __name__=="__main__":
    print(json.dumps(inspect(json.loads(Path(sys.argv[1]).read_text(encoding="utf-8-sig"))),indent=2,allow_nan=False))
