from f5lib import *
from props_a import carton,tin,rags,coil,jar
from props_g import out,lamp,button,meter,rmeter,isolator,dhandle,lever,prism,loom,eye
from props_i import rrect
from props_n import trim_
from props_o import pipe,collar,ceil
import types
R={}
def _bolt(s,x,y,z,d='-z',r=.06,mat='bolt',h=.045):   # one hex head, no hidden faces (a third of the kit bolt's triangles)
    a={'x':0,'y':1,'z':2}[d[1]]; sg=-1 if d[0]=='-' else 1; u,w=[(1,2),(0,2),(0,1)][a]; v=[]
    for k,rr in((-.006,r*1.25),(h*1.25,r*1.1)):
        for i in range(6): t=i*math.pi/3; q=[x,y,z]; q[a]+=sg*k; q[u]+=rr*math.cos(t); q[w]+=rr*math.sin(t); v.append(q)
    s._add(v,[(i,(i+1)%6,6+(i+1)%6,6+i) for i in range(6)]+[tuple(range(6,12))],mat)
def _box(s,x,y,z,sx,sy,sz,mat,b=None,**k): Prop.box(s,x,y,z,sx,sy,sz,mat,b=0 if b is not None and b<=.015 else b,**k)   # thin steel: the bevel comes from the normal map
def prop(**k):
    def d(f):
        def g(p): p.bolt=types.MethodType(_bolt,p); p.box=types.MethodType(_box,p); f(p)
        R[f.__name__]=(g,k); return f
    return d
def fl(p,x,y,z,r,ax,mat='dsteel',nb=6):    # pipe flange with through bolts
    R_=r*1.55; p.cyl(x,y,z,R_,.12,mat,ax,16); s=max(.03,r*.11)
    for i in range(nb): t=2*math.pi*(i+.5)/nb; u,v=R_*.82*math.cos(t),R_*.82*math.sin(t); p.cyl(*{'x':(x,y+u,z+v),'y':(x+u,y,z+v),'z':(x+u,y+v,z)}[ax],s,.24,'bolt',ax,5)
def boltring_y(p,x,y,z,R_,n,r=.07):
    for i in range(n): t=2*math.pi*(i+.5)/n; p.bolt(x+R_*math.cos(t),y,z+R_*math.sin(t),'+y',r)
# ---- FLOOR 4 batch R (Dec 22): the core room.
# Core pieces share one frame: origin = world (0,-122.97,-165), no turn. Floor y FL, ceiling y CL, drum r 4.84, live light rings r 5.03 at y 5.1/2.3/-.5/-3.3/-6.1.
FL=-7.03; CL=8.97
def rmeter(p,x,y,z,r,img):       # kit gauge with the dial card set .03 under the print, so it cannot flicker at a distance
    out(p,[(r*1.22,-.01),(r*1.22,.05),(r*1.12,.08)],'dsteel',x,y,z,24,False); out(p,[(r*1.13,.06),(r*1.13,.15),(r*1.05,.19),(r*.95,.19),(r*.93,.10)],'black',x,y,z,24,False)
    out(p,[(r*.95,.09),(r*.95,.105),(0,.105)],'dialw',x,y,z,20,False); p.disc(x,y,z-.125,r*.935,img)
F.update({'conc':('7f7c74','6d6a62',0,.9,.35,'98948a',0,.0,None),'lag':('a59d88','8f8773',0,.92,.08,'777060',0,.10,None),'orr':('8f4a35','7b3f2d',0,.5,.35,'4f4a45',.4,.10,None)})
rad=math.radians
def face(p,a,y=0): return p.push(0,y,0,ry=math.degrees(math.atan2(-math.cos(rad(a)),-math.sin(rad(a)))))   # local -Z looks outwards at angle a (x=cos, z=sin)
def pol(r,a,y): return (r*math.cos(rad(a)),y,r*math.sin(rad(a)))
def band(p,r0,r1,y0,y1,a0,a1,n,mat):       # closed ring sector
    v=[];f=[]
    for i in range(n+1):
        a=a0+(a1-a0)*i/n; v+=[pol(r0,a,y0),pol(r1,a,y0),pol(r1,a,y1),pol(r0,a,y1)]
    for i in range(n): f+=[(i*4+j,i*4+(j+1)%4,i*4+4+(j+1)%4,i*4+4+j) for j in range(4)]
    p._add(v,f+[(0,1,2,3),(n*4,n*4+1,n*4+2,n*4+3)],mat)
def hring(p,prof,mat,n=72): p.lathe(prof+[prof[0]],mat,n=n,caps=False)     # closed profile turned round the core
def wheel(p,x,y,z,r,ax,mat='fmaroon'):
    p.ring(x,y,z,r,r*.09,mat,ax,16,4); A={'x':((0,1,0),(0,0,1)),'y':((1,0,0),(0,0,1)),'z':((1,0,0),(0,1,0))}[ax]
    for i in range(5): t=2*math.pi*i/5; q=[x,y,z]; p.tube([q,[q[j]+r*(A[0][j]*math.cos(t)+A[1][j]*math.sin(t)) for j in range(3)]],r*.055,mat,4,caps=False)
    p.cyl(x,y,z,r*.17,r*.28,mat,ax,8)
def gv(p,x,y,z,r,ax,h=(0,0,-1),mat='fnavy'):    # gate valve, bolted bonnet and rising stem along h
    for s in(-1,1): q=[x,y,z]; q['xyz'.index(ax)]+=s*r*1.5; fl(p,*q,r,ax,mat,6)
    p.cyl(x,y,z,r*1.18,r*2.8,mat,ax,18); a='xyz'[[abs(c) for c in h].index(1)]; k=lambda d:(x+h[0]*d,y+h[1]*d,z+h[2]*d)
    p.cyl(*k(r*1.3),r*.85,r*1.5,mat,a,14); p.cyl(*k(r*2.0),r*1.08,r*.2,mat,a,14); p.cyl(*k(r*2.2),r*1.0,r*.12,'dsteel',a,14); p.cyl(*k(r*2.7),r*.34,r*1.2,mat,a,10); p.cyl(*k(r*3.6),r*.12,r*1.7,'galv',a,8); wheel(p,*k(r*3.9),r*1.3,a)
# ---------------- the core's surroundings
@prop(tex=1024)
def CoreBaseR(p):          # grout bed, bolted sole ring, gussets, curb. r 6.95, .67 high; clears the lowest light ring
    p.lathe([(6.95,FL-.02),(6.95,FL+.05),(6.86,FL+.12)],'fmust',n=72,caps=False); p.lathe([(6.86,FL+.12),(6.3,FL+.14),(5.0,FL+.14)],'conc',n=72,caps=False)
    p.lathe([(6.42,FL+.10),(6.42,FL+.30),(6.36,FL+.34),(4.95,FL+.34)],'dsteel',n=72,caps=False); p.lathe([(5.42,FL+.30),(5.42,FL+.60),(5.36,FL+.65),(4.86,FL+.65)],'fgrey',n=72,caps=False)
    for i in range(24):
        a=i*15; face(p,a+7.5); prism(p,[(-6.28,FL+.32),(-6.28,FL+.40),(-5.40,FL+.60),(-5.36,FL+.32)],-.055,.055,'fgrey'); p.pop()
        x,_,z=pol(5.92,a,0); p.cyl(x,FL+.375,z,.23,.07,'dsteel','y',10); p.cyl(x,FL+.47,z,.15,.13,'bolt','y',6); p.cyl(x,FL+.60,z,.07,.16,'galv','y',8)
    for a in(45,165,285): # earthing straps down to a boss set in the slab
        face(p,a+15); p.tube([(0,FL+.5,-5.40),(0,FL+.5,-5.55),(0,FL+.42,-6.15),(0,FL+.40,-6.5),(0,FL+.16,-6.75),(0,FL+.10,-7.25)],.055,'copper',7); p.box(0,FL+.5,-5.45,.22,.18,.07,'brass',b=.015); p.box(0,FL+.06,-7.3,.42,.12,.42,'dsteel',b=.02); p.bolt(0,FL+.12,-7.3,'+y',.08,'brass'); p.pop()
@prop(tex=1024,floor=False)
def CoreClampR(p):         # seismic collar at y 3.9 between the two top lights, four pairs of raked ties to the ceiling
    hring(p,[(5.22,3.60),(5.66,3.60),(5.66,3.69),(5.42,3.72),(5.42,4.10),(5.66,4.13),(5.66,4.22),(5.22,4.22)],'fgrey')
    for i in range(12): face(p,i*30); p.box(0,3.91,-5.17,.46,.46,.14,'rubber',b=.02); p.cyl(0,3.91,-5.44,.10,.12,'galv','z',8); p.cyl(0,3.91,-5.50,.17,.09,'bolt','z',6); p.pop()
    for a in(45,135,225,315): # split joints
        face(p,a)
        for s in(-1,1): p.box(s*.16,3.91,-5.68,.11,.90,.72,'dsteel',b=.02)
        [(p.cyl(0,y,z,.055,.62,'galv','x',8),[p.cyl(s*.25,y,z,.10,.08,'bolt','x',6) for s in(-1,1)]) for y in(3.66,4.16) for z in(-5.86,)]; p.pop()
    for a in(0,90,180,270):
        P=V(pol(8.3,a,CL)); face(p,a); p.box(0,CL-.05,-8.3,1.5,.12,1.0,'dsteel',b=.02); [p.bolt(sx*.6,CL-.11,-8.3+sz*.36,'-y',.075) for sx in(-1,1) for sz in(-1,1)]; [p.box(s*.42,CL-.32,-8.3,.09,.46,.5,'dsteel',b=.015) for s in(-1,1)]; p.cyl(0,CL-.40,-8.3,.08,1.12,'galv','x',10); p.pop()
        for s in(-1,1):
            A=V(pol(5.74,a+s*17,3.91)); f=math.atan2(math.cos(rad(a)),math.sin(rad(a))); B=V(pol(8.3,a,CL-.40))+V((-math.sin(rad(a)),0,math.cos(rad(a))))*s*.22
            d=(B-A); q=lambda t:tuple(A+d*t); p.tube([q(.02),q(.98)],.075,'galv',8); p.tube([q(.34),q(.36),q(.56),q(.58)],.13,'fmust',8); [p.tube([q(t),q(t+.03)],.12,'bolt',6) for t in(.29,.60)]; p.tube([q(-.02),q(.07)],.14,'dsteel',8); p.tube([q(.92),q(1.0)],.13,'dsteel',8)
            face(p,a+s*17); p.box(0,3.91,-5.62,.40,.52,.42,'dsteel',b=.03); p.pop()
@prop(tex=1024,floor=False)
def CorePlatformR(p):      # inspection gallery on the door side, a 25..155 deg, deck y .85 (7.9 above the floor), ladder at 32 deg
    D=.85; a0,a1=25,155
    band(p,5.42,5.54,D-.24,D,a0,a1,26,'dsteel'); band(p,7.46,7.60,D-.30,D,a0,a1,26,'dsteel'); [band(p,r-.02,r+.02,D-.10,D-.015,a0,a1,26,'galv') for r in(5.95,6.4,6.85,7.2)]
    n=52
    for i in range(1,n): face(p,a0+(a1-a0)*i/n); p.box(0,D-.055,-6.5,.045,.09,1.96,'galv',b=0); p.pop()
    for a in(a0,a1): face(p,a); p.box(0,D-.12,-6.5,.10,.24,2.2,'dsteel',b=.015); p.pop()
    band(p,7.575,7.615,D-.02,D+.40,39,a1,24,'fmust'); band(p,5.44,5.48,D-.02,D+.30,a0,a1,26,'fmust')
    for a in(30,60,90,120,150):    # brackets on the drum's own ribs
        face(p,a); p.box(0,-.36,-5.24,.56,2.2,.12,'dsteel',b=.02); p.box(0,D-.40,-6.38,.26,.22,2.3,'dsteel',b=.02); [p.box(s*.115,-.42,-6.18,.06,.30,2.42,'dsteel',b=.01,rx=43) for s in(-1,1)]; p.box(0,-1.16,-5.36,.34,.34,.22,'dsteel',b=.02); p.box(0,.36,-7.02,.34,.34,.34,'dsteel',b=.02); [p.bolt(s*.2,y,-5.30,'-z',.07) for s in(-1,1) for y in(-1.3,-.95,.2,.55)]; p.pop()
    T=3.35
    for a in(39,58.3,77.6,97,116.3,135.6,155,25): face(p,a); p.cyl(0,D+T/2-.1,-7.53,.055,T+.2,'fmust','y',8); p.box(0,D+.03,-7.53,.26,.06,.2,'dsteel',b=.01); p.pop()
    for y,r in((D+T,.06),(D+1.75,.045)):
        N=22; p.tube([pol(5.6,a1,y)]+[pol(7.53,a1-(a1-39)*i/N,y) for i in range(N+1)],r,'fmust',7); p.tube([pol(5.6,a0,y),pol(7.53,a0,y)],r,'fmust',7)
    for a in(a0,a1): face(p,a); p.cyl(0,D+T/2-.1,-5.6,.055,T+.2,'fmust','y',8); p.box(0,D+.03,-5.6,.26,.06,.2,'dsteel',b=.01); p.pop()
    face(p,32); # ladder on the outside
    for s in(-1,1): p.tube([(s*.62,FL+.02,-7.92),(s*.62,D+3.3,-7.92),(s*.62,D+3.55,-7.80),(s*.62,D+3.55,-7.55),(s*.62,D+3.3,-7.46),(s*.62,D+.02,-7.46)],.06,'fmust',8); p.box(s*.62,FL+.04,-7.92,.34,.08,.34,'dsteel',b=.015); [p.box(s*.62,y,-7.72,.07,.12,.42,'dsteel',b=.01) for y in(D-.14,)]
    for i in range(9): p.cyl(0,FL+.8+i*.86,-7.92,.042,1.2,'galv','x',7)
    for s in(-1,1): p.tube([(s*.62,-2.6,-7.92),(s*.62,-1.2,-5.2) if False else (s*.62,D-.9,-7.58),(s*.62,D-.25,-7.52)],.045,'dsteel',6)
    p.pop()
    face(p,87); p.box(0,D+2.3,-7.72,1.1,.95,.30,'fcream',b=.04); [p.box(s*.42,D+2.3,-7.58,.10,1.3,.06,'dsteel',b=.01) for s in(-1,1)]; rmeter(p,.27,D+2.42,-7.87,.18,'g1'); rmeter(p,-.24,D+2.42,-7.87,.18,'g2'); lamp(p,0,D+2.02,-7.87,'lampa',.06); p.tube([(-.35,D+1.86,-7.74),(-.35,D+.5,-7.70),(-.35,D-.2,-7.66),(-.35,D-.55,-7.3),(-.35,D-.62,-5.3)],.05,'cable',7); p.pop()
@prop(tex=512,floor=False)
def CoreFeedsR(p):         # six porcelain bushings from the cap up through the ceiling, relief stack in the middle
    for i in range(6):
        x,_,z=pol(3.70,i*60,0); p.lathe([(.66,7.60),(.66,7.78),(.60,7.83),(.42,7.86)],'dsteel',x,0,z,n=12,caps=False); [p.bolt(x+.53*math.cos(j*1.0472+.3),7.80,z+.53*math.sin(j*1.0472+.3),'+y',.055) for j in range(6)]
        pr=[(.30,7.84)]
        for k in range(3): y=7.88+k*.15; pr+=[(.43,y+.03),(.42,y+.06),(.30,y+.11)]
        p.lathe(pr+[(.26,8.36)],'ceramic',x,0,z,n=12,caps=False); p.lathe([(.27,8.32),(.29,8.36),(.29,8.50),(.24,8.54)],'brass',x,0,z,n=16,caps=False); p.cyl(x,8.74,z,.20,.50,'cable','y',14); p.lathe([(.30,8.74),(.36,8.80),(.36,8.88),(.62,8.90),(.62,9.0)],'dsteel',x,0,z,n=12,caps=False); [p.bolt(x+.50*math.cos(j*1.5708+.78),8.90,z+.50*math.sin(j*1.5708+.78),'-y',.05) for j in range(4)]
    p.lathe([(1.15,7.62),(1.15,7.80),(.62,7.84)],'dsteel',n=28,caps=False); boltring_y(p,0,7.80,0,.92,8); p.cyl(0,8.35,0,.52,1.2,'fgrey','y',24); fl(p,0,8.30,0,.52,'y','dsteel',8); p.lathe([(.55,8.80),(.86,8.86),(.86,9.0)],'dsteel',n=24,caps=False)
    for a in(30,150,270): x,_,z=pol(4.75,a,0); face(p,a); p.box(0,7.93,-4.75,.12,.62,.62,'dsteel',b=.03); p.ring(0,8.12,-4.75,.20,.05,'galv','x',14,5); p.pop()
    for a in(90,210,330): # thermocouple heads with their leads to the ceiling
        x,_,z=pol(2.2,a,0); p.cyl(x,7.85,z,.13,.4,'brass','y',8); p.cyl(x,8.12,z,.20,.22,'fcream','y',14,b=.03); p.tube([(x,8.2,z),(x,8.9,z),(x,9.0,z)],.045,'cable',6)
@prop(tex=1024)
def CoreCoolingR(p):       # two lagged cooling mains, floor to drum, on the door side under the gallery (75 and 105 deg)
    for a,s,m in((75,1,'fnavy'),(105,-1,'orr')):     # wheels point at each other
        face(p,a); X=7.55; r=.34; collar(p,0,-X,r,FL); q=p.arc((0,-2.7,-6.75),.8,180,90,'yz',7)
        pts=[(0,FL-.02,-X),(0,-2.7,-X)]+[(0,-2.7+.8*math.sin(t),-6.75-.8*math.cos(t)) for t in[i*math.pi/16 for i in range(1,9)]]+[(0,-1.9,-4.9)]
        pipe(p,pts,r,'fgrey',16); fl(p,0,FL+.75,-X,r,'y','dsteel',6); gv(p,0,FL+2.2,-X,r,'y',(s,0,0),m)
        p.cyl(0,FL+3.45,-X,.45,.86,'lag','y',16,b=.04); [p.cyl(0,FL+3.45+k*.26,-X,.462,.05,'galv','y',16) for k in(-1,1)]
        fl(p,0,-1.9,-6.05,r,'z','dsteel',6); [p.lathe([(r,k),(r*1.3,k+.05),(r,k+.10)],'galv',0,-1.9,0,axis='z',n=16,caps=False) for k in[-5.86+j*.11 for j in range(3)]] if False else None
        out(p,[(.74,-.02),(.74,.10),(.66,.16),(.40,.20)],'dsteel',0,-1.9,-5.02,24,False); [p.bolt(.6*math.cos(j*.785+.39),-1.9+.6*math.sin(j*.785+.39),-5.15,'-z',.055) for j in range(8)]
        rmeter(p,-s*.62,FL+4.25,-X-.18,.2,'gdial'); p.tube([(-s*.62,FL+4.25,-X-.1),(-s*.5,FL+4.0,-X),(-s*.2,FL+3.95,-X)],.045,'brass',6)
        p.box(s*.0,FL+4.7,-6.4,.16,.16,2.3,'dsteel',b=.015) if False else None
        p.box(0,-3.3,-7.3 if False else -6.62,.14,.16,2.9 if False else 1.5,'dsteel',b=.015) if False else None
        p.pop()
@prop(tex=512)
def CoreTrenchR(p):        # cable trench covers from the core bed (z -7.05) to the restart desk (z -15.3), 2.3 wide, .13 high
    z0,z1=-15.28,-7.02; L=z1-z0; zc=(z0+z1)/2; y=FL
    for s in(-1,1): prism_z(p,[(s*1.18,y-.02),(s*1.18,y+.03),(s*1.10,y+.13),(s*1.0,y+.13),(s*1.0,y-.02)],z0,z1,'dsteel')
    n=4; w=L/n
    for i in range(n):
        c=z0+w*(i+.5); p.box(0,y+.055,c,1.98,.11,w-.05,'fgrey',b=.015); [p.bolt(s*.86,y+.11,c+k*(w/2-.18),'+y',.045) for s in(-1,1) for k in(-1,1)]
        for j in range(7):
            for k in range(4):
                X=-.63+.42*k; Z=c-w/2+.32+j*(w-.64)/6; e=1 if(j+k)%2 else -1; d,h=(.11*e,.11),(.025,-.025*e)
                p._add([(X-d[0],y+.122,Z-d[1]),(X+.03,y+.140,Z-.03*e),(X+d[0],y+.122,Z+d[1]),(X-.03,y+.140,Z+.03*e)],[(0,1,2,3)],'galv')
        for s in(-1,1): p.box(s*.45,y+.118,c+.0,.30,.024,.10,'dark',b=0)
def prism_z(p,prof,z0,z1,mat):                     # closed (x,y) outline swept along z
    n=len(prof); v=[(x,y,z) for z in(z0,z1) for x,y in prof]; p._add(v,[tuple(range(n)),tuple(range(n,2*n))]+[(i,(i+1)%n,n+(i+1)%n,n+i) for i in range(n)],mat)
# ---------------- the restart desk. Frame = the RebootConsole model pivot, floor y -6, wall z +2.45
@prop(tex=512,floor=False)
def RebootButtonBaseR(p):  # origin = ButtonBase centre, axis up; r 1.35, y -.12..; open guard collar round the live cap
    p.lathe([(1.35,-.12),(1.35,.02),(1.28,.10),(1.20,.12),(0,.12)],'fmust',n=40); p.lathe([(1.18,.10),(1.18,.16),(0,.16)],'dsteel',n=36,caps=False)
    for i in range(8): t=i*math.pi/4+.39; p.bolt(1.27*math.cos(t),.095,1.27*math.sin(t),'+y',.05)
    for i in range(4): # guard hoops, fore and aft left open for the hand
        s=(-1,1)[i%2]; k=(-1,1)[i//2]
        if k>0: p.tube([(s*1.27,.05,-.55),(s*1.29,.50,-.55),(s*1.29,.60,-.45),(s*1.29,.60,.45),(s*1.29,.50,.55),(s*1.27,.05,.55)],.045,'dsteel',7)
@prop(tex=512,floor=False)
def RebootCapR(p):         # origin = Button centre, axis up; r 1.15, .4 high; mushroom head
    p.lathe([(.86,-.20),(.90,-.04),(1.06,-.02),(1.15,.03),(1.15,.09),(1.10,.15),(.95,.19),(.55,.205),(0,.21)],'orr',n=44); p.lathe([(.80,.196),(.82,.212),(.86,.212),(.88,.196)],'fbone',n=40,caps=False)
@prop(tex=1024,floor=False)
def RebootDeskR(p):        # goes OVER the BW28 housing (pedestal x +-3 z -.85..1.75, top y -2.575, gantry x +-6.2 z 2.05..2.45, bezel z 2.125): every skin sits .04+ outside it
    Y=-6
    p.box(0,Y+.15,.45,6.3,.34,2.92,'dsteel',b=.03); p.box(0,-4.36,.46,6.16,2.96,2.80,'ftan',b=.05); p.box(0,-2.70,.05,6.6,.30,3.36,'fcream',b=.05); p.box(0,-2.90,.05,6.44,.12,3.2,'dsteel',b=.02)
    prism(p,[(-1.50,-2.92),(-.90,-2.92),(-.90,-3.45)],-2.95,2.95,'ftan'); F0=-.94
    for s in(-1,1):
        p.box(s*1.98,-4.50,F0,1.84,2.3,.08,'ftan',b=.03); lever(p,s*1.30,-4.4,F0-.04); [p.hinge(s*2.88,-4.50+k*.8,F0-.04) for k in(-1,1)]; p.louvres(s*2.0,-5.15,F0-.04,1.3,.7,5,'ftan')
        p.push(s*2.45,-2.57,1.05); prism(p,[(-.42,0),(-.42,.10),(.42,.62),(.5,.62),(.5,0)],-.58,.58,'fgrey'); p.push(0,.36,0,rx=58); rmeter(p,0,0,-.0,.27,'g1' if s>0 else 'gdial'); p.pop(); p.pop()
        p.push(s*2.45,-2.55,-.35,rx=90); [button(p,.3-.3*i,0,0,('black','lampa','black')[i],.075) for i in range(3)]; p.pop()
        for k in range(3): p.box(s*3.10,-4.4,-.45+k*.9,.06,2.2,.72,'ftan',b=.02)
    p.box(0,-4.45,F0,1.72,2.2,.07,'fcream',b=.02); isolator(p,0,-3.95,F0-.04,.7); [lamp(p,.42-.42*i,-4.65,F0-.04,('lampg','lampa','lampr')[i],.09) for i in range(3)]; p.louvres(0,-5.2,F0-.04,1.2,.5,4,'fcream')
    for s in(-1,1):       # gantry posts
        p.box(s*6.02,.02,2.235,.50,12.06,.49,'fgrey',b=.03); [p.box(s*6.02+k*.22,.0,1.96,.06,11.7,.12,'fgrey',b=.01) for k in(-1,1)]; p.box(s*6.02,Y+.05,2.05,1.15,.12,.80,'dsteel',b=.02); [p.bolt(s*6.02+k*.45,Y+.11,1.85,'+y',.07) for k in(-1,1)]; [p.box(s*6.02+k*.34,Y+.38,2.18,.05,.55,.44,'dsteel',b=.01) for k in(-1,1)]
        [p.bolt(s*6.02,y,1.99,'-z',.08) for y in(-4.6,-2.2,.2,5.75)]
    p.box(0,5.90,2.22,11.7,.30,.52,'fgrey',b=.03); p.box(0,.96,2.24,11.7,.34,.44,'fgrey',b=.03)
    for s in(-1,1): p.box(0,3.5+s*2.25,2.10,12.10,.36,.38,'ftan',b=.05); p.box(s*5.86,3.5,2.10,.36,4.18,.37,'ftan',b=.05); [p.bolt(s*5.86,3.5+k*1.7,1.915,'-z',.06) for k in(-1,1)]; [p.bolt(k*5.0,3.5+s*2.25,1.91,'-z',.06) for k in(-1,0,1)]
    for x in(-.45,0,.45): p.tube([(x,-2.58,1.50),(x,-2.3,1.56),(x,-1.9,1.82),(x,.90,1.84)],.075,'cable',7)
    for y in(-1.6,-.3): p.box(0,y,1.96,1.4,.12,.34,'galv',b=.015)
    p.box(0,.66,1.90,1.7,.40,.44,'dsteel',b=.03); [p.box(x,-.9,2.16,.10,3.5,.14,'galv',b=.01) for x in(-.62,.62)]; [p.box(0,y,2.29,1.4,.10,.26,'galv',b=.01) for y in(-2.45,.55)]
# ---------------- small things in and round the room
@prop(tex=256,floor=False)
def CubicleConduitR(p):    # origin = Conduit part centre, y up, front -Z, wall z +.22; y -3.53..3.54
    p.cyl(0,0,0,.12,7.0,'galv','y',12); p.lathe([(.20,3.40),(.24,3.44),(.30,3.47),(.30,3.54)],'dsteel',n=14,caps=False); p.cyl(0,-3.42,0,.19,.22,'dsteel','y',6); p.cyl(0,-3.27,0,.15,.12,'galv','y',12)
    for y in(-1.17,1.17): p.box(0,y,.15,.54,.16,.12,'galv',b=.012); p.lathe([(.135,y-.06),(.15,y-.05),(.15,y+.05),(.135,y+.06)],'galv',n=12,caps=False); [p.bolt(s*.2,y,.09,'-z',.03) for s in(-1,1)]
    p.box(0,0,-.02,.42,.62,.44,'fgrey',b=.03); p.box(0,0,-.25,.36,.54,.04,'fgrey',b=.012); [p.bolt(s*.13,k*.2,-.27,'-z',.022) for s in(-1,1) for k in(-1,1)]
@prop(tex=256,floor=False)
def PAHornR(p):            # origin = the Horn part's centre, mouth to -Z and down; ceiling y +.57
    p.push(0,0,0,rx=-35); p.lathe([(.13,.42),(.16,.30),(.22,.10),(.32,-.12),(.46,-.33),(.58,-.44),(.62,-.45),(.61,-.41),(.44,-.27),(.30,-.08),(.20,.12)],'fcream',axis='z',n=26,caps=False); out(p,[(.215,-.09),(0,-.09)],'dark',0,0,0,20,False); p.cyl(0,0,.52,.21,.30,'fgrey','z',18,b=.03); p.cyl(0,0,.70,.13,.08,'dsteel','z',12); p.pop()
    for s in(-1,1): p.box(s*.30,.20,.10,.05,.62,.14,'dsteel',b=.01); p.cyl(s*.27,-.02,.08,.07,.10,'bolt','x',6)
    p.box(0,.48,.10,.66,.05,.16,'dsteel',b=.01); p.box(0,.535,.10,.8,.07,.5,'dsteel',b=.015); p.tube([(.05,.05,.62),(.10,.30,.60),(.16,.50,.30)],.03,'cable',6)
@prop(tex=256,floor=False)
def LiveWireR(p):          # origin = the ceiling point over the torn gland; hangs to y -5.15. The spark part stays live
    p.box(0,-.05,0,.62,.10,.62,'dsteel',b=.02); p.lathe([(.24,-.32),(.27,-.28),(.27,-.08)],'dsteel',n=14,caps=False); p.cyl(0,-.36,0,.19,.12,'bolt','y',6)
    p.tube([(0,-.3,0),(.03,-1.0,.02),(.09,-1.9,-.05),(.04,-2.8,-.10),(-.05,-3.6,-.04)],.115,'cable',10); p.lathe([(.14,-3.7),(.15,-3.55),(.125,-3.4)],'rubber',-.05,0,-.04,n=10,caps=False)
    for x,z,m,c,y in((.13,.02,'fmaroon',.30,-4.7),(-.16,.08,'fnavy',-.34,-4.45),(0,-.14,'fmust',0,-5.0),(-.02,.12,'black',.12,-4.2)):
        p.tube([(-.05,-3.55,-.04),(-.05+x*.5,-3.85,-.04+z*.5),(x*1.6,(y-3.7)/2,z*2.0),(c*.9,y,z*1.5)],.042,m,6)
        for k in(-1,0,1): p.tube([(c*.9,y+.02,z*1.5),(c*.9+k*.035,y-.15,z*1.5+k*.02)],.012,'copper',4)
# ---------------- the five that were held back
@prop(tex=1024)
def ChlorineRackR(p):      # old bounds x -3.6..5.4, y 0..16, z +-2.5: two ton drums on a cradle, weigh dials, gas panel bolted to the wall at x 5.42
    for z in(-2.1,2.1): p.box(-.05,.16,z,7.1,.32,.24,'dsteel',b=.02)
    for x in(-3.3,-1.7,1.7,3.2): p.box(x,.17,0,.24,.30,4.1,'dsteel',b=.02)
    for z in(-1.12,1.12):
        p.lathe([(0,-3.02),(.45,-3.0),(.80,-2.86),(.96,-2.62),(.96,2.62),(.96,2.92),(.90,2.92),(.88,2.62),(.5,2.52),(0,2.50)],'ftan',0,1.62,z,axis='x',n=24); [p.lathe([(.955,x-.12),(1.03,x-.08),(1.03,x+.08),(.955,x+.12)],'dsteel',0,1.62,z,axis='x',n=24,caps=False) for x in(-1.7,1.7)]; [p.lathe([(.955,x-.03),(.985,x),(.955,x+.03)],'ftan',0,1.62,z,axis='x',n=24,caps=False) for x in(-2.55,0,2.5)]
        for x in(-1.7,1.7):
            for s in(-1,1): p.box(x,.62,z+s*.66,.42,.78,.24,'dsteel',b=.02,rx=-s*26); p.cyl(x,.80,z+s*.62,.14,.5,'galv','x',12)
        for s in(-1,1): p.cyl(2.66,1.62+s*.40,z,.10,.30,'brass','x',8); p.cyl(2.86,1.62+s*.40,z,.13,.10,'brass','x',6); wheel(p,2.80,1.62+s*.40,z-.24,.11,'z','brass') if False else p.cyl(2.78,1.62+s*.40,z-.2,.05,.24,'brass','z',6)
        p.tube([(2.9,2.02,z),(3.25,2.12,z),(3.5,2.5,z*.95),(3.75,2.55,z*.8),(3.9,2.35,z*.65),(4.2,2.45,z*.5)],.05,'copper',7)
        p.box(3.35,1.05,z,.12,1.5,.12,'dsteel',b=.01); p.push(3.42,1.0,z*1.0,ry=-90); p.pop()
        p.push(-3.42,.95,z,ry=90); p.box(0,-.35,.1,.7,.5,.24,'fgrey',b=.03); rmeter(p,0,.08,0,.34,'gdial'); p.pop()
    p.box(5.36,2.5,0,.12,5.0,2.9,'fbone',b=.02); p.box(4.72,.06,0,1.3,.12,2.6,'dsteel',b=.02); [p.box(4.7,1.2,s*1.1,.2,2.4,.2,'dsteel',b=.02) for s in(-1,1)]; p.box(4.75,2.42,0,1.2,.14,2.6,'dsteel',b=.02)
    p.cyl(4.25,2.66,0,.13,2.3,'galv','z',12); [p.box(4.5,2.6,s*.85,.4,.24,.2,'dsteel',b=.02) for s in(-1,1)]
    p.push(5.02,3.55,0,ry=90) if False else p.push(5.30,3.62,0,ry=90); p.box(0,0,-.32,1.5,1.7,.6,'fcream',b=.05); rmeter(p,.36,.36,-.62,.24,'g1'); rmeter(p,-.36,.36,-.62,.24,'g2'); p.box(0,-.38,-.64,.24,.72,.10,'dsteel',b=.02); p.box(0,-.38,-.70,.10,.60,.04,'jar',b=.01); [button(p,s*.45,-.45,-.62,'black',.08) for s in(-1,1)]; p.pop()
    p.tube([(4.25,2.75,0),(4.25,3.0,0),(4.45,3.15,0),(4.7,3.15,0)],.06,'copper',7)
    p.cyl(4.98,10.2,-.3,.10,11.55,'ftan','y',12); p.lathe([(.10,15.80),(.26,15.86),(.26,15.97)],'dsteel',4.98,0,-.3,n=14,caps=False); [(p.box(5.24,y,-.3,.40,.10,.12,'galv',b=.01),p.cyl(4.98,y,-.3,.135,.10,'galv','y',12)) for y in(6.2,9.2,12.2,15.0)]; gvs(p,4.98,5.4,-.3)
    for s in(-1,1): p.tube([(-3.5,.28,s*2.3),(-3.5,3.1,s*2.3),(-3.42,3.2,s*2.2),(-3.42,3.2,0)],.07,'fmust',8)
    p.tube([(-3.5,1.75,-2.3),(-3.5,1.75,2.3)],.045,'fmust',7)
def gvs(p,x,y,z): p.cyl(x,y,z,.17,.4,'brass','y',10); p.cyl(x-.24,y,z,.07,.3,'brass','x',8); wheel(p,x-.42,y,z,.22,'x')
@prop(tex=1024)
def SectionalTankR(p):     # 8.2 cube on bearers; pressed panels with bolted flanges, hatch, ladder x 4.42, overflow x -4.6, drain valve in front
    [p.box(0,.3,z,8.5,.6,.36,'dsteel',b=.03) for z in(-3.5,-1.2,1.2,3.5)]; p.box(0,5.5,0,7.9,9.8,7.9,'fnavy',b=0)
    for f in range(4):
        p.push(0,0,0,ry=f*90)
        for i in range(4):
            for j in range(5):
                x=-2.98+1.987*i; y=1.56+1.97*j; o=.86; q=.52; v=[(x-o,y-o,-3.97),(x+o,y-o,-3.97),(x+o,y+o,-3.97),(x-o,y+o,-3.97),(x-q,y-q,-4.13),(x+q,y-q,-4.13),(x+q,y+q,-4.13),(x-q,y+q,-4.13),(x,y,-4.06)]
                p._add(v,[(0,1,5,4),(1,2,6,5),(2,3,7,6),(3,0,4,7),(4,5,8),(5,6,8),(6,7,8),(7,4,8)],'fnavy')
        for i in range(5): X=-3.97+1.985*i; p.box(X,5.5,-4.06 if i not in(0,4) else -4.0,.10,9.86,.17 if i not in(0,4) else .26,'fnavy',b=.012); [p.bolt(X+k*.085,1.1+j*.985,-4.0,'-z',.045) for j in range(10) for k in((1,) if i==0 else (-1,) if i==4 else (1,))] if f in(0,1) else None
        for j in range(6): p.box(0,.60+1.96*j,-4.055,7.9,.10,.15,'fnavy',b=.012)
        p.pop()
    p.box(0,10.47,0,8.3,.12,8.3,'dsteel',b=.03); [p.box(x,10.56,0,.10,.09,8.1,'dsteel',b=.01) for x in(-2.8,2.8)]
    p.box(-1.6,10.66,-2.3,1.8,.28,1.8,'fgrey',b=.05); p.box(-1.6,10.83,-2.3,1.95,.08,1.95,'fgrey',b=.02); [p.hinge(-1.6+s*.5,10.86,-1.35) for s in()]; dh=p.push(-1.6,10.87,-3.0,rx=90); dhandle(p,0,0,0,.6); p.pop()
    pipe(p,[(0,10.5,0),(0,15.95,0)],.42,'fgrey',16); fl(p,0,10.66,0,.42,'y'); gv(p,0,12.4,0,.42,'y',(0,0,-1)); fl(p,0,14.4,0,.42,'y'); ceil(p,0,0,.42)
    pipe(p,[(-3.9,9.6,1.5),(-4.3,9.6,1.5),(-4.52,9.5,1.5),(-4.6,9.25,1.5),(-4.6,-.02,1.5)],.2,'fgrey',12); fl(p,-4.14,9.6,1.5,.2,'x','dsteel',5); collar(p,-4.6,1.5,.2); [(p.box(-4.32,y,1.5,.56,.10,.12,'galv',b=.012),p.cyl(-4.6,y,1.5,.235,.16,'galv','y',12)) for y in(2.6,6.4)]
    for s in(-1,1): p.tube([(4.44,.02,s*.5),(4.44,11.0,s*.5),(4.32,11.22,s*.5),(4.05,11.22,s*.5),(3.95,11.05,s*.5),(3.95,10.5,s*.5)],.055,'fmust',7)
    for i in range(11): p.cyl(4.44,.75+i*.95,0,.04,1.0,'fmust','z',7)
    for y in(2.55,6.5,9.9): [p.box(4.22,y,s*.5,.44,.10,.08,'fmust',b=.01) for s in(-1,1)]
    p.box(-4.24,5.2,-2.0,.06,8.4,.10,'jar',b=.01); [p.cyl(-4.2,y,-2.0,.09,.3,'brass','x',8) for y in(1.0,9.4)]; [p.box(-4.17,1.4+.95*i,-1.8,.03,.04,.22,'dialw',b=0) for i in range(9)]
    p.push(2.0,1.15,-4.0); fl(p,0,0,-.14,.22,'z','dsteel',6); p.cyl(0,0,-.32,.22,.4,'fmaroon','z',14); p.cyl(0,.22,-.34,.12,.3,'fmaroon','y',10); p.cyl(0,.45,-.34,.04,.3,'galv','y',7); wheel(p,0,.58,-.34,.24,'y') ; p.pop() if True else None
@prop(tex=1024)
def HeaderR(p):            # suction header along x at y 4, r .78, x -7.2..13.55; three valved risers to the ceiling at x -3.3/0/3.3
    p.lathe([(.78,-7.0),(.78,13.5)],'fgrey',0,4,0,axis='x',n=20,caps=False)
    p.cyl(-7.02,4,0,1.16,.16,'dsteel','x',24,b=.03); p.lathe([(.9,-7.10),(.6,-7.17),(0,-7.20)],'dsteel',0,4,0,axis='x',n=20,caps=False); [p.bolt(-7.10,4+1.0*math.sin(i*.628),1.0*math.cos(i*.628),'-x',.07) for i in range(10)]
    for x in(-6.80,6.9): p.cyl(x,4,0,1.16,.15,'dsteel','x',24,b=.025)
    p.cyl(7.08,4,0,1.16,.15,'dsteel','x',24,b=.025); [p.cyl(6.99,4+1.0*math.sin(i*.628),1.0*math.cos(i*.628),.06,.50,'bolt','x',6) for i in range(10)]
    p.cyl(13.42,4,0,1.28,.20,'dsteel','x',24,b=.03); [p.bolt(13.32,4+1.08*math.sin(i*.785),1.08*math.cos(i*.785),'-x',.08) for i in range(8)]
    for x in(-5.0,-1.65,1.65,5.0): p.lathe([(.775,x-.05),(.81,x),(.775,x+.05)],'fgrey',0,4,0,axis='x',n=20,caps=False)
    for x in(-3.3,0.0,3.3):
        p.lathe([(.70,4.45),(.62,4.75),(.44,5.05)],'fgrey',x,0,0,n=18,caps=False); pipe(p,[(x,4.9,0),(x,15.95,0)],.42,'fgrey',14); gv(p,x,6.4,0,.40,'y',(0,0,-1),'orr' if x==0 else 'fnavy'); fl(p,x,11,0,.42,'y','dsteel',6); ceil(p,x,0,.42)
    for x in(-5.9,-1.0,4.6,9.0,12.4):
        p.box(x,1.55,0,.30,2.9,.36,'dsteel',b=.02); p.box(x,.06,0,1.1,.12,1.2,'dsteel',b=.02); [p.bolt(x+s*.42,.12,k*.46,'+y',.06) for s in(-1,1) for k in(-1,1)]; [p.box(x,.42,s*.36,.08,.62,.40,'dsteel',b=.01) for s in(-1,1)]
        p.box(x,3.06,0,.5,.12,1.5,'dsteel',b=.02); [p.box(x,3.30,s*.62,.44,.52,.12,'dsteel',b=.015,rx=s*30) for s in(-1,1)]; p.lathe([(.785,x-.12),(.83,x-.11),(.83,x+.11),(.785,x+.12)],'galv',0,4,0,axis='x',n=20,caps=False)
    rmeter(p,1.62,5.5,-.05,.30,'gdial'); p.cyl(1.62,5.0,0,.05,.7,'brass','y',8); p.cyl(1.62,4.82,0,.12,.14,'brass','y',6); p.cyl(8.2,3.12,0,.12,.4,'brass','y',8); p.cyl(8.2,2.86,0,.06,.3,'brass','y',8)
@prop(tex=1024)
def AnalyserPanelR(p):     # wall panel 4.4 x 4.4 (y 2..6.4) on the wall z 0, waste trough on legs, conduit x -2.0
    p.box(0,4.2,-.08,4.4,4.4,.16,'fgrey',b=.03); p.box(0,4.2,-.17,4.16,4.16,.05,'fcream',b=.015); [p.bolt(s*2.0,4.2+k*2.0,-.19,'-z',.06) for s in(-1,1) for k in(-1,1)]
    p.box(0,5.42,-.38,3.9,1.36,.40,'fgrey',b=.05); p.box(0,5.42,-.585,3.72,1.18,.03,'dsteel',b=.01)
    for i,im in enumerate(('mv','ma')): meter(p,1.28-1.05*i,5.52,-.60,.86,im)
    p.box(-1.12,5.50,-.62,1.24,.96,.07,'black',b=.03); p.box(-1.12,5.58,-.66,1.0,.62,.02,'dialw',b=0); p.tube([(-1.55,5.40,-.675),(-1.30,5.62,-.675),(-1.12,5.50,-.675),(-.95,5.70,-.675),(-.72,5.60,-.675)],.012,'fnavy',4); p.box(-1.12,5.20,-.67,1.0,.10,.02,'fgrey',b=0)
    [button(p,1.62-.34*i,4.92,-.60,('lampg','black','black','lampa','black')[i],.06) for i in range(5)]
    p.box(0,4.02,-.24,3.9,.08,.10,'galv',b=.01); p.box(0,2.52,-.36,3.9,.08,.50,'dsteel',b=.015); [p.box(s*1.88,2.42,-.28,.08,.30,.24,'dsteel',b=.01) for s in(-1,1)]
    for i in range(3):
        x=1.25-1.25*i; p.lathe([(.27,2.56),(.30,2.60),(.30,3.40),(.24,3.55),(.13,3.62),(.13,3.72)],'jar',x,0,-.37,n=18,caps=False); p.lathe([(.322,2.62),(.322,2.80+.14*i)],'fbrown',x,0,-.37,n=18,caps=False); p.cyl(x,3.76,-.37,.16,.14,'black','y',12); p.ring(x,3.18,-.37,.31,.025,'galv','y',16,5); p.box(x,3.18,-.14,.12,.08,.12,'galv',b=.01)
        p.tube([(x,3.8,-.37),(x,4.02,-.37),(x,4.12,-.33),(x,4.75,-.33)],.032,'copper',6); p.box(x+.55,3.35,-.24,.18,1.2,.10,'jar',b=.015) if i<3 and i!=0 else None; [p.box(x+.55,y,-.24,.24,.12,.16,'brass',b=.01) for y in(2.74,3.96)] if i else None
        p.cyl(x-.16,3.9,-.37,.03,.26,'brass','x',6)
    p.box(0,1.40,-.36,3.94,.10,.54,'fgrey',b=.015); [p.box(0,1.60,z,4.0,.44,.06,'fgrey',b=.015) for z in(-.64,-.08)]; [p.box(s*1.97,1.60,-.36,.06,.44,.58,'fgrey',b=.015) for s in(-1,1)]; p.box(0,1.50,-.36,3.86,.06,.48,'dark',b=0)
    for s in(-1,1): p.box(s*1.8,.68,-.36,.14,1.36,.46,'dsteel',b=.02); p.box(s*1.8,.04,-.36,.34,.08,.56,'dsteel',b=.01)
    for i in range(3): p.tube([(1.0-1.25*i,2.50,-.45),(1.0-1.25*i,1.62,-.42)],.035,'copper',6)
    p.tube([(-1.0,1.36,-.36),(-1.0,1.0,-.36),(-1.0,.9,-.3),(-1.0,-.02,-.3)],.10,'fgrey',10); collar(p,-1.0,-.3,.12)
    p.cyl(-2.0,11.1,-.24,.09,9.75,'galv','y',10); p.lathe([(.09,15.82),(.20,15.88),(.20,15.97)],'dsteel',-2.0,0,-.24,n=12,caps=False); p.box(-2.0,6.28,-.26,.30,.34,.30,'dsteel',b=.02); [(p.box(-2.0,y,-.08,.40,.12,.16,'galv',b=.012),p.cyl(-2.0,y,-.24,.12,.10,'galv','y',10)) for y in(8,11,14)]
@prop(tex=1024)
def UVReactorR(p):         # vessel along x at y 2.7; riser with its valve at x +1.6 to the ceiling, x -1.6 down to the floor (as the old one)
    for x in(-2.4,2.4): p.box(x,.85,-.1,.28,1.7,1.3,'dsteel',b=.03); p.box(x,.05,-.1,.9,.10,1.9,'dsteel',b=.02); [p.bolt(x+s*.33,.10,-.1+k*.78,'+y',.06) for s in(-1,1) for k in(-1,1)]; p.lathe([(.985,x-.14),(1.03,x-.12),(1.03,x+.12),(.985,x+.14)],'galv',0,2.7,-.1,axis='x',n=30,caps=False)
    p.lathe([(.98,-3.25),(.98,3.25)],'fgrey',0,2.7,-.1,axis='x',n=30,caps=False)
    for s in(-1,1):
        p.cyl(s*3.18,2.7,-.1,1.18,.14,'dsteel','x',30,b=.02); p.cyl(s*3.34,2.7,-.1,1.18,.14,'fnavy','x',30,b=.02); p.lathe([(1.0,3.40),(.96,3.60),(.80,3.72),(.0,3.74)] if s>0 else [(0,-3.74),(.80,-3.72),(.96,-3.60),(1.0,-3.40)],'fnavy',0,2.7,-.1,axis='x',n=30,caps=False)
        [p.cyl(s*3.26,2.7+1.07*math.sin(i*.628),-.1+1.07*math.cos(i*.628),.055,.44,'bolt','x',6) for i in range(10)]
        for k in range(5): t=k*1.2566+.5; y,z=2.7+.5*math.sin(t),-.1+.5*math.cos(t); p.cyl(s*3.86,y,z,.13,.28,'black','x',10); p.cyl(s*4.02,y,z,.09,.12,'brass','x',8)
        p.tube([(s*4.08,2.5,-.5),(s*4.12,2.1,-1.0),(s*3.6,1.72,-1.5),(s*1.4,1.75,-1.9),(s*.7,2.3,-1.9)],.08,'cable',7)
        [p.tube([(s*4.06,2.7+.5*math.sin(k*1.2566+.5),-.1+.5*math.cos(k*1.2566+.5)),(s*4.11,2.6,-.35),(s*4.08,2.5,-.5)],.035,'cable',5) for k in(0,1,2)]
    r=.36; p.lathe([(.62,3.45),(.50,3.72),(.38,3.92)],'fgrey',1.6,0,0,n=16,caps=False); pipe(p,[(1.6,3.6,0),(1.6,15.95,0)],r,'fgrey',14); gv(p,1.6,4.78,0,.38,'y',(0,0,-1)); fl(p,1.6,10.5,0,r,'y'); ceil(p,1.6,0,r)
    pipe(p,[(-1.6,1.95,0),(-1.6,-.02,0)],r,'fgrey',14); p.lathe([(.38,1.45),(.50,1.66),(.62,1.95)],'fgrey',-1.6,0,0,n=16,caps=False); fl(p,-1.6,1.18,0,r,'y'); collar(p,-1.6,0,r)
    p.cyl(-.3,3.78,-.0,.30,.24,'dsteel','y',14); p.cyl(-.3,4.02,0,.27,.34,'fnavy','y',16,b=.04); p.cyl(-.3,4.28,0,.12,.2,'galv','y',10)     # wiper drive
    p.box(0,3.5,-2.05,1.9,1.9,.7,'fcream',b=.05); p.box(0,1.35,-2.05,.30,2.6,.30,'dsteel',b=.02); p.box(0,.05,-2.0,1.0,.10,1.0,'dsteel',b=.02); [p.bolt(s*.36,.10,-2.0+k*.36,'+y',.05) for s in(-1,1) for k in(-1,1)]
    p.box(0,3.5,-2.41,1.72,1.72,.05,'fcream',b=.015); meter(p,.32,3.86,-2.44,.8,'ma'); rmeter(p,-.46,3.86,-2.44,.24,'g1'); [lamp(p,.5-.5*i,3.12,-2.44,('lampg','lampa','lampr')[i],.08) for i in range(3)]; [p.hinge(.93,3.5+k*.6,-2.41) for k in(-1,1)]
