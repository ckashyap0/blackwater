# R91 (Dec 29, Ryan: 'when Marty screams the teeth look so unrealistic compared to anything else, we need next level').
# A whole mouth instead of a row of flat spikes: wet gums that climb between the teeth, uneven human teeth that go wrong (too long, too sharp, a second
# row coming in behind), roots showing, stains at the gum line, a ridged palate and a tongue. Our own model, all of it code. No blood.
# Armature space of BW_MartyScream (metres, front = -Y). Everything rides UpperTeeth or LowerTeeth, like the old piece.
import bpy,sys,math,numpy as np
from mathutils import Vector,Matrix
rng=np.random.default_rng(12)
SRC='/home/claude/icon/BW_MartyScream_Dec12.blend'
def fbm(x,y,z=0,o=4,s=0):
    from mathutils import noise
    v=0;a=1;f=1;t=0
    for i in range(o): v+=a*noise.noise(Vector((x*f+s,y*f-s*1.7,z*f+s*.3)));t+=a;a*=.5;f*=2.03
    return v/t
def ss(a,b,x):
    x=min(1,max(0,(x-a)/(b-a)));return x*x*(3-2*x)
OFF=0;LAST=[]
class Arch:
    # a parabola-like dental arch: s = signed arc length from the middle
    def __init__(s,front,half,depth):
        s.pts=[];n=400
        for i in range(-n,n+1):
            u=i/n;x=half*math.sin(u*math.pi/2*.96)/math.sin(math.pi/2*.96);y=front+depth*(1-math.cos(u*math.pi/2*.96))/(1-math.cos(math.pi/2*.96))
            s.pts.append((x,y))
        s.P=np.array(s.pts);d=np.r_[0,np.cumsum(np.hypot(*np.diff(s.P,axis=0).T))];s.S=d-d[n];s.L=s.S[-1]
    def at(s,q):
        x=np.interp(q,s.S,s.P[:,0]);y=np.interp(q,s.S,s.P[:,1]);e=.0008
        dx=np.interp(q+e,s.S,s.P[:,0])-np.interp(q-e,s.S,s.P[:,0]);dy=np.interp(q+e,s.S,s.P[:,1])-np.interp(q-e,s.S,s.P[:,1])
        l=math.hypot(dx,dy) or 1;t=Vector((dx/l,dy/l,0));return Vector((x,y,0)),t,Vector((t.y,-t.x,0)) # point, along, outward
V,F,Mt,Grp,Att,UV=[],[],[],[],[],[] # attribute: (kind-specific t, random tone, extra)
def grid(P,close,mat,grp,att):
    b=len(V);R=len(P);C=len(P[0])
    for r in range(R):
        for c in range(C): V.append(P[r][c]);Grp.append(grp);Att.append(att(r,c))
    for r in range(R-1):
        for c in range(C if close else C-1):
            d=(c+1)%C;F.append((b+r*C+c,b+r*C+d,b+(r+1)*C+d,b+(r+1)*C+c));Mt.append(mat)
    # a flat island per piece, its true size, seam down the back
    n=C if close else C-1;mr=R//3 if close else 0
    cu=np.r_[0,np.cumsum([max((P[q][(c+1)%C]-P[q][c]).length for q in(mr,R//2)) for c in range(n)])];rv=np.r_[0,np.cumsum([np.mean([(P[q+1][c]-P[q][c]).length for c in range(C)]) for q in range(R-1)])]
    global OFF
    for q in range(R-1):
        for c in range(n):UV.append([(cu[c]+OFF,rv[q]),(cu[c+1]+OFF,rv[q]),(cu[c+1]+OFF,rv[q+1]),(cu[c]+OFF,rv[q+1])])
    LAST[:]=[cu,rv,OFF];OFF+=cu[-1]+.01
    return b,R,C
UP=Arch(-.1500,.0385,.0375);LO=Arch(-.1455,.0335,.0340)
# kind, width mm, length mm, thick mm. his own: read from the middle outwards, right then left, so no two sides match
K=dict(I=('incisor',9.0,17.5,5.6),i=('incisor',7.0,16.0,5.0),C=('canine',7.6,25.0,6.6),P=('premolar',6.9,17.0,6.6),p=('premolar',7.0,14.0,7.0),M=('molar',9.5,10.5,8.6))
def row(side,up):
    seq='IiCPpM'
    out=[];s=.0002
    for n,k in enumerate(seq):
        kind,w,l,d=K[k]
        if not up: w*=.74 if n<2 else .86;l*=.80 if n<2 else .84;d*=.86
        j=rng.normal(0,1,6)
        w*=(1+.05*j[0]);l*=(1+.10*j[1])
        w*=.001*.985;l*=.001;d*=.001
        out.append(dict(s=side*(s+w/2+.00012),w=w,l=l,d=d,kind=kind,rot=7.5*j[2]*(1.2 if n in(1,3) else .7),lean=3.2*j[3],push=.00075*j[4]*(1.5 if n==1 else 1),drop=.0010*j[5],n=n,seed=rng.uniform(0,99),tone=rng.uniform(0,1),chip=rng.uniform(0,1)))
        s+=w+.00025+max(0,rng.normal(0,.00035))
    return out
def tooth(t,arch,up,zgum,inward=0,scale=1,mat=0,grp='UpperTeeth'):
    p,al,ou=arch.at(t['s']);sg=-1 if up else 1
    al=(Matrix.Rotation(math.radians(t['rot']),3,'Z')@al);ou=(Matrix.Rotation(math.radians(t['rot']),3,'Z')@ou)
    c=p+ou*(t['push']-inward)
    w,l,d=t['w']*scale,t['l']*scale,t['d']*scale;root=.0052*scale;Nr,Nc=14,12;R=[]
    kind=t['kind'];ch=t['chip']
    for r in range(Nr):
        q=r/(Nr-1);h=-root+(l+root)*q                 # height from the gum line, root first
        k=max(0,h/l)
        neck=.86+.14*ss(-.2,.20,h/l) if h<l*.3 else 1 # pinched at the neck
        if kind=='incisor':
            ww=w*neck*(1.05-.05*k-.40*ss(.60,1.03,k));dd=d*neck*(1-.45*k-.46*ss(.30,1,k));ex=3.0
        elif kind=='canine':
            ww=w*neck*(1.06-.10*k-.92*ss(.26,1.07,k)**1.15);dd=d*neck*(1-.10*k-.86*ss(.30,1.05,k));ex=2.1
        elif kind=='premolar':
            ww=w*neck*(1.05-.05*k-.80*ss(.40,1.06,k));dd=d*neck*(1-.05*k-.76*ss(.42,1.05,k));ex=2.3
        else:
            ww=w*neck*(1+.05*math.sin(k*3)-.34*ss(.6,1.02,k));dd=d*neck*(1-.32*ss(.6,1.02,k));ex=2.9
        bend=(.10 if kind!='canine' else .17)*l*k*k    # the tip comes back in
        ring=[]
        for a in range(Nc):
            th=2*math.pi*a/Nc;ca,sa=math.cos(th),math.sin(th)
            x=ww/2*math.copysign(abs(ca)**(2/ex),ca);y=dd/2*math.copysign(abs(sa)**(2/ex),sa)
            if y>0 and kind in('incisor','canine'): y*=1+.10*math.cos(ca*math.pi*1.5)*(1-k) # lobes down the front
            hh=h
            if q>.80: # the edge: worn, nicked, never straight
                e=ss(.80,1,q);u=x/(w/2)
                n1=fbm(u*2.6,t['seed'],0,3);cusp=0
                if kind=='incisor': cusp=-.10*l*abs(u-(.35 if ch>.5 else -.3))**1.2-(.10*l if ch>.62 and u>.2 else 0)
                if kind in('premolar','molar'): cusp=.10*l*(math.cos(u*3.6+(1 if y>0 else 0))-.6)
                hh+=e*(l*.17*n1+cusp)
            z=zgum+sg*(hh+t['drop'])
            b=1+.03*fbm(x*260,h*200,t['seed'],3)
            v=c+al*(x*b)+ou*(y*b-bend)+Vector((0,0,z))
            v+=al*(math.tan(math.radians(t['lean']))*h)
            ring.append(v)
        R.append(ring)
    g=lambda r,cc:(max(0,min(1,(-root+(l+root)*r/(Nr-1))/l)),t['tone'],0)
    b,rr,cc=grid(R,True,mat,grp,g)
    m=sum(R[-1],Vector())/Nc+Vector((0,0,sg*l*.012));V.append(m);Grp.append(grp);Att.append((1,t['tone'],0))
    for a in range(Nc):F.append((b+(rr-1)*cc+a,b+(rr-1)*cc+(a+1)%cc,len(V)-1));Mt.append(mat);cu,rv,of=LAST;UV.append([(cu[a]+of,rv[-1]),(cu[a+1]+of,rv[-1]),((cu[a]+cu[a+1])/2+of,rv[-1]+d*.25)])
def gum(arch,teeth,up,zgum,grp,over,back):
    # one sheet: from under the lip, down to the margin round every tooth, across between them, and in over the palate (or down to the floor)
    sg=-1 if up else 1;Nu=90;L=arch.L*1.02;cs=sorted(teeth,key=lambda t:t['s']);edges=[]
    P=[];info=[]
    def marg(s): # how far the gum reaches toward the tip here (0 at the middle of a tooth, up between them) and how full it is
        best=min(cs,key=lambda t:abs(t['s']-s));u=(s-best['s'])/(best['w']/2);k=min(1,abs(u))
        rec=.0010+.0012*max(0,fbm(best['seed'],3.1)) # receded here and there
        return .0040*k**3.0-rec*(1-k**2),k,best
    for i in range(Nu+1):
        s=-L+2*L*i/Nu;p,al,ou=arch.at(np.clip(s,-arch.L,arch.L));m,k,b=marg(s);e=abs(s)/L
        jug=(1-min(1,k)**2)*.0011                   # the root under the gum
        d=b['d']/2;ln=[]
        prof=[]
        H=over
        for v in(1,.86,.70,.54,.40,.28,.18,.10,.04): # labial face, top to margin
            h=-H*v+m*(1-v)**1.4
            out=d*.80+.0016*math.sin(min(1,(1-v)*1.15)*math.pi)+jug*math.sin(v*math.pi)*1.2-.0010*(1-v)-.0045*ss(.72,1,v)
            prof.append((h,out,v))
        prof.append((m,d*.80+.0004,0));prof.append((m+.0003,d*.30*(1 if k>.86 else .55),-.02)) # rolls over the edge, in against the tooth
        prof.append((m*.7,-d*.45,-.05));prof.append((m*.6-.0006,-d*1.02-.0006,-.1))
        for v in(.12,.26,.42,.60,.80,1): # in to the middle line
            prof.append(('in',v,-v))
        for h,out,v in prof:
            if h=='in':
                w=out;c0=p-ou*(d*1.1);mid=Vector((0,np.interp(e,[0,1],[arch.P[:,1].min()+.011,back]),0))
                q=c0.lerp(mid,w)
                dep=(over*1.12 if up else over*.95)*(math.sin(min(1,w*1.25)*math.pi/2)**.8)
                if up: dep-=.0012*math.cos(w*math.pi*1.0)*0
                rug=(.0008*math.sin(q.y*1500+fbm(q.x*160,q.y*160)*3.2)*ss(.10,.35,w)*(1-ss(.65,1,w)) if up else .0006*fbm(q.x*400,q.y*400))
                z=zgum+sg*(-dep+rug)
                x=q+Vector((0,0,z))
            else:
                x=p+ou*(out)+Vector((0,0,zgum+sg*h))
            f=.00028*fbm(x.x*420,x.y*420,x.z*420,3)
            ln.append(x+ou*f)
        P.append(ln);info.append((m,k))
    C=len(P[0]);lab=[max(0,1-abs(j-9)/9) for j in range(C)]
    grid(P,False,1,grp,lambda r,c:(lab[c],info[r][1],1 if c>12 else 0))
def tongue():
    Nr,Nc=26,22;R=[]
    for r in range(Nr):
        q=r/(Nr-1);y=-.1295+.0630*q
        half=.0205*math.sqrt(max(0,1-(1-min(1,q/.42))**2.6))*(1+.10*q)+.0002;th=.0078*math.sqrt(max(0,1-(1-min(1,q/.30))**2.2))+.0002
        zc=1.8455+.0125*ss(.1,.95,q)+.0018*math.sin(q*7);ring=[]
        for a in range(Nc):
            t=2*math.pi*a/Nc;x=half*math.cos(t);z=th*math.sin(t)
            if z>0:
                z*=1-.42*math.exp(-(x/(half*.16+1e-5))**2)*ss(.08,.4,q); z+=.0016*abs(math.cos(t))**3 # groove, sides curled up
                z+=.00045*fbm(x*520,y*520,0,3)
            ring.append(Vector((x+.0014*math.sin(q*5),y,zc+z)))
        R.append(ring)
    b,rr,cc=grid(R,True,2,'LowerTeeth',lambda r,c:(r/(Nr-1),max(0,math.sin(2*math.pi*c/Nc)),0))
    m=sum(R[0],Vector())/Nc-Vector((0,.0006,0));V.append(m);Grp.append('LowerTeeth');Att.append((0,.5,0))
    for a in range(cc):F.append((b+(a+1)%cc,b+a,len(V)-1));Mt.append(2);cu,rv,of=LAST;UV.append([(cu[a+1]+of,0),(cu[a]+of,0),((cu[a]+cu[a+1])/2+of,-.002)])
ZU,ZL=1.8800,1.8400
up=row(1,True)+row(-1,True);lo=row(1,False)+row(-1,False)
for t in up:tooth(t,UP,True,ZU)
for t in lo:tooth(t,LO,False,ZL,grp='LowerTeeth')
# the second row, coming in behind: small, thin, crooked, only some of them
for side,n in((1,1),(1,3),(-1,0),(-1,2),(-1,4)):
    b=[t for t in up if t['n']==n and t['s']*side>0][0]
    t=dict(b,s=b['s']+side*.003,kind='canine',w=.0052,d=.0046,l=.0125+.002*rng.normal(),rot=rng.normal(0,18),lean=rng.normal(0,9),push=0,drop=0,seed=rng.uniform(0,99),tone=.9);tooth(t,UP,True,ZU-.0012,inward=.0088)
for side,n in((1,0),(-1,1),(1,3)):
    b=[t for t in lo if t['n']==n and t['s']*side>0][0]
    t=dict(b,s=b['s']+side*.0025,kind='canine',w=.0046,d=.0042,l=.0105,rot=rng.normal(0,18),lean=rng.normal(0,9),push=0,drop=0,seed=rng.uniform(0,99),tone=.95);tooth(t,LO,False,ZL+.0008,inward=.0080,grp='LowerTeeth')
gum(UP,up,True,ZU,'UpperTeeth',.0135,-.088);gum(LO,lo,False,ZL,'LowerTeeth',.0125,-.090);tongue()
def build():
    me=bpy.data.meshes.new('Teeth');me.from_pydata([v[:] for v in V],[],F);o=bpy.data.objects.new('NewTeeth',me);bpy.context.scene.collection.objects.link(o)
    for i,p in enumerate(me.polygons):p.material_index=Mt[i];p.use_smooth=True
    a=me.attributes.new('A','FLOAT_VECTOR','POINT')
    for i,x in enumerate(Att):a.data[i].vector=x
    for g in('UpperTeeth','LowerTeeth'):
        vg=o.vertex_groups.new(name=g);vg.add([i for i,x in enumerate(Grp) if x==g],1,'REPLACE')
    ul=me.uv_layers.new(name='UVMap')
    for p,u in zip(me.polygons,UV):
        for li,q in zip(p.loop_indices,u):ul.data[li].uv=(q[0]*4,q[1]*4)
    import bmesh;bm=bmesh.new();bm.from_mesh(me)
    # outward normals: closed bits by recalc, the gum sheets by hand (their labial face looks out)
    n=[f for f in bm.faces if f.material_index!=1];bmesh.ops.recalc_face_normals(bm,faces=n)
    for grp in(0,1):
        fs=[f for f in bm.faces if f.material_index==1 and (Grp[f.verts[0].index]=='UpperTeeth')==(grp==0)]
        f=min(fs,key=lambda f:f.calc_center_median().y+abs(f.calc_center_median().x))
        if f.normal.y>0:
            for q in fs:q.normal_flip()
    bm.to_mesh(me);bm.free();return o
