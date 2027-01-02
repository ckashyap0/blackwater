# R100: the yard outside the lobby windows. Everything is gray; origins at ground level (y=0)
import kit; from kit import *
kit.R.clear(); Z=RX(90)
@item
def Tank(): # radius 13 shell, 40 tall on a 1.2 plinth
    p=new('Tank'); r=13.; h=40.
    p.lathe('Concrete',[(0,0),(15,0),(15,.9),(14.7,1.2),(0,1.2)],48)
    pr=[(r,1.2)]
    for i in range(8):
        y=1.2+h*i/8; pr+=[(r,y+.05),(r,y+4.72),(r+.05,y+4.76),(r+.05,y+4.95)]
        if i in (2,5): pr+=[(r+.55,y+4.95),(r+.55,y+5.0),(r,y+5.0)]
        else: pr+=[(r,y+5.0)]
    pr+=[(r+.35,h+1.25),(r+.35,h+1.5),(r-.2,h+1.7),(7,h+3.2),(1.6,h+4.4),(1.6,h+5.2),(1.9,h+5.25),(1.9,h+5.4),(0,h+5.9)]
    p.lathe('Shell',pr,56)
    for j in range(8): # plate seams, staggered
        for i in range(14): a=360*(i+(j%2)*.5)/14; p.box('Shell',-.05,.05,1.25+5*j,5.9+5*j,r-.02,r+.05,0,M=RY(a))
    for i in range(20): a=360*i/20; p.box('Shell',-.1,.1,0,.12,-6.6,-.1,0,M=RY(a)@T(0,h+1.62,13.)@RX(-14.2)@T(0,.0,0)@RY(0))
    n=32 # rail round the roof
    for i in range(n): p.box('Iron',-.05,.05,h+1.5,h+4.1,r+.1,r+.22,0,M=RY(360*i/n))
    for y in (h+2.8,h+4.05): p.lathe('Iron',[(r+.1,y),(r+.22,y),(r+.22,y+.12),(r+.1,y+.12),(r+.1,y)],64)
    N=64; T0=200; A=lambda t:radians(-T0/2+T0*t)
    for i in range(N): # stair winding up the front (-x is the lobby side: a=-90)
        t=(i+.5)/N; p.box('Iron',-.42,.42,0,.09,r+.05,r+2.0,0,M=RY(-90-T0/2+T0*t)@T(0,1.4+h*t,0))
    for rr in (r+.12,r+2.0): p.tube('Iron',[(rr*sin(A(i/48)-pi/2),1.3+h*i/48,rr*cos(A(i/48)-pi/2)) for i in range(49)],.13,4)
    for dy in (1.6,3.1): p.tube('Iron',[((r+2)*sin(A(i/48)-pi/2),1.4+dy+h*i/48,(r+2)*cos(A(i/48)-pi/2)) for i in range(49)],.06,4)
    for i in range(0,49,2): a=A(i/48)-pi/2; p.box('Iron',-.05,.05,0,3.1,-.05,.05,0,M=T((r+2)*sin(a),1.4+h*i/48,(r+2)*cos(a)))
    return p
@item
def WaterTower():
    p=new('WaterTower'); H=44
    for i in range(6):
        a=radians(60*i); b=radians(60*(i+1)); f=lambda q,t:((12-4.2*t)*sin(q),H*t,(12-4.2*t)*cos(q))
        p.tube('Iron',[f(a,0),f(a,1.02)],.42,8); p.box('Concrete',-1.3,1.3,0,1.2,-1.3,1.3,.1,M=T(12*sin(a),0,12*cos(a)))
        for k in range(4):
            t0,t1=k/4,(k+1)/4; p.tube('Iron',[f(a,t0),f(b,t1)],.1,4); p.tube('Iron',[f(b,t0),f(a,t1)],.1,4)
            if k: p.tube('Iron',[f(a,t0),f(b,t0)],.2,5)
    p.lathe('Shell',[(0,H-5.4),(3,H-5.0),(6.4,H-3.4),(8.6,H-.8),(9.3,H+1.6),(9.3,H+2.0),(9.75,H+2.0),(9.75,H+2.3),(9.3,H+2.3),(9.3,H+12),(9.75,H+12.1),(9.75,H+12.4),(9.9,H+12.6),(5,H+16.6),(1.2,H+18.6),(1.2,H+19.6),(1.5,H+19.7),(0,H+21)],44)
    for i in range(20): p.box('Iron',-.05,.05,H+2.2,H+4.7,10.6,10.7,0,M=RY(18*i))
    p.lathe('Iron',[(9.3,H+2.05),(10.9,H+2.05),(10.9,H+2.25),(9.3,H+2.25)],44)
    for y in (H+3.4,H+4.65): p.lathe('Iron',[(10.6,y),(10.72,y),(10.72,y+.1),(10.6,y+.1),(10.6,y)],44)
    p.lathe('Shell',[(1.1,0),(1.1,H-5)],16); p.tube('Iron',[(0,H+20.6,0),(0,H+25,0)],.08,5)
    for s in (-.35,.35): p.tube('Iron',[(-12.3,1,s),(-8.3,H,s)],.05,4)
    for i in range(44): t=i/44; p.tube('Iron',[(-12.3+4*t,1+(H-1)*t,-.35),(-12.3+4*t,1+(H-1)*t,.35)],.035,4)
    return p
@item
def WallPanel(): # 17.8 long, faces -x (the lobby)... built facing +z
    p=new('WallPanel'); h=8.9
    p.box('Concrete',-h,h,0,1.1,-.7,.8,.06); p.box('Brick',-h,h,1.1,7.0,-.45,.45,0)
    for i in range(3): x=-h+(2*h)*(i+.5)/3; p.frame('Brick',x-2.55,1.7,x+2.55,6.3,[(0,.44),(0,.66),(.28,.66),(.28,.44)])
    for i in range(33): x=-h+.27+.54*i; p.box('Brick',x-.13,x+.13,6.55,7.0,.44,.7,0)
    p.box('Concrete',-h,h,7.0,7.3,-.75,.85,.05); p.extrude('Concrete',[(-.85,7.3),(.95,7.3),(.95,7.45),(.05,8.0),(-.85,7.45)],-h,h)
    for i in range(12): x=-h+.74+1.483*i; p.box('Iron',x-.05,x+.05,7.7,9.6,0,.1,0); p.lathe('Iron',[(0,9.95),(.13,9.65),(0,9.5)],4,c=(x,0,.05))
    p.box('Iron',-h,h,9.1,9.2,0,.1,0); return p
@item
def WallPier():
    p=new('WallPier'); p.box('Concrete',-1.35,1.35,0,1.4,-1.35,1.35,.08); p.box('Brick',-1.1,1.1,1.4,8.6,-1.1,1.1,.02); p.box('Concrete',-1.35,1.35,8.6,8.95,-1.35,1.35,.06); p.box('Concrete',-1.2,1.2,8.95,9.2,-1.2,1.2,.05)
    p._add('Concrete',[(-1.05,9.2,-1.05),(1.05,9.2,-1.05),(1.05,9.2,1.05),(-1.05,9.2,1.05),(0,10.3,0)],[(0,1,4),(1,2,4),(2,3,4),(3,0,4)]); return p
@item
def YardGate(): # 14 between pillar centres, faces +z
    p=new('YardGate')
    for s in (-1,1):
        M=T(7*s); p.box('Concrete',-1.9,1.9,0,1.6,-1.9,1.9,.1,M=M); p.box('Brick',-1.55,1.55,1.6,12,-1.55,1.55,.02,M=M); p.frame('Brick',-1.0,2.6,1.0,11,[(0,1.5),(0,1.72),(.2,1.72),(.2,1.5)],M=M)
        for i,(w,y) in enumerate(((1.95,12),(1.75,12.4),(1.45,12.8))): p.box('Concrete',-w,w,y,y+.42,-w,w,.06,M=M)
        p.lathe('Iron',[(.5,13.2),(.6,13.3),(.3,13.5),(.22,14.0),(.4,14.1)],14,M=M); p.lathe('LampGlass',[(.34,14.1),(.62,14.6),(.66,15.1),(.4,15.6),(0,15.7)],16,M=M); p.lathe('Iron',[(.7,15.55),(.4,15.85),(.12,16.1),(0,16.6)],16,M=M)
        x0,x1=(.06,5.1) if s>0 else (-5.1,-.06)
        for y in (.5,3.2,8.0): p.box('Iron',x0,x1,y,y+.24,-.12,.12,.02)
        for i in range(11):
            x=x0+(x1-x0)*i/10; e=abs(x)/5.1; top=8.2+2.6*(1-e)**.7*0+2.4*cos(e*pi/2); p.box('Iron',x-.07,x+.07,.3,top,-.07,.07,0); p.lathe('Iron',[(0,top+.7),(.17,top+.25),(0,top)],4,c=(x,0,0))
        P=[(s*5.1*t,8.2+2.4*cos(t*pi/2),0) for t in [i/16 for i in range(17)]]; p.tube('Iron',P,.13,6)
        for i in range(5): x=x0+(x1-x0)*(i+.5)/5; p.lathe('Iron',[(.36,-.05),(.46,-.05),(.46,.05),(.36,.05),(.36,-.05)],16,M=T(x,3.95,0)@Z)
    p.sweep('Iron',[(0,-.12),(0,.12),(.25,.12),(.25,-.12),(0,-.12)],[(-6,11.4),(-3.6,13.0),(0,13.7),(3.6,13.0),(6,11.4)])
    p.box('Sign',-3.9,3.9,12.5,14.0,-.1,.1,.04); return p
@item
def StreetLamp(): # arm toward -x, bulb at (-3.9, 11.2)
    p=new('StreetLamp'); p.lathe('Iron',[(0,0),(.85,0),(.85,.35),(.62,.5),(.55,1.6),(.68,1.75),(.42,2.0),(.3,2.4),(.2,9.6),(.32,9.75),(.32,9.95),(.18,10.05),(.16,11.4),(.26,11.5),(0,11.9)],20,flute=10,fd=.05)
    p.tube('Iron',[(0,10.4,0),(-.5,11.5,0),(-1.6,12.3,0),(-2.9,12.4,0),(-3.7,12.1,0),(-3.9,11.75,0)],.12,8); p.tube('Iron',[(0,9.9,0),(-1.2,10.5,0),(-1.9,11.3,0),(-1.7,12.0,0),(-1.2,11.9,0)],.06,6)
    p.lathe('Iron',[(0,11.95),(.2,11.9),(.3,11.7),(.95,11.35),(1.05,11.2),(1.0,11.15)],24,c=(-3.9,0,0)); p.lathe('LampGlass',[(.75,11.2),(.6,10.85),(.25,10.65),(0,10.6)],20,c=(-3.9,0,0)); return p
def tree(n,seed):
    p=new(n); rnd=random.Random(seed)
    def br(q,d,l,r,dep):
        P=[q];m=5
        for i in range(m): d=(d+Vector((rnd.uniform(-.2,.2),rnd.uniform(-.03,.12),rnd.uniform(-.2,.2)))).normalized(); q=q+d*l/m; P.append(q)
        rr=[r*(1-.45*i/m) for i in range(m+1)]; p.tube('Bark',P,rr,7 if dep==0 else 5 if dep<2 else 3,cap=False)
        if dep<4:
            for k in range(4 if dep==0 else 3 if dep<3 else 2): i=rnd.randint(2,m); dd=(d*.6+Vector((rnd.uniform(-1,1),rnd.uniform(.0,.7),rnd.uniform(-1,1)))).normalized(); br(P[i],dd,l*rnd.uniform(.5,.72),rr[i]*.62,dep+1)
    br(Vector((0,0,0)),Vector((.05,1,0)),9,.62,0); return p
R['TreeA']=lambda: tree('TreeA',4); R['TreeB']=lambda: tree('TreeB',11)
@item
def PumpHouse(): # 56 wide (x), 20 deep, faces +z
    p=new('PumpHouse'); W=28;D=10;H=17; rnd=random.Random(5)
    p.box('Concrete',-W-.4,W+.4,0,1.6,-D-.4,D+.4,.08); p.box('Brick',-W,W,1.6,H,-D,D,0); p.box('Concrete',-W-.5,W+.5,H,H+.7,-D-.5,D+.5,.08); p.box('Brick',-W-.1,W+.1,H+.7,H+2,-D-.1,D+.1,.03); p.box('Concrete',-W-.35,W+.35,H+2,H+2.3,-D-.35,D+.35,.05)
    n=8; w=2*W/n
    for i in range(n+1): x=-W+w*i; p.box('Brick',x-.6,x+.6,1.6,H,D-.1,D+.5,.03); p.box('Concrete',x-.75,x+.75,H-1.1,H,D-.1,D+.65,.04)
    for i in range(n):
        x=-W+w*(i+.5); a=2.1
        if i==4:
            p.box('Iron',x-2.4,x+2.4,1.6,8.6,D,D+.16,.02); p.frame('Concrete',x-2.4,1.6,x+2.4,8.6,[(0,D),(0,D+.4),(.4,D+.4),(.4,D)]); 
            for k in range(4): p.box('Iron',x-2.3+1.18*k,x-1.25+1.18*k,2.2,8.2,D+.14,D+.26,.03)
            continue
        arch=[(x-a,4.2)]+[(x-a*cos(pi*k/12),11.4+a*sin(pi*k/12)) for k in range(13)]+[(x+a,4.2)]
        p.sweep('Concrete',[(0,D),(0,D+.3),(.45,D+.3),(.45,D)],arch); p.box('Concrete',x-a-.6,x+a+.6,3.7,4.2,D,D+.6,.04)
        lit=i in (1,5,6); V=[(q[0],q[1],D+.03) for q in arch]; p._add('WinLit' if lit else 'WinDark',V,[tuple(range(len(V)))[::-1]])
        for k in (-1,0,1): p.box('Iron',x+k*1.05-.06,x+k*1.05+.06,4.2,11.4+(a*a-(k*1.05)**2)**.5,D+.03,D+.14,0)
        for y in (6.0,7.8,9.6,11.4): p.box('Iron',x-a,x+a,y-.05,y+.05,D+.03,D+.13,0)
    for i in range(4): # saw-tooth roof lights
        x0=-W+14*i; p._add('Shell',[(x0+.6,H+2.2,z) for z in (-D,D)]+[(x0+13,H+2.2,z) for z in (-D,D)]+[(x0+.9,H+8,z) for z in (-D,D)],[(0,2,4),(1,5,3),(0,4,5,1),(2,3,5,4)]); 
    for x,h in ((-19,24),(21,30)):
        p.lathe('Brick',[(1.9,H),(1.45,H+h-3),(1.45,H+h-1.4),(1.8,H+h-1.1),(1.8,H+h),(1.2,H+h),(1.2,H+h-1)],20,c=(x,0,-4))
    return p
@item
def PipeRack(): # 20 along x
    p=new('PipeRack'); L=10.
    for z,y,r in ((-1.4,3.4,.75),(.6,3.3,.6),(1.9,3.2,.42),(-.6,5.9,.6)):
        p.tube('Shell',[(-L,y,z),(L,y,z)],r,14)
        for x in (-6.6,3.3): 
            for d in (-.14,.14): p.lathe('Shell',[(r,-.09),(r+.32,-.09),(r+.32,.09),(r,.09)],16,M=T(x+d,y,z)@RZ(90))
    for x in (-L+.1,0): 
        p.box('Iron',x-.2,x+.2,0,6.2,-2.6,-2.2,.02); p.box('Iron',x-.2,x+.2,0,6.2,2.4,2.8,.02); p.box('Iron',x-.2,x+.2,2.3,2.65,-2.6,2.8,.02); p.box('Iron',x-.2,x+.2,5.0,5.3,-2.6,2.8,.02)
        for s in (-1,1): p.box('Concrete',x-.6,x+.6,0,.5,s*2.5-.6,s*2.5+.6,.05)
    p.lathe('Iron',[(.62,-.07),(.75,-.07),(.75,.07),(.62,.07),(.62,-.07)],20,M=T(5.5,5.4,-1.4)); p.tube('Iron',[(5.5,4.1,-1.4),(5.5,5.5,-1.4)],.1,6)
    for i in range(3): p.box('Iron',-.7,.7,-.05,.05,-.05,.05,0,M=T(5.5,5.4,-1.4)@RY(60*i))
    return p
P4=[]
def a(n,x,z,r=0,sx=1,sy=1,sz=1,y=20.05): P4.append((n,x,y,z,r,sx,sy,sz))
for x,z,r,h in ((146,-82,14,42),(140,72,15,46),(112,32,13,40),(110,-12,12,44),(110,-48,12,40)): a('Tank',x,z,0,r/13,h/40,r/13)
a('WaterTower',152,6)
for z in (26.6,46.6,66.6,86.6,106.6,126.6): a('WallPanel',81,z+0,-90); a('WallPanel',81,20-z,-90)
for z in (36.5,56.5,76.5,96.5,116.5,136.5): a('WallPier',81,z,-90); a('WallPier',81,20-z,-90)
a('YardGate',81,10,-90)
for z in (60,10,-40): a('StreetLamp',76.5,z)
for i,(x,z) in enumerate(((57.6,-3),(57.9,21),(57.5,42),(89,50),(90,-30),(91,14))): a('TreeA' if i%2 else 'TreeB',x,z,77*i,1,(.8,1,.85,1.25,1.3,1.15)[i],1)
a('PumpHouse',188,40,-90); a('PumpHouse',182,-44,-90,.8,.9,1); a('PumpHouse',196,118,-90)
for i in range(10): a('PipeRack',97,-90+20*i,90)
C4={'Shell':('3C3E42','Metal'),'Iron':('1C1C1F','Metal'),'Concrete':('4A4A4D','Concrete'),'Brick':('39393C','Brick'),'Bark':('1E1D1D','Wood'),'LampGlass':('CFC9BA','Neon'),'WinLit':('8E8672','Neon'),'WinDark':('121418','Glass'),'Sign':('141416','SmoothPlastic')}
