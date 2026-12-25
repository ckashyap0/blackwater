from props_v import *
import props_v; from props_r import _bolt
R={}
def prop(**k):
    def d(f):
        def g(p): p.bolt=types.MethodType(_bolt,p); p.box=types.MethodType(props_v._box,p); f(p)
        R[f.__name__]=(g,k); return f
    return d
# ---- FLOOR 3 batch W (Dec 25): stairs, walkways, frames, pipes. Origins are given per model.
F.update({'concS':('7d7970','69655c',0,.88,.45,'96928a',0,.0,None),'concT':('88847b','74706a',0,.72,.25,'9a968d',0,.0,None),'npipe':('cfcbc0','bcb7aa',0,.55,.42,'5a5a56',.6,.42,None),'chain':('6b6f70','5b5f60',.6,.5,.4,'8a8e90',.9,.3,None)})
fam('concR','827d73','6e6a61',.12,.10)
def slab(p,pts,x0,x1,m): prism(p,pts,x0,x1,m)       # (z,y) outline swept along x
def grand(p,half):          # 12 steps, 20 wide between two parapets. origin = floor at the middle of the foot of this half; z grows upstairs. half 0 = lower, 1 = upper
    y0=6.0*half
    for i in range(12):
        y=y0+.5*(i+1); z=i; dip=.035
        # tread in three strips: worn hollow in the middle where people walk
        xs=[-9.98,-8.6,-6.2,-2.0,2.0,6.2,8.6,9.98]; hs=[0,0,-dip*.5,-dip,-dip,-dip*.5,0,0]
        v=[];f=[]
        for x,h in zip(xs,hs): v+=[(x,y-.52,z),(x,y+h-.03,z),(x,y+h,z+.05),(x,y+h*.3,z+1.02)]
        for k in range(len(xs)-1): a,b=k*4,k*4+4; f+=[(a,b,b+1,a+1),(a+1,b+1,b+2,a+2),(a+2,b+2,b+3,a+3)]
        p._add(v,f,'concT')
        # steel nosing let into the edge, with countersunk screws, broken into two lengths
        for a,b in((-9.7,-.06),(.06,9.7)):
            p.box((a+b)/2,y-.010,z+.16,b-a,.05,.30,'chain',b=0); p.box((a+b)/2,y-.09,z-.012,b-a,.20,.05,'chain',b=0)
            [p.box(a+.5+q*(b-a-1)/6,y+.017,z+.16,.09,.012,.09,'bolt',b=0) for q in range(7)]
    for s in(-1,1):
        yb=lambda z:y0+z*.5
        c=[(-.02,-.0),(-.02,yb(0)+2.62),(12.02,yb(12)+2.62),(12.02,0)]
        x0,x1=(10.0,11.0) if s>0 else(-11.0,-10.0); slab(p,c,x0,x1,'concS')
        # sunk panels outside, coping with a drip edge, gutter inside
        c2=[(-.02,yb(0)+2.60),(-.02,yb(0)+2.90),(12.02,yb(12)+2.90),(12.02,yb(12)+2.60)]; slab(p,c2,x0-.10,x1+.10,'concR')
        xo=s*11.03
        for k in range(3): z0=.45+k*3.9; z1=z0+3.3; slab(p,[(z0,.55),(z0,yb(z0)+2.05),(z1,yb(z1)+2.05),(z1,.55)],min(xo,xo+s*.05),max(xo,xo+s*.05),'concR')
        slab(p,[(-.02,0),(-.02,.35),(12.02,.35),(12.02,0)],min(xo,xo+s*.10),max(xo,xo+s*.10),'dsteel')
        # tube handrail on posts
        rx=s*10.5; p.tube([(rx,yb(0)+3.62,0),(rx,yb(12)+3.62,12)],.085,'tmust',10,caps=False)
        for z in(1.5,4.5,7.5,10.5): p.cyl(rx,yb(z)+3.24,z,.05,.72,'tmust','y',8); p.box(rx,yb(z)+2.93,z,.36,.08,.36,'dsteel',b=.0,rx=-math.degrees(math.atan(.5)))
    if half==0:
        for s in(-1,1): rx=s*10.5; p.tube([(rx,3.62,0),(rx,3.55,-.15),(rx,3.3,-.25),(rx,2.9,-.25)],.085,'tmust',10)
    else:
        for s in(-1,1): rx=s*10.5; p.tube([(rx,yb(12)+3.62,12)]+[(rx,yb(12)+3.62,12.0)],.085,'tmust',10) if False else None
@prop(tex=2048,seed=101)
def GrandStairA(p): grand(p,0)
@prop(tex=2048,seed=102)
def GrandStairB(p): grand(p,1)

def srail(p,x,z0,y0,z1,y1,posts,m='tmust',h=2.75):
    a=(y1-y0)/(z1-z0); Y=lambda z:y0+(z-z0)*a
    for q in(h,h*.52): p.tube([(x,Y(z0)+q,z0),(x,Y(z1)+q,z1)],.085 if q==h else .06,m,9)
    for z in posts: p.cyl(x,Y(z)+h/2,z,.07,h,m,'y',8); p.box(x,Y(z)+.10,z,.24,.3,.24,'dsteel',b=0)
@prop(tex=2048,seed=103)
def GalleryStairR(p):       # origin (0,-287,-240): 16 grating steps, 6 wide, rise .75, run 1.25, up towards -z
    a=.6; Y=lambda z:-(z)*a
    for i in range(16):
        z=9.38-1.25*i; y=-5.0+.75*i; p.box(0,y-.02,z-.60,5.9,.10,.06,'galv',b=0); p.box(0,y-.03,z+.60,5.9,.18,.10,'tmust',b=0)
        for s in(-1,1): p.box(s*2.95,y-.08,z,.06,.24,1.26,'dsteel',b=0)
        for k in range(8): p.box(0,y-.035,z-.46+k*.135,5.86,.09,.035,'galv',b=0)
        for k in range(9): p.box(-2.6+k*.65,y-.05,z,.035,.06,1.14,'galv',b=0)
    for s in(-1,1):
        v=[(10.2,-5.5),(10.2,-5.02),(-10.0,-5.02+20.2*a),(-10.0,-6.2+20.2*a),(9.0,-5.5)]; slab(p,v,s*3.15-.07,s*3.15+.07,'tnavyS')
        for off,w in((-5.06,.12),):
            slab(p,[(10.2,off),(10.2,off+.10),(-10.0,off+.10+20.2*a),(-10.0,off+20.2*a)],s*3.15-.20,s*3.15+.20,'tnavyS')
        srail(p,s*3.2,9.8,-4.9,-9.6,-4.9+19.4*a,(9.4,4.7,0,-4.7,-9.2)); p.box(s*3.15,-5.46,9.7,.8,.08,1.1,'dsteel',b=0); [p.bolt(s*3.15+k*.28,-5.42,9.95,'+y',.06) for k in(-1,1)]
@prop(tex=1024,seed=104)
def PitStairR(p):           # origin (52.17,-300,-155): 9 grating steps 3.25 wide, rise .75, run 1, up towards +z; rail on the -x side
    for i in range(9):
        z=-3.5+i; y=.75+.75*i; p.box(0,y-.05,z-.44,3.2,.16,.10,'tmust',b=0); p.box(0,y-.02,z+.46,3.2,.10,.05,'galv',b=0); [p.box(0,y-.035,z-.32+k*.13,3.2,.08,.035,'galv',b=0) for k in range(6)]; [p.box(s*1.6,y-.08,z,.05,.22,1.0,'dsteel',b=0) for s in(-1,1)]; [p.box(-1.2+k*.6,y-.05,z,.035,.05,.86,'galv',b=0) for k in range(5)]
    for s in(-1,1): slab(p,[(-5.6,.05),(-5.3,.05),(4.75,7.3),(4.75,8.0),(-5.6,.55)] if False else [(-5.5,.02),(-4.6,.02),(4.75,6.75),(4.75,7.75),(-5.5,.40)],s*1.73-.07,s*1.73+.07,'tnavyS'); p.box(s*1.73,.03,-5.15,.5,.06,1.1,'dsteel',b=0)
    x=-1.9; a=.75
    for q,r in((3.45,.085),(1.8,.06)): p.tube([(x,.02+q-.0,-5.6),(x,q+.45,-4.1) if False else (x,q+.1,-4.9),(x,q+7.55,4.1+.95)],r,'tmust',9)
    for z,h in((-5.5,3.4),(-1.4,3.3),(2.8,3.3)): y=max(0,(z+4.9)*a); p.cyl(x,y+h/2+.1,z,.07,h,'tmust','y',8)
@prop(tex=1024,floor=False,seed=105)
def BeamSegR(p):            # 25 long I beam 1.2 x .6 along x, centred; splice plate at the middle
    p.box(0,0,0,25.0,1.2,.10,'tnavyS',b=0); [p.box(0,s*.55,0,25.0,.10,.60,'tnavyS',b=0) for s in(-1,1)]; [p.box(0,0,s*.09,1.4,.86,.08,'tnavyS',b=0) for s in(-1,1)]; [p.bolt(x,y,s*.13,'-z' if s<0 else '+z',.06) for s in(-1,1) for x in(-.5,-.17,.17,.5) for y in(-.28,.28)]; [p.box(x,0,0,.08,1.0,.56,'tnavyS',b=0) for x in(-9.4,-3.1,3.1,9.4)]
@prop(tex=512,floor=False,seed=106)
def JoistR(p):              # 14 long channel along z, .7 high, top at y 0
    p.box(0,-.35,0,.08,.70,14.0,'tnavyS',b=0); [p.box(0,y,0,.42,.08,14.0,'tnavyS',b=0) for y in(-.04,-.66)]
@prop(tex=1024,seed=107)
def ColumnR(p):             # 10.05 high H column .7 square, base plate with grout and bolts, gussets, cap
    p.box(0,.06,0,1.5,.12,1.5,'conc',b=.02); p.box(0,.16,0,1.2,.10,1.2,'dsteel',b=0); [p.bolt(i*.45,.21,j*.45,'+y',.08) for i in(-1,1) for j in(-1,1)]; p.box(0,5.1,0,.09,9.8,.62,'tnavyS',b=0); [p.box(s*.31,5.1,0,.09,9.8,.70,'tnavyS',b=0) for s in(-1,1)]; [slab(p,[(s*.05,.21),(s*.55,.21),(s*.05,1.1)],-.04,.04,'tnavyS') for s in(-1,1)]; p.box(0,9.97,0,1.0,.10,.9,'dsteel',b=0); [p.box(s*.62,9.3,0,.08,1.3,.5,'tnavyS',b=0,rz=s*-34) for s in(-1,1)]
def frame(p,w,h,d=1.3):     # w = clear width, h = clear height; steel lining with stops, hinges pins, a worn kick zone and a plate threshold. origin floor middle, wall along x, through z
    for s in(-1,1): p.box(s*(w/2+.10),h/2,0,.22,h,d,'tnavyS',b=.02); [p.box(s*(w/2+.20),h/2+.08,q*(d/2+.0),.44,h+.16,.10,'tnavyS',b=.02) for q in(-1,1)]; p.box(s*(w/2-.03),h/2,.12,.08,h-.05,.28,'tnavyS',b=0); [p.box(s*(w/2-.02),y,-.32,.06,.62,.30,'steelp',b=0) for y in(h*.16,h*.5,h*.84)]
    p.box(0,h+.13,0,w+.46,.24,d-.04,'tnavyS',b=.02); [p.box(0,h+.22,q*(d/2),w+.88,.44,.14,'tnavyS',b=.02) for q in(-1,1)]; p.box(0,h-.03,.12,w,.08,.28,'tnavyS',b=0); p.box(0,.025,0,w,.05,d+.06,'chain',b=0); [p.box(-w/2+.5+i*(w-1)/8,.056,q*.42,.10,.014,.10,'bolt',b=0) for i in range(9) for q in(-1,1)]
@prop(tex=1024,seed=108)
def DoorFrameS(p): frame(p,7.5,10.0)
@prop(tex=1024,seed=109)
def DoorFrameL(p): frame(p,9.5,11.75)
@prop(tex=1024,floor=False,seed=110)
def CopingR(p):             # 15 long precast coping along x, 1.9 wide, top y .2, water side -z: bull nose, joint, steel edge angle, overflow slots
    slab(p,[(-.98,-.12),(-1.02,.02),(-.96,.14),(-.82,.22),(.80,.22),(.92,.16),(.95,.02),(.92,-.12)],-7.49,-.03,'concR'); slab(p,[(-.98,-.12),(-1.02,.02),(-.96,.14),(-.82,.22),(.80,.22),(.92,.16),(.95,.02),(.92,-.12)],.03,7.49,'concR'); p.box(0,.02,0,14.9,.20,1.6,'concS',b=0)
    p.box(0,.215,.60,14.9,.05,.34,'chain',b=0); [p.box(-6.9+i*1.725,.245,.60,.10,.012,.10,'bolt',b=0) for i in range(9)]; [p.box(x,-.22,-.86,1.1,.24,.10,'dark',b=0) for x in()]
@prop(tex=1024,floor=False,seed=111)
def PipeSegR(p):            # 16 long along x, radius 1 (scaled to every pipe): neutral paint, tinted in Studio. Weld beads, a strap mark
    p.lathe([(1.0,-8.0),(1.0,-3.0),(1.0,3.0),(1.0,8.0)],'npipe',axis='x',n=24,caps=False); [p.lathe([(.99,x-.09),(1.03,x-.03),(1.03,x+.03),(.99,x+.09)],'npipe',axis='x',n=24,caps=False) for x in(-7.92,0,7.92)]
@prop(tex=512,floor=False,seed=112)
def PipeElbowR(p):          # quarter bend, tube .5, centre line 1.5; old mesh box 2 x 2 x 1, turning point at +x +y
    p.tube([(1.5+1.5*cs(a),1.5+1.5*sn(a),0) for a in range(180,271,9)],.5,'npipe',18,caps=False)
    for c,ax in(((1.44,0,0),'x'),((0,1.44,0),'y')): p.lathe([(.49,-.05),(.52,0),(.49,.05)],'npipe',*c,axis=ax,n=18,caps=False)
@prop(tex=256,floor=False,seed=113)
def ClampR(p):              # pipe clamp round a pipe along x: old box .2 x .7 x .8 (pipe r .30); lug and nut on top
    p.lathe([(.32,-.09),(.35,-.09),(.35,.09),(.32,.09)],'galv',axis='x',n=18,caps=False); [p.box(0,0,s*.36,.18,.26,.05,'galv',b=0) for s in(-1,1)]; [p.cyl(0,0,s*.385,.05,.03,'bolt','z',6) for s in(-1,1)]
@prop(tex=256,floor=False,seed=114)
def CeilPlateR(p): p.box(0,.0,0,.50,.05,.50,'galv',b=0); [p.box(x,-.035,z,.08,.03,.08,'bolt',b=0) for x in(-.17,.17) for z in(-.17,.17)]; p.cyl(0,-.045,0,.09,.05,'bolt','y',6)
@prop(tex=512,floor=False,seed=115)
def WallArmR(p):            # 3.2 x .35 x .4 arm under a pipe pair, fixed at +x end by a plate
    p.box(0,.12,0,3.2,.08,.40,'tnavyS',b=0); p.box(0,-.03,0,3.2,.26,.07,'tnavyS',b=0); p.box(1.56,-.22,0,.08,1.1,.7,'dsteel',b=0); slab(p,[(-.035,-.72),(.035,-.72),(.035,-.10),(-.035,-.10)],.55,1.55,'tnavyS'); [p.bolt(1.52,y,z,'-x',.06) for y in(-.62,.16) for z in(-.24,.24)]
@prop(tex=512,seed=116)
def LureStandR(p):          # hand lamp stand 2.3 high: cast foot, tube, wire cage round the live bulb at y 1.8 (.5 across)
    p.lathe([(.52,0),(.52,.10),(.42,.17),(.16,.24),(.13,.30)],'dsteel',n=22); p.cyl(0,.85,0,.075,1.2,'tmust','y',10); p.cyl(0,.75,0,.12,.10,'dsteel','y',10); p.lathe([(.10,1.35),(.22,1.42),(.22,1.54),(.17,1.57)],'dsteel',n=16)
    for i in range(6): a=i*60; p.tube([(.22*cs(a),1.5,.22*sn(a)),(.33*cs(a),1.66,.33*sn(a)),(.33*cs(a),1.98,.33*sn(a)),(.20*cs(a),2.18,.20*sn(a)),(0,2.24,0)],.018,'galv',5)
    [p.ring(0,y,0,.335,.018,'galv','y',18,5) for y in(1.68,1.95)]; p.tube([(0,2.24,0),(0,2.34,0)],.05,'dsteel',8); p.tube([(-.10,.55,.05),(-.35,.30,.2),(-.55,.06,.35),(-.95,.04,.5),(-1.1,.04,.9)],.035,'cable',6)
@prop(tex=512,seed=117)
def SwitchPostR(p):         # 6.2 high steel channel on a foot plate, conduit up its back
    p.box(0,.06,0,.95,.12,.95,'dsteel',b=.02); [p.bolt(i*.34,.12,j*.34,'+y',.06) for i in(-1,1) for j in(-1,1)]; p.box(0,3.15,.0,.30,6.1,.06,'tnavyS',b=0); [p.box(s*.13,3.15,.10,.04,6.1,.2,'tnavyS',b=0) for s in(-1,1)]; p.cyl(0,3.0,.13,.055,5.8,'galv','y',8); [p.box(0,y,.13,.22,.10,.10,'galv',b=0) for y in(1.2,3.2,5.2)]
@prop(tex=512,floor=False,seed=118)
def HatRailR(p):            # origin = middle of the board; back z 0. 8 long, five iron coat hooks at x -3.2..3.2
    p.box(0,0,-.06,8.0,.70,.12,'dwoodx',b=.03); p.box(0,.30,-.13,7.9,.06,.03,'dwoodx',b=0) if False else None
    for i in range(5):
        x=-3.2+1.6*i; p.box(x,-.02,-.135,.26,.56,.03,'black',b=0); [p.cyl(x,y,-.155,.035,.02,'bolt','z',6) for y in(.18,-.22)]; p.tube([(x,-.05,-.14),(x,-.52,-.20),(x,-.86,-.36),(x,-.90,-.70),(x,-.84,-.94),(x,-.68,-1.03),(x,-.52,-1.03)],.045,'black',7); p.cyl(x,-.49,-1.03,.075,.06,'black','y',8)
@prop(tex=512,floor=False,seed=119)
def HardHatR(p):            # origin = old Shell centre: hat on its hook, peak towards -z. 1.2 x .52 x 1.32
    n=24; v=[];f=[]; prof=[(.60,-.24),(.60,-.12),(.57,.02),(.48,.15),(.32,.235),(.14,.262),(0,.267)]
    p.push(0,0,0); 
    for r,h in prof:
        for i in range(n): a=2*math.pi*i/n; v.append((r*math.cos(a),h,r*1.10*math.sin(a)))
    for k in range(len(prof)-1): f+=[(k*n+i,k*n+(i+1)%n,(k+1)*n+(i+1)%n,(k+1)*n+i) for i in range(n)]
    p._add(v,f,'npipe'); v=[];f=[]
    for i in range(n): a=2*math.pi*i/n; e=.06+(.26*max(0,-math.sin(a))**1.5); v+=[(.59*math.cos(a),-.235,.65*math.sin(a)),((.59+e*.55)*math.cos(a),-.27,(.65+e)*math.sin(a)),((.59+e*.55)*math.cos(a),-.30,(.65+e)*math.sin(a)),(.57*math.cos(a),-.27,.63*math.sin(a))]
    for i in range(n): j=(i+1)%n; f+=[(i*4+k,j*4+k,j*4+k+1,i*4+k+1) for k in range(3)]
    p._add(v,f,'npipe'); [p.box(x,.245-abs(x)*.12,0,.07,.05,.95-abs(x)*.6,'npipe',b=.02) for x in(-.18,0,.18)]; p.pop()
@prop(tex=512,floor=False,seed=120)
def RiserR(p):              # origin = middle of the 16 high pipe (its axis), wall behind at +z .55; valve body at y -4.5, live wheel in front of it at z -1.0
    p.cyl(0,0,0,.22,16.0,'npipe','y',16); [fl(p,0,y,0,.22,'y','dsteel',6) for y in(-4.02,-4.98,3.4)]; p.cyl(0,-4.5,0,.31,.86,'tnavy','y',16); p.cyl(0,-4.5,-.38,.20,.34,'tnavy','z',12); p.cyl(0,-4.5,-.58,.26,.07,'tnavy','z',12); p.cyl(0,-4.5,-.82,.045,.45,'galv','z',8)
    for y in(-6.5,-.8,4.0): p.lathe([(.23,y-.07),(.27,y-.07),(.27,y+.07),(.23,y+.07)],'galv',n=16,caps=False); p.box(0,y,.36,.10,.10,.32,'galv',b=0); p.box(0,y,.52,.56,.26,.05,'galv',b=0); [p.bolt(s*.2,y,.49,'-z',.035) for s in(-1,1)]
    [p.lathe([(.23,s*7.98),(.40,s*7.95),(.40,s*7.88),(.23,s*7.82)],'dsteel',n=16,caps=False) for s in(-1,1)]
@prop(tex=512,floor=False,seed=121)
def RosterFrameR(p):        # 3.6 x 3.1 oak frame round the live felt (3.28 x 2.68), pencil ledge. origin felt centre; back z .09
    for s in(-1,1): p.box(s*1.72,0,-.03,.20,3.02,.24,'dwoody',b=.03); p.box(0,s*1.42,-.03,3.66,.21,.27,'dwoodx',b=.03)
    p.box(0,-1.55,-.16,2.7,.05,.36,'dwoodx',b=0); p.box(0,-1.51,-.33,2.7,.09,.04,'dwoodx',b=0); p.cyl(.5,-1.50,-.18,.03,.5,'tmust','x',6); [p.box(s*1.72,q*1.42,-.172,.22,.22,.02,'brass',b=0) for s in(-1,1) for q in(-1,1)]; p.box(0,1.42,-.175,1.5,.12,.02,'brass',b=0)
@prop(tex=1024,floor=False,seed=122)
def LabWindowR(p):          # frame for the 40 x 9.5 glass, both sides. origin glass centre
    for q in(-1,1):
        z=q*.52
        for s in(-1,1): p.box(s*20.05,0,z,.42,9.9,.16,'tnavyS',b=.02); p.box(0,s*4.80,z,40.56,.40,.20,'tnavyS',b=.02)
        for x in(-13.33,-6.67,0,6.67,13.33): p.box(x,0,q*.20,.20,9.4,.22,'tnavyS',b=.02)
        p.box(0,1.9,q*.19,39.8,.14,.18,'tnavyS',b=0); [p.bolt(x,s*4.80,z+q*.08,'+z' if q>0 else '-z',.05) for s in(-1,1) for x in range(-19,20,4)]
        p.box(0,-5.02,q*.72,40.6,.12,.62,'concR',b=.02)
    [p.box(s*19.95,0,0,.12,9.5,1.0,'tnavyS',b=0) for s in(-1,1)]; [p.box(0,s*4.70,0,39.9,.12,1.0,'tnavyS',b=0) for s in(-1,1)]
@prop(tex=512,floor=False,seed=123)
def BoothWindowR(p):        # 3 x 3 inspection window in a 1 thick wall: origin glass centre, faces z -.5 and .5
    for q in(-1,1): [p.box(s*1.66,0,q*.55,.40,3.75,.14,'tnavyS',b=.02) for s in(-1,1)]; [p.box(0,s*1.68,q*.55,3.76,.40,.18,'tnavyS',b=.02) for s in(-1,1)]; [p.bolt(s*1.68,y,q*(.64 if abs(y)>1.5 else .62),'+z' if q>0 else '-z',.055) for s in(-1,1) for y in(-1.66,-.83,0,.83,1.66)]
    [p.box(s*1.50,0,0,.10,3.0,1.1,'tnavyS',b=0) for s in(-1,1)]; [p.box(0,s*1.50,0,3.0,.10,1.1,'tnavyS',b=0) for s in(-1,1)]
@prop(tex=512,seed=124)
def HatchCurbR(p):          # 3.9 square, clear 3.0; low worn steel frame let into the slab, hinge lugs and yellow edge. origin floor middle
    for s in(-1,1): p.box(s*1.68,.08,0,.36,.16,3.72,'chain',b=.02); p.box(0,.08,s*1.68,3.0,.16,.36,'chain',b=.02); p.box(s*1.84,.165,0,.06,.02,3.7,'tmust',b=0); p.box(0,.165,s*1.84,3.7,.02,.06,'tmust',b=0); p.box(s*.8,.20,1.68,.3,.12,.22,'dsteel',b=0)
    [p.box(s*1.52,-.45,0,.05,.95,3.0,'dsteel',b=0) for s in(-1,1)]; [p.box(0,-.45,s*1.52,3.0,.95,.05,'dsteel',b=0) for s in(-1,1)]
@prop(tex=1024,seed=125)
def BundCurbR(p):           # 10 long kerb along x, 1.6 high, 1.0 deep: chipped concrete with old yellow paint on top
    slab(p,[(-.5,0),(-.47,1.30),(-.40,1.40),(.40,1.40),(.47,1.30),(.5,0)],-5,5,'concS'); slab(p,[(-.475,1.28),(-.44,1.45),(-.34,1.55),(.34,1.55),(.44,1.45),(.475,1.28)],-5,5,'tmust')
def pumpset(p,mc,mm):       # end-suction pump on the -x side, motor on the +x side, one bedplate. shaft y 2.5. suction face x -5.65 (pipe r .85), discharge face y 5.35 at x -3.6 (pipe r .70)
    p.box(0,.16,0,11.4,.32,4.2,'concS',b=.05); p.box(0,.52,-1.55,10.8,.42,.34,'dsteel',b=.02); p.box(0,.52,1.55,10.8,.42,.34,'dsteel',b=.02); [p.box(x,.50,0,.34,.36,2.8,'dsteel',b=0) for x in(-5.1,-2.4,.4,2.0,5.1)]; p.box(-3.6,.76,0,3.2,.08,3.0,'dsteel',b=0); p.box(3.3,.76,0,3.8,.08,3.0,'dsteel',b=0)
    [p.bolt(x,.73,z,'+y',.10) for x in(-5.1,-1.2,1.2,5.1) for z in(-1.55,1.55)]
    c=-3.6; p.lathe([(1.0,-.72),(1.55,-.66),(1.80,-.40),(1.86,0),(1.80,.40),(1.55,.66),(1.0,.72)],mc,c,2.5,0,axis='x',n=36)
    p.lathe([(1.72,-.10),(1.98,-.10),(1.98,.10),(1.72,.10)],mc,c,2.5,0,axis='x',n=36,caps=False); [p.bolt(c-.10,2.5+1.90*cs(a),1.90*sn(a),'-x',.07) for a in range(15,360,30) if not 330<a or a<30]
    p.lathe([(.95,-.6),(.80,-1.0),(.80,-1.85)],mc,c,2.5,0,axis='x',n=24,caps=False); p.lathe([(.80,-1.93),(1.32,-1.93),(1.32,-2.05),(.72,-2.05)],'dsteel',c,2.5,0,axis='x',n=24,caps=False); p.lathe([(.80,-1.72),(1.32,-1.72),(1.32,-1.86),(.80,-1.86)],mc,c,2.5,0,axis='x',n=24,caps=False); [p.cyl(c-1.89,2.5+1.13*cs(a),1.13*sn(a),.07,.52,'bolt','x',6) for a in range(22,360,45)]
    p.lathe([(1.05,3.6),(.80,4.35),(.70,4.60),(.70,5.10)],mc,c,0,0,n=24,caps=False); p.lathe([(.68,5.02),(1.14,5.02),(1.14,5.16),(.68,5.16)],mc,c,0,0,n=24,caps=False); p.lathe([(.68,5.21),(1.14,5.21),(1.14,5.35),(.68,5.35)],'dsteel',c,0,0,n=24,caps=False); [p.cyl(c+.96*cs(a),5.18,.96*sn(a),.06,.50,'bolt','y',6) for a in range(22,360,45)]
    [p.box(c,1.0,s*1.15,1.1,.55,.42,mc,b=.04) for s in(-1,1)]; [p.box(c+k*.32,1.55,s*1.10,.10,.9,.34,mc,b=0) for k in(-1,1) for s in(-1,1)]
    [p.box(c,2.5+1.88*cs(a),1.88*sn(a),.9,.14,.20,mc,b=0,rx=a) for a in(60,120,240,300)]
    p.lathe([(1.25,.70),(1.25,.86),(.78,.92),(.62,1.3),(.62,2.35),(.74,2.40),(.74,2.60),(.3,2.62)],mc,c,2.5,0,axis='x',n=26); [p.box(c+1.55,2.5+.72*cs(a),.72*sn(a),1.0,.30,.08,mc,b=0,rx=a) for a in(0,90,180,270)]; p.box(c+1.9,1.35,0,.5,1.2,.9,mc,b=.03); p.cyl(c+1.6,3.3,0,.12,.30,'brass','y',10); p.cyl(c+1.6,3.5,0,.20,.14,'brass','y',12)
    # coupling under a slotted guard
    p.cyl(-.1,2.5,0,.18,2.4,'steelp','x',12); p.push(0,2.5,0); v=[(.92*cs(a),.92*sn(a)+.0) for a in range(0,181,15)]; prism(p,[(q[0],q[1]) for q in v]+[(-.92,-1.72),(.92,-1.72)],-.62,.62,'tmust'); p.pop(); [p.box(-.45+k*.18,1.95,s*.925,.07,.9,.02,'black',b=0) for k in range(6) for s in(-1,1)]; [p.bolt(k*.45,1.05,-.93,'-z',.05) for k in(-1,1)]
    # motor
    motor(p,3.25,2.5,0,1.42,3.75,'x',mm); [p.box(3.25+k*1.05,1.02,s*1.0,.5,.55,.62,mm,b=.03) for k in(-1,1) for s in(-1,1)]; p.cyl(.98,2.5,0,.22,.5,'steelp','x',12)
    p.box(3.2,3.95,-.62,1.5,.85,.95,mm,b=.05); p.box(3.2,4.40,-.62,1.6,.08,1.05,'dsteel',b=.02); [p.bolt(3.2+i*.66,4.45,-.62+j*.40,'+y',.045) for i in(-1,1) for j in(-1,1)]; p.tube([(3.95,3.85,-.62),(4.35,3.85,-.7),(4.75,3.4,-1.2),(4.9,2.2,-1.75),(4.9,.4,-1.85)],.09,'cable',9); p.tube([(3.0,3.88,0),(3.0,4.15,.25),(3.0,4.15,.65),(3.0,3.75,.8)],.07,'galv',8)
    tag(p,-3.6,1.55,-1.33,.9,.4); tag(p,3.2,3.95,-1.10,.8,.4)
    p.tube([(-3.6,4.75,-.70),(-3.6,4.75,-1.05),(-3.6,5.0,-1.15)],.045,'brass',7); rmeter(p,-3.6,5.25,-1.05,.28,'g1'); p.tube([(-4.9,3.28,-.2),(-4.9,3.6,-.4),(-4.9,3.75,-.4)],.045,'brass',7); rmeter(p,-4.9,3.95,-.30,.24,'g2')
    p.tube([(-1.9,1.1,-.3),(-1.9,.9,-.9),(-1.9,.85,-1.3),(-1.9,.38,-2.0)],.05,'galv',7)
@prop(tex=2048,seed=126)
def BigPumpR(p): pumpset(p,'tpowR','tnavy')
@prop(tex=1024,seed=127)
def BackwashPumpR(p):       # 6.4 x 4.1 x 2.4, pump on the +x side
    p.push(0,0,0,ry=180,sc=.56); pumpset(p,'tnavy','tmar'); fl(p,-3.6,5.45,0,.62,'y'); gv(p,-3.6,6.35,0,.58,'y',(0,0,-1)) ; p.pop()
# ---- batch X (Dec 25 evening): stair sill, valve key, hiding places
F.update({'canvas':('6d6a55','5e5b48',0,.95,.10,'4a4838',0,.0,None),'grip':('7d2b24','6b231d',0,.62,.30,'4c1a16',0,.0,None)})
@prop(tex=1024,floor=False,seed=130)
def StairSillR(p):          # 20 x 1.04 x .55: the landing edge between the hall floor and the top step. origin: top surface, middle; stairs towards -z
    for a,b in((-10.0,-3.36),(-3.32,3.32),(3.36,10.0)): p.box((a+b)/2,-.28,.02,b-a,.54,1.02,'concT',b=.02)
    for a,b in((-9.9,-.05),(.05,9.9)): p.box((a+b)/2,-.012,-.36,b-a,.05,.30,'chain',b=0); p.box((a+b)/2,-.10,-.505,b-a,.22,.05,'chain',b=0); [p.box(a+.5+q*(b-a-1)/6,.016,-.36,.09,.012,.09,'bolt',b=0) for q in range(7)]
@prop(tex=1024,floor=False,seed=131)
def ValveKeyR(p):           # long T key for the floor valves, lies along z: T bar at -z, square socket at +z. 1.7 x .34 x 3.1
    p.cyl(0,0,.1,.085,2.6,'steelp','z',14); p.lathe([(.085,-1.18),(.15,-1.14),(.15,-.98),(.085,-.94)],'dsteel',0,0,0,axis='z',n=16,caps=False)
    p.cyl(0,0,-1.32,.11,.34,'dsteel','z',14); p.cyl(0,0,-1.42,.085,1.62,'steelp','x',14); [p.cyl(s*.56,0,-1.42,.125,.52,'grip','x',16,b=.03) for s in(-1,1)]; [p.lathe([(.125,s*q-.012),(.14,s*q),(.125,s*q+.012)],'grip',0,0,-1.42,axis='x',n=16,caps=False) for s in(-1,1) for q in(.38,.50,.62,.74)]; [p.cyl(s*.835,0,-1.42,.10,.03,'dsteel','x',14) for s in(-1,1)]
    p.box(0,0,1.42,.32,.32,.42,'dsteel',b=.03); p.box(0,0,1.62,.36,.36,.10,'steelp',b=.02); p.box(0,0,1.672,.20,.20,.02,'dark',b=0); p.lathe([(.085,1.02),(.17,1.10),(.17,1.18),(.12,1.22)],'dsteel',0,0,0,axis='z',n=16,caps=False)
    p.lathe([(.088,-.30),(.105,-.28),(.105,.28),(.088,.30)],'tmust',0,0,0,axis='z',n=16,caps=False)
    p.tube([(0,.12,-.62),(.10,.17,-.60),(.24,.10,-.52)],.018,'steelp',6); p.push(.40,.06,-.42,ry=28); p.cyl(0,0,0,.21,.035,'brass','y',22); p.cyl(0,.02,0,.17,.01,'tmar','y',22); p.pop()
@prop(tex=1024,seed=132)
def HideLockerBodyR(p):     # 4.5 x 8.32 x 3.4, open front (z -1.5), empty inside. Doors are their own mesh (HideDoorR)
    p.box(0,.2,0,4.4,.4,3.2,'dsteel',b=.03); p.box(0,8.22,0,4.5,.2,3.4,'tnavy',b=.04); [p.box(s*2.16,4.3,.05,.12,7.8,3.1,'tnavy',b=.02) for s in(-1,1)]; p.box(0,4.3,1.60,4.3,7.8,.08,'tnavy',b=0)
    [p.box(s*2.05,4.3,-1.46,.20,7.8,.10,'tnavy',b=0) for s in(-1,1)]; p.box(0,8.02,-1.46,4.1,.2,.10,'tnavy',b=0); p.box(0,.48,-1.46,4.1,.16,.10,'tnavy',b=0); p.box(0,.42,0,4.0,.04,2.9,'galv',b=0)
    p.box(0,7.35,.35,4.1,.08,2.3,'galv',b=0); p.box(0,7.18,1.5,4.0,.5,.10,'dwoodx',b=.02); [p.tube([(x,7.05,1.42),(x,6.9,1.25),(x,6.95,1.08),(x,7.08,1.05)],.035,'galv',6) for x in(-1.4,-.5,.5,1.4)]; p.louvres(0,1.4,1.55,2.4,.8,4,'tnavy')
    [p.cyl(s*2.05,y,-1.53,.055,.42,'bolt','y',8) for s in(-1,1) for y in(1.4,4.3,7.2)]; [p.box(s*2.23,y,0,.03,.10,2.8,'dsteel',b=0) for s in(-1,1) for y in(2.4,5.9)]
@prop(tex=1024,seed=133)
def HideDoorR(p):           # one leaf, 1.96 x 7.4 x .14. origin: hinge line at the floor of the leaf, leaf grows to +x, outside is -z. Five real slits at eye height, the same turned upside down
    W=1.96;H=7.4; f=.20
    [p.box(x,H/2,0,f,H,.12,'tnavy',b=.02) for x in(f/2,W-f/2)]; p.box(W/2,H/2,0,W-2*f+.02,1.0,.10,'tnavy',b=0)
    for s in(-1,1):          # above and below the middle rail, mirrored, so one mesh serves both leaves
        y=lambda q:H/2+s*q
        p.box(W/2,y(3.55),0,W-2*f+.02,.30,.12,'tnavy',b=0); p.box(W/2,y(.80),0,W-2*f+.02,.62,.05,'tnavy',b=0); p.box(W/2,y(2.95),0,W-2*f+.02,.92,.05,'tnavy',b=0)
        for i in range(7): p.box(W/2,y(1.18+i*.205),0,W-2*f+.02,.115,.045,'tnavy',b=0,rx=s*24)
        p.box(W/2,y(.80),-.035,W-2*f-.24,.40,.03,'tnavy',b=0); p.box(W/2,y(2.95),-.035,W-2*f-.24,.68,.03,'tnavy',b=0)
    p.box(W-.32,H/2,-.09,.16,.8,.08,'steelp',b=.02); dhandle(p,W-.32,H/2,-.13,.5,vert=True); [p.box(.10,y,-.07,.24,.36,.03,'dsteel',b=0) for y in(1.0,3.9-.2,6.4)]
@prop(tex=1024,seed=134)
def HideTarpR(p):           # canvas thrown over the steel table (8 x 4): hangs to .5 off the floor, front has a gap to crawl through. y 4.87 table top
    import random as rr; g=rr.Random(5); T=4.90
    def sheet(P,n,m,mat='canvas'):      # P(u,v) -> xyz, double sided
        v=[];f=[]
        for j in range(m+1):
            for i in range(n+1): v.append(P(i/n,j/m))
        k=len(v); v2=[(a[0],a[1]+.0,a[2]) for a in v]
        f=[(j*(n+1)+i,j*(n+1)+i+1,(j+1)*(n+1)+i+1,(j+1)*(n+1)+i) for j in range(m) for i in range(n)]; p._add(v,f,mat); p._add(v2,[q[::-1] for q in f],mat)
    w=lambda t,s:math.sin(t*9+s)*.10+math.sin(t*23+s*2)*.045
    sheet(lambda u,v:(-4.08+8.16*u,T+.03*math.sin(u*11+v*5)+.02*math.sin(v*17),-2.08+4.16*v),28,14)
    sheet(lambda u,v:(-4.08+8.16*u,T-v*(4.35+.25*math.sin(u*7)),2.08+v*(.16+w(u*4,1))),30,8)
    for s in(-1,1): sheet(lambda u,v,s=s:(s*(4.08+v*(.18+w(u*2.4,s+2))),T-v*(4.3+.3*math.sin(u*6+s)),-2.08+4.16*u),18,8)
    for a,b,q in((-4.08,-1.35,0),(1.55,4.08,3)): sheet(lambda u,v:(a+(b-a)*u+(.22 if q==0 else -.22)*v*v*(1 if (u>.5)==(q==0) else 0),T-v*(4.2+.35*math.sin(u*5+q)),-2.08-v*(.18+w(u*2,q))),14,8)
    sheet(lambda u,v:(-1.35+2.9*u,T-v*(.55+.25*math.sin(u*math.pi)),-2.08-v*(.10+.05*math.sin(u*9))),12,3)
    p.tube([(-4.15,T-.5,-2.2),(-4.2,T-.6,0),(-4.15,T-.5,2.2)],.035,'cable',6); [p.lathe([(.05,-.01),(.09,-.01),(.09,.02),(.05,.02)],'brass',x,T-.18,-2.13,axis='z',n=10,caps=False) for x in(-3.8,-2.6,2.7,3.8)]
