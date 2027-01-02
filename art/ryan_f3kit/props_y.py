# FLOOR 2 kit (R106, Dec 30): original models. Frame: x right, y up, front = -Z, floor y 0 (wall pieces: back on z 0).
from f5lib import *
from props_v import fam,prop as _p,rad,cs,sn,band,gv
from props_g import out,lamp,button,dhandle,lever
from props_r import _bolt,fl
from props_o import collar,hwheel,motor,bend
import types,random
R={}
def _box(s,x,y,z,sx,sy,sz,mat,b=None,**k): Prop.box(s,x,y,z,sx,sy,sz,mat,b=0 if (b is not None and b<=.015) or min(sx,sy,sz)<=.05 else b,**k)
def prop(**k):
    def d(f):
        def g(p): p.bolt=types.MethodType(_bolt,p); p.box=types.MethodType(_box,p); f(p)
        R[f.__name__]=(g,k); return f
    return d
fam('enamel','c6c0ac','b9b29c',.30,.30); fam('enblue','31465a','293b4c',.34,.30); fam('wgreen','4e6558','43574b',.42,.40); fam('wgreenR','4e6558','43574b',.42,.45)
fam('ironR','4b4743','3d3936',.30,.75); fam('mainR','3e5a63','34494f',.45,.55); fam('redl','8a332a','762b24',.45,.25); fam('galvR','8b9192','777e80',.16,.42,.7)
def plateframe(p,w,h,y=0,t=.16,mat='enamel',rim='dsteel'):
    """an enamel plate in a pressed steel tray, standing off the wall on four posts"""
    z=-.34; p.box(0,y,z+t/2,w,h,t,rim,b=.04); p.box(0,y,z-.012,w-.20,h-.20,.05,mat,b=.02)
    for s in(-1,1):
        p.box(s*(w/2-.05),y,z-.03,.10,h,.10,rim,b=.03); p.box(0,y+s*(h/2-.05),z-.03,w-.02,.10,.10,rim,b=.03)
        for q in(-1,1):
            x,yy=s*(w/2-.30),y+q*(h/2-.26); p.cyl(x,yy,-.09,.07,.18,'bolt','z',10); p.cyl(x,yy,-.02,.14,.04,'dsteel','z',14); p.bolt(x,yy,z-.045,'-z',.055)
@prop(tex=512,floor=False)
def SignS(p): plateframe(p,1.9,1.2)
@prop(tex=512,floor=False)
def SignM(p): plateframe(p,4.4,1.7)
@prop(tex=1024,floor=False)
def SignL(p): plateframe(p,6.6,1.9)
@prop(tex=1024,floor=False)
def SignXL(p): plateframe(p,11,2.8)
def saddle(p,mat='galvR',fit=1.62,open_=0):
    """repair clamp for a 3.1 stud pillar: two half shells, rubber under them, three draw bolts each side. centre = 0,0,0, axis y"""
    r=fit; H=2.7
    for s in(-1,1):
        n=22; a0,a1=6,174
        P=[(r*cs(a),r*sn(a)) for a in[a0+(a1-a0)*i/n for i in range(n+1)]]
        def shell(r0,r1,h,m):
            v=[];f=[]
            for i in range(n+1):
                a=a0+(a1-a0)*i/n
                for rr,yy in((r0,-h/2),(r1,-h/2),(r1,h/2),(r0,h/2)): v.append((rr*cs(a),yy,s*rr*sn(a)))
            for i in range(n):
                for j in range(4): f.append((i*4+j,i*4+(j+1)%4,(i+1)*4+(j+1)%4,(i+1)*4+j))
            f+= [(0,1,2,3),(n*4,n*4+3,n*4+2,n*4+1)]; p._add(v,f,m)
        shell(r-.05,r+.03,H+.24,'rubber'); shell(r+.03,r+.17,H,mat)
        for y in(-H/2+.07,0,H/2-.07): shell(r+.16,r+.27,.14,mat)
        for q in(-1,1):
            p.box(q*(r+.40),0,s*.20,.62,H,.13,mat,b=.03)
            for y in(-.9,0,.9): p.box(q*(r+.30),y+.32,s*.40,.40,.08,.36,mat,b=.02)
    for q in(-1,1):
        for y in(-.9,0,.9):
            p.cyl(q*(r+.50),y,0,.075,1.05,'bolt','z',10)
            for s in(-1,1): p.cyl(q*(r+.50),y,s*.33,.15,.13,'bolt','z',6); p.cyl(q*(r+.50),y,s*.275,.18,.03,'bolt','z',14)
@prop(tex=1024,floor=False)
def ClampFit(p): saddle(p)
@prop(tex=1024,floor=False)
def ClampHalf(p):     # one half as it hangs on the rack: the open side looks at you, top at y 0
    r=1.62;H=2.5;n=20
    def shell(r0,r1,h,m,y=0):
        v=[];f=[]
        for i in range(n+1):
            a=8+164*i/n
            for rr,yy in((r0,-h/2),(r1,-h/2),(r1,h/2),(r0,h/2)): v.append((rr*cs(a),y+yy-H/2,rr*sn(a)-r-.25))
        for i in range(n):
            for j in range(4): f.append((i*4+j,i*4+(j+1)%4,(i+1)*4+(j+1)%4,(i+1)*4+j))
        f+=[(0,1,2,3),(n*4,n*4+3,n*4+2,n*4+1)]; p._add(v,f,m)
    shell(r-.05,r+.03,H+.1,'rubber'); shell(r+.03,r+.17,H,'galvR')
    for y in(-H/2+.07,0,H/2-.07): shell(r+.16,r+.27,.14,'galvR',y)
    for q in(-1,1):
        p.box(q*(r+.38),-H/2,-r-.05,.58,H,.13,'galvR',b=.03)
        for y in(-.85,0,.85): p.cyl(q*(r+.48),y-H/2,-r+.02,.15,.12,'bolt','z',6); p.cyl(q*(r+.48),y-H/2,-r-.24,.075,.44,'bolt','z',10)
@prop(tex=1024)
def ClampRack(p):     # trestle with three pegs, a bolt bin and a spanner board
    for x in(-7.5,-2.5,2.5,7.5):
        p.box(x,3.2,0,.34,6.4,.34,'tmust',b=.05); p.box(x,.09,-.0,.9,.18,2.6,'tmust',b=.04); p.box(x,1.25,.60,.2,2.7,.2,'tmust',rx=-24); p.box(x,1.25,-.60,.2,2.7,.2,'tmust',rx=24)
        for z in(-1.1,1.1): p.bolt(x,.18,z,'+y',.08)
    for y in(6.3,1.0): p.box(0,y,0,15.3,.34,.30,'tmust',b=.05)
    p.box(0,5.75,-.12,15.0,.20,.12,'dsteel',b=.03)
    for c in(-5.0,0,5.0):
        for q in(-.9,.9): p.tube([(c+q,5.9,-.15),(c+q,5.9,-.75),(c+q,6.12,-.95)],.085,'bolt',8); p.box(c+q,5.9,-.17,.3,.42,.06,'dsteel')
    p.box(0,.74,-.62,6.2,.08,1.1,'galvR'); p.box(0,1.02,-1.15,6.2,.62,.07,'galvR'); p.box(0,1.02,-.09,6.2,.62,.07,'galvR')
    for x in(-3.1,-1.03,1.03,3.1): p.box(x,1.02,-.62,.07,.62,1.1,'galvR')
    rn=random.Random(5)
    for c in(-2.06,0,2.06):
        for i in range(16): p.cyl(c+rn.uniform(-.8,.8),.86+rn.random()*.16,-.62+rn.uniform(-.38,.38),.075,rn.uniform(.4,.75),'bolt' if rn.random()<.7 else 'rust','xz'[rn.randrange(2)],6)
fam('trail','c79f26','a57f1c',.50,.38)
@prop(tex=1024,floor=False)
def TankGate(p):      # 5.9 wide mesh gate, hinge on the left post (x=+2.95), origin bottom middle
    for x in(-2.86,2.86): p.tube([(x,.16,0),(x,3.6,0)],.115,'tmust',10)
    for y in(.18,1.9,3.58): p.tube([(-2.86,y,0),(2.86,y,0)],.115,'tmust',10)
    p.tube([(-2.8,.25,0),(2.8,1.85,0)],.07,'tmust',8)
    for i in range(1,16): x=-2.86+i*5.72/16; p.cyl(x,1.88,.0,.026,3.4,'galv','y',5)
    for i in range(1,10): y=.18+i*3.4/10; p.cyl(0,y,.03,.026,5.7,'galv','x',5)
    for y in(.55,3.1):
        p.cyl(3.06,y,0,.16,.34,'dsteel','y',12); p.box(2.98,y,0,.16,.2,.2,'dsteel')
    p.box(-2.86,1.95,-.02,.34,.62,.30,'dsteel',b=.05); p.tube([(-2.86,2.02,-.18),(-2.86,2.02,-.42),(-2.45,2.02,-.44)],.055,'bolt',8)
@prop(tex=2048,floor=False)
def FloodGate(p):     # 14.8 x 11, bottom y 0, middle z 0; both faces ribbed
    W,H=14.8,11
    p.box(0,H/2,0,W-.2,H-.1,.36,'wgreenR',b=.05)
    for s in(-1,1):
        for x in(-7.15,-4.3,-1.43,1.43,4.3,7.15): p.box(x,H/2,s*.36,.34,H-.2,.42,'wgreenR',b=.06)
        for y in(.28,2.9,5.5,8.1,10.72): p.box(0,y,s*.30,W-.2,.36,.32,'wgreenR',b=.06)
        for x in(-7.15,-4.3,-1.43,1.43,4.3,7.15):
            for y in(1.5,4.2,6.8,9.4): p.bolt(x,y,s*.56,'+z' if s>0 else '-z',.09)
        for x in(-5.72,-2.86,0,2.86,5.72): p.box(x,.95,s*.20,2.3,.62,.05,'tmust')
    p.box(0,-.02,0,W-.1,.20,.56,'rubber',b=.06)
    for x in(-6.2,6.2): p.box(x,H+.3,0,.5,.8,.34,'dsteel',b=.05); p.cyl(x,H+.42,0,.16,.6,'bolt','z',12)
@prop(tex=1024,floor=False)
def FloodGear(p):     # chain box beside the door: wall z 0, wheel shaft comes out at 0,0,-1.45
    p.box(0,0,-.10,2.7,3.3,.20,'dsteel',b=.05); p.box(0,0,-.62,2.1,2.7,.90,'wgreen',b=.12); p.box(0,0,-1.10,1.7,2.3,.10,'wgreen',b=.05)
    for x in(-.7,.7):
        for y in(-1,1): p.bolt(x,y,-1.16,'-z',.075)
    for x in(-1.2,1.2):
        for y in(-1.45,1.45): p.bolt(x,y,-.21,'-z',.09)
    out(p,[(.46,-1.10),(.46,-1.22),(.30,-1.27),(.30,-1.42)],'dsteel',0,0,0,20) if False else p.cyl(0,0,-1.22,.42,.2,'dsteel','z',22); p.cyl(0,0,-1.36,.16,.3,'bolt','z',14)
    p.cyl(1.35,.75,-.62,.24,1.2,'dsteel','x',16); p.cyl(2.05,.75,-.62,.62,.34,'dsteel','x',26); p.cyl(2.05,.75,-.62,.40,.50,'bolt','x',20); p.box(2.05,-.15,-.12,.8,.5,.24,'dsteel')
    for z in(-.05,-1.19):
        for i in range(18): p.push(2.05,.75+i*.36+.2,z,0,90 if i%2 else 0,0); p.tube([(-.07,-.15,0),(.07,-.15,0),(.07,.15,0),(-.07,.15,0)],.035,'bolt',5,closed=True); p.pop()
@prop(tex=1024,floor=False)
def WheelRed(p):      # 2.5 handwheel, axis z, front -z, hub back on z 0
    R0=1.22; p.ring(0,0,-.34,R0,.105,'redl','z',36,10); p.cyl(0,0,-.20,.26,.40,'redl','z',18); p.cyl(0,0,-.42,.13,.10,'bolt','z',6)
    for i in range(5):
        a=i*72+18; p.tube([(.2*cs(a),.2*sn(a),-.26),(.7*cs(a),.7*sn(a),-.30),(R0*cs(a),R0*sn(a),-.34)],.075,'redl',8)
    p.cyl(R0*.0+.86,.86,-.56,.085,.36,'redl','z',12)
@prop(tex=1024)
def WinchStand(p):    # davit with a hand winch: base 2.8, jib reaches 2.9 in front (towards -z)
    p.box(0,.10,.1,2.8,.20,2.6,'dsteel',b=.04)
    for x in(-1.15,1.15):
        for z in(-.95,1.15): p.bolt(x,.20,z,'+y',.10)
    for s in(-1,1):
        p.box(s*.95,1.9,.25,.24,3.5,.55,'tmust',b=.05); p.box(s*.95,1.0,-.40,.18,2.0,.22,'tmust',rx=26); p.cyl(s*.95,2.2,.3,.34,.30,'dsteel','x',20)
    p.box(0,3.62,.25,2.2,.26,.60,'tmust',b=.05); p.box(0,3.95,.25,.6,.5,.5,'tmust',b=.05)
    p.tube([(0,3.9,.25),(0,4.35,-.5),(0,4.62,-1.7),(0,4.66,-2.75)],.17,'tmust',12); p.tube([(0,3.8,-.05),(0,4.36,-1.5)],.09,'tmust',8)
    p.cyl(0,4.40,-2.75,.36,.16,'dsteel','x',24); p.cyl(0,4.40,-2.75,.10,.44,'bolt','x',10)
    for s in(-1,1): p.box(s*.16,4.42,-2.75,.06,.62,.42,'dsteel')
@prop(tex=512,floor=False)
def WinchDrum(p):     # axis x, centre 0
    p.cyl(0,0,0,.30,1.5,'rope','x',18)
    for i in range(9): p.ring(-.56+i*.14,0,0,.34,.068,'rope','x',18,6)
    for s in(-1,1): p.cyl(s*.72,0,0,.66,.09,'dsteel','x',28)
    p.cyl(.55+.35,0,0,.12,1.3,'bolt','x',12); p.cyl(1.0,0,0,.5,.16,'dsteel','x',24)
    for i in range(20): p.push(1.0,0,0,rx=i*18); p.box(0,.52,0,.15,.12,.10,'dsteel',b=0); p.pop()
@prop(tex=512,floor=False)
def WinchCrank(p):    # beside the drum: arm and red grip
    p.cyl(1.52,0,0,.17,.22,'dsteel','x',14); p.box(1.60,.52,0,.12,1.2,.24,'dsteel',b=.03); p.cyl(1.98,1.02,0,.13,.72,'redl','x',14); p.cyl(1.66,1.02,0,.07,.2,'bolt','x',8)
@prop(tex=1024,floor=False)
def SwitchBox(p):     # pillar lamp switch: 1.7 x 2.3, straps for a round pillar, conduit away upwards
    p.box(0,0,-.30,1.7,2.3,.50,'wgreen',b=.09); p.box(0,0,-.58,1.5,2.1,.08,'wgreen',b=.03)
    for x in(-.62,.62):
        for y in(-.9,.9): p.bolt(x,y,-.63,'-z',.06)
    p.box(0,.0,-.64,.56,1.5,.06,'dsteel',b=.02); p.box(0,0,-.665,.16,1.2,.04,'dark',b=0)
    p.box(0,.86,-.64,1.0,.26,.04,'enamel',b=0); p.box(0,-.92,-.64,1.0,.22,.04,'enamel',b=0)
    p.cyl(0,1.26,-.30,.17,.26,'dsteel','y',14); p.tube([(0,1.3,-.30),(0,3.4,-.30)],.105,'galvR',10)
    for y in(2.0,3.1): p.box(0,y,-.18,.46,.12,.34,'dsteel',b=.02); p.bolt(.17,y,-.36,'-z',.04); p.bolt(-.17,y,-.36,'-z',.04)
    p.cyl(-.45,-1.22,-.30,.14,.2,'dsteel','y',12)
    for y in(.78,-.78): p.box(0,y,-.06,1.95,.18,.12,'dsteel',b=.02)
@prop(tex=512,floor=False)
def SwitchLever(p):   # pivot at 0,0,0, points up
    p.cyl(0,0,0,.13,.22,'dsteel','x',14); p.tube([(0,0,0),(0,.35,-.05),(0,.72,-.05)],.055,'bolt',10); p.lathe([(.05,0),(.13,.05),(.15,.25),(.12,.42),(.0,.47)],'redl',0,.70,-.05,n=16)
@prop(tex=2048)
def BigMain(p):       # 5 stud water main, 12 long along x, axis at y 0
    rr=2.45; p.cyl(0,0,0,rr,11.4,'mainR','x',40)
    for s in(-1,1):
        out_=[(rr-.05,-.2),(rr+.62,-.2),(rr+.62,.2),(rr-.05,.2)]; p.lathe(out_,'mainR',s*5.8,0,0,'x',40,False)
        for i in range(16): p.bolt(s*5.62,(rr+.36)*cs(i*22.5),(rr+.36)*sn(i*22.5),'-x' if s>0 else '+x',.13)
    for x in(-3,3): p.lathe([(rr,-.14),(rr+.12,-.10),(rr+.12,.10),(rr,.14)],'mainR',x,0,0,'x',40,False)
@prop(tex=1024)
def MainBend(p):      # quarter bend: from -x (flange at x -3.6) down (flange at y -3.6), centre line meets at 0,0
    rr=2.45; n=9; P=[(-3.6,0,0)]+[(-3.4+3.4*sn(90*i/n),-3.4+3.4*cs(90*i/n),0) for i in range(n+1)]+[(0,-3.6,0)]; p.tube(P,rr,'mainR',36,caps=False)
    p.lathe([(rr-.05,-.2),(rr+.62,-.2),(rr+.62,.2),(rr-.05,.2)],'mainR',-3.6,0,0,'x',40,False); p.lathe([(rr-.05,-.2),(rr+.62,-.2),(rr+.62,.2),(rr-.05,.2)],'mainR',0,-3.6,0,'y',40,False)
@prop(tex=512,floor=False)
def MainHanger(p):    # strap round the main and two rods to the roof 9.7 above its axis
    rr=2.62; p.tube(p.arc((0,0,0),rr,180,360,'yz' if False else 'xy',18),.10,'dsteel',6) if False else None
    pts=[(0,rr*sn(a),rr*cs(a)) for a in range(180,361,10)]; v=[];f=[]
    for q in pts:
        k=(rr+.09)/rr
        for x,m in((-.3,1),(.3,1),(.3,k),(-.3,k)): v.append((x,q[1]*m,q[2]*m))
    for i in range(len(pts)-1):
        for j in range(4): f.append((i*4+j,i*4+(j+1)%4,(i+1)*4+(j+1)%4,(i+1)*4+j))
    p._add(v,f,'dsteel')
    for s in(-1,1):
        p.box(0,.25,s*(rr+.05),.6,.55,.14,'dsteel',b=.03); p.cyl(0,5.0,s*(rr+.05),.10,9.4,'galvR','y',10); p.cyl(0,.62,s*(rr+.05),.2,.16,'bolt','y',6); p.box(0,9.64,s*(rr+.05),1.1,.12,1.1,'dsteel',b=.03)
@prop(tex=2048)
def SpillTower(p):    # bellmouth overflow: an iron trumpet standing in a pool. 15 across, lip at y 9.5
    p.lathe([(3.0,0),(3.0,.5),(2.45,.7),(2.35,2.6),(2.42,4.6),(2.8,6.4),(3.7,7.9),(5.2,8.9),(6.9,9.35),(7.4,9.5),(7.5,9.72),(7.3,9.86),(6.9,9.7),(5.1,9.15),(3.5,8.2),(2.55,6.6),(2.1,4.4),(2.05,.6)],'ironR',n=56,caps=False)
    p.cyl(0,1.0,0,2.1,.3,'dark','y',30)
    for i in range(8):
        a=i*45; p.push(0,0,0,ry=a); p._add([(2.36,.6,-.11),(2.36,.6,.11),(3.4,7.55,-.11),(3.4,7.55,.11),(6.3,9.18,-.11),(6.3,9.18,.11),(5.6,7.7,-.11),(5.6,7.7,.11),(3.6,3.6,-.11),(3.6,3.6,.11),(2.95,.6,-.11),(2.95,.6,.11)],[(0,2,8,10),(2,4,6,8),(1,11,9,3),(3,9,7,5),(10,8,9,11),(8,6,7,9),(6,4,5,7)],'ironR'); p.pop()
    for i in range(16): p.bolt(2.75*cs(i*22.5),.5,2.75*sn(i*22.5),'+y',.11)
    for i in range(24): a=i*15+7.5; p.push(0,0,0,ry=a); p.box(6.75,10.3,0,.10,1.2,.34,'ironR',b=.02); p.pop()
    p.ring(0,10.9,0,6.75,.10,'ironR','y',48,8)
@prop(tex=1024)
def Shore(p):         # raking timber shore for a pillar at the back (z +): sole plate, post, two rakers, wedges. 14 high
    p.box(0,.22,-3.6,7.5,.44,1.2,'owA'); p.box(0,7.0,-.45,.95,13.2,.8,'owB')
    for s in(-1,1):
        a=(s*2.8,.45,-3.6); b=(s*.18,11.8,-1.0); L=math.dist(a,b); m=[(a[i]+b[i])/2 for i in range(3)]; d=V((b[0]-a[0],b[1]-a[1],b[2]-a[2])).normalized()
        q=V((0,1,0)).rotation_difference(d).to_euler('XYZ'); p.stack.append(p.stack[-1]@Matrix.Translation(m)@V((0,1,0)).rotation_difference(d).to_matrix().to_4x4()); p.box(0,0,0,.72,L,.72,'owC'); p.pop()
        p.box(s*2.8,.60,-4.2,.8,.26,1.0,'owB',rx=9)
    p.box(0,6.0,-1.02,3.2,.6,.34,'owC'); p.box(0,11.9,-1.1,1.7,.7,.7,'owA')
    for y in(5.9,6.15,11.8,12.05): p.bolt(.22,y,-1.45 if y>10 else -1.19,'-z',.09); p.bolt(-.22,y,-1.45 if y>10 else -1.19,'-z',.09)
    p.box(0,.22,-.45,1.9,.44,1.5,'owA')
@prop(tex=2048)
def RowBoat(p):       # clinker skiff, 12 long (z), keel on the floor, open top
    L=12;nS=17;nR=9
    def sec(t):   # t -1..1 along z
        w=2.15*(1-abs(t)**2.6*(.98 if t<0 else .30)); h=1.75+.55*abs(t)**2; k=.18+.55*max(0,-t)**3; return w,h,k
    def grid(off,mat,flip):
        v=[];f=[]
        for i in range(nS):
            t=-1+2*i/(nS-1); w,h,k=sec(t)
            for j in range(-nR,nR+1):
                u=abs(j)/nR; a=u*math.pi/2; st=(abs(j)%1.5)/1.5*.0; x=(w-off)*math.sin(a)**.75*(1 if j>0 else -1 if j<0 else 0); y=k+off+(h-k-off)*(1-math.cos(a))**.95+.05*(abs(j)%2); v.append((x,y,t*L/2*(1-off*.02)))
        m=2*nR+1
        for i in range(nS-1):
            for j in range(m-1): q=(i*m+j,i*m+j+1,(i+1)*m+j+1,(i+1)*m+j); f.append(q if not flip else q[::-1])
        p._add(v,f,mat); return v,m
    grid(0,'tnavy',False); grid(.14,'owCz',True)
    for s in(-1,1):
        P=[]
        for i in range(nS): t=-1+2*i/(nS-1); w,h,k=sec(t); P.append((s*(w-.02),h+.08,t*L/2))
        p.tube(P,.13,'owBz',7)
    def hx(t,y,off=.14):      # half width of the inside of the hull at height y
        w,h,k=sec(t); u=max(0,min(1,(y-k-off)/(h-k-off))); c=1-u**(1/.95); return (w-off)*math.sqrt(max(0,1-c*c))**.75
    for t in(-.34,.12,.56):
        w,h,k=sec(t); y=h-.50; q=min(hx(t-.10,y-.08),hx(t+.10,y-.08))-.05; p.box(0,y,t*L/2,2*q,.13,.95,'owA',b=.03)
    for i in range(2,12):
        t=-1+2*i/12; w,h,k=sec(t); ys=[k+.17+(h-k-.32)*q for q in(0,.12,.35,.62,1)]
        p.tube([(-(hx(t,y)-.045) if j else 0,y+.05,t*L/2) for j,y in reversed(list(enumerate(ys)))]+[(hx(t,y)-.045,y+.05,t*L/2) for y in ys[1:]],.05,'owBz',5)
    w,h,k=sec(1); P=[(( w-.03)*math.sin(j/9*math.pi/2)**.75*(1 if j>0 else -1)*(1 if j else 0),k+.02+(h-k)*(1-math.cos(j/9*math.pi/2))**.95) for j in range(0,10)]; Q=[(-x,y) for x,y in P[:0:-1]]+P; m=len(Q); p._add([(x,y,L/2-.13) for x,y in Q]+[(x,y,L/2+.03) for x,y in Q],[tuple(range(m))[::-1],tuple(range(m,2*m))]+[(j,(j+1)%m,m+(j+1)%m,m+j) for j in range(m)],'owCx'); p.tube([(0,sec(-1+2*i/12)[2]-.02,(-1+2*i/12)*L/2) for i in range(13)],.10,'owBz',7)
    p.ring(0,1.9,-L/2-.06,.16,.035,'bolt','x',14,6)
    p.box(.55,1.50,1.0,.15,.09,5.6,'owA',ry=4); p.box(.80,1.50,-2.3,.55,.05,1.3,'owA',ry=4)
@prop(tex=2048)
def TankStair(p):     # 6 wide: foot at z 0 (y 0), climbs towards +z: 17.7 up in 24. grating treads, channel stringers, tube rails both sides
    H,D=17.7,24.0; n=24; a=math.degrees(math.atan2(H,D)); Ls=math.hypot(H,D)
    for s in(-1,1):
        p.push(s*3.02,H/2-.25,D/2,rx=-a) if False else None
        p.stack.append(p.stack[-1]@Matrix.Translation((s*3.0,H/2-.28,D/2))@Matrix.Rotation(-math.radians(a),4,'X'))
        p.box(0,0,0,.16,1.05,Ls+.2,'wgreenR',b=.03); p.box(-s*.17,.48,0,.42,.10,Ls+.2,'wgreenR',b=.02); p.box(-s*.17,-.48,0,.42,.10,Ls+.2,'wgreenR',b=.02); p.pop()
        for q in(1.75,3.3): p.tube([(s*3.0,q+.2,-.4),(s*3.0,q+.35,.2),(s*3.0,q+H,D-.2),(s*3.0,q+H,D+.05)],.105,'trail',9)
        for i in range(7): z=.35+i*(D-.75)/6; y=z*H/D; p.cyl(s*3.0,y+1.75,z,.105,3.3,'trail','y',9); p.box(s*3.0,y+.25,z,.36,.5,.36,'dsteel',b=.03)
    for i in range(n):
        y=H*(i+1)/n-.06; z=D*(i+.5)/n
        p.box(0,y,z-.46,5.7,.16,.09,'galvR',b=0); p.box(0,y,z+.46,5.7,.16,.09,'galvR',b=0); p.box(0,y+.07,z-.47,5.7,.05,.16,'tmust',b=0)
        for k in range(4): p.box(0,y+.01,z-.30+k*.2,5.7,.13,.045,'galvR',b=0)
        for k in range(7): p.box(-2.55+k*.85,y,z,.045,.10,.9,'galvR',b=0)
    p.box(0,.03,-.2,6.6,.06,1.4,'dsteel',b=0)
@prop(tex=512,floor=False)
def FuseLink(p):      # a cartridge fuse, 1.1 long along x
    p.cyl(0,0,0,.15,.62,'enamel','x',18); 
    for s in(-1,1): p.cyl(s*.36,0,0,.165,.16,'brass','x',18); p.box(s*.52,0,0,.24,.20,.05,'brass')
@prop(tex=1024,floor=False)
def FlyWheel(p):      # 2.7 flywheel, axis z, front -z
    p.lathe([(1.05,-.18),(1.34,-.18),(1.34,.18),(1.05,.18),(1.05,-.18)],'redl',0,0,0,'z',40,False); p.cyl(0,0,0,.34,.52,'dsteel','z',20); p.cyl(0,0,-.32,.14,.14,'bolt','z',6)
    for i in range(6): a=i*60; p.tube([(.3*cs(a),.3*sn(a),0),(1.1*cs(a),1.1*sn(a),0)],.11,'redl',8)
@prop(tex=512,floor=False)
def StartBox(p):      # push button station: button (its own part in the game) sits at 0,.25,-.5
    p.box(0,0,-.24,1.35,1.9,.48,'enamel',b=.08); p.box(0,.25,-.49,.84,.84,.05,'dsteel',b=.02); p.box(0,-.55,-.49,.9,.34,.03,'dsteel',b=0)
    for x in(-.52,.52):
        for y in(-.8,.8): p.bolt(x,y,-.49,'-z',.05)
    p.cyl(0,1.05,-.24,.14,.24,'dsteel','y',12); p.tube([(0,1.1,-.24),(0,3.0,-.24)],.09,'galvR',9)
@prop(tex=512,floor=False)
def StartKnob(p):
    p.cyl(0,0,-.05,.30,.10,'dsteel','z',22); p.lathe([(.25,0),(.27,.12),(.22,.20),(0,.23)],'redl',0,0,-.08,'z',22) if False else p.cyl(0,0,-.17,.24,.18,'redl','z',22,b=.05)
@prop(tex=1024)
def LanePost(p):      # guide post for the lane plates
    p.cyl(0,2.6,0,.13,5.2,'galvR','y',12); p.box(0,.06,0,1.0,.12,1.0,'dsteel',b=.03); [p.bolt(x,.12,z,'+y',.07) for x in(-.35,.35) for z in(-.35,.35)]
@prop(tex=1024)
def SampleStand(p):   # sampling point at a pool's edge: post, enamel back board, riser with a brass tap, tray with a drain, bottle shelf at y 2.62
    p.box(0,.06,0,1.7,.12,1.3,'dsteel',b=.03); [p.bolt(x,.12,z,'+y',.075) for x in(-.65,.65) for z in(-.45,.45)]
    for s in(-1,1): p.cyl(s*.85,2.6,.1,.09,5.2,'galvR','y',10); p.cyl(s*.85,5.22,.1,.12,.08,'dsteel','y',10)
    p.box(0,.12,.1,1.9,.12,.2,'dsteel'); p.box(0,4.35,.02,1.9,1.5,.07,'enamel',b=.02); p.box(0,5.08,.01,2.0,.08,.12,'dsteel',b=.02); p.box(0,3.62,.01,2.0,.08,.12,'dsteel',b=.02)
    p.box(0,2.58,-.42,1.9,.08,1.0,'galvR',b=0); p.box(0,2.72,-.92,1.9,.26,.05,'galvR',b=0); [p.box(s*.94,2.72,-.42,.05,.26,1.0,'galvR',b=0) for s in(-1,1)]
    p.tube([(0,-1.6,1.5),(0,.9,1.5),(0,1.3,1.35),(0,1.5,.9),(0,1.7,.42),(0,2.1,.24),(0,3.9,.20)],.10,'galvR',10); p.cyl(0,3.9,.06,.15,.34,'brass','z',14); p.cyl(0,3.9,-.18,.13,.34,'brass','z',12)
    p.tube([(0,3.9,-.30),(0,3.88,-.50),(0,3.76,-.60),(0,3.55,-.60)],.075,'brass',10); p.cyl(0,4.14,-.18,.05,.26,'brass','y',8); p.box(0,4.28,-.18,.62,.07,.12,'redl',b=.02)
    for y in(.8,1.9): p.box(0,y,.24,1.7,.14,.10,'dsteel',b=.02)
@prop(tex=512,floor=False)
def Pigtail(p):       # copper lead from a container valve (0,0,0) up to the header 5.4 above, with one loop
    P=[(0,0,0),(0,.35,-.35),(0,1.0,-.75),(.1,1.8,-.85)]
    for i in range(17): a=i*360/16-90; P.append((.15+.52*cs(a)*0+.52*sn(a+90)*0+.55*math.sin(math.radians(i*22.5)),2.35+.55-.55*math.cos(math.radians(i*22.5)),-.8+i*.025))
    P+= [(.05,3.2,-.45),(0,4.2,-.15),(0,5.0,0),(0,5.4,0)]; p.tube(P,.065,'brass',8)
    p.cyl(0,.02,0,.15,.22,'brass','y',6); p.cyl(0,5.3,0,.15,.24,'brass','y',6)
# (R106, Ryan: 'make them different, not all the same') five leads, each bent by another hand. Valve at 0,0,0, header at 0,5.4,0; behind them is -z
def smoothpath(P,k=6):
    o=[]
    for i in range(len(P)-1):
        a=P[max(i-1,0)];b=P[i];c=P[i+1];d=P[min(i+2,len(P)-1)]
        for q in range(k):
            t=q/k; o.append(tuple(.5*(2*b[j]+(c[j]-a[j])*t+(2*a[j]-5*b[j]+4*c[j]-d[j])*t*t+(3*b[j]-a[j]-3*c[j]+d[j])*t**3) for j in range(3)))
    return o+[P[-1]]
def lead(p,P,mat,k=6,r=.065):
    p.tube(smoothpath(P,k),r,mat,8); p.cyl(0,.02,0,.15,.22,'brass','y',6); p.cyl(0,5.3,0,.15,.24,'brass','y',6)
def coil(cx,cz,y0,y1,R,turns,a0,n=10):
    m=int(turns*n); return [(cx+R*cs(a0+360*turns*i/m),y0+(y1-y0)*i/m,cz+R*sn(a0+360*turns*i/m)) for i in range(m+1)]
@prop(tex=512,floor=False)
def LeadA(p): lead(p,[(0,0,0),(0,.5,-.02),(-.18,1.3,-.35),(-.42,2.2,-.55),(-.28,3.2,-.42),(.05,4.2,-.12),(0,4.9,0),(0,5.4,0)],'brass')          # one long bow, no loop
@prop(tex=512,floor=False)
def LeadB(p): lead(p,[(0,0,0),(0,.45,0),(.12,.8,-.25)]+coil(0,-.62,1.15,2.35,.42,3,60)+[(.1,2.9,-.4),(0,3.8,-.1),(0,4.8,0),(0,5.4,0)],'copperd',3)   # three tight turns, low
@prop(tex=512,floor=False)
def LeadC(p):                                                                                                                                       # square bends and a union
    p.tube([(0,0,0),(0,1.05,0),(.05,1.2,-.05),(.55,1.55,-.35),(.62,1.75,-.4),(.62,3.2,-.4),(.55,3.4,-.35),(.05,3.75,-.05),(0,3.9,0),(0,5.4,0)],.065,'brass',8)
    p.cyl(.62,2.45,-.4,.14,.34,'brass','y',6); p.cyl(.62,2.45,-.4,.17,.10,'bolt','y',6); p.cyl(0,.02,0,.15,.22,'brass','y',6); p.cyl(0,5.3,0,.15,.24,'brass','y',6)
@prop(tex=512,floor=False)
def LeadD(p):                                                                                                                                       # one big slack loop thrown to the left, tied up with wire
    lead(p,[(0,0,0),(0,.4,0),(-.2,1.0,-.3),(-.75,1.25,-.5),(-1.15,1.8,-.55),(-.95,2.5,-.58),(-.35,2.6,-.6),(-.1,2.1,-.64),(-.45,1.6,-.68),(-.6,2.3,-.75),(-.3,3.2,-.6),(-.02,4.2,-.2),(0,4.9,0),(0,5.4,0)],'copperd')
    p.ring(-.55,2.56,-.6,.13,.022,'bolt','x',10,5)
@prop(tex=512,floor=False)
def LeadE(p):                                                                                                                                       # two flat turns, high, with a tag
    lead(p,[(0,0,0),(0,.8,-.02),(.1,1.7,-.2),(.2,2.5,-.35)]+coil(-.12,-.55,3.05,3.55,.40,2,40)+[(.05,4.1,-.3),(0,4.8,0),(0,5.4,0)],'brass',3)
    p.cyl(.12,1.72,-.16,.10,.03,'bolt','y',8); p.box(.27,1.42,-.14,.26,.42,.02,'enamel',b=.01,rz=8)
@prop(tex=512,floor=False)
def PipeDrop(p):      # hanger: clamp round a .5 pipe at 0,0,0, rod up to a plate 6 above
    p.ring(0,0,0,.34,.06,'dsteel','x',16,6); p.cyl(0,3.15,0,.055,5.6,'bolt','y',8); p.cyl(0,.42,0,.12,.14,'bolt','y',6); p.box(0,5.96,0,.8,.08,.8,'dsteel',b=.02); [p.bolt(x,5.92,z,'-y',.05) for x in(-.28,.28) for z in(-.28,.28)]
@prop(tex=1024,floor=False)
def LifeRing(p):      # on its board: wall z 0
    p.box(0,0,-.07,3.0,3.5,.14,'tmar',b=.04); p.box(0,1.62,-.16,2.7,.05,.10,'dsteel',b=0)
    n=40; p.ring(0,-.05,-.42,.98,.27,'enamel','z',n,12)
    for a in(45,135,225,315):
        q=p.arc((0,-.05,-.42),.98,a-9,a+9,'xy',4); p.tube(q,.285,'redl',12)
    R0=1.30; p.tube(p.arc((0,-.05,-.42),R0,0,360-9,'xy',39),.035,'rope',5,closed=True)
    p.box(0,1.10,-.30,.30,.16,.46,'dsteel',b=.03); p.box(0,1.24,-.52,.30,.22,.06,'dsteel',b=0)
    [p.bolt(x,y,-.14,'-z',.06) for x in(-1.35,1.35) for y in(-1.6,1.45)]
# ---- (Dec 30, evening) more for the reservoir: things its people left there
fam('suit','8a7650','75633f',.25,.0); fam('waders','3d4636','323a2c',.15,.0); fam('sackg','8c8167','776d55',.10,.0); fam('hosec','6b5a42','594a35',.12,.0); fam('copperd','8a5a3a','6d4a33',.45,.10,.8); fam('waxy','4a5a4f','3e4c43',.35,.35)
def loft(p,secs,mat,n=20,caps=True):     # secs: (x,y,z,rx,rz) ellipses in the xz plane
    v=[];f=[]
    for x,y,z,a,b in secs:
        for i in range(n): t=2*math.pi*i/n; v.append((x+a*math.cos(t),y,z+b*math.sin(t)))
    for k in range(len(secs)-1):
        for i in range(n): f.append((k*n+i,k*n+(i+1)%n,(k+1)*n+(i+1)%n,(k+1)*n+i))
    if caps: f+=[tuple(range(n)),tuple((len(secs)-1)*n+i for i in range(n))]
    p._add(v,f,mat)
@prop(tex=2048)
def DivingStand(p):   # an old standard diving dress on its frame, helmet on. nobody in it
    p.box(0,.12,0,3.6,.24,2.6,'dwood',b=.04); p.box(0,4.0,.75,.34,7.8,.30,'dwood',b=.04); p.box(0,6.35,.45,3.0,.30,.34,'dwood',b=.05)
    for s in(-1,1): p.box(s*.75,1.0,.9,.2,2.1,.2,'dwood',rz=s*32)
    loft(p,[(0,2.75,0,.95,.62),(0,3.1,-.02,1.02,.70),(0,3.7,-.03,.92,.62),(0,4.5,-.05,1.02,.68),(0,5.4,-.02,1.10,.66),(0,5.95,.02,1.05,.58),(0,6.3,.05,.78,.50)],'suit',26)
    for s in(-1,1):
        loft(p,[(s*.62,.36,-.18,.38,.62),(s*.62,.55,-.16,.40,.64),(s*.60,.78,.0,.36,.46),(s*.60,1.2,.02,.40,.44),(s*.56,2.0,-.06,.44,.46),(s*.50,2.8,-.02,.50,.52)],'suit',18)
        loft(p,[(s*.62,.24,-.22,.42,.74),(s*.62,.40,-.22,.42,.74)],'dsteel',18); p.box(s*.62,.62,-.62,.70,.10,.12,'dwood',b=.02)
        A=[(s*1.0,6.0,.02),(s*1.32,5.5,-.02),(s*1.44,4.7,-.10),(s*1.46,3.9,-.24),(s*1.42,3.25,-.40)]
        p.tube(A,.33,'suit',14); p.tube([(s*1.42,3.40,-.36),(s*1.42,3.16,-.42)],.36,'rubber',14); p.tube([(s*1.42,3.2,-.41),(s*1.40,2.75,-.5),(s*1.36,2.5,-.52)],.26,'rubber',12); p.tube([(s*1.18,2.95,-.55),(s*1.16,2.7,-.62)],.10,'rubber',8)
        for y in(5.2,4.4): p.tube(p.arc((s*1.40,y,-.05),.355,0,340,'xz',16),.03,'dwoodx',5)
    loft(p,[(0,5.80,-.02,1.22,.90),(0,6.05,-.02,1.18,.88),(0,6.35,0,.92,.80),(0,6.55,0,.80,.78)],'copperd',30)
    for i in range(12): a=i*30; p.bolt(1.10*cs(a),6.02,.80*sn(a)-.02,'+y',.07,'brass')
    p.lathe([(.80,6.55),(.86,6.60),(.86,6.74),(.80,6.80),(.93,7.05),(.98,7.45),(.92,7.85),(.72,8.18),(.40,8.38),(0,8.45)],'copperd',n=32)
    def port(yaw,pit,r):
        p.push(0,7.42,0,0,yaw,0); p.push(0,0,0,pit,0,0); p.lathe([(r*1.0,-.86),(r*1.28,-.92),(r*1.28,-1.10),(r*1.02,-1.12),(r*1.0,-.95)],'brass',0,0,0,'z',22,False); p.cyl(0,0,-.98,r*1.0,.04,'glass','z',22)
        for i in(-1,0,1): p.box(i*r*.55,0,-1.12,.045,r*1.9,.05,'brass',b=0)
        for i in range(8): p.bolt(r*1.15*cs(i*45+22),r*1.15*sn(i*45+22),-1.10,'-z',.035,'brass')
        p.pop(); p.pop()
    port(0,0,.40); port(78,0,.33); port(-78,0,.33); 
    p.tube([(.45,7.75,.72),(.6,7.95,1.05),(.8,7.6,1.3),(.95,5.5,1.25),(1.2,2.5,1.1),(1.5,.40,1.0),(1.1,.33,-.6),(.2,.33,-.95),(-1.0,.33,-.9)],.11,'rubber',10); p.cyl(.42,7.72,.66,.17,.34,'brass','z',14)
    for s in(-1,1): p.box(s*.0+s*.42,4.75,-.78,.70,.95,.20,'dsteel',b=.06); p.tube([(s*.42,5.2,-.78),(s*.62,5.9,-.80)],.03,'rope',5)
    p.tube(p.arc((0,3.35,-.03),1.02,0,350,'xz',26),.09,'dwoodx',7)
@prop(tex=1024,floor=False)
def WaderRack(p):     # three pairs of waders, hung by the feet to dry. wall z 0, rail at y 0
    p.box(0,0,-.10,6.6,.55,.20,'dwood',b=.04)
    for c in(-2.2,0,2.2):
        for s in(-1,1):
            x=c+s*.42; p.tube([(x,.05,-.2),(x,.05,-.55),(x,.22,-.68)],.06,'bolt',8)
            k=.02*c; loft(p,[(x,.42,-.46,.34,.30),(x,.30,-.55,.36,.58),(x,.05,-.55,.35,.60),(x,-.15,-.46,.31,.42),(x,-.7,-.42,.32,.34),(x+k,-1.7,-.42,.38,.36),(x-s*.05,-2.7,-.44,.46,.38)],'waders',16)
        loft(p,[(c,-2.6,-.44,.92,.40),(c,-3.2,-.46,1.0,.46),(c,-4.3,-.44,.96,.42),(c,-4.9,-.42,.84,.34)],'waders',20,True)
        for s in(-1,1): p.tube([(c+s*.55,-4.85,-.62),(c+s*.62,-5.5,-.5),(c+s*.48,-5.95,-.45)],.045,'hosec',5)
@prop(tex=1024)
def Sandbags(p):      # low wall of bags, 8 long, three courses
    rn=random.Random(3)
    for r,(n,x0) in enumerate(((5,-3.2),(4,-2.4),(3,-1.7))):
        for i in range(n):
            x=x0+i*1.62+rn.uniform(-.08,.08); y=.32+r*.52; p.push(x,y,rn.uniform(-.12,.12),rn.uniform(-3,3),rn.uniform(-9,9),rn.uniform(-4,4))
            v=[];f=[]; N=14; M_=9
            for a in range(M_):
                t=-1+2*a/(M_-1); w=max(.04,(1-abs(t)**3.2))**.5
                for b in range(N): q=2*math.pi*b/N; cy,cz=math.cos(q),math.sin(q); v.append((t*.90,.30*w*math.copysign(abs(cy)**.7,cy)+.03*math.sin(5*t+b),.56*(w*.8+.2)*math.copysign(abs(cz)**.7,cz)))
            for a in range(M_-1):
                for b in range(N): f.append((a*N+b,a*N+(b+1)%N,(a+1)*N+(b+1)%N,(a+1)*N+b))
            f+=[tuple(range(N)),tuple((M_-1)*N+b for b in range(N))]; p._add(v,f,'sackg'); p.tube([(.84,.0,-.1),(.98,.05,0),(.84,.02,.1)],.035,'rope',5); p.pop()
    for k in range(5): p.box(-3.6+k*1.7,.03,-.95+rn.uniform(-.1,.1),rn.uniform(.5,1.1),.05,.5,'sackg',ry=rn.uniform(0,90))
@prop(tex=1024)
def PipeStack(p):     # spare cast pipes on bearers, 12 long
    for x in(-3.6,3.6): p.box(x,.18,0,.5,.36,6.0,'owA'); [p._add([(x-.2,.36,s*2.95),(x+.2,.36,s*2.95),(x+.2,.36,s*2.35),(x-.2,.36,s*2.35),(x-.2,.86,s*2.9),(x+.2,.86,s*2.9)],[(0,1,2,3),(0,4,5,1),(1,5,2),(0,3,4),(3,2,5,4)],'owBx') for s in(-1,1)]
    R0=.72
    for z,y in((-1.5,.36+R0),(0,.36+R0),(1.5,.36+R0),(-.75,.36+R0*2.74),(.75,.36+R0*2.74)):
        dx=.35*math.sin(z*7+y); p.lathe([(R0-.14,-5.4),(R0,-5.4),(R0,4.7),(R0+.15,4.8),(R0+.15,5.5),(R0-.02,5.5),(R0-.02,4.9),(R0-.14,4.8),(R0-.14,-5.4)],'ironR',dx,y,z,'x',26,False)
@prop(tex=1024)
def SpareValve(p):    # a big gate valve lying in its timber cradle. 5 high
    for z in(-1.1,1.1): p.box(0,.25,z,5.2,.5,.6,'owA')
    for s in(-1,1): p.box(s*1.5,.72,0,.5,.45,2.9,'owB')
    y=2.35; p.cyl(0,y,0,1.35,3.0,'waxy','x',32)
    for s in(-1,1): p.lathe([(1.2,-.16),(1.95,-.16),(1.95,.16),(1.2,.16)],'waxy',s*1.62,y,0,'x',36,False); p.cyl(s*1.5,y,0,1.22,.06,'dark','x',30); [p.bolt(s*1.79,y+1.66*cs(i*36),1.66*sn(i*36),'+x' if s>0 else '-x',.12) for i in range(10)]
    p.box(0,y+1.25,0,1.35,1.5,2.5,'waxy',b=.25); p.box(0,y+2.05,0,1.7,.24,2.9,'waxy',b=.06); [p.bolt(a*.68,y+2.17,b*1.25,'+y',.10) for a in(-1,1) for b in(-1,-.35,.35,1)]
    for s in(-1,1): p.box(0,y+2.9,s*.55,.34,1.6,.24,'waxy',rx=s*8)
    p.cyl(0,y+3.65,0,.34,.36,'waxy','y',18); p.cyl(0,y+3.4,0,.12,2.4,'bolt','y',10); p.ring(0,y+4.05,0,1.15,.10,'redl','y',30,8); [p.tube([(0,y+4.05,0),(1.12*cs(i*72),y+4.05,1.12*sn(i*72))],.07,'redl',7) for i in range(5)]
@prop(tex=1024)
def HandPump(p):      # portable diaphragm pump: two handles, a coil of canvas hose
    for s in(-1,1): p.box(s*1.0,.18,0,.28,.36,3.6,'owA'); p.box(0,.44,s*1.2,2.3,.16,.7,'owB')
    p.lathe([(.35,.52),(1.05,.56),(1.15,.85),(1.0,1.15),(.62,1.42),(.55,1.6)],'tmar',n=30); p.ring(0,.86,0,1.17,.07,'dsteel','y',30,6); [p.bolt(1.12*cs(i*30),.93,1.12*sn(i*30),'+y',.055) for i in range(12)]
    p.cyl(0,1.95,0,.14,.8,'bolt','y',10); p.box(0,2.25,0,.36,.3,4.6,'dsteel',b=.05)
    for s in(-1,1): p.box(s*.42,1.55,.0,.14,1.8,.3,'tmar',b=.04); p.cyl(0,2.25,s*2.3,.11,2.6,'owBx','x',10)
    p.cyl(0,2.25,0,.12,1.1,'bolt','x',10); p.tube([(1.0,.9,0),(1.5,.9,0),(1.75,.75,.1)],.24,'dsteel',12)
    P=[(1.75,.75,.1),(2.3,.3,.4)]
    for i in range(54): a=i*24; r=1.25-.0*i; P.append((3.3+(1.35-.009*i)*cs(a+190),.22+.30*(i//15),.1+(1.35-.009*i)*sn(a+190)))
    p.tube(P,.17,'hosec',9); p.cyl(P[-1][0],P[-1][1],P[-1][2],.24,.34,'brass','x',12)
@prop(tex=1024,floor=False)
def RakeRack(p):      # long tools on the wall: silt rake, squeegee, boat hook, net. wall z 0, floor y 0
    for y in(3.0,7.2): p.box(0,y,-.09,6.4,.42,.18,'dwood',b=.03); [p.tube([(x,y,-.18),(x,y,-.46),(x,y+.2,-.54)],.045,'bolt',7) for x in(-2.6,-2.3,-1.0,-.7,.7,1.0,2.2,2.5)]
    for x,h in((-2.45,9.3),(-.85,9.0),(.85,9.8),(2.35,8.4)): p.cyl(x,h/2+.55,-.36,.085,h-1.0,'owBy','y',10)
    p.box(-2.45,.92,-.40,2.2,.16,.16,'dsteel',b=.03); [p.tube([(-3.4+i*.27,.90,-.42),(-3.4+i*.27,.35,-.46),(-3.4+i*.27,.12,-.58)],.035,'dsteel',5) for i in range(8)]
    p.box(-.85,.74,-.38,1.9,.30,.14,'dwood',b=.03); p.box(-.85,.44,-.38,1.9,.42,.05,'rubber',b=0)
    p.tube([(.85,1.05,-.36),(.85,.6,-.36),(.85,.12,-.38)],.07,'dsteel',8); p.tube([(.85,.65,-.36),(1.15,.55,-.38),(1.25,.25,-.42),(1.08,.12,-.46)],.055,'dsteel',7)
    p.tube(p.arc((2.35,-.0+1.0,-.36),.62,95,440,'xy',22),.05,'dsteel',6); loft(p,[(2.35,1.0,-.44,.55,.05),(2.35,.6,-.52,.48,.13),(2.35,.15,-.54,.24,.10)],'rope',14)
@prop(tex=1024,floor=False)
def FloatValve(p):    # ball float on its arm: wall flange at z 0, arm out to z -5.6, copper ball
    p.cyl(0,0,-.12,.95,.24,'waxy','z',26); [p.bolt(.74*cs(i*60),.74*sn(i*60),-.24,'-z',.08) for i in range(6)]; p.cyl(0,0,-.8,.42,1.2,'waxy','z',20); p.cyl(0,0,-1.35,.62,.36,'waxy','z',20)
    p.box(0,.10,-1.75,.42,1.5,.60,'waxy',b=.08); p.cyl(0,-.80,-1.75,.36,.5,'waxy','y',18); p.cyl(0,.55,-1.75,.12,.8,'brass','x',12)
    p.tube([(0,.55,-1.6),(0,.4,-3.0),(0,.02,-4.8)],.09,'brass',10); p.lathe([(0,-.98),(.38,-.90),(.72,-.66),(.93,-.32),(.98,0),(.93,.32),(.72,.66),(.38,.90),(0,.98)],'copperd',0,-.25,-5.6,'y',30,False); p.ring(0,-.25,-5.6,.985,.035,'brass','y',36,6)
@prop(tex=1024)
def DuckBoard(p):     # slatted walkway, 10 long along x, 2.6 wide
    rn=random.Random(8)
    for z in(-.95,0,.95): p.box(0,.10,z,10,.20,.26,'owA')
    for i in range(22):
        if i in(7,16): continue
        p.box(-4.8+i*.457,.25,rn.uniform(-.05,.05),.36,.10,2.6+rn.uniform(-.1,.1),'owB' if i%3 else 'owC',b=.02,ry=rn.uniform(-1.6,1.6)); [p.cyl(-4.8+i*.457,.305,z,.03,.02,'bolt','y',6) for z in(-.95,.95)]
    p.box(1.9,.10+.18,1.75,.36,.10,2.5,'owC',b=.02,ry=66)
@prop(tex=1024)
def RopeCoil(p):      # mooring rope with a grapnel
    P=[]
    for i in range(150): a=i*18; k=i//40; r=(1.25-.10*k)+.05*math.sin(a*.013); P.append((r*cs(a),.13+.225*(i/20)*.52,r*sn(a)))
    p.tube(P,.115,'rope',8); p.tube([P[-1],(1.5,.6,.9),(2.0,.12,1.2),(2.7,.11,.7)],.115,'rope',8)
    p.cyl(3.35,.30,.7,.09,1.3,'dsteel','x',10); p.ring(2.68,.24,.7,.17,.05,'dsteel','x',12,6)
    for i in range(4): a=i*90+45; p.tube([(3.95,.30,.7),(4.15,.30+.30*cs(a),.7+.30*sn(a)),(3.8,.30+.55*max(cs(a),-.4),.7+.62*sn(a)),(3.5,.30+.62*max(cs(a),-.35),.7+.70*sn(a))],.06,'dsteel',7)
@prop(tex=1024)
def LampTripod(p):    # work lamp on a tripod, dead
    for i in range(3): a=i*120+30; p.tube([(0,4.2,0),(1.7*cs(a),.06,1.7*sn(a))],.07,'tmust',8); p.cyl(1.7*cs(a),.05,1.7*sn(a),.13,.10,'rubber','y',10); p.tube([(0,2.0,0),(.92*cs(a),1.95,.92*sn(a))],.04,'dsteel',6)
    p.cyl(0,4.6,0,.10,2.0,'galvR','y',10); p.cyl(0,4.2,0,.20,.4,'dsteel','y',14); p.box(0,5.75,-.05,2.5,.10,.10,'dsteel')
    for s in(-1,1):
        p.push(s*.72,6.25,0,rx=-14,ry=s*-10); p.box(0,0,0,1.15,.95,.42,'tmust',b=.10); p.box(0,0,-.24,1.0,.80,.06,'dsteel',b=.02); p.box(0,0,-.28,.86,.66,.03,'lens',b=0); [p.box(x,0,-.34,.03,.8,.03,'dsteel',b=0) for x in(-.3,0,.3)]; [p.box(x,0,.26,.06,.8,.14,'tmust',b=0) for x in(-.35,-.12,.12,.35)]; p.pop()
    p.tube([(0,5.6,.1),(.15,4.0,.25),(.1,1.0,.35),(.5,.08,.8),(1.6,.07,1.5),(2.7,.07,1.1)],.05,'cable',7)
@prop(tex=1024)
def DippingTable(p):  # keeper's table by the water: book, bottles, lantern, a mug
    p.box(0,2.9,0,4.4,.16,2.2,'owA'); [p.box(a*1.95,1.42,b*.85,.24,2.84,.24,'owB') for a in(-1,1) for b in(-1,1)]; p.box(0,.7,.85,3.8,.2,.14,'owB'); p.box(0,2.62,-.95,4.0,.34,.12,'owB')
    p.box(-.9,3.03,-.2,1.5,.10,1.0,'paper',ry=9,b=.01); p.box(-.9,2.995,-.2,1.62,.05,1.1,'dwood',ry=9,b=0); p.cyl(-.3,3.12,.1,.03,.9,'dwoodx','x',6)
    for i,(x,z) in enumerate(((.55,.5),(.95,.62),(1.3,.45))): p.lathe([(.16,0),(.16,.5),(.06,.66),(.06,.82),(.08,.84)],'glass',x,2.98,z,n=14); p.cyl(x,3.86,z,.06,.12,'cork','y',8)
    p.lathe([(.32,0),(.34,.12),(.26,.18)],'dsteel',1.5,2.98,-.45,n=20); p.lathe([(.24,.16),(.27,.5),(.22,.82)],'glass',1.5,2.98,-.45,n=20,caps=False); p.lathe([(.26,.80),(.28,.88),(.14,1.08),(.10,1.2)],'dsteel',1.5,2.98,-.45,n=20); p.tube(p.arc((1.5,4.05,-.45),.34,0,180,'xy',10),.025,'dsteel',5)
    p.box(-2.0,.45,1.9,1.5,.9,1.1,'owC',ry=14); p.box(1.2,1.55,-2.2,1.6,.14,1.3,'owB',ry=-8); [p.box(1.2+a*.6,.75,-2.2+b*.45,.16,1.5,.16,'owB',ry=-8) for a in(-1,1) for b in(-1,1)]

# ---- (Dec 30, night) Ryan went round with a camera: nothing hangs in the air, everything is bolted to something
GH=3.62
@prop(tex=1024,floor=False)
def GateLeaf(p):      # the gate at the head of the stairs. hinge pin = x 0, z 0; it reaches to x -5.36; deck = y 0
    A,B=-.16,-5.36
    for x in(A,B): p.tube([(x,.20,0),(x,GH,0)],.10,'trail',12)
    for y in(.20,1.92,GH): p.tube([(A,y,0),(B,y,0)],.10,'trail',12)
    for x in(A,B):
        for y in(.20,GH): p.cyl(x,y,0,.112,.224,'trail','y',12)
    n=13
    for i in range(1,n): x=A+(B-A)*i/n; p.cyl(x,1.91,.0,.028,3.36,'galv','y',6)
    for i in range(1,9):
        y=.20+(GH-.20)*i/9
        if abs(y-1.92)>.15: p.cyl((A+B)/2,y,.05,.028,abs(B-A)-.12,'galv','x',6)
    for y in(.72,3.02): p.cyl(0,y,0,.085,.36,'dsteel','y',12); p.box(-.09,y,0,.16,.26,.10,'dsteel',b=.02)
    p.box(B+.02,1.92,0,.10,.66,.30,'dsteel',b=.03); p.cyl(B+.0,1.92,-.24,.05,.30,'bolt','z',8); p.tube([(B,1.92,-.38),(B+.55,1.92,-.38)],.055,'bolt',8); p.cyl(B-.10,1.92,0,.05,.18,'bolt','x',8)
def _gpost(p):
    p.box(0,.05,0,.86,.10,.70,'dsteel',b=.03); [p.bolt(x,.10,z,'+y',.055) for x in(-.31,.31) for z in(-.23,.23)]
    p.cyl(0,1.95,0,.20,3.74,'trail','y',16); p.lathe([(.20,3.80),(.235,3.82),(.235,3.90),(.17,4.0),(0,4.04)],'trail',0,0,0,'y',16) if False else (p.cyl(0,3.86,0,.235,.10,'trail','y',16,b=.03),p.cyl(0,3.94,0,.15,.08,'trail','y',16,b=.03))
@prop(tex=512,floor=False)
def GatePostH(p):     # with the two hinge eyes on its -x side
    _gpost(p)
    for y in(.72,3.02):
        for d in(-.225,.225): p.cyl(-.30,y+d,0,.085,.08,'dsteel','y',12); p.box(-.21,y+d,0,.20,.07,.14,'dsteel',b=.01)
        p.cyl(-.30,y,0,.04,.66,'bolt','y',8); p.cyl(0,y+.225,0,.215,.07,'dsteel','y',16); p.cyl(0,y-.225,0,.215,.07,'dsteel','y',16)
@prop(tex=512,floor=False)
def GatePostL(p):     # with the keep for the bolt on its +x side
    _gpost(p); p.box(.225,1.92,0,.07,.40,.26,'dsteel',b=.01); [p.bolt(.262,1.92+d,0,'+x',.04) for d in(-.14,.14)]
    for d in(-.225,.225): p.cyl(0,1.92+d,0,.212,.06,'dsteel','y',16)
@prop(tex=1024)
def StartStand(p):    # push button station on its own post, number plate over it on the same post. button (its own part) at 0,3.95,-.5; plate face at 0,6.0,-.30
    p.box(0,.06,-.05,1.1,.12,.95,'dsteel',b=.03); [p.bolt(x,.12,z,'+y',.07) for x in(-.4,.4) for z in(-.38,.28)]
    p.cyl(0,3.4,.12,.13,6.7,'galvR','y',14); p.cyl(0,6.77,.12,.15,.06,'dsteel','y',14); p.cyl(0,.22,.12,.19,.2,'dsteel','y',14)
    p.box(0,3.7,-.24,1.35,1.9,.44,'enamel',b=.08); p.box(0,3.95,-.475,.84,.84,.05,'dsteel',b=.02); p.box(0,3.15,-.475,.9,.34,.03,'dsteel',b=0)
    for x in(-.52,.52):
        for y in(2.9,4.5): p.bolt(x,y,-.462,'-z',.05)
    for y in(3.1,4.3): p.box(0,y,.10,.42,.22,.36,'dsteel',b=.02); [p.bolt(x,y,.285,'+z',.04) for x in(-.15,.15)]
    p.tube([(.42,2.76,-.24),(.42,2.3,-.24),(.34,1.9,-.1),(.30,.12,.05)],.06,'dsteel',8); p.cyl(.42,2.72,-.24,.10,.12,'bolt','y',6)
    p.box(0,6.0,-.12,1.36,1.06,.08,'dsteel',b=.03); p.box(0,6.0,-.17,1.22,.92,.04,'enamel',b=.01); [p.bolt(x,y,-.19,'-z',.035) for x in(-.53,.53) for y in(5.62,6.38)]
    for y in(5.75,6.25): p.box(0,y,.03,.36,.18,.24,'dsteel',b=.02); [p.bolt(x,y,.265,'+z',.035) for x in(-.13,.13)]; p.box(0,y,.25,.36,.18,.03,'dsteel',b=0)
@prop(tex=2048)
def Gantry(p):        # A-frame lifting gantry on castors, 6.8 wide, 8.4 high, trolley and chain block. Everything sits on a plate, every plate on its bolts
    T=7.9
    for s in(-1,1):
        x=s*3.05
        for q in(-1,1):
            import math as _m
            a=_m.degrees(_m.atan2(1.18,6.9)); p.box(x,.62+3.40,q*(1.42-.60),.30,7.0,.30,'ycrane',b=.03,rx=-q*a)
            p.box(x,.52,q*1.42,.46,.14,.62,'ycrane',b=.02); p.box(x,.42,q*1.42,.36,.10,.44,'dsteel',b=.02)
            p.cyl(x,.20,q*1.42,.20,.16,'yblk','x',20,b=.03); p.cyl(x,.20,q*1.42,.08,.30,'bolt','x',10)
            for d in(-.11,.11): p.box(x+d,.27,q*1.42,.04,.28,.20,'dsteel',b=0)
        p.box(x,1.05,0,.24,.24,2.55,'ycrane',b=.03); p.box(x,4.0,0,.22,.22,1.55,'ycrane',b=.03)
        p.box(x,7.42,0,.34,.16,.86,'ycrane',b=.02)
        p.box(x,7.54,0,.90,.08,.86,'dsteel',b=.01)
        for dx in(-.34,.34):
            for dz in(-.32,.32): p.bolt(x+dx,7.50,dz,'-y',.055)
        p.box(x,6.35,0,.24,.24,.86,'ycrane',b=.02); p.box(s*2.535,6.965,0,.13,1.50,.13,'ycrane',b=.02,rz=s*32); p.box(s*2.12,7.55,0,.42,.05,.34,'dsteel',b=0)
    p.box(0,7.63,0,6.9,.10,.74,'ycrane',b=.02); p.box(0,7.93,0,6.9,.52,.12,'ycrane',b=.01); p.box(0,8.23,0,6.9,.10,.74,'ycrane',b=.02)
    for x in(-3.36,3.36): p.box(x,7.93,0,.08,.52,.70,'ycrane',b=0)
    for z in(-.44,.44): p.box(.6,7.72,z,.80,.52,.07,'dsteel',b=.02); [p.cyl(.6+d,7.76,z*.72,.10,.14,'bolt','z',14) for d in(-.25,.25)]; [p.bolt(.6+d,7.58,z*1.09,'+z' if z>0 else '-z',.05) for d in(-.28,.28)]
    p.cyl(.6,7.42,0,.06,.98,'bolt','z',10); p.box(.6,7.22,0,.16,.42,.14,'dsteel',b=.03)
    p.cyl(.6,6.70,0,.44,.52,'tmar','z',24,b=.05); p.cyl(.6,6.70,-.30,.30,.10,'dsteel','z',20); p.cyl(.6,6.70,.30,.30,.10,'dsteel','z',20)
    for k in range(17): p.ring(.6,6.18-k*.17,0,.055,.02,'bolt','x' if k%2 else 'z',8,5)
    p.box(.6,3.30,0,.26,.30,.20,'dsteel',b=.04); p.tube([(.6,3.16,0),(.6,3.0,0),(.76,2.86,0),(.76,2.68,0),(.6,2.56,0),(.44,2.64,0),(.43,2.76,0)],.065,'dsteel',8)
    p.tube([(.32,6.6,-.38),(.30,4.6,-.40),(.38,2.9,-.40),(.52,2.8,-.40),(.62,4.6,-.40),(.88,6.6,-.38)],.022,'bolt',5)
