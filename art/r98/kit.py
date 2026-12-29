from geo import *
import random
R={}
def item(f): R[f.__name__]=f; return f
def new(n): return Item(n)
BEAD=[(-.03,.0),(-.03,.05),(0,.08),(.03,.05),(.03,0)]
def reeds(o0,n,w,z,h):  # n half-round reeds side by side, each w wide
    P=[]
    for i in range(n):
        for j in range(6): a=pi*j/5; P.append((o0+w*(i+.5)-w*.5*cos(a),z+h*sin(a)))
    return P
def panelrun(L,name):
    p=new(name); h=L/2
    p.extrude('Dark',[(0,0),(.42,0),(.42,.5),(.38,.58),(.32,.62),(.32,.78),(.26,.84),(.2,.86),(0,.86)],-h,h)
    p.box('Dark',-h,h,.8,6.35,-.02,.14,0)
    p.extrude('Ivory',[(0,6.3),(.2,6.3),(.24,6.36),(.24,6.42),(.4,6.5),(.46,6.56),(.46,6.64),(.4,6.7),(0,6.7)],-h,h)
    n=max(1,round(L/4.1)); w=L/n
    for i in range(n):
        x0=-h+i*w+.32; x1=-h+(i+1)*w-.32
        p.frame('Dark',x0,1.25,x1,5.95,[(.0,.13),(.0,.26),(-.07,.32),(-.14,.3),(-.2,.22),(-.26,.2),(-.3,.13)][::1])
        p.box('Dark',x0+.55,x1-.55,1.8,5.4,.1,.27,.1,1)
        p.frame('Ivory',x0+.42,1.67,x1-.42,5.53,[(-.025,.13),(-.025,.17),(.025,.17),(.025,.13)])
    return p
def cornice(L,name):
    p=new(name); h=L/2
    # y measured down from the ceiling (0)
    p.extrude('Dark',[(0,0),(1.15,0),(1.15,-.16),(1.02,-.2),(.92,-.34),(.72,-.46),(.62,-.5),(.62,-.86),(.34,-.9),(.28,-1.0),(.28,-1.25),(0,-1.25)],-h,h)
    n=int(L/.62); w=L/n
    for i in range(n): x=-h+(i+.5)*w; p.box('Dark',x-.17,x+.17,-.8,-.52,.58,.82,0)
    p.extrude('Ivory',[(.26,-1.04),(.34,-1.04),(.34,-1.16),(.26,-1.16)],-h,h); p.extrude('Ivory',[(1.12,-.05),(1.19,-.05),(1.19,-.12),(1.12,-.12)],-h,h)
    return p
for n,L in (('L1',29.7),('L2',23.7),('Rear',81.7),('RearR',11.7),('Right',90.)):
    R['Panel'+n]=(lambda L=L,n=n: panelrun(L,'Panel'+n))
for n,L in (('Side',90.),('Rear',81.7),('RearM',8.6),('RearR',11.7),('Front',102.)):
    R['Cornice'+n]=(lambda L=L,n=n: cornice(L,'Cornice'+n))
@item
def Pilaster():
    p=new('Pilaster')
    p.box('Dark',-1.25,1.25,0,1.0,0,1.05,.05); p.box('Dark',-1.15,1.15,1.0,1.25,0,.95,.06)
    p.sweep('Gray',[(-.98,0),(-.98,.62)]+[(-.86+.344*i+dx,z) for i in range(5) for dx,z in ((0,.72),(.05,.72),(.1,.6),(.172,.56),(.244,.6),(.294,.72))]+[(.98,.62),(.98,0)],[(0,1.2),(0,16.6)])
    for y in (6.55,16.55): p.box('Ivory',-1.12,1.12,y,y+.16,0,.84,.03)
    for i,(w,z) in enumerate(((1.02,.8),(1.12,.92),(1.24,1.05))): p.box('Dark',-w,w,16.75+i*.42,17.14+i*.42,0,z,.04)
    p.box('Dark',-1.24,1.24,17.95,18.75,0,.95,.03)
    for i in range(7): # small fan on the capital
        a=radians(-54+18*i); p.box('Ivory',-.035,.035,.18,.72,.8,.99,.015,M=T(0,15.6,-.08)@RZ(math.degrees(a)))
    return p
@item
def Portal():
    p=new('Portal'); W=8.0; H=15.05
    U=[(W,0),(W,H),(-W,H),(-W,0)]
    pr=[(0,-1.2),(0,.46),(.06,.52),(.3,.52),(.34,.44)]+reeds(.36,4,.13,.44,.09)+[(.9,.44),(.94,.32),(1.16,.32),(1.16,-.05)]
    p.sweep('Dark',[(-a,z) for a,z in pr],U)
    for a,z in ((.18,.52),(1.05,.32)): p.sweep('Ivory',[(-a-.045,z-.01),(-a-.045,z+.05),(-a+.045,z+.05),(-a+.045,z-.01)],U)
    for sx in (-1,1):
        M=T(sx*9.55)
        p.box('Dark',-.42,.42,0,1.1,-.05,.75,.05,M=M)
        p.sweep('Gray',[(-.36,0),(-.36,.36)]+[(-.3+.2*i+dx,z) for i in range(3) for dx,z in ((0,.44),(.04,.44),(.1,.34),(.16,.44))]+[(.36,.36),(.36,0)],[(0,1.1),(0,17.2)],M=M)
        for i in range(3): p.box('Dark',-.38-.04*i,.42,17.2+.36*i,17.52+.36*i,-.05,.5+.12*i,.03,M=M@Matrix.Scale(sx*-1 if False else 1,4))
        p.box('Ivory',-.4,.4,1.1,1.22,-.05,.56,.02,M=M); p.box('Ivory',-.4,.4,17.06,17.18,-.05,.52,.02,M=M)
        for i in range(4): # speed lines beside the floor display
            x0,x1=3.0,7.55-.55*i; a,b=(x0,x1) if sx>0 else (-x1,-x0); y=14.35-.36*i
            p.box('Ivory',a,b,y-.045,y+.045,.0,.09,.02)
        for i in range(3): # stepped wings beside the name plate
            x0,x1=5.15,8.7-.75*i; a,b=(x0,x1) if sx>0 else (-x1,-x0); y=16.75+.62*i
            p.box('Dark',a,b,y-.2,y+.2,-.05,.2+.07*i,.04); p.box('Ivory',a,b,y-.03,y+.03,.1,.24+.07*i,.012)
    p.frame('Dark',-4.72,16.23,4.72,18.67,[(0,.0),(0,.26),(.06,.32),(.16,.32),(.22,.24),(.3,.24),(.3,0)])
    p.frame('Ivory',-4.72,16.23,4.72,18.67,[(.24,.2),(.24,.29),(.3,.29),(.3,.2)])
    p.frame('Dark',-2.52,12.83,2.52,14.47,[(0,0),(0,.3),(.05,.34),(.16,.34),(.2,.26),(.2,0)])
    p.box('Steel',-8,8,.0,.12,-1.25,.5,.03)
    for i in range(6): p.box('Steel',-7.9,7.9,.11,.15,-1.1+.27*i,-1.0+.27*i,0)
    return p
@item
def LiftPier():
    p=new('LiftPier')
    p.box('Dark',-1.12,1.12,0,1.3,0,.62,.05)
    p.sweep('Gray',[(-1.02,0),(-1.02,.2)]+[(-.94+.376*i+dx,z) for i in range(5) for dx,z in ((0,.3),(.05,.3),(.12,.17),(.188,.13),(.256,.17),(.326,.3))]+[(1.02,.2),(1.02,0)],[(0,1.3),(0,16.4)])
    p.box('Ivory',-1.06,1.06,1.3,1.44,0,.42,.02); p.box('Ivory',-1.06,1.06,16.3,16.44,0,.42,.02)
    for i in range(4): w=1.0-.2*i; p.box('Dark',-w,w,16.5+.5*i,16.95+.5*i,0,.34+.1*(3-i),.04); p.box('Ivory',-w,w,16.93+.5*i,17.0+.5*i,0,.3+.1*(3-i),.01)
    return p
@item
def EndPanel():
    p=new('EndPanel'); h=4.05
    p.box('Dark',-h,h,0,1.3,0,.5,.05); p.box('Dark',-h,h,1.3,18.9,0,.12,0); p.box('Ivory',-h,h,1.3,1.42,0,.4,.02)
    p.frame('Dark',-h+.35,2.0,h-.35,18.3,[(0,.1),(0,.34),(-.1,.4),(-.24,.36),(-.34,.24),(-.42,.1)])
    for i in range(3): d=.95+.34*i; p.frame('Ivory',-h+d,2.6+.34*i,h-d,17.7-.34*i,[(-.035,.1),(-.035,.17),(.035,.17),(.035,.1)])
    # a tall fan
    for i in range(9):
        a=-60+15*i; L=3.0-.0*abs(i-4); p.box('Steel',-.05,.05,.7,L-.18*abs(i-4),.12,.24,.02,M=T(0,12.2,0)@RZ(a))
    for r in (.62,): p.lathe('Ivory',[(0,.0),(r,.0),(r,.1),(r-.1,.16),(0,.16)],20,M=T(0,12.2,.1)@RX(90),a0=0)
    for i in range(3): p.box('Gray',-.62+.45*i,-.28+.45*i,4.1,11.2-.0*i,.1,.28,.08,2)
    return p
@item
def CabinSide():
    p=new('CabinSide'); h=4.45
    p.box('Dark',-h,h,0,10.6,-.02,.06,0); p.box('Steel',-h,h,0,.9,0,.14,.03)
    for i in range(3):
        x0=-h+.12+i*2.93; x1=x0+2.76
        p.box('Gray',x0,x1,1.05,4.3,.04,.17,.07,2); p.box('Gray',x0,x1,4.9,10.4,.04,.17,.07,2)
        p.frame('Ivory',x0+.28,5.2,x1-.28,10.1,[(-.02,.15),(-.02,.195),(.02,.195),(.02,.15)])
    p.tube('Steel',[(-h+.3,4.6,.12),(-h+.3,4.6,.42),(-h+.5,4.6,.5),(h-.5,4.6,.5),(h-.3,4.6,.42),(h-.3,4.6,.12)],.085,10)
    for x in (-1.5,1.5): p.tube('Steel',[(x,4.6,.1),(x,4.6,.5)],.05,8)
    return p
@item
def Gate():
    p=new('Gate'); h=7.7; n=16; w=2*h/n
    for y in (.0,9.25): p.box('Steel',-h,h,y,y+.28,-.14,.14,.05)
    for i in range(n+1): x=-h+i*w; p.box('Dark',x-.05,x+.05,.2,9.3,-.05,.05,.02); p.lathe('Steel',[(0,.0),(.07,.05),(0,.24)],6,c=(x,9.5,0))
    L=9.0/3
    for i in range(n):
        for j in range(3):
            y0=.28+j*L
            for a,b,z in (((-h+i*w,y0),(-h+(i+1)*w,y0+L),.075),((-h+(i+1)*w,y0),(-h+i*w,y0+L),-.075)):
                dx=b[0]-a[0];dy=b[1]-a[1];l=math.hypot(dx,dy); p.box('Dark',-.035,.035,0,l,-.015,.015,0,M=T(a[0],a[1],z)@RZ(-math.degrees(math.atan2(dx,dy))))
    return p
def beam(L,name):
    p=new(name); h=L/2
    p.extrude('Dark',[(-1.15,0),(-1.15,-.3),(-1.0,-.36),(-.86,-.6),(-.86,-1.12),(-.7,-1.2),(-.62,-1.34),(.62,-1.34),(.7,-1.2),(.86,-1.12),(.86,-.6),(1.0,-.36),(1.15,-.3),(1.15,0)],-h,h)
    for z in (-.34,.34): p.box('Ivory',-h,h,-1.39,-1.32,z-.04,z+.04,0)
    return p
R['BeamX']=lambda: beam(101.4,'BeamX'); R['BeamZ']=lambda: beam(89.6,'BeamZ')
@item
def BeamBoss():
    p=new('BeamBoss')
    for i,(w,y) in enumerate(((1.5,-1.38),(1.15,-1.52),(.8,-1.66))): p.box('Dark',-w,w,y-.14,y+.1,-w,w,.05)
    p.lathe('Ivory',[(.55,-1.78),(.5,-1.86),(.3,-1.9),(0,-1.92)],20); p.lathe('Dark',[(.2,-1.88),(.16,-2.05),(0,-2.12)],14)
    return p
@item
def Chandelier():
    p=new('Chandelier')
    p.lathe('Dark',[(0,0),(2.6,0),(2.6,-.12),(2.35,-.2),(2.3,-.32),(1.7,-.36),(1.6,-.5),(.9,-.54),(.7,-.72),(.22,-.8),(.12,-.95)],40)
    p.lathe('Ivory',[(2.46,-.15),(2.5,-.2),(2.42,-.24)],40)
    p.lathe('Steel',[(.09,-.9),(.09,-1.75),(.2,-1.8),(.24,-1.92),(.09,-2.02),(.09,-2.4)],14)
    for r,y,h in ((2.3,-2.55,.62),(1.62,-3.2,.55),(.98,-3.78,.48)):
        p.lathe('Glow',[(r-.1,y-.02),(r-.06,y-h*.5),(r-.16,y-h+.02)],40)
        p.lathe('Glow',[(r-.16,y-h+.04),(r-.55,y-h-.02)],40)
        for q in (y,y-h): p.lathe('Dark',[(r-.14,q-.05),(r,q-.05),(r,q+.05),(r-.14,q+.05),(r-.14,q-.05)],40)
        for i in range(16):
            a=2*pi*i/16; p.box('Steel',-.03,.03,y-h,y,r-.07,r+.05,.012,M=RY(360*i/16))
        for i in range(4): a=2*pi*i/4+.4; p.tube('Steel',[(0,y+.15,0),((r-.1)*sin(a),y,(r-.1)*cos(a))],.03,6)
    p.lathe('Dark',[(.0,-4.22),(.3,-4.26),(.42,-4.34),(.3,-4.46),(.12,-4.56),(.16,-4.68),(0,-4.8)],18); p.tube('Steel',[(0,-2.3,0),(0,-4.3,0)],.07,8)
    return p
@item
def Sconce():
    p=new('Sconce')
    for i,(w,a,b,z) in enumerate(((.5,-1.5,1.35,.1),(.36,-1.75,1.6,.18),(.2,-2.0,1.85,.26))): p.box('Dark' if i!=1 else 'Ivory',-w,w,a,b,0,z,.03)
    p.lathe('Glow',[(.22,-.42),(.4,-.2),(.62,.25),(.82,.8)],20,c=(0,.1,.2),a0=-pi/2,a1=pi/2)
    for i in range(7): a=radians(-84+28*i); p.tube('Steel',[((r+.03)*sin(a),.1+y,.2+(r+.03)*cos(a)) for r,y in ((.2,-.46),(.4,-.2),(.62,.25),(.84,.86))],.026,6)
    p.lathe('Dark',[(0,-.75),(.1,-.7),(.18,-.55),(.3,-.42),(.24,-.36),(0,-.36)],16,c=(0,.1,.22))
    p.lathe('Dark',[(.8,.76),(.87,.76),(.87,.84),(.8,.84),(.8,.76)],20,c=(0,.1,.2),a0=-pi/2,a1=pi/2)
    return p
def tuft(u,v,s,d): a=(u+v)/s; b=(u-v)/s; return d*abs(sin(pi*a)*sin(pi*b))**.38
@item
def Sofa():
    p=new('Sofa'); W=5.0
    p.box('Leather',-W+.35,W-.35,.55,1.25,-1.05,1.0,.08,2)
    for i in range(3): # seat cushions
        x0=-4.05+2.7*i; x1=x0+2.68
        def f(u,v,x0=x0,x1=x1):
            e=min(1,12*min(u,1-u,v,1-v)); return (x0+(x1-x0)*u,1.62+.42*e**.35+.05*sin(pi*u)*sin(pi*v),1.02-1.98*v+0)
        p.grid('Leather',f,18,14); p.box('Leather',x0+.01,x1-.01,1.2,1.68,-.95,1.02,.1,2)
    def back(u,v):
        x=-W+.3+(2*W-.6)*u; y=1.5+2.55*v; e=min(1,9*min(v,1-v)); roll=.0
        return (x,y,-.62-.18*v+tuft(x,y-1.5,1.24,.19)*e)
    p.grid('Leather',back,98,26); p.box('Leather',-W+.3,W-.3,.7,4.05,-1.2,-.72,.12,2)
    p.tube('Leather',[(-W+.3,4.05,-.95),(W-.3,4.05,-.95)],.34,18)
    for sx in (-1,1):
        x=sx*(W-.4); p.box('Leather',x-.36,x+.36,.55,2.7,-1.15,1.06,.12,2)
        p.tube('Leather',[(x,2.78,-1.15),(x,2.78,1.1)],.44,20); 
        p.lathe('Steel',[(0,.0),(.12,.03),(.15,0)],12,M=T(x,2.78,1.11)@RX(90))
        for k in range(9): p.lathe('Steel',[(0,.03),(.035,.015),(.045,0)],8,M=T(x+.42*cos(pi*k/8)*1.0,2.78+.0-(-.0)+.0-.0+ -(.42*sin(pi*k/8)) if False else 2.78+.34*sin(2*pi*k/9),1.11)@RX(90)) if False else None
        for z in (-.85,.8): p.lathe('Steel',[(0,0),(.12,0),(.1,.12),(.17,.3),(.2,.5),(.2,.6)],14,c=(sx*(W-.6),0,z))
    for j in range(1,5): # buttons sit in the dimples
        for i in range(-9,10):
            x=.62*i; y=1.5+.62*j
            if (i+j)%2==0 and abs(x)<W-.6 and y<3.8: p.lathe('Leather',[(0,.05),(.05,.035),(.07,0)],8,M=T(x,y,-.62-.18*(y-1.5)/2.55+.01)@RX(90))
    p.box('Ivory',-W+.4,W-.4,.6,.68,1.0,1.03,.01)
    return p
@item
def PhoneTable():
    p=new('PhoneTable')
    p.lathe('Dark',[(0,0),(1.0,0),(1.0,.12),(.86,.2),(.8,.32),(.5,.38),(.3,.5),(.22,.8),(.2,1.5),(.27,1.62),(.2,1.74),(.22,2.3),(.42,2.62),(.7,2.78),(.7,2.86)],28,flute=0)
    for y in (.16,1.62): p.lathe('Ivory',[(.98 if y<1 else .25,y-.03),(1.03 if y<1 else .3,y),(.98 if y<1 else .25,y+.03)],28)
    p.lathe('Marble',[(0,2.86),(1.2,2.86),(1.26,2.92),(1.26,3.04),(1.2,3.1),(0,3.1)],40); p.lathe('Ivory',[(1.25,2.94),(1.29,2.98),(1.25,3.02)],40)
    y=3.1 # telephone
    p.lathe('Lacquer',[(0,y),(.52,y),(.52,y+.08),(.44,y+.14),(.34,y+.3),(.28,y+.5),(.3,y+.58),(0,y+.62)],4*6,flute=4,fd=.12)
    M=T(0,y+.3,-.3)@RX(-58)
    p.lathe('Ivory',[(0,.02),(.27,.02),(.27,.06),(.22,.08),(0,.08)],24,M=M@T(0,0,0)); p.lathe('Lacquer',[(0,.08),(.09,.08),(.08,.12),(0,.12)],14,M=M)
    for i in range(10): a=radians(30+30*i); p.lathe('Lacquer',[(0,.086),(.03,.086),(.03,.07)],8,M=M@T(.165*sin(a),0,.165*cos(a)))
    for x in (-.2,.2): p.box('Lacquer',x-.05,x+.05,y+.55,y+.76,-.1,.1,.03)
    p.tube('Lacquer',[(-.5,y+.72,0),(-.42,y+.84,0),(-.2,y+.88,0),(.2,y+.88,0),(.42,y+.84,0),(.5,y+.72,0)],[.07,.08,.065,.065,.08,.07],10)
    for x in (-.52,.52): p.lathe('Lacquer',[(.12,-.08),(.17,-.04),(.15,.06),(.05,.1)],14,c=(x,y+.7,0)); 
    P=[(.45+.03*cos(i*1.3),y+.05+.0,.1+.02*i) if False else (.5+.16*sin(i*.33)+.03*cos(i*1.57),y+.045+.03*sin(i*1.57)+.0,.1+.028*i) for i in range(26)]; p.tube('Lacquer',P,.018,5)
    return p
@item
def Urn():
    p=new('Urn')
    p.box('Dark',-.95,.95,0,.35,-.95,.95,.06); p.box('Ivory',-.87,.87,.35,.42,-.87,.87,.02)
    p.lathe('Marble',[(0,.42),(.72,.42),(.74,.52),(.5,.62),(.36,.8),(.4,.95),(.62,1.1),(.84,1.5),(.98,2.0),(1.02,2.4),(.92,2.62),(.8,2.7),(.86,2.78),(1.1,2.86),(1.12,2.96),(.98,3.0),(.86,2.9),(.8,2.6),(0,2.55)],60,flute=20,fd=.035)
    for r,y in ((1.025,2.42),(1.115,2.91)): p.lathe('Ivory',[(r-.03,y-.04),(r+.025,y),(r-.03,y+.04)],40)
    rnd=random.Random(8)
    def br(q,d,l,r,dep):
        P=[q]; n=5
        for i in range(n): d=(d+Vector((rnd.uniform(-.16,.16),rnd.uniform(-.02,.12),rnd.uniform(-.16,.16)))).normalized(); q=q+d*l/n; P.append(q)
        rr=[r*(1-.55*i/n) for i in range(n+1)]; p.tube('Bone',P,rr,5 if dep else 6)
        if dep<3:
            for k in range(2 if dep else 3): i=rnd.randint(2,n); dd=(d+Vector((rnd.uniform(-.75,.75),rnd.uniform(.0,.5),rnd.uniform(-.75,.75)))).normalized(); br(P[i],dd,l*rnd.uniform(.5,.72),rr[i]*.75,dep+1)
    for i in range(5): a=2*pi*i/5; br(Vector((.25*sin(a),2.5,.25*cos(a))),Vector((.34*sin(a),1,.34*cos(a))).normalized(),2.7+.5*rnd.random(),.075,0)
    return p
@item
def Desk(): # x = along the desk, +z = the guest side
    p=new('Desk'); L=6.0; D=1.8
    def stad(k,y0,y1,d,seg=14): # rounded-end slab
        t=bmesh.new(); pts=[]
        r=D+d; hx=L+d-r
        for sx,a0 in ((1,0),(-1,pi)):
            for i in range(seg+1): a=a0-pi/2+pi*i/seg; pts.append((sx*hx+r*cos(a),r*sin(a)))
        lo=[t.verts.new((x,y0,z)) for x,z in pts]; hi=[t.verts.new((x,y1,z)) for x,z in pts]; n=len(pts)
        for i in range(n): t.faces.new((lo[i],lo[(i+1)%n],hi[(i+1)%n],hi[i]))
        t.faces.new(lo); f=t.faces.new(hi); bmesh.ops.recalc_face_normals(t,faces=t.faces); bmesh.ops.bevel(t,geom=[e for e in t.edges if abs(e.verts[0].co.y-e.verts[1].co.y)<1e-5],offset=.035,segments=1,affect='EDGES'); p.merge(k,t); return pts
    stad('Dark',0,.45,-.12); stad('Ivory',.45,.53,-.16); stad('Dark',.53,3.35,-.3); stad('Ivory',3.35,3.43,-.18); stad('Dark',3.43,3.62,-.1); stad('Marble',3.62,3.88,.14)
    r=D-.3; hx=L-.3-r; per=[] # reeded front, all the way round
    n=int(2*hx/.24)
    for sz in (1,-1):
        for i in range(n+1): per.append((-hx+2*hx*i/n,sz*r))
    m=int(pi*r/.24)
    for sx in (1,-1):
        for i in range(1,m): a=-pi/2+pi*i/m; per.append((sx*(hx+r*cos(a)),r*sin(a)))
    for i,(x,z) in enumerate(per):
        if z>0 and any(abs(x-c)<1.02 for c in (-3.1,0,3.1)): continue
        p.lathe('Gray',[(.1,.6),(.1,3.3)],8,c=(x,0,z))
    for c in (-3.1,0,3.1):
        p.box('Dark',c-1.0,c+1.0,.6,3.3,r-.02,r+.14,.05); 
        for q in (.16,.3,.44): p.frame('Ivory',c-1+q,.6+q,c+1-q,3.3-q,[(-.02,r+.12),(-.02,r+.17),(.02,r+.17),(.02,r+.12)])
    y=3.88
    # lamp
    M=T(-4.0,y,-.1); p.lathe('Steel',[(0,0),(.5,0),(.5,.06),(.4,.1),(.14,.16),(.07,.3),(.06,1.1),(.12,1.16),(.06,1.24),(.05,1.5)],24,M=M)
    p.lathe('Shade',[(.18,1.72),(.4,1.66),(.72,1.42),(.8,1.2)],28,M=M); p.lathe('Steel',[(0,1.8),(.06,1.78),(.2,1.7)],16,M=M); p.lathe('Steel',[(.78,1.18),(.83,1.18),(.83,1.23),(.78,1.23)],28,M=M)
    # bell
    M=T(3.4,y,.7); p.lathe('Dark',[(0,0),(.34,0),(.34,.07),(.28,.1)],24,M=M); p.lathe('Steel',[(.3,.11),(.29,.18),(.22,.3),(.1,.36),(0,.37)],24,M=M); p.lathe('Steel',[(.035,.36),(.035,.44),(.07,.45),(.06,.5),(0,.51)],10,M=M)
    # open register and pen
    M=T(-.6,y,.35)@RY(6)
    for sx in (-1,1): p.grid('Paper',lambda u,v,sx=sx:(sx*(.02+.95*u),.05+.16*sin(pi*min(1,u*1.0))**.6*(1-.55*u),.68-1.36*v),12,2,M=M)
    p.box('Dark',-1.02,1.02,0,.05,-.74,.74,.015,M=M)
    for sx in (-1,1):
        for i in range(7): p.box('Lacquer',sx*.2 if sx>0 else -.82,.82 if sx>0 else -.2,.178-.0,.186,-.5+.15*i,-.49+.15*i,0,M=M)
    p.tube('Lacquer',[(1.25,.05,.4),(1.5,.06,-.35)],[.02,.045],8,M=M); p.lathe('Lacquer',[(0,0),(.2,0),(.2,.1),(.1,.2),(.1,.26),(0,.26)],14,M=T(1.4,y,-.35))
    return p
@item
def KeyRack(): # hangs on the wall behind the desk, bottom at y=0
    p=new('KeyRack'); W=3.3; H=4.6; nx,ny=8,5
    p.box('Dark',-W,W,0,H,0,.12,0); p.frame('Dark',-W,0,W,H,[(-.02,0),(-.02,.8),(.06,.86),(.2,.86),(.26,.74),(.26,0)]); p.frame('Ivory',-W,0,W,H,[(.1,.85),(.1,.89),(.16,.89),(.16,.85)])
    for i in range(1,nx): x=-W+2*W*i/nx; p.box('Gray',x-.03,x+.03,0,H,.1,.76,0)
    for j in range(1,ny): y=H*j/ny; p.box('Gray',-W,W,y-.03,y+.03,.1,.76,0)
    rnd=random.Random(3)
    for i in range(nx):
        for j in range(ny):
            x=-W+2*W*(i+.5)/nx; y=H*j/ny; p.box('Ivory',x-.12,x+.12,y+.0-.05 if j else .03,y+.05 if j else .1,.74,.8,.008)
            q=rnd.random()
            if q<.55: # key on its hook
                M=T(x,y+.62,.7)@RZ(rnd.uniform(-7,7)); p.tube('Steel',[(0,.12,-.5),(0,.1,0),(0,.16,.04)],.014,5,M=M); p.lathe('Steel',[(.07,-.012),(.1,0),(.07,.012),(.045,0),(.07,-.012)],12,M=M@T(0,0,0)@RX(90)); p.box('Steel',-.014,.014,-.36,-.09,-.012,.012,0,M=M); p.box('Steel',.0,.08,-.36,-.3,-.01,.01,0,M=M); p.box('Lacquer',-.09,.09,-.34,-.06,.03,.05,.01,M=M@T(.02,-.05,0)@RZ(9))
            elif q<.8: 
                for k in range(rnd.randint(1,3)): p.box('Paper',x-.3,x+.3,y+.05+.035*k,y+.075+.035*k,.12,.66,0,M=T(x,0,.4)@RY(rnd.uniform(-5,5))@T(-x,0,-.4))
    for i,(w,z) in enumerate(((2.8,.7),(2.0,.6),(1.2,.5))): p.box('Dark',-w,w,H+.26+.3*i,H+.54+.3*i,0,z,.04)
    p.box('Ivory',-2.0,2.0,H+.68,H+.74,.55,.63,.01)
    return p
@item
def BoardFrame(): # around a 12 x 16 board, centre at the origin
    p=new('BoardFrame'); a,b=5.96,7.95
    p.frame('Dark',-a,-b,a,b,[(-.05,0),(-.05,.24),(.04,.3),(.1,.3),(.14,.42),(.3,.46),(.46,.42),(.5,.3),(.62,.28),(.7,.18),(.7,0)])
    for o,z in ((.02,.29),(.56,.29)): p.frame('Ivory',-a,-b,a,b,[(o-.04,z-.03),(o-.04,z+.04),(o+.04,z+.04),(o+.04,z-.03)])
    p.frame('Dark',-a,-b,a,b,[(.0,-1.05),(.0,.02),(.64,.02),(.64,-1.05)])
    for sx in (-1,1):
        for sy in (-1,1): # stepped corners
            for i in range(3): q=.95-.26*i; x=sx*(a+.3); y=sy*(b+.3); p.box('Dark' if i!=1 else 'Ivory',x-q*.55,x+q*.55,y-q*.55,y+q*.55,0,.5+.06*i,.03)
    for i in range(3): w=2.6-.7*i; p.box('Dark',-w,w,-b-.75-.24*(i+1)+.24,-b-.75+.02-.24*i+.2,0,.36-.08*i,.03)
    return p
@item
def PictureLight():
    p=new('PictureLight')
    for x in (-2.4,2.4): p.tube('Steel',[(x,0,-.5),(x,.22,-.2),(x,.26,.1),(x,.1,.3)],.05,8); p.lathe('Steel',[(0,.0),(.2,.0),(.16,.08),(0,.1)],14,M=T(x,0,-.52)@RX(90))
    p.lathe('Lacquer',[(.2,-4.2),(.24,-4.18),(.24,4.18),(.2,4.2)],16,a0=radians(-140),a1=radians(140),M=RZ(90)@RY(90))
    for x in (-4.2,4.2): p.lathe('Steel',[(0,-.05),(.26,-.05),(.26,.05),(0,.05)],16,M=T(x,0,0)@RZ(90))
    return p
@item
def Window(): # opening 7 x 10, centre at the origin, z=0 at the room face of the wall
    p=new('Window'); a,b=3.5,5.0
    p.frame('Dark',-a,-b,a,b,[(0,-1.1),(0,.2),(.08,.28),(.2,.28),(.26,.2),(.44,.2),(.5,.1),(.62,.1),(.62,0)])
    p.frame('Ivory',-a,-b,a,b,[(.1,.27),(.1,.33),(.18,.33),(.18,.27)])
    p.extrude('Ivory',[(0,-b-.02),(.7,-b-.02),(.76,-b-.08),(.76,-b-.2),(.66,-b-.26),(0,-b-.3)],-a-.7,a+.7)
    for i in range(2): p.box('Dark',-a-.4+.5*i,a+.4-.5*i,-b-.56-.22*i,-b-.3-.22*i,0,.42-.12*i,.03)
    z0,z1=-1.12,-.86
    for x in (-1.2,1.2): p.box('Dark',x-.09,x+.09,-b,b,z0,z1,.02)
    for y in (-2.2,2.4): p.box('Dark',-a,a,y-.09,y+.09,z0,z1,.02)
    for x in (-2.35,2.35): p.box('Dark',x-.05,x+.05,2.4,b,z0,z1,.01)
    for i in range(5): # fan light in the middle top pane
        an=-60+30*i; p.box('Dark',-.04,.04,.35,2.5,z0+.05,z1-.05,.01,M=T(0,2.45,0)@RZ(an)) if abs(an)<31 else None
    p.lathe('Dark',[(.3,.0),(.42,.0),(.42,.18),(.3,.18),(.3,0)],16,M=T(0,2.45,z0+.04)@RX(90),a0=pi/2,a1=3*pi/2)
    return p
@item
def Clock(): # face radius 2.1, centre at the origin
    p=new('Clock'); M=RX(90)
    p.lathe('Dark',[(0,0),(2.9,0),(2.9,.14),(2.72,.22),(2.6,.34),(2.42,.42),(2.2,.42),(2.1,.32),(2.1,.2),(0,.2)],48,M=M)
    p.lathe('Ivory',[(2.24,.4),(2.3,.46),(2.36,.4)],48,M=M); p.lathe('Ivory',[(1.98,.2),(1.98,.23),(1.94,.23),(1.94,.2)],48,M=M)
    for i in range(12):
        q=i%3==0; p.box('Ivory',-.09 if q else -.045,.09 if q else .045,1.2 if q else 1.42,1.82,.19,.27,.012,M=RZ(-30*i))
    for i in range(60):
        if i%5: p.box('Ivory',-.012,.012,1.72,1.82,.19,.225,0,M=RZ(-6*i))
    for sx in (-1,1):
        for i in range(3): x0=2.75; w=1.7-.45*i; y=.42*(1-i); p.box('Dark',min(sx*x0,sx*(x0+w)),max(sx*x0,sx*(x0+w)),y-.15,y+.15,0,.2,.03); p.box('Ivory',min(sx*x0,sx*(x0+w)),max(sx*x0,sx*(x0+w)),y-.025,y+.025,.1,.225,.008)
    return p
@item
def PortraitFrame(): # canvas 8.8 x 6.3
    p=new('PortraitFrame'); a,b=4.4,3.15
    p.frame('Dark',-a,-b,a,b,[(.28,0),(.28,.3),(.36,.42),(.5,.5),(.66,.46),(.74,.32),(.86,.28),(.96,.14),(.96,0)])
    p.frame('Ivory',-a,-b,a,b,[(-.02,.05),(-.02,.2),(.28,.26),(.28,.05)])
    for i in range(44):
        for sy in (-1,1): p.lathe('Steel',[(0,.05),(.05,.03),(.06,0)],6,M=T(-a-.4+(2*a+.8)*i/43,sy*(b+.5),.49)@RX(90))
    return p
@item
def WaterCooler(): # front = +z
    p=new('WaterCooler')
    p.box('Dark',-.86,.86,0,.3,-.86,.86,.05); p.box('Ivory',-.78,.78,.3,3.3,-.78,.78,.14,3); p.box('Dark',-.84,.84,3.3,3.55,-.84,.84,.08,2)
    p.box('Dark',-.5,.5,1.95,2.75,.74,.8,.03); p.box('Steel',-.42,.42,1.9,1.98,.74,1.1,.02)
    for x in (-.22,.22): p.tube('Steel',[(x,2.62,.76),(x,2.62,1.0),(x,2.48,1.04)],.045,8); p.box('Dark',x-.07,x+.07,2.66,2.74,.88,1.08,.02)
    for i in range(6): p.box('Dark',-.4,.4,.7+.13*i,.75+.13*i,.77,.79,0)
    p.lathe('Dark',[(.0,3.55),(.55,3.55),(.5,3.7),(.36,3.74)],24)
    p.lathe('Bottle',[(.3,3.6),(.3,3.85),(.42,4.0),(.7,4.2),(.76,4.4),(.74,4.8),(.77,4.85),(.74,4.95),(.77,5.35),(.74,5.45),(.76,5.8),(.66,6.0),(.4,6.06),(0,6.02)],28)
    return p
@item
def Medallion(): # flat floor inlay, top at y=.03
    p=new('Medallion')
    def ring(k,r0,r1,y=.03,n=72): p.lathe(k,[(r1,0),(r1,y),(r0,y),(r0,0)],n)
    ring('Black',0.0001,9.0,.018); ring('Ivory',8.78,9.0); ring('Steel',8.3,8.42); ring('Ivory',3.0,3.12); ring('Steel',2.62,2.7)
    for i in range(24):
        a=15*i; L=8.1 if i%2==0 else 6.4; k='Ivory' if i%6==0 else 'Gray2' if i%2==0 else 'Steel'; w=.42 if i%2==0 else .24
        V=[(0,.03,L),(-w*.5,.03,3.3 if i%2 else 3.2),(w*.5,.03,3.3 if i%2 else 3.2),(-w,.03,4.6),(w,.03,4.6)]
        p._add(k,V,[(1,2,4,3),(3,4,0)],RY(a))
    for i in range(12): p._add('Ivory',[(0,.03,2.4),(-.3,.03,1.0),(.3,.03,1.0),(0,.03,.35)],[(1,3,2,0)],RY(30*i))
    return p
