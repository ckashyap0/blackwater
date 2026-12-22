"""Offline nominal envelope intersections. Input is the read-only R53 pipe snapshot."""
import itertools, json, sys
from pathlib import Path
import numpy as np
from scipy.optimize import minimize
from R53_pipe_validate import validate

EPS = 0.001

class Pipe:
    def __init__(self, row):
        self.path, self.kind = row["path"], row["kind"]
        self.r, self.h = row["r"], row["h"]
        self.c, self.x, self.y = (np.array(row[k], dtype=float) for k in ("c","x","y"))
        self.x /= np.linalg.norm(self.x)
        self.bend = self.kind == "bend"
        if self.bend:
            self.y -= (self.y@self.x)*self.x
            self.y /= np.linalg.norm(self.y)
            # Local sockets (1,-.5),(-.5,1) in diameters. Curvature radius 1.5D.
            self.o = self.c + 2*self.r*(self.x+self.y)
            t = np.linspace(0,np.pi/2,65)[:,None]
            self.axis = self.o - 3*self.r*(np.cos(t)*self.x + np.sin(t)*self.y)
        else:
            self.axis = self.c + np.array([[-self.h],[self.h]])*self.x
        self.lo, self.hi = self.axis.min(0)-self.r, self.axis.max(0)+self.r

    def margin(self, p):
        if self.bend:
            q = p-self.o
            x,y = q@self.x,q@self.y
            z = q@np.cross(self.x,self.y)
            return np.minimum(np.minimum(-x,-y),self.r-np.hypot(np.hypot(x,y)-3*self.r,z))
        q = p-self.c
        t = q@self.x
        return np.minimum(self.h-np.abs(t),self.r-np.linalg.norm(q-t[:,None]*self.x,axis=1))

def joint(a,b):
    if a.bend and b.bend:
        return False
    if b.bend:
        a,b=b,a
    if a.bend:
        for p,t in ((a.axis[0],a.y),(a.axis[-1],a.x)):
            if abs(t@b.x)<.999999 or np.linalg.norm(np.cross(b.c-p,t))>EPS:
                continue
            axial=(b.c-p)@t
            if b.kind in ("flange","collar") and abs(axial)<=b.h+EPS:
                return True
            if abs(axial-b.h)<=EPS and abs(a.r-b.r)<=EPS:
                return True
        return False
    if abs(a.x@b.x)<.999999 or np.linalg.norm(np.cross(a.c-b.c,a.x))>EPS:
        return False
    gap=abs((a.c-b.c)@a.x)-a.h-b.h
    return gap<=EPS and (abs(gap)<=EPS or "run" in (a.kind,b.kind) and a.kind!=b.kind)

def volume_samples(pipe):
    t=np.linspace(0,np.pi/2,33)[:,None,None]
    angle=np.arange(16)[None,:,None]*np.pi/8
    radial=np.cos(t)*pipe.x+np.sin(t)*pipe.y
    center=pipe.o-3*pipe.r*radial
    offset=pipe.r*(np.cos(angle)*radial+np.sin(angle)*np.cross(pipe.x,pipe.y))
    return np.vstack([(center+scale*offset).reshape(-1,3) for scale in (.5,.94)])

def witnesses(a,b):
    if np.any(np.minimum(a.hi,b.hi)-np.maximum(a.lo,b.lo)<-EPS):
        return None
    expected=joint(a,b)
    # Project each sample onto the other axis. Include the interior crossing
    # of nonparallel straight axes, and midpoints of overlapping parallel spans.
    pairs=[]
    for u,v in ((a,b),(b,a)):
        if v.bend:
            dist=np.linalg.norm(u.axis[:,None]-v.axis,axis=2)
            p,q=u.axis,v.axis[dist.argmin(1)]
        else:
            p=np.vstack([u.axis,u.c]) if not u.bend else u.axis
            q=v.c+np.clip((p-v.c)@v.x,-v.h,v.h)[:,None]*v.x
        pairs.extend(zip(p,q) if u is a else zip(q,p))
    if not a.bend and not b.bend:
        if abs(a.x@b.x)>.999999:
            t=(b.c-a.c)@a.x
            mid=(max(-a.h,t-b.h)+min(a.h,t+b.h))/2
            pairs.append((a.c+mid*a.x,b.c+(mid-t)*a.x))
        else:
            s,t=np.linalg.lstsq(np.column_stack((a.x,-b.x)),b.c-a.c,rcond=None)[0]
            pairs.append((a.c+np.clip(s,-a.h,a.h)*a.x,b.c+np.clip(t,-b.h,b.h)*b.x))
    p,q=np.array(pairs).transpose(1,0,2)
    depths=a.r+b.r-np.linalg.norm(p-q,axis=1)
    if depths.max()<=-EPS and not (a.bend or b.bend):
        return None
    # A positive axis overlap alone can be a false hit at a flat end.
    # Require a point strictly inside both analytic volumes.
    candidates=np.vstack([p,q,(p+q)/2,(p*b.r+q*a.r)/(a.r+b.r)])
    for pipe in (a,b):
        if pipe.bend:
            candidates=np.vstack([candidates,volume_samples(pipe)])
    margins=np.minimum(a.margin(candidates),b.margin(candidates))
    best=candidates[margins.argmax()]
    depth=float(margins.max())
    # Maximise the radius of a ball inside both finite solids. Straight
    # cylinders have convex feasible sets. Bend refinement is local only.
    def constraints(z):
        point=z[None,:3]
        return [a.margin(point)[0]-z[3], b.margin(point)[0]-z[3]]
    if not expected:
        sol=minimize(lambda z:-z[3],np.r_[best,depth],method="SLSQP",
                     constraints={"type":"ineq","fun":constraints},
                     options={"ftol":1e-9,"maxiter":80})
        # Recheck the actual point even if the solver stopped early.
        value=min(a.margin(sol.x[None,:3])[0],b.margin(sol.x[None,:3])[0])
        if value>depth:
            best,depth=sol.x[:3],float(value)
    if depth<=EPS and not expected:
        return None
    return dict(first=a.path,second=b.path,classification="expected joint" if expected else "inspect",
                axis_overlap_studs=round(float(depths.max()),4),
                interior_margin_studs=round(max(0.,depth),4),point=best.round(5).tolist())

if __name__=="__main__":
    data=json.loads(Path(sys.argv[1]).read_text(encoding="utf-8-sig"))
    validate(data)
    pipes=[Pipe(row) for row in data["pipes"]]
    if not pipes:
        raise SystemExit("No pipe geometry in snapshot")
    hits=[hit for a,b in itertools.combinations(pipes,2) if (hit:=witnesses(a,b))]
    hits.sort(key=lambda h:-h["interior_margin_studs"])
    print(json.dumps(dict(areas=data["areas"],tested=len(pipes),skipped=data["skipped"],
                          intersections=[h for h in hits if h["classification"]=="inspect"],
                          joints=[h for h in hits if h["classification"]=="expected joint"]),indent=2))
