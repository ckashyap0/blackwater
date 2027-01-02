from f5lib import *
from props_a import carton,tin,rags,coil,jar
from props_g import out,lamp,button,meter,isolator,dhandle,lever,prism,loom,eye
from props_n import trim_
from props_o import pipe,collar,hwheel,motor,bend
from props_r import _bolt,fl,rmeter
import types
R={}
def _box(s,x,y,z,sx,sy,sz,mat,b=None,**k): Prop.box(s,x,y,z,sx,sy,sz,mat,b=0 if (b is not None and b<=.015) or min(sx,sy,sz)<=.05 else b,**k)
def prop(**k):
    def d(f):
        def g(p): p.bolt=types.MethodType(_bolt,p); p.box=types.MethodType(_box,p); f(p)
        R[f.__name__]=(g,k); return f
    return d
# ---- FLOOR 3 batch V (Dec 25): the chemical plant. Same frame as the old kit model: floor y 0, front -Z, viewer's right is -x, back of wall props z 0.
def fam(n,a,b,chip=.26,rust=.16,m=0): F[n]=(a,b,m,.58,chip,'4a4c4d',.7,rust,None)
for n,a,b in(('tcream','b9ab8a','a4966f'),('tpow','73858d','64767e'),('tnavy','3b4c61','32414f'),('tmar','69392f','582f28'),('ttan','9c8562','877252'),('tgrey','78807f','687170'),('tmust','a98439','91712f'),('tbone','bfb8a2','aca58e'),('torr','8c5236','774630')): fam(n,a,b)
fam('tcreamR','b3a583','9c8d69',.34,.34); fam('tpowR','6e8088','5e7078',.34,.34); fam('ttanR','977f5c','806b4b',.34,.36); fam('tgreyR','737b7a','626b6a',.34,.36)
F.update({'conc':('7f7c74','6d6a62',0,.9,.35,'98948a',0,.0,None),'lag':('a59d88','8f8773',0,.92,.08,'777060',0,.10,None),'plyw':('b6b09c','a19a84',0,.45,.12,'8b8470',0,.06,None),'steelp':('9aa0a0','8a9090',.8,.3,.08,'70777a',.8,.03,None),'cloth':('8d8468','7b7258',0,.95,.0,'6a624b',0,.10,None),
 'ink':('6f6858','625c4d',0,.9,.0,'625c4d',0,.0,None),'tubew':('d2ccba','c4bda9',0,.25,.10,'8a8676',.0,.02,None),'amber':('6a4322','5c3a1d',0,.12,.0,'5c3a1d',0,.0,None),'liq':('8b7a45','7c6c3b',0,.15,.0,'7c6c3b',0,.0,None),'slate':('2f3335','272b2c',0,.45,.3,'5a5f60',0,.0,None),'sample':('6f8a8e','62797d',0,.15,.0,'62797d',0,.0,None)})
rad=math.radians; cs=lambda a:math.cos(rad(a)); sn=lambda a:math.sin(rad(a))
def fpl(p,x,z,s=.9,y=0): p.box(x,y+.05,z,s,.10,s,'dsteel',b=.02); [p.bolt(x+i*s*.36,y+.10,z+j*s*.36,'+y',.05) for i in(-1,1) for j in(-1,1)]
def band(p,r,y,mat,x=0,z=0,h=.12,t=.07,n=44): p.lathe([(r-.02,y-h/2),(r+t,y-h/2+.03),(r+t,y+h/2-.03),(r-.02,y+h/2)],mat,x,0,z,n=n,caps=False)
def rung(p,x,z,y0,y1,w=1.1,mat='tmust',st=.95,wall=.5,back=1):     # ladder in the x plane, stand-offs towards +z*back
    for s in(-1,1):
        p.tube([(x+s*w/2,y0,z),(x+s*w/2,y1,z)],.06,mat,7); 
        for k in range(max(2,int((y1-y0)/4.5)+1)): yy=y0+.6+k*(y1-y0-1.2)/max(1,int((y1-y0)/4.5)); p.box(x+s*w/2,yy,z+back*wall/2,.10,.14,wall,mat,b=0)
    for i in range(int((y1-y0-.5)/st)+1): p.cyl(x,y0+.5+i*st,z,.045,w,mat,'x',6)
def cage(p,x,z,y0,y1,mat='tmust',r=.95):      # hoops in front of a ladder
    n=int((y1-y0)/2.4)+1
    for i in range(n): y=y0+i*(y1-y0)/(n-1); p.tube([(x-.62,y,z)]+[(x+r*cs(a),y,z-.35+r*sn(a)) for a in range(200,341,20)]+[(x+.62,y,z)],.045,mat,5)
    for a in(210,250,290,330): p.tube([(x+r*cs(a),y0,z-.35+r*sn(a)),(x+r*cs(a),y1,z-.35+r*sn(a))],.035,mat,5)
def manway(p,x,y,z,r,mat,ry=0,L=.35):         # bolted hatch, looks towards local -z
    p.push(x,y,z,ry=ry); out(p,[(r*.86,-.3),(r*.86,L),(r,L),(r,L+.13)],mat,0,0,0,26,False); out(p,[(r,L+.15),(r,L+.28),(r*.96,L+.31),(0,L+.31)],mat,0,0,0,26,False)
    for i in range(12): p.bolt(r*.88*cs(i*30),r*.88*sn(i*30),-L-.31,'-z',.055)
    dhandle(p,0,0,-L-.31,r*.8); p.pop()
def nozzle(p,x,y,z,r,L,ax,mat='dsteel'):      # stub with a flange at its end; L signed
    c=[x,y,z]; i='xyz'.index(ax); c[i]+=L/2; p.cyl(*c,r,abs(L),mat,ax,16); c[i]+=L/2-(.07 if L>0 else -.07); fl(p,*c,r,ax,mat,8)
def gv(p,x,y,z,r,ax,h=(0,0,-1),mat='tnavy',w='tmar'):   # gate valve
    for s in(-1,1): q=[x,y,z]; q['xyz'.index(ax)]+=s*r*1.5; fl(p,*q,r,ax,mat,8)
    p.cyl(x,y,z,r*1.18,r*2.8,mat,ax,18); a='xyz'[[abs(c) for c in h].index(1)]; k=lambda d:(x+h[0]*d,y+h[1]*d,z+h[2]*d)
    p.cyl(*k(r*1.4),r*.85,r*1.3,mat,a,14); p.cyl(*k(r*2.1),r*1.05,r*.22,mat,a,14); p.cyl(*k(r*2.7),r*.3,r*1.2,'dsteel',a,8); p.cyl(*k(r*3.5),r*.12,r*1.4,'galv',a,8); hwheel(p,*k(r*3.9),r*1.3,a,w)
def glassg(p,x,y0,y1,z,mat='brass'):           # sight glass standing off a wall towards -z
    for y in(y0,y1): p.cyl(x,y,z-.22,.06,.44,mat,'z',8); p.box(x,y,z-.42,.2,.24,.2,mat,b=.03)
    p.cyl(x,(y0+y1)/2,z-.42,.055,y1-y0,'glass','y',8); [p.tube([(x+s*.12,y0,z-.42),(x+s*.12,y1,z-.42)],.022,'steelp',5) for s in(-1,1)]
def tag(p,x,y,z,w=.9,h=.5): p.box(x,y,z-.02,w,h,.04,'steelp',b=0); [p.box(x,y+h*(.28-.19*i),z-.045,w*(.7-.12*(i%2)),.022,.01,'ink',b=0) for i in range(4)]
def panel_row(p,x,y,z,n,dx,ms=('lampr','lampa','lampg')): [lamp(p,x+i*dx,y,z,ms[i%len(ms)],.07) for i in range(n)]

@prop(tex=2048)
def BulkTank(p):           # 14.8 x 31.3 x 17.1: riveted storage tank on a concrete ring, caged ladder at the front
    p.lathe([(7.0,0),(7.0,.55),(6.9,.62)],'conc',n=56); r=6.55
    p.lathe([(r,.6),(r,28.2)],'tcreamR',n=64,caps=False); p.lathe([(r+.12,28.15),(r+.12,28.45),(5.0,29.35),(3.0,30.05),(1.1,30.45),(1.1,30.9),(1.35,30.9),(1.35,31.1),(0,31.1)],'tcreamR',n=64,caps=False)
    for i,y in enumerate((.75,6.2,11.7,17.2,22.7,28.05)):
        band(p,r,y,'tcreamR' if 0<i<5 else 'dsteel',h=.34,n=64)
    for y in(6.2,11.7,17.2,22.7): [p.bolt((r+.07)*cs(a),y,(r+.07)*sn(a),'+x' if False else '-z',.05) for a in range(248,293,5)]
    for a in(20,65,115,160,200,340): p.push(r*cs(a),14.4,r*sn(a),ry=-a); p.box(.02,0,0,.10,26.8,.36,'tcreamR',b=.02); p.pop()
    rung(p,0,-7.35,.1,30.0,1.2,wall=.95); cage(p,0,-7.35,7.2,30.0)
    p.box(0,29.0,-6.6,2.6,.12,1.9,'dsteel',b=.02); [p.tube([(s*1.3,29.0,-7.5),(s*1.3,31.0,-7.5),(s*1.3,31.0,-5.4),(s*1.3,29.3,-5.4)],.06,'tmust',7) for s in(-1,1)]
    manway(p,-3.45,2.9,-5.6,1.15,'tcream',ry=31); manway(p,3.0,30.05,0,.01,'tcream') if False else None
    for x,h in((2.6,2.0),(4.2,2.0)): p.push(0,0,0); z=-math.sqrt(r*r-x*x); pipe(p,[(x,h,z+.3),(x,h,-7.9)],.46,'tgreyR'); fl(p,x,h,z-.35,.46,'z'); gv(p,x,h,-7.55,.42,'z',(0,1,0)); pipe(p,[(x,h,-8.1)]+bend(p,(x,h-.7,-8.4),.7,90,180,'yz')+[(x,.0,-9.1)] if False else [(x,h,-8.0),(x,h,-8.5),(x,h-.25,-8.95),(x,h-.7,-9.1),(x,.0,-9.1)],.46,'tgreyR'); collar(p,x,-9.1,.46); p.pop()
    glassg(p,-1.9,4.6,26.5,-6.25); [p.box(-2.22,5.2+i*1.05,-6.55,.36 if i%5 else .6,.05,.03,'slate',b=0) for i in range(20)]
    nozzle(p,0,31.05,0,.5,.25,'y','tcream')
    p.push(0,0,0,ry=49); tag(p,0,5.6,-6.55); p.pop()

@prop(tex=2048,seed=3)
def TreatVessel(p):        # 10.6 x 23.9 x 12.5: clarifying vessel, skirt, two wheels, riser at the front left
    r=4.35; p.lathe([(4.55,0),(4.55,.22),(4.2,.28)],'dsteel',n=48); [p.bolt(4.38*cs(i*22.5),.22,4.38*sn(i*22.5),'+y',.08) for i in range(16)]
    p.lathe([(4.15,.2),(4.15,2.7),(r,3.0),(r,19.6),(4.1,20.8),(3.3,21.9),(2.0,22.7),(.9,23.0)],'tpowR',n=52,caps=False)
    for y in(3.05,8.6,14.1,19.55): band(p,r,y,'tpowR',h=.26,n=52)
    p.lathe([(.8,22.8),(.8,23.62),(1.05,23.62),(1.05,23.93),(0,23.93)],'dsteel',n=24)
    manway(p,1.6,5.8,-4.0,1.15,'tpow',ry=-22); manway(p,2.6,17.2,-3.4,.8,'tpow',ry=-37)
    x=-3.2; pipe(p,[(x,17.2,-2.8),(x,17.2,-4.6)]+[(x,17.05,-5.2),(x,16.6,-5.45),(x,2.2,-5.45),(x,1.7,-5.2),(x,1.55,-4.6),(x,1.55,-2.5)],.52,'tgreyR',20)
    for y in(15.2,9.4,4.4): fl(p,x,y,-5.45,.52,'y'); 
    fl(p,x,17.2,-4.3,.52,'z'); fl(p,x,1.55,-4.3,.52,'z')
    for y in(12.4,6.0): gv(p,x,y,-5.45,.5,'y'); p.box(x,y-1.9,-4.4,.22,.2,2.0,'dsteel',b=.02); p.lathe([(.53,y-2.0),(.6,y-1.98),(.6,y-1.8),(.53,y-1.78)],'dsteel',x,0,-5.45,n=20,caps=False)
    pipe(p,[(x,1.7,-5.45),(x,0,-5.45)],.4,'tgreyR'); collar(p,x,-5.45,.4)
    glassg(p,.2,8.0,13.2,-4.3); [rmeter(p,1.3+.75*i,11.2,-4.14+.14*i,.27,'g1' if i else 'g2') for i in(0,1)]
    # platform ladder on the right-hand side
    p.push(0,0,0,ry=-90); rung(p,0,-4.95,.1,21.4,1.15,wall=.75); p.pop()
    tag(p,-.9,4.0,-4.3)

@prop(tex=2048,seed=5)
def HorizTank(p):          # 23.6 x 10.9 x 9.3, lying on two saddles, flanges at the ends
    r=4.05; y0=5.35; p.lathe([(0,-11.7),(1.8,-11.55),(3.2,-11.0),(3.9,-10.1),(r,-9.3),(r,9.3),(3.9,10.1),(3.2,11.0),(1.8,11.55),(0,11.7)],'ttanR',0,y0,0,axis='x',n=52,caps=False)
    for x in(-9.3,-3.1,3.1,9.3): p.lathe([(r-.02,x-.15),(r+.08,x-.11),(r+.08,x+.11),(r-.02,x+.15)],'ttanR',0,y0,0,axis='x',n=52,caps=False)
    for x in(-6.4,6.4):
        v=[(-3.3,.3)]+[(-3.9*sn(a)*1.02 if False else 4.16*cs(a),y0+4.16*sn(a)) for a in range(212,329,8)]+[(3.3,.3)]
        prism(p,v,x-.45,x+.45,'conc'); p.box(x,.15,0,1.5,.3,7.2,'conc',b=.05); p.lathe([(4.1,-.6),(4.17,-.56),(4.17,.56),(4.1,.6)],'dsteel',x,y0,0,axis='x',n=52,caps=False)
    nozzle(p,0,y0+r-.1,0,.55,1.55,'y','dsteel'); nozzle(p,-7.6,y0+r-.1,0,.3,.9,'y','dsteel')
    manway(p,8.0,y0+.3,-3.95,1.0,'ttan'); glassg(p,-9.9,2.8,8.0,-3.4); 
    pipe(p,[(3.2,1.7,0),(3.2,.85,0),(3.2,.55,-.3),(3.2,.5,-.8),(3.2,.5,-4.3)],.36,'tgreyR'); gv(p,3.2,.62,-3.2,.34,'z',(0,1,0)); fl(p,3.2,.5,-4.4,.36,'z')
    rung(p,-1.6,-4.35,.0,9.6,1.15,wall=.4); tag(p,5.2,4.6,-4.05)

@prop(tex=1024,seed=7)
def PressVessel(p):        # 2.8 x 9.3 x 3.0: small upright pressure vessel on three legs
    for a in(90,210,330): x,z=.98*cs(a),.98*sn(a); p.box(x,1.2,z,.2,2.4,.2,'dsteel',b=.02); fpl(p,x,z,.55)
    r=1.28; p.lathe([(.25,1.25),(.75,1.35),(1.1,1.65),(r,2.15),(r,7.7),(1.1,8.25),(.7,8.55),(.3,8.65)],'tcreamR',n=34)
    for y in(2.2,7.65): band(p,r,y,'tcreamR',n=34,t=.05)
    p.lathe([(.28,8.5),(.28,9.05),(.5,9.05),(.5,9.32),(0,9.32)],'dsteel',n=18); pipe(p,[(0,1.4,0),(0,.75,0),(0,.5,-.2),(0,.45,-.6),(0,.45,-1.3)],.17,'tgreyR',12); fl(p,0,.45,-1.35,.17,'z')
    manway(p,0,3.3,-1.15,.55,'tcream',L=.16); [rmeter(p,-.36+.72*i,6.6,-1.17,.26,'g1' if i else 'g2') for i in(0,1)]; glassg(p,.75,4.4,6.0,-.98); tag(p,-.35,4.9,-1.25,.6,.4)

@prop(tex=1024,seed=9)
def DayTankR(p):           # 5.2 x 9.6 x 5.7: glass-fibre day tank in a steel frame with a small pump in front
    [p.box(i*2.3,4.2,j*2.3,.22,8.4,.22,'tnavy',b=.02) for i in(-1,1) for j in(-1,1)]; [fpl(p,i*2.3,j*2.3,.55) for i in(-1,1) for j in(-1,1)]
    for y in(1.35,5.0,8.3): [p.box(0,y,j*2.3,4.6,.2,.16,'tnavy',b=.02) for j in(-1,1)]; [p.box(i*2.3,y,0,.16,.2,4.6,'tnavy',b=.02) for i in(-1,1)]
    p.box(0,1.5,0,4.6,.12,4.6,'dsteel',b=0)
    p.lathe([(2.05,1.56),(2.12,1.8),(2.12,8.2),(1.95,8.75),(1.2,9.1),(.72,9.15),(.72,9.4),(.8,9.42),(.8,9.6),(0,9.6)],'tubew',n=40,caps=False); [p.lathe([(2.1,y-.12),(2.2,y),(2.1,y+.12)],'tubew',n=40,caps=False) for y in(3.2,4.9,6.6)]
    pipe(p,[(0,2.1,-1.9),(0,2.1,-2.75),(0,1.9,-2.95),(0,.6,-2.95)],.16,'tgreyR',12); fl(p,0,2.1,-2.3,.16,'z'); p.box(0,.12,-2.6,2.3,.24,1.0,'dsteel',b=.03); motor(p,-.6,.62,-2.6,.34,1.0,'x','tmar'); p.cyl(.15,.62,-2.6,.42,.3,'tnavy','x',18,b=.04)
    p.box(1.55,4.0,-2.45,.6,3.6,.05,'tbone',b=0); [p.box(1.55-(.0 if i%5==0 else .1),2.5+i*.2,-2.48,.4 if i%5==0 else .2,.025,.012,'slate',b=0) for i in range(16)]

@prop(tex=1024,seed=11)
def MixTankR(p):           # 8.4 x 11.6 x 8.7: open mixing tank, drive on a bridge, ladder
    r=3.9; p.lathe([(4.05,0),(4.05,.2),(r,.25),(r,8.0),(4.08,8.02),(4.08,8.22),(3.72,8.22),(3.72,7.1)],'tpowR',n=48,caps=False); p.lathe([(3.72,7.1),(0,7.1)],'liq',n=48,caps=False); [band(p,r,y,'tpowR',n=48) for y in(2.6,5.4)]
    for z in(-.75,.75): p.box(0,8.42,z,8.3,.42,.2,'dsteel',b=.02)
    p.box(0,8.68,0,8.3,.08,1.9,'galv',b=0); [p.box(-4+i*.5,8.73,0,.05,.05,1.86,'dsteel',b=0) for i in range(17)]
    p.box(0,9.0,0,1.5,.55,1.4,'tnavy',b=.05); p.cyl(0,9.5,0,.55,.5,'tnavy','y',20,b=.05); motor(p,0,10.6,0,.62,1.9,'y','tmar'); p.cyl(0,7.6,0,.12,2.0,'steelp','y',10); p.cyl(0,7.3,0,.3,.3,'dsteel','y',12)
    for z in(-.92,.92): [p.tube([(x,8.7,z),(x,10.9,z)],.05,'tmust',6) for x in(-4.0,-1.6,1.6,4.0)]; [p.tube([(-4.0,y,z),(4.0,y,z)],.05,'tmust',6) for y in(9.8,10.9)]
    p.push(0,0,0,ry=0); rung(p,2.6,-3.95,.0,10.6,1.1,wall=.7); p.pop()
    pipe(p,[(-2.0,1.0,-3.0),(-2.0,1.0,-4.35)],.32,'tgreyR'); gv(p,-2.0,1.0,-3.72,.26,'z',(0,1,0)) ; tag(p,-.3,4.2,-3.88)

@prop(tex=1024,seed=13)
def ChemTankR(p):          # 15.6 x 8.4 x 5.4: lying chemical tank with a walkway strip and sight glass
    r=2.45;y0=4.1; p.lathe([(0,-7.6),(1.2,-7.5),(2.0,-7.05),(2.38,-6.4),(r,-5.9),(r,5.9),(2.38,6.4),(2.0,7.05),(1.2,7.5),(0,7.6)],'tcreamR',0,y0,0,axis='x',n=40,caps=False)
    for x in(-5.9,0,5.9): p.lathe([(r-.02,x-.12),(r+.06,x-.08),(r+.06,x+.08),(r-.02,x+.12)],'tcreamR',0,y0,0,axis='x',n=40,caps=False)
    for x in(-4.2,4.2): prism(p,[(-2.0,.2)]+[(2.53*cs(a),y0+2.53*sn(a)) for a in range(218,323,9)]+[(2.0,.2)],x-.3,x+.3,'dsteel'); p.box(x,.1,0,1.0,.2,4.4,'dsteel',b=.03); [p.bolt(x+i*.36,.2,j*1.95,'+y',.06) for i in(-1,1) for j in(-1,1)]
    nozzle(p,0,y0+r-.05,0,.42,1.2,'y'); nozzle(p,3.0,y0+r-.05,0,.22,.9,'y'); p.lathe([(.7,6.4),(.7,6.95),(.85,6.95),(.85,7.15),(0,7.2)],'tcream',-3.2,0,0,n=22,caps=False)
    glassg(p,6.3,2.6,5.6,-2.2); tag(p,-1.4,4.3,-2.44); pipe(p,[(1.4,2.0,0),(1.4,1.1,0),(1.4,.75,-.3),(1.4,.7,-.9),(1.4,.7,-2.4)],.24,'tgreyR',14); gv(p,1.4,.72,-1.7,.22,'z',(0,1,0)); fl(p,1.4,.7,-2.5,.24,'z')

@prop(tex=2048,seed=15)
def SiloR(p):              # 12.1 x 22.7 x 9.7, centre x 1.53: lime silo on legs, screw feeder, filling pipe
    r=4.1; [p.box(2.9*i,3.6,2.9*j,.45,7.2,.45,'dsteel',b=.03) for i in(-1,1) for j in(-1,1)]; [fpl(p,2.9*i,2.9*j,1.1) for i in(-1,1) for j in(-1,1)]
    for j in(-1,1): p.tube([(-2.9,.8,2.9*j),(2.9,6.6,2.9*j)],.10,'dsteel',6); p.tube([(-2.9,6.6,2.9*j+.12*j),(2.9,.8,2.9*j+.12*j)],.10,'dsteel',6); p.tube([(2.9*j,.8,-2.9),(2.9*j,6.6,2.9)],.10,'dsteel',6)
    p.lathe([(.7,2.6),(.7,2.9),(r,7.1),(r,20.2),(3.0,21.3),(1.0,21.9),(.9,22.0)],'tcreamR',n=48,caps=False); [band(p,r,y,'tcreamR',h=.3,n=48) for y in(7.2,11.5,15.8,20.1)]
    p.box(.6,22.1,.4,1.8,1.1,1.8,'tnavy',b=.05); p.louvres(.6,22.1,-.5,1.4,.7,5,'tnavy')
    p.box(1.2,2.15,0,3.6,.95,1.3,'tnavy',b=.05); p.push(4.6,2.7,0,rz=14); p.cyl(0,0,0,.42,5.4,'tgreyR','x',18); motor(p,3.0,0,0,.45,1.2,'x','tmar'); fl(p,-2.4,0,0,.42,'x'); p.pop(); p.box(5.2,1.3,0,.22,2.6,.22,'dsteel',b=.02); fpl(p,5.2,0,.7)
    pipe(p,[(-3.2,.9,-3.6),(-3.2,20.6,-3.6),(-2.95,21.3,-3.2),(-2.3,21.55,-2.2),(-1.2,21.55,-.8)],.24,'tgreyR',12); [p.box(-3.05,y,-3.1,.16,.2,1.0,'dsteel',b=0) for y in(9,14,19)]; fl(p,-3.2,.95,-3.6,.24,'y'); p.box(-3.2,.45,-3.6,.3,.9,.3,'dsteel',b=.02)
    rung(p,1.6,-4.45,.0,21.6,1.15,wall=.65); cage(p,1.6,-4.45,7.6,21.6); tag(p,-.8,10.0,-4.05)

@prop(tex=2048,seed=17)
def ScrubberR(p):          # 7.6 x 20.7 x 8.4: packed scrubber tower, sump, fan duct, spray pipe
    p.lathe([(3.5,0),(3.5,3.6),(3.62,3.62),(3.62,3.9),(2.5,4.4),(2.45,4.6),(2.45,16.6),(2.0,17.6),(1.15,18.3),(1.05,18.5),(1.05,20.45),(1.18,20.5),(1.18,20.74),(1.0,20.74),(1.0,19.0)],'plyw',n=44,caps=False); [p.lathe([(2.43,y-.18),(2.7,y-.18),(2.7,y+.18),(2.43,y+.18)],'plyw',n=44,caps=False) for y in(4.75,8.7,12.6,16.4)]
    for y in(8.7,12.6,16.4): [p.bolt(2.6*cs(i*22.5),y+.18,2.6*sn(i*22.5),'+y',.06) for i in range(16)]
    manway(p,-.8,6.7,-2.3,.8,'plyw',ry=19); manway(p,.7,14.4,-2.3,.8,'plyw',ry=-17); glassg(p,2.5,.9,3.1,-2.4)
    pipe(p,[(-2.4,1.0,-2.5),(-2.4,1.0,-3.6),(-2.4,1.2,-3.85),(-2.4,1.6,-3.95),(-2.4,15.2,-3.95),(-2.35,15.7,-3.75),(-2.1,15.9,-3.2),(-1.2,15.9,-1.7)],.26,'tgreyR',14); [fl(p,-2.4,y,-3.95,.26,'y') for y in(4.2,10.2)]; gv(p,-2.4,2.7,-3.95,.24,'y')
    p.box(1.0,.12,-3.9,2.6,.24,1.2,'dsteel',b=.03); motor(p,1.7,.72,-3.9,.4,1.2,'x','tnavy'); p.cyl(.75,.72,-3.9,.5,.35,'tmar','x',18,b=.04); pipe(p,[(.55,.72,-3.9),(-1.6,.72,-3.9),(-2.2,.85,-3.9),(-2.4,1.3,-3.95)],.2,'tgreyR',12)
    p.box(0,2.2,3.5,2.6,2.2,.6,'dsteel',b=.03); p.push(0,0,0,ry=-90); rung(p,0,-3.7,.0,17.4,1.0,wall=.35) if False else None; p.pop(); tag(p,.2,10.6,-2.44)
# ---------------- machines
def lampL(p,x,y,z,m,r=.07): p.cyl(x,y,z-.02,r*1.5,.05,'bolt','z',8); p.cyl(x,y,z-.06,r,.06,m,'z',8)
def isoL(p,x,y,z,s=.6,on=True): p.box(x,y,z-.02,s,s,.05,'dsteel',b=0); p.cyl(x,y,z-.08,s*.21,.08,'black','z',10); p.push(x,y,z-.13,rz=90 if on else 0); p.box(0,s*.10,0,s*.17,s*.62,.06,'black',b=0); p.box(0,s*.33,-.036,s*.05,s*.12,.012,'yellow',b=0); p.pop()
def meterL(p,x,y,z,s,img): p.box(x,y,z-.045,s,s,.11,'black',b=0); p.plate(x,y,z-.104,s*.84,s*.84,img,t=.002,back=None)
def gvL(p,x,y,z,r,w='tmar'):      # small valve in an upright pipe, wheel to the front
    for q in(-1,1): p.cyl(x,y+q*r*1.6,z,r*1.6,r*.45,'tnavy','y',10)
    p.cyl(x,y,z,r*1.25,r*2.9,'tnavy','y',10); p.cyl(x,y,z-r*2.0,r*.5,r*2.4,'dsteel','z',7); p.ring(x,y,z-r*3.4,r*1.5,r*.2,w,'z',12,4); [p.box(x,y,z-r*3.4,r*(3 if k else .25),r*(.25 if k else 3),r*.25,w,b=0) for k in(0,1)]
@prop(tex=2048,seed=21)
def MCCRow(p):             # 14.1 x 8.4 x 2.45: row of six starter cubicles, back z 1.15
    p.box(0,.16,.05,14.1,.32,2.3,'dsteel',b=.03); p.box(0,8.28,.02,14.1,.24,2.34,'tnavy',b=.03)
    for i in range(6):
        x=-5.8+2.32*i; m='tcream' if i not in(2,) else 'tpow'; p.box(x,4.24,.08,2.28,7.84,2.14,m,b=.03)
        ys=((1.35,1.7),(3.35,2.0),(5.3,1.6),(7.05,1.6)) if i%3 else ((1.75,2.5),(4.35,2.5),(6.9,1.95))
        for k,(y,h) in enumerate(ys):
            p.box(x,y,-1.04,2.12,h-.08,.10,m,b=.025); [p.cyl(x+.98,y+s*h*.33,-1.10,.05,.26,'bolt','y',6) for s in(-1,1)]
            if k==len(ys)-1: meterL(p,x+.42,y+.1,-1.09,.62,'ma'); meterL(p,x-.42,y+.1,-1.09,.62,'mv')
            elif k==0: p.louvres(x,y,-1.09,1.6,h*.5,6,m)
            else: isoL(p,x-.45,y+.12,-1.10,.62,on=(i+k)%3!=0); [lampL(p,x+.18+.26*q,y+.42,-1.09,('lampr','lampa','lampg')[q]) for q in range(3)]; lampL(p,x+.2,y-.12,-1.09,'lampg',.08); lampL(p,x+.5,y-.12,-1.09,'lampr',.08); tag(p,x+.35,y-h*.33,-1.09,.7,.24)
            p.box(x-.92,y-.05 if k else y+.2,-1.13,.09,.44,.07,'black',b=0) if k in(0,len(ys)-1) else None
    for x in(-6.2,-3.6,1.2,5.4): p.cyl(x,8.4,.4,.2,.1,'dsteel','y',12) if False else None
    [eye(p,x,8.4,z) for x in(-6.7,6.7) for z in(-.7,.8)] if False else None

@prop(tex=1024,seed=22)
def DryTransformer(p):     # 6.9 x 7.6 x 3.85: small oil transformer with finned radiators and bushings
    [p.box(x,.18,0,.4,.36,3.6,'dsteel',b=.03) for x in(-2.0,2.0)]; p.box(0,2.9,0,4.4,5.1,2.1,'tgreyR',b=.08); p.box(0,5.55,0,4.7,.2,2.4,'tgreyR',b=.03); p.box(0,5.75,0,4.6,.18,2.3,'tgreyR',b=.03); [p.bolt(-2.1+i*.6,5.85,z,'+y',.05) for i in range(8) for z in(-1.0,1.0)]
    for z in(-1,1):
        for i in range(12): p.box(-1.93+i*.35,2.95,z*1.45,.06,3.9,.72,'tgreyR',b=0)
        [p.cyl(0,y,z*1.42,.11,4.1,'tgreyR','x',10) for y in(1.1,4.8)]
    for x in(-1,1): [p.box(x*2.7,2.95,-.75+i*.3,.9,3.9,.06,'tgreyR',b=0) for i in range(6)]; [p.cyl(x*2.65,y,0,.11,1.8,'tgreyR','z',10) for y in(1.1,4.8)]
    for i,x in enumerate((-1.3,0,1.3)): p.lathe([(.3,5.84),(.3,6.0),(.16,6.02)]+[q for k in range(4) for q in((.28-.02*k,6.1+k*.26),(.15,6.22+k*.26))]+[(.12,7.2),(.12,7.42),(0,7.45)],'torr',x,0,.45,n=18,caps=False); p.cyl(x,7.5,.45,.06,.2,'copper','y',8)
    p.cyl(2.5,6.75,0,.5,1.9,'tgreyR','z',20,b=.05); p.box(2.3,6.05,0,.2,.7,.4,'dsteel',b=.02); out(p,[(.24,0),(.24,.08),(0,.1)],'dialw',2.5,6.75,-.95,16,False); tag(p,0,3.4,-1.84,1.2,.8); p.box(0,3.4,-1.80,1.4,1.0,.04,'dsteel',b=0)
@prop(tex=256,floor=False,seed=23)
def JBoxS(p):              # 1.2 x 1.3 x .4 wall box, conduit stubs down
    p.box(0,.5,-.17,1.2,1.0,.34,'tgrey',b=.04); p.box(0,.5,-.36,1.1,.9,.05,'tgrey',b=.02); [p.bolt(x,y,-.385,'-z',.05) for x in(-.44,.44) for y in(.14,.86)]
    for x in(-.33,.33): p.cyl(x,-.06,-.17,.13,.16,'dsteel','y',10); p.cyl(x,-.2,-.17,.085,.22,'galv','y',10)
    tag(p,0,.55,-.385,.5,.28)

@prop(tex=1024,seed=24)
def PolymerUnit(p):        # 11.2 x 8.2 x 5.35: powder hopper, two mixing tanks, panel, one steel frame
    p.box(0,.2,0,11.0,.4,5.0,'dsteel',b=.04); p.box(0,.42,0,10.8,.04,4.8,'galv',b=0)
    for x,m in((-3.2,'tpowR'),(.4,'tpowR')):
        p.lathe([(1.6,.44),(1.6,4.6),(1.68,4.62),(1.68,4.8),(0,4.86)],m,x,0,.5,n=36,caps=False); [band(p,1.6,y,m,x,.5,n=36,t=.05) for y in(1.5,3.4)]; p.box(x,4.98,.5,1.2,.24,.9,'dsteel',b=.02); motor(p,x,6.0,.5,.42,1.5,'y','tmar'); p.cyl(x,5.15,.5,.3,.2,'dsteel','y',14); glassg(p,x+.5,1.2,3.8,-1.0)
    pipe(p,[(-3.2,1.0,-1.0),(-3.2,1.0,-1.75),(-1.4,1.0,-1.75),(.4,1.0,-1.75),(.4,1.0,-1.0)],.16,'tgreyR',12); gv(p,-1.4,1.0,-1.75,.16,'x',(0,1,0))
    p.push(3.7,0,.6); [p.box(i*1.0,2.0,j*1.0,.16,3.2,.16,'tnavy',b=.02) for i in(-1,1) for j in(-1,1)]; prism(p,[(-1.15,7.4),(1.15,7.4),(1.15,5.9),(.3,3.5),(-.3,3.5),(-1.15,5.9)],-1.15,1.15,'tbone'); p.box(0,7.47,0,2.5,.14,2.5,'tbone',b=.03); p.box(.2,7.62,0,1.2,.16,1.6,'dsteel',b=.03); p.box(0,3.3,0,.9,.5,.9,'dsteel',b=.03); p.cyl(-1.6,3.1,0,.26,3.0,'tgreyR','x',16); motor(p,.95,3.1,0,.34,.9,'x','tmar'); p.pop()
    pipe(p,[(2.1,3.1,.6),(1.6,3.3,.6),(1.3,5.2,.6)],.24,'tgreyR',12) if False else None
    p.box(3.6,2.6,-2.1,2.4,4.2,.7,'tcream',b=.05); p.box(3.6,2.6,-2.48,2.2,4.0,.06,'tcream',b=.02); meter(p,3.1,4.0,-2.51,.6,'ma'); meter(p,4.0,4.0,-2.51,.6,'mv'); panel_row(p,3.0,3.2,-2.51,4,.36); [button(p,3.0+.36*i,2.7,-2.51,('lampg','lampr','black','black')[i]) for i in range(4)]; lever(p,2.7,1.9,-2.51,.9); p.louvres(3.7,1.2,-2.51,1.5,.6,5,'tcream')
    for z in(-2.42,): [p.tube([(x,.4,z),(x,3.4,z)],.05,'tmust',6) for x in(-5.3,-2.9,-.6,1.7)]; [p.tube([(-5.3,y,z),(1.7,y,z)],.05,'tmust',6) for y in(1.9,3.4)]
    [p.tube([(-5.3,y,-2.42),(-5.3,y,2.4)],.05,'tmust',6) for y in(1.9,3.4)]; p.tube([(-5.3,.4,2.4),(-5.3,3.4,2.4)],.05,'tmust',6)

@prop(tex=2048,seed=25)
def BeltPress(p):          # 22.5 x 11.9 x 10.4: roller press with a cloth belt, hopper, drive, panel
    for z in(-1.8,4.6): p.box(0,.25,z,20.0,.5,.6,'dsteel',b=.04); [p.box(x,2.7,z,.5,4.6,.5,'tgreyR',b=.04) for x in(-9.0,-4.5,0,4.5,9.0)]; p.box(0,5.2,z,19.6,.6,.5,'tgreyR',b=.04); p.box(0,2.6,z,19.0,.36,.4,'tgreyR',b=.03)
    [p.box(x,.6,1.4,.4,.3,6.0,'dsteel',b=.03) for x in(-9.0,0,9.0)]
    R_=[(-9.0,6.4,.8),(9.0,6.4,.8),(-5.2,4.0,1.05),(-1.4,4.2,1.25),(2.6,4.0,1.05),(6.2,4.1,.9),(-8.6,3.0,.5),(8.6,2.4,.5)]
    for x,y,r in R_:
        p.cyl(x,y,1.4,r,5.5,'rubber' if r>.6 else 'galv','z',26,b=.04); p.cyl(x,y,1.4,.2,7.2,'steelp','z',10); [p.box(x,y,z,.9,.9,.36,'tnavy',b=.05) for z in(-2.15,4.95)]
    # belt: one closed cloth band over the rollers
    top=[(-9.0+.86*cs(a),6.4+.86*sn(a)) for a in range(90,271,20)][::-1]; path=[(-9.0+.84*cs(a),6.4+.84*sn(a)) for a in range(270,89,-18)]+[(9.0+.84*cs(a),6.4+.84*sn(a)) for a in range(90,-91,-18)]+[(6.4,5.05),(4.4,3.4),(2.6,2.92),(.8,3.9),(-1.4,5.48),(-3.4,4.0),(-5.2,2.92),(-7.0,3.9)]
    n=len(path); v=[(x,y,z) for z in(-1.1,3.9) for x,y in path]+[(x*.996,y-.05 if y>5 else y+.05,z) for z in(-1.1,3.9) for x,y in path]; f=[(i,(i+1)%n,n+(i+1)%n,n+i) for i in range(n)]; p._add(v[:2*n],f,'cloth')
    prism(p,[(-1.3,11.2),(4.1,11.2),(3.2,8.2),(-.4,8.2)],-9.6,-6.2,'tpowR'); [p.box(x,8.0,z,.3,5.2,.3,'tgreyR',b=.03) for x in(-9.8,-6.0) for z in(-1.8,4.6)]; [p.box(-7.9,10.4,z,4.1,.3,.3,'tgreyR',b=.03) for z in(-1.8,4.6)]; pipe(p,[(-7.9,11.0,1.4),(-7.9,11.6,1.4),(-7.9,11.75,1.9),(-7.9,11.75,6.6)],.18,'tgreyR',10) if False else pipe(p,[(-7.9,11.0,1.4),(-7.9,11.9,1.4)],.4,'tgreyR',14)
    p.box(10.2,4.6,1.4,1.4,1.4,1.2,'tnavy',b=.06) if False else None; motor(p,9.0,6.4,5.9,.6,1.6,'x','tmar'); p.box(9.0,6.4,5.25,1.1,1.3,.5,'tnavy',b=.05)
    p.box(9.9,1.6,1.4,1.6,1.6,5.4,'dsteel',b=.05); p.push(9.4,3.6,1.4,rz=-38); p.box(0,0,0,.08,2.6,5.2,'galv',b=0); p.pop()
    for z in(-3.4,): p.box(0,2.3,z,16.0,.12,2.0,'galv',b=.02); [p.box(x,1.15,zz,.18,2.3,.18,'dsteel',b=0) for x in(-7.8,-2.6,2.6,7.8) for zz in(-2.6,-4.3)]; [p.tube([(x,2.3,-4.33),(x,5.4,-4.33)],.05,'tmust',6) for x in(-7.8,-3.9,0,3.9,7.8)]; [p.tube([(-7.8,y,-4.33),(7.8,y,-4.33)],.05,'tmust',6) for y in(3.9,5.4)]; [p.box(8.4,.55+i*.75,z-(-.0),1.0,.1,1.8,'galv',b=.02) for i in range(0)]
    p.box(-10.3,3.1,-1.2,1.7,5.2,.9,'tcream',b=.05); p.box(-10.3,.25,-1.2,1.8,.5,1.0,'dsteel',b=.03); meter(p,-10.7,4.9,-1.66,.55,'ma'); meter(p,-9.95,4.9,-1.66,.55,'mv'); panel_row(p,-10.85,4.15,-1.66,4,.36); [button(p,-10.8+.36*i,3.7,-1.66,('lampg','lampr','black','lampa')[i]) for i in range(4)]; lever(p,-9.75,2.7,-1.66,.9)
    [p.box(x,.03,1.4,2.4,.06,5.0,'galv',b=0) for x in(-6,-2,2,6)]

@prop(tex=2048,seed=26)
def PlatePress(p):         # 29.1 x 6.4 x 5.7: plate filter press, 60 plates between two heads, hand wheel and ram
    for x,m in((-9.2,'tnavy'),(11.2,'tnavy')): p.box(x,3.2,0,.9,5.4,4.6,m,b=.10); [p.box(x,.35,z,1.8,.7,.9,'dsteel',b=.04) for z in(-1.8,1.8)]; [p.bolt(x+s*.5,.7,z,'+y',.09) for s in(-1,1) for z in(-2.0,-1.6,1.6,2.0)]
    for z in(-2.35,2.35): p.cyl(1.0,3.6,z,.22,20.4,'steelp','x',14); [p.box(x,3.6,z,.5,.8,.6,'dsteel',b=.04) for x in(-9.2,11.2)]
    n=46
    for i in range(n):
        x=-8.35+i*.335; c=i%2; p.box(x,3.15,0,.24,4.2,4.0,'tbone' if c else 'plyw',b=0); p.box(x+.1675,3.15,0,.096,3.9,3.7,'cloth',b=0)
        [p.box(x,3.75,s*2.18,.2,.3,.5,'plyw',b=0) for s in(-1,1)]
        if c: p.cyl(x,1.15,-2.08,.06,.2,'brass','z',6)
    p.box(7.6,3.3,0,.7,5.0,4.3,'tnavy',b=.08); [p.cyl(7.6,3.6,z,.4,.5,'dsteel','x',14) for z in(-2.35,2.35)]; p.cyl(9.4,3.2,0,.55,3.2,'steelp','x',22); p.cyl(8.1,3.2,0,.85,.4,'dsteel','x',22,b=.04); p.cyl(12.6,3.2,0,.95,2.2,'tnavy','x',28,b=.06); fl(p,11.8,3.2,0,.72,'x','tnavy',10); hwheel(p,13.95,3.2,0,1.5,'x'); p.cyl(13.6,3.2,0,.2,.8,'steelp','x',12)
    p.box(-.6,.22,0,16.6,.12,3.4,'galv',b=.02); p.box(-.6,.55,-2.5,17.0,.5,.7,'tpowR',b=.05); [p.box(x,.16,0,.3,.32,3.6,'dsteel',b=.02) for x in(-7.6,-3,2,6.4)]
    pipe(p,[(-9.6,4.4,-1.2),(-11.4,4.4,-1.2),(-11.75,4.25,-1.2),(-11.9,3.9,-1.2),(-11.9,.0,-1.2)],.32,'tgreyR'); fl(p,-10.2,4.4,-1.2,.32,'x'); gv(p,-11.9,2.2,-1.2,.3,'y'); collar(p,-11.9,-1.2,.32); pipe(p,[(-9.6,2.0,1.2),(-11.9,2.0,1.2),(-12.3,1.85,1.2),(-12.45,1.5,1.2),(-12.45,0,1.2)],.32,'tgreyR'); fl(p,-10.2,2.0,1.2,.32,'x'); collar(p,-12.45,1.2,.32)
    p.box(-13.4,1.3,0,2.0,1.6,2.6,'tmar',b=.06); p.box(-13.4,.25,0,2.4,.5,3.0,'dsteel',b=.04); motor(p,-13.4,2.75,.3,.5,1.5,'x','tnavy'); rmeter(p,-13.4,1.6,-1.32,.32,'g1')
    tag(p,-9.2,4.6,-2.32,.7,.5)

@prop(tex=1024,seed=27)
def SludgeScrew(p):        # 18.7 x 10.9 x 3.3, centre x .85: inclined screw conveyor
    a=27; p.push(.3,5.3,0,rz=a); L=18.6
    prism(p,[(-1.0,.9),(-1.0,-.1)]+[(1.0*cs(t),-.1+.95*sn(t)) for t in range(200,341,20)]+[(1.0,-.1),(1.0,.9)],-L/2,L/2,'tgreyR'); p.box(0,.98,0,L,.14,2.3,'tgreyR',b=.03); [p.box(-L/2+1.2+i*2.7,1.08,0,1.6,.08,1.7,'tnavy',b=.02) for i in range(7)]; [p.box(-L/2+.1+i*2.65,-.1,0,.16,2.2,2.4,'dsteel',b=0) for i in range(8)]
    motor(p,L/2-.4,2.0,0,.62,1.8,'x','tmar'); p.box(L/2-1.9,1.75,0,1.0,1.4,1.3,'tnavy',b=.06); p.pop()
    for x,h in((-3.4,2.55),(2.0,5.2),(6.6,7.5)): [p.box(x,h/2,z,.32,h,.32,'dsteel',b=.02) for z in(-1.1,1.1)]; p.box(x,h*.45,0,.2,.2,2.2,'dsteel',b=0); [fpl(p,x,z,.8) for z in(-1.1,1.1)]
    p.box(-6.6,2.3,0,3.0,.2,3.2,'tpowR',b=.02); prism(p,[(-1.6,4.4),(1.6,4.4),(.95,2.35),(-.95,2.35)],-8.1,-5.1,'tpowR'); [p.box(-6.6+i*1.4,1.1,z,.24,2.2,.24,'dsteel',b=.02) for i in(-1,1) for z in(-1.4,1.4)]; [fpl(p,-6.6+i*1.4,z,.6) for i in(-1,1) for z in(-1.4,1.4)]
    p.box(8.75,6.95,0,1.2,4.1,1.6,'tgreyR',b=.04) ; p.box(8.9,4.75,0,1.4,.3,1.8,'cloth',b=.04)
@prop(tex=1024,seed=28)
def BlowerR(p):            # 13.3 x 11.8 x 5.0, centre x -1.07: roots blower, belt guard, silencer standing behind
    p.box(-1.0,.3,0,12.6,.6,4.4,'dsteel',b=.05); [p.bolt(x,.6,z,'+y',.09) for x in(-7,-2.6,1.8,5) for z in(-1.9,1.9)]
    p.box(1.6,1.1,0,3.4,1.0,2.6,'tnavy',b=.06); rrect_=lambda :None
    p.push(1.6,2.9,0); v=[(1.15*cs(a)*.9,.75+1.0*sn(a)) for a in range(0,181,15)]+[(1.15*cs(a)*.9,-.75+1.0*sn(a)) for a in range(180,361,15)]; prism(p,v,-1.5,1.5,'tpow'); [p.box(s*1.55,0,0,.16,3.7,2.4,'tpow',b=.05) for s in(-1,1)]; [p.box(-1.1+i*.55,0,0,.1,3.6,2.3,'tpow',b=0) for i in range(5)]; [p.bolt(-1.63,y,z,'-x',.07) for y in(-1.6,-.6,.6,1.6) for z in(-1.0,1.0)]; [p.cyl(1.7,y,0,.45,.3,'dsteel','x',18) for y in(-.75,.75)]; p.pop()
    p.box(3.9,2.5,0,.7,4.2,3.2,'tmust',b=.10); p.louvres(3.9,2.5,-1.6,.5,3.0,9,'tmust') ; motor(p,1.4,1.7,0,.1,.1,'x','tmar') if False else None
    motor(p,-3.4,2.1,0,1.05,3.2,'x','tmar'); p.box(-3.4,.85,0,2.6,.5,2.2,'dsteel',b=.04); p.cyl(-1.0,2.1,0,.18,2.0,'steelp','x',10) 
    p.lathe([(.5,5.4),(1.55,5.9),(1.55,10.6),(.6,11.1)],'tgreyR',1.6,0,0,n=32); [band(p,1.55,y,'tgreyR',1.6,0,n=32) for y in(6.1,8.2,10.4)]; p.cyl(1.6,5.0,0,.5,.9,'tgreyR','y',18); fl(p,1.6,4.9,0,.5,'y'); fl(p,1.6,11.15,0,.5,'y')
    pipe(p,[(1.6,11.0,0),(1.6,11.5,0)],.5,'tgreyR',18); p.lathe([(.5,11.45),(.75,11.5),(.75,11.75),(0,11.75)],'dsteel',1.6,0,0,n=20,caps=False)
    pipe(p,[(0,1.4,-1.2),(-.4,1.4,-1.7),(-5.8,1.4,-1.7),(-6.4,1.7,-1.7),(-6.6,2.3,-1.7),(-6.6,7.4,-1.7)],.42,'tgreyR',18); [fl(p,-6.6,y,-1.7,.42,'y') for y in(3.0,7.45)]; gv(p,-6.6,5.0,-1.7,.4,'y'); [p.box(x,.95,-1.7,.4,.5,.8,'dsteel',b=.03) for x in(-2.4,-5.2)]
    [rmeter(p,.4+.8*i,4.35,-1.02,.26,'g1' if i else 'g2') for i in range(0)]; tag(p,1.6,1.15,-1.31,1.0,.45)

@prop(tex=1024,seed=29)
def StrainerSkid(p):       # 12.3 x 7.1 x 3.8, centre x 1.25 (stands where the lamp skid stood): duplex strainers in the main
    p.box(1.2,.2,0,11.6,.4,3.4,'dsteel',b=.04); pipe(p,[(-4.9,2.6,0),(7.4,2.6,0)],.62,'tgreyR',22); [fl(p,x,2.6,0,.62,'x',nb=10) for x in(-4.8,7.3)]
    for x in(-1.6,1.2,4.0): p.lathe([(.5,.9),(1.1,1.2),(1.2,1.6),(1.2,4.2),(1.35,4.22),(1.35,4.45),(1.35,4.47),(1.35,4.7),(1.1,4.9),(0,5.05)],'tpowR',x,0,0,n=32); [p.bolt(x+1.25*cs(i*36),4.7,1.25*sn(i*36),'+y',.07) for i in range(10)]; p.tube([(x-.5,4.95,0),(x-.5,5.4,0),(x+.5,5.4,0),(x+.5,4.95,0)],.06,'galv',7); p.cyl(x,.65,0,.2,.6,'tgreyR','y',12); [p.box(x+.8*cs(a),.8,.8*sn(a),.16,.9,.16,'dsteel',b=0) for a in(45,135,225,315)]; rmeter(p,x,3.6,-1.17,.28,'g1'); out(p,[(.16,0),(.16,.1),(0,.12)],'brass',x,2.0,-1.17,12,False)
    for x in(-3.6,6.0): gv(p,x,2.6,0,.56,'x',(0,1,0)); p.box(x,1.1,0,.4,1.5,1.0,'dsteel',b=.03)
    [p.box(x,1.1,0,.3,1.5,.9,'dsteel',b=.03) for x in(-4.6,7.05)]
    p.box(-.2,1.4,-1.5,1.0,1.4,.4,'tcream',b=.04) if False else None

@prop(tex=2048,seed=30)
def SoftenerRow(p):        # 27.2 x 9.8 x 5.6: six pressure softeners on one base with front headers (1974, takes the place of the membrane rack)
    p.box(0,.22,.1,27.0,.44,4.8,'dsteel',b=.05); [p.box(x,.46,.1,.2,.05,4.7,'galv',b=0) for x in range(-13,14,2)]
    for i in range(6):
        x=-11.2+4.48*i; m='tcreamR'; [p.box(x+1.15*cs(a),1.1,.5+1.15*sn(a),.24,1.4,.24,'dsteel',b=0) for a in(45,135,225,315)]
        p.lathe([(.5,1.5),(1.2,1.7),(1.7,2.2),(1.8,2.7),(1.8,7.4),(1.7,7.95),(1.2,8.5),(.5,8.7),(.5,9.1),(.7,9.1),(.7,9.32),(0,9.32)],m,x,0,.5,n=24); [band(p,1.8,y,m,x,.5,n=24,t=.05) for y in(2.75,7.35)]
        p.push(x+.85,3.9,-1.02,ry=-28); p.cyl(0,0,-.08,.5,.3,m,'z',14); p.cyl(0,0,-.28,.58,.12,m,'z',14,b=.03); [p.box(.46*cs(q*60),.46*sn(q*60),-.36,.09,.09,.06,'bolt',b=0) for q in range(6)]; p.pop(); meterL(p,x+.72,6.5,-1.08,.42,'ma0')
        pipe(p,[(x-.9,6.4,-.9),(x-.9,6.4,-2.2)],.22,'tgreyR',12); pipe(p,[(x-.9,2.6,-.8),(x-.9,2.6,-2.2)],.22,'tgreyR',12); pipe(p,[(x-.9,6.4,-2.2),(x-.9,2.6,-2.2)],.22,'tgreyR',12); [gvL(p,x-.9,y,-2.2,.2) for y in(5.3,3.7)]
    for y,m in((6.75,'tnavy'),(2.2,'tmar')): pipe(p,[(-13.4,y,-2.25),(13.4,y,-2.25)],.3,m,16); [fl(p,x,y,-2.25,.3,'x') for x in(-13.4,-8.96,-4.48,0,4.48,8.96,13.4)]
    [p.box(x,1.1,-2.25,.2,1.5,.3,'dsteel',b=0) for x in(-13.0,-6.7,0,6.7,13.0)]; pipe(p,[(12.6,9.2,.5),(12.6,9.5,.5)],.2,'tgreyR') if False else None
# ---------------- electrical, lamps, hiding places
@prop(tex=512,seed=41)
def ControlCab(p):         # 3.3 x 7.2 x 1.72, back z .8
    p.box(0,.18,0,3.3,.36,1.55,'dsteel',b=.03); p.box(0,3.75,.03,3.2,6.8,1.5,'tgrey',b=.05); p.box(0,7.1,-.02,3.3,.16,1.64,'tgrey',b=.03)
    p.box(0,3.7,-.76,2.96,6.4,.10,'tgrey',b=.03); [p.hinge(1.42,y,-.80,.34) for y in(1.2,3.7,6.2)]; lever(p,-1.2,3.6,-.81,1.1)
    meterL(p,.45,6.1,-.81,.8,'ma'); meterL(p,-.55,6.1,-.81,.8,'mv'); [lampL(p,.75-.5*i,5.2,-.81,('lampg','lampa','lampr','lampg')[i],.10) for i in range(4)]; isoL(p,.5,4.2,-.81,.7); [lampL(p,-.3-.4*i,4.3,-.81,('black','lampr')[i],.11) for i in range(2)]
    tag(p,.3,3.1,-.81,1.3,.5); p.louvres(0,1.3,-.81,2.3,1.1,7,'tgrey')
@prop(tex=512,floor=False,seed=42)
def HighBayR(p):           # hangs from y 0: 2.8 across, 3.82 deep. The live Lamp disc stays under it at y -3.7
    p.cyl(0,-.06,0,.3,.12,'dsteel','y',14); p.cyl(0,-1.0,0,.07,1.9,'dsteel','y',8); p.cyl(0,-2.05,0,.34,.5,'dsteel','y',16,b=.05); [p.lathe([(.34,y-.03),(.42,y),(.34,y+.03)],'dsteel',n=16,caps=False) for y in(-2.2,-2.05,-1.9)]
    p.lathe([(.32,-2.28),(.5,-2.42),(.9,-2.75),(1.28,-3.3),(1.4,-3.62),(1.4,-3.72),(1.36,-3.72),(1.24,-3.32),(.86,-2.82),(.46,-2.5),(0,-2.46)],'tcream',n=30,caps=False)
@prop(tex=512,seed=43)
def WorkLampR(p):          # tripod floodlight. The live Lamp (2.8 x .74 x .36 at 0,6.95,-.53) stays in front of the housings
    for a in(90,210,330): p.tube([(0,3.4,.2),(1.45*cs(a),.08,.35+1.25*sn(a))],.07,'tmust',7); p.box(1.45*cs(a),.05,.35+1.25*sn(a),.3,.1,.3,'rubber',b=.02); p.tube([(0,1.6,.2),(.78*cs(a),1.6,.28+.68*sn(a))],.04,'dsteel',5)
    p.cyl(0,2.9,.2,.13,2.8,'tmust','y',10); p.cyl(0,3.4,.2,.22,.5,'dsteel','y',12,b=.03); p.cyl(0,5.2,.2,.09,2.6,'galv','y',10); p.cyl(0,4.35,.2,.16,.3,'dsteel','y',10); p.box(0,6.45,.12,2.6,.16,.16,'dsteel',b=.02)
    for s in(-1,1): x=s*.95; p.box(x,7.0,-.12,1.15,1.05,.55,'dsteel',b=.05); [p.box(x,6.72+i*.18,.24,1.0,.05,.22,'dsteel',b=0) for i in range(4)]; [p.box(x+k*.6,6.7,.0,.05,.6,.16,'tmust',b=0) for k in(-1,1)]; p.box(x,7.56,-.42,1.15,.06,.5,'dsteel',b=0); [p.box(x-.4+i*.27,6.98,-.76,.03,.95,.03,'galv',b=0) for i in range(4)]; [p.box(x,y,-.76,1.1,.03,.03,'galv',b=0) for y in(6.52,7.44)]; [p.box(x+k*.54,y,-.58,.03,.03,.36,'galv',b=0) for k in(-1,1) for y in(6.52,7.44)]
    sweep=[(0,6.3,.35),(.1,4.0,.5),(.2,1.0,.7),(.5,.08,1.1),(1.2,.06,1.7),(1.5,.06,2.1)]; p.tube(sweep,.05,'cable',6)
@prop(tex=1024,seed=44)
def HideLocker(p):         # 4.5 x 8.32 x 3.6: tall ventilated locker, one door a hand open. Front -1.65 (door), back 1.62
    p.box(0,.2,0,4.3,.4,3.1,'dsteel',b=.03); p.box(0,8.22,0,4.5,.2,3.3,'tnavy',b=.04); [p.box(s*2.15,4.3,0,.14,7.8,3.2,'tnavy',b=.02) for s in(-1,1)]; p.box(0,4.3,1.55,4.2,7.8,.1,'tnavy',b=0); p.box(0,4.3,-1.35,4.16,7.7,.04,'dark',b=0)
    for s in(-1,1):
        p.push(s*2.06,0,-1.5,ry=0 if s<0 else 7); x=-s*1.02; p.box(x,4.3,-.06,2.0,7.6,.12,'tnavy',b=.03); p.box(x,4.3,-.135,1.72,7.3,.03,'tnavy',b=0)
        p.louvres(x,6.7,-.15,1.3,1.5,8,'tnavy'); p.louvres(x,1.6,-.15,1.3,1.2,6,'tnavy'); [p.cyl(-s*.02,y,-.13,.06,.4,'bolt','y',8) for y in(1.4,4.3,7.2)]
        if s>0: p.box(x-.72,4.3,-.2,.16,.8,.10,'steelp',b=.02); dhandle(p,x-.72,4.3,-.24,.5,vert=True)
        else: p.box(x+.8,4.3,-.18,.12,.6,.08,'steelp',b=.02)
        tag(p,x,5.4,-.15,.7,.34); p.pop()
@prop(tex=1024,seed=45)
def HideBench(p):          # 8 x 5.6 x 4.1: steel work table with a skirt at the back. Open below, players crouch there: legs and skirt sit on the old colliders
    p.box(0,4.62,0,8.0,.36,4.0,'tgreyR',b=.04); p.box(0,4.83,0,7.96,.07,3.96,'steelp',b=.02)
    for i in(-1,1):
        for j in(-1,1): p.box(i*3.65,2.2,j*1.65,.3,4.45,.3,'tnavy',b=.03); p.box(i*3.65,.05,j*1.65,.6,.1,.6,'dsteel',b=.02)
        p.box(i*3.65,4.2,0,.2,.3,3.0,'tnavy',b=.02)
    p.box(0,2.67,1.72,7.0,3.35,.06,'tnavy',b=0); [p.box(x,2.67,1.67,.1,3.2,.06,'tnavy',b=0) for x in(-2.3,0,2.3)]; p.box(0,4.2,1.65,7.0,.3,.2,'tnavy',b=.02)
    p.push(2.3,4.865,.2,ry=9); p.box(0,.36,0,1.7,.72,.9,'tmar',b=.05); p.box(0,.76,0,1.72,.1,.92,'tmar',b=.03); dhandle(p,0,.83,0,.7,o=.0) if False else p.tube([(-.4,.8,0),(-.4,1.0,0),(.4,1.0,0),(.4,.8,0)],.035,'steelp',6); [p.box(x,.55,-.48,.18,.24,.05,'steelp',b=0) for x in(-.5,.5)]; p.pop()
    p.box(-2.9,5.05,.9,1.1,.36,.8,'tcream',b=.03); rags(p,-1.2,4.85,-.6,.8,.6,2); p.cyl(-.2,4.98,1.1,.16,.2,'tmust','y',12); [p.cyl(-3.2+.3*i,5.02,-1.2,.10,.3,'steelp','y',8) for i in range(3)]
# ---------------- lab
@prop(tex=1024,seed=51)
def LabIsland(p):          # 8 x 4.9 x 2.8 bench: cupboards at the front, raised service shelf at the back (top y 4.9), two gas taps
    p.box(0,.16,.05,7.8,.32,2.4,'slate',b=0); p.box(0,1.68,.05,7.92,2.75,2.55,'tbone',b=.03); p.box(0,3.13,0,8.0,.18,2.8,'slate',b=.03)
    for i in range(4):
        x=-2.97+1.98*i; p.box(x,1.35,-1.26,1.86,1.9,.07,'tbone',b=.02); p.box(x,2.68,-1.26,1.86,.62,.07,'tbone',b=.02); dhandle(p,x,2.7,-1.29,.6,.1,.03); dhandle(p,x+(.65 if i%2 else -.65),1.8,-1.29,.5,.1,.03,vert=True)
    p.box(0,4.0,.95,7.9,1.6,.72,'tbone',b=.03); p.box(0,4.84,.95,8.0,.12,.86,'slate',b=.02); [p.box(x,3.9,.57,2.2,.9,.05,'tbone',b=0) for x in(-2.6,0,2.6)]
    for x in(-1.3,1.3): p.cyl(x,3.32,.3,.10,.2,'brass','y',10); p.cyl(x,3.5,.3,.05,.3,'brass','y',8); [p.tube([(x,3.58,.3),(x+s*.2,3.58,.12),(x+s*.2,3.52,.0)],.035,'brass',6) for s in(-1,1)]; [p.box(x+s*.12,3.7,.24,.05,.05,.2,'tmar',b=0) for s in(-1,1)]
@prop(tex=1024,seed=52)
def FumeHoodR(p):          # 6 x 8.4 x 2.84: brick-red bench, glass sash half up, duct collar
    p.box(0,.15,.05,5.8,.3,2.5,'slate',b=0); p.box(0,1.55,.05,6.0,2.6,2.6,'tbone',b=.04); p.box(0,2.98,0,6.0,.24,2.8,'slate',b=.03); [p.box(x,1.55,-1.29,1.9,2.3,.07,'tbone',b=.02) for x in(-1.95,0,1.95)]; [dhandle(p,x+.6,2.1,-1.32,.5,.1,.03,vert=True) for x in(-1.95,0,1.95)]
    [p.box(s*2.85,5.45,.05,.3,4.7,2.6,'tbone',b=.03) for s in(-1,1)]; p.box(0,5.45,1.3,5.5,4.7,.14,'tbone',b=0); p.box(0,7.6,.02,6.06,1.4,2.70,'tbone',b=.05); p.box(0,8.32,.05,1.8,.16,1.8,'dsteel',b=.02)
    p.box(0,6.5,-1.1,5.34,.9,.06,'smoke',b=0); [p.box(0,y,-1.12,5.45,.10,.12,'steelp',b=.02) for y in(6.02,6.95)]; [p.box(s*2.66,5.0,-1.12,.10,4.0,.12,'steelp',b=0) for s in(-1,1)]; p.box(0,5.4,1.1,4.9,.08,.1,'dark',b=0); p.box(0,4.0,1.1,4.9,.08,.1,'dark',b=0)
    p.cyl(1.6,3.45,.4,.28,.7,'amber','y',14); p.cyl(1.6,3.9,.4,.1,.3,'amber','y',10); p.cyl(.9,3.3,.2,.22,.4,'sample','y',14); p.box(-1.2,3.4,.4,1.2,.6,.9,'tcream',b=.04); p.ring(-1.2,3.74,.4,.3,.04,'dsteel','y',14,5)
    meterL(p,2.2,7.6,-1.32,.55,'ma0'); [lampL(p,1.5-.35*i,7.6,-1.31,('lampg','lampr')[i],.09) for i in range(2)]; isoL(p,-2.2,7.6,-1.31,.55)
@prop(tex=1024,seed=53)
def GlassCab(p):           # 4 x 7 x 1.74 glazed reagent cabinet, back z .8
    p.box(0,.2,0,3.9,.4,1.5,'dsteel',b=.02); p.box(0,6.92,0,4.0,.16,1.64,'tpow',b=.03); [p.box(s*1.93,3.65,.02,.14,6.5,1.54,'tpow',b=.02) for s in(-1,1)]; p.box(0,3.65,.75,3.8,6.5,.08,'tbone',b=0); p.box(0,1.15,-.05,3.75,1.6,1.4,'tpow',b=.02)
    for y in(2.0,3.25,4.5,5.7): p.box(0,y,.05,3.74,.08,1.3,'steelp',b=0)
    g=p.rng
    for j,y in enumerate((2.04,3.29,4.54,5.74)):
        x=-1.6
        while x<1.6:
            r=g.uniform(.13,.21); h=g.uniform(.5,.85); m=g.choice(('amber','amber','sample','tubew','tcream','amber')); q=x+r; p.lathe([(r*.95,0),(r,.03),(r,h*.68),(r*.42,h*.84),(r*.42,h),(0,h)],m,q,y,.1+g.uniform(-.12,.2),n=8,caps=False); p.box(q,y+h*.35,.1-r*1.6 if False else .1-r-.14+.0,r*1.0,h*.28,.02,'paper',b=0) if False else None; x+=2*r+g.uniform(.06,.22)
    for s in(-1,1):
        x=s*.94; [p.box(x+k*.84,4.45,-.77,.16,4.9,.10,'tpow',b=.02) for k in(-1,1)]; [p.box(x,y,-.77,1.84,.18,.10,'tpow',b=.02) for y in(2.08,6.8)]; p.box(x,1.15,-.77,1.8,1.5,.08,'tpow',b=.02)
        dhandle(p,x-s*.8,4.2,-.82,.5,.1,.03,vert=True)
@prop(tex=256,floor=False,seed=54)
def SampleBottle(p): p.lathe([(.155,0),(.165,.03),(.165,.72),(.08,.90),(.075,1.0)],'sample',n=14,caps=False); p.lathe([(.09,.96),(.10,1.0),(.10,1.12),(.08,1.15),(0,1.15)],'slate',n=12,caps=False); p.lathe([(.167,.25),(.170,.26),(.170,.55),(.167,.56)],'paper',n=14,caps=False)
@prop(tex=512,floor=False,seed=55)
def JarTesterR(p):         # 3.4 x 2.48 x 1.4: six beakers, paddles on one gear bar, lit base
    p.box(0,.14,0,3.4,.28,1.3,'tgrey',b=.04); p.box(0,2.2,.1,3.4,.4,.8,'tgrey',b=.05); [p.box(s*1.62,1.2,.2,.14,1.9,.5,'tgrey',b=.02) for s in(-1,1)]; p.box(0,1.2,.45,3.1,1.7,.05,'tubew',b=0)
    for i in range(6): x=-1.25+.5*i; p.lathe([(.2,.29),(.21,.32),(.21,1.15),(.23,1.18),(.19,1.18),(.19,.95),(0,.95)],'sample' if i%2 else 'liq',x,0,-.12,n=12,caps=False); p.cyl(x,1.45,-.12,.02,1.15,'steelp','y',5); p.box(x,.62,-.12,.26,.14,.02,'steelp',b=0); lampL(p,x,2.2,-.3,'black',.07)
@prop(tex=1024,seed=56)
def ChlorinatorR(p):       # 4.6 x 8.7 x 2.1, wall: gas board with two glass tubes, dial, pipes to a floor stand. Centre x .3, back z 0
    p.box(.3,4.6,-.12,4.4,6.6,.20,'tcream',b=.04); [p.box(.3+s*1.9,.65,-.35,.24,1.3,.5,'dsteel',b=.02) for s in(-1,1)]; p.box(.3,1.3,-.5,4.4,.16,.9,'dsteel',b=.03)
    for x in(-.7,1.3): p.box(x,5.9,-.3,.9,3.2,.24,'tgrey',b=.04); p.cyl(x,5.9,-.52,.17,2.5,'glass','y',14); [p.box(x,y,-.52,.55,.3,.5,'brass',b=.04) for y in(4.55,7.25)]; p.cyl(x,5.6,-.52,.09,.16,'tmar','y',8); [p.box(x+.32,4.9+i*.22,-.43,.12 if i%5 else .2,.02,.02,'slate',b=0) for i in range(10)]; p.cyl(x,3.7,-.45,.32,.7,'tnavy','z',18,b=.04); hwheel(p,x,3.7,-.95,.42,'z')
    pipe(p,[(-.7,4.4,-.52),(-.7,4.0,-.45)],.09,'brass',8); pipe(p,[(1.3,4.4,-.52),(1.3,4.0,-.45)],.09,'brass',8); pipe(p,[(-.7,3.4,-.45),(-.7,2.4,-.45),(1.3,2.4,-.45),(1.3,3.4,-.45)],.09,'brass',8); pipe(p,[(.3,2.4,-.45),(.3,1.35,-.45)],.09,'brass',8)
    pipe(p,[(-.7,7.4,-.52),(-.7,8.2,-.52),(1.3,8.2,-.52),(1.3,7.4,-.52)],.09,'brass',8); pipe(p,[(.3,8.2,-.52),(.3,8.65,-.52)],.09,'brass',8); rmeter(p,.3,6.9,-.22,.32,'g1'); tag(p,.3,5.4,-.22,.7,.5); p.box(.3,1.9,-.62,1.4,1.0,.8,'tgrey',b=.05)
@prop(tex=512,floor=False,seed=57)
def ColorTester(p):        # bench turbidity / colour tester with two eyepieces, 1.6 x 1.2 x 1.1 (in place of the digital one)
    p.box(0,.36,.05,1.5,.68,1.0,'tgrey',b=.06); p.box(0,.86,.12,1.3,.4,.8,'black',b=.05); [p.cyl(x,.92,-.35,.13,.3,'black','z',14) for x in(-.25,.25)]; [p.cyl(x,.92,-.505,.09,.02,'glass','z',12) for x in(-.25,.25)]; p.cyl(.52,.36,-.5,.17,.10,'black','z',16); p.cyl(-.5,.36,-.5,.17,.10,'black','z',16); p.box(0,.36,-.46,.5,.3,.03,'dialw',b=0); [p.box(-.2+i*.1,.36,-.48,.012,.14 if i%2 else .22,.01,'slate',b=0) for i in range(5)]; [p.cyl(x,1.12,.2,.08,.1,'steelp','y',10) for x in(-.35,0,.35)]
# ---------------- yard goods, lifting, fan room
@prop(tex=1024,seed=61)
def SkipBin(p):            # 10.2 x 4.6 x 6.2 waste skip
    v=[(-4.0,.3),(4.0,.3),(5.05,4.3),(-5.05,4.3)]
    p._add([(x,y,z) for z in(-2.75,2.75) for x,y in v]+[(x*.97,y+(.12 if y<1 else .0),z*.955) for z in(-2.75,2.75) for x,y in v],[(0,1,2,3),(4,7,6,5),(0,3,7,4),(1,5,6,2),(0,4,5,1),(8,11,10,9),(12,13,14,15),(8,12,15,11),(9,10,14,13),(8,9,13,12),(3,2,10,11),(6,7,15,14),(2,6,14,10),(7,3,11,15)],'tmarS')
    for z in(-1,1): p.box(0,4.3,z*2.82,10.1,.3,.3,'tmarS',b=.03); [p.box(x,2.3,z*2.86,.24,3.9,.2,'tmarS',b=.02) for x in(-3.2,-1.1,1.1,3.2)]
    for s in(-1,1): p.box(s*5.03,4.3,0,.3,.3,5.9,'tmarS',b=.03); [p.cyl(s*3.9,2.9,z*3.0,.16,.36,'steelp','z',12) for z in(-1,1)]
    [p.box(0,.15,z,8.0,.3,.4,'dsteel',b=.02) for z in(-1.9,1.9)]
    g=p.rng; [p.box(g.uniform(-3.4,3.4),3.0+g.uniform(-.1,.35),g.uniform(-1.8,1.8),g.uniform(.8,2.2),g.uniform(.15,.7),g.uniform(.6,1.6),g.choice(('rust','owAx','card','conc','galv','owBx')),b=.02,ry=g.uniform(0,180),rx=g.uniform(-14,14),rz=g.uniform(-14,14)) for i in range(26)]; p.box(0,2.6,0,8.4,.5,5.1,'conc',b=.04)
fam('tmarS','5a4438','4b382e',.4,.5)
@prop(tex=2048,seed=62)
def GantryR(p):            # 21.2 x 18.8 x 6.8: travelling gantry on wheels with chain hoist
    p.box(0,17.6,0,21.0,1.5,.22,'tmust',b=0); [p.box(0,17.6+s*.82,0,21.0,.18,1.0,'tmust',b=.02) for s in(-1,1)]; [p.box(x,17.6,0,.1,1.5,.9,'tmust',b=0) for x in(-10.3,-7,-3.5,0,3.5,7,10.3)]
    for s in(-1,1):
        for z in(-1,1):
            p.push(0,0,0); a=V((s*9.6,16.7,z*.35)); b=V((s*9.6,1.35,z*2.9)); d=b-a; L=d.length; p.push(*((a+b)/2),rx=math.degrees(math.atan2(-z*2.55,15.35))*1); p.box(0,0,0,.5,L,.5,'tmust',b=.03); p.pop(); p.pop()
            p.box(s*9.6,.95,z*2.95,.9,.8,.9,'dsteel',b=.04); p.cyl(s*9.6,.55,z*2.95,.55,.34,'rubber','x',22,b=.05); p.cyl(s*9.6,.55,z*2.95,.2,.9,'steelp','x',10)
        p.box(s*9.6,1.5,0,.45,.45,5.4,'tmust',b=.03); p.box(s*9.6,7.6,0,.35,.35,4.05,'tmust',b=.02); p.tube([(s*9.6,16.0,-.2),(s*9.6,7.7,1.9)],.1,'dsteel',6); p.tube([(s*9.5,14.4,0),(s*7.6,16.8,0)],.16,'tmust',8)
    p.push(-3.2,0,0); [p.cyl(q,17.05,z,.24,.16,'dsteel','z',14) for q in(-.4,.4) for z in(-.24,.24)]; [p.box(0,16.4,z,1.3,1.5,.1,'dsteel',b=0) for z in(-.62,.62)]; p.box(0,15.4,0,1.5,.9,1.1,'tmar',b=.08); p.cyl(0,15.4,-.75,.55,.4,'tmar','z',20,b=.04); p.tube([(-.25,15.0,0),(-.25,8.2,0)],.05,'steelp',6); p.tube([(.25,15.0,0),(.25,8.2,0)],.05,'steelp',6); [p.tube([(q,15.3,-.8),(q,5.2,-.8)],.03,'steelp',5) for q in(-.45,.45)]; p.tube([(-.45,5.2,-.8),(0,4.9,-.8),(.45,5.2,-.8)],.03,'steelp',5); p.box(0,8.0,0,.8,.6,.4,'tmar',b=.05); p.tube([(0,7.8,0),(0,7.3,0),(.25,7.05,0),(.3,6.75,0),(0,6.5,0),(-.32,6.65,0),(-.36,6.95,0)],.09,'steelp',8); p.pop()
    [p.box(x,17.6,-.14,1.6,.5,.02,'tbone',b=0) for x in(4.8,)]
@prop(tex=1024,seed=63)
def EvaporatorR(p):        # 5.3 x 9.1 x 4.3: chlorine evaporator, wide drum with pipes, dials and a control box
    p.lathe([(1.95,0),(1.95,.2),(1.75,.25),(1.75,6.4),(1.9,6.42),(1.9,6.8),(1.6,7.0),(0,7.1)],'tcreamR',-.4,0,.1,n=36); [band(p,1.75,y,'tcreamR',-.4,.1,n=36,t=.05) for y in(2.2,4.4)]; [p.bolt(-.4+1.82*cs(i*30),6.8,.1+1.82*sn(i*30),'+y',.07) for i in range(12)]
    pipe(p,[(-.9,7.0,.1),(-.9,8.5,.1),(-.9,8.8,.0),(-.9,8.9,-.3),(-.9,8.9,-.9),(-.9,8.75,-1.2),(-.9,8.4,-1.3),(-.9,4.2,-2.0) if False else (-.9,7.4,-1.3)],.16,'brass',10); pipe(p,[(.2,7.0,.1),(.2,9.0,.1)],.2,'tgreyR',12); fl(p,.2,8.95,.1,.2,'y'); gv(p,.2,7.9,.1,.18,'y',(0,0,-1))
    p.box(1.95,3.6,-.5,1.0,3.2,1.2,'tnavy',b=.05); p.box(1.95,.9,-.5,.3,2.2,.3,'dsteel',b=.02); fpl(p,1.95,-.5,.8); meterL(p,1.95,4.5,-1.11,.6,'ma0'); [lampL(p,1.7+.3*i,3.8,-1.11,('lampr','lampg')[i%2]) for i in range(3)]; p.box(1.2,3.6,-.4,.8,.4,.4,'dsteel',b=.02)
    [rmeter(p,-.85+.9*i,5.5,-1.58,.3,'g1' if i else 'g2') for i in(0,1)]; tag(p,-.4,3.4,-1.65,.8,.5); pipe(p,[(-.4,1.0,-1.5),(-.4,1.0,-2.1)],.22,'tgreyR',12); fl(p,-.4,1.0,-2.12,.22,'z')
@prop(tex=1024,seed=64)
def ActValveR(p):          # 8.3 x 6.2 x 3.0: big butterfly valve in a pipe along x, geared motor on top, on two saddles
    pipe(p,[(-4.1,1.75,0),(4.1,1.75,0)],1.0,'tgreyR',32); [fl(p,x,1.75,0,.98,'x',nb=12) for x in(-4.0,-.62,.62,4.0)]; p.cyl(0,1.75,0,1.35,1.1,'tnavy','x',30,b=.05); [prism(p,[(-.9,0),(.9,0),(.8,.75),(.5,.9),(-.5,.9),(-.8,.75)],x-.25,x+.25,'conc') for x in(-2.5,2.5)]
    p.cyl(0,3.35,0,.4,1.0,'tnavy','y',18); p.box(0,4.3,0,1.6,1.2,1.4,'tnavy',b=.10); motor(p,1.7,4.3,0,.5,1.8,'x','tmar'); p.box(-1.1,4.3,0,.8,.9,1.0,'tcream',b=.05); hwheel(p,0,4.3,-1.25,.75,'z'); p.cyl(0,4.3,-.95,.12,.6,'steelp','z',10); p.cyl(0,5.1,0,.3,.5,'dsteel','y',14); p.cyl(0,5.5,0,.36,.3,'glass','y',14); p.cyl(0,5.7,0,.4,.12,'dsteel','y',14); tag(p,-2.0,2.0,-.98,.6,.4)
@prop(tex=1024,seed=65)
def CarboyRackR(p):        # 12.4 x 9.4 x 3.3: steel rack with two rows of carboys and a bund tray
    [p.box(x,4.7,z,.24,9.4,.24,'tnavy',b=.02) for x in(-6.05,0,6.05) for z in(-1.45,1.45)]; p.box(0,.32,0,12.0,.24,3.2,'tmust',b=0); [p.box(0,.5,z,12.0,.5,.10,'tmust',b=0) for z in(-1.58,1.58)]
    for y in(1.0,5.0): [p.box(0,y,z,12.1,.3,.16,'tnavy',b=.02) for z in(-1.45,1.45)]; [p.box(-5.6+i*.8,y+.17,0,.5,.06,3.0,'galv',b=0) for i in range(15)]
    p.box(0,9.2,-1.45,12.1,.24,.16,'tnavy',b=.02); p.box(0,9.2,1.45,12.1,.24,.16,'tnavy',b=.02); [p.tube([(s*6.05,1.2,-1.4),(s*6.05,8.9,1.4)],.05,'dsteel',5) for s in(-1,1)]; p.tube([(-6.0,5.4,1.52),(0,9.0,1.52)],.05,'dsteel',5); [p.tube([(0,5.4,1.52),(6.0,9.0,1.52)],.05,'dsteel',5)]
    g=p.rng
    for y in(1.2,5.2):
        for i in range(5):
            x=-4.9+i*2.45+(0 if abs(-4.9+i*2.45)>.4 else .0); 
            if (y,i)==(5.2,3): continue
            m=g.choice(('tubew','tubew','plyw')); x+=(.0 if i!=2 else (.55)); x-=(.25 if i in(3,4) else 0)*(-1 if i==4 else 1)*0; p.lathe([(.78,0),(.86,.08),(.86,1.75),(.6,2.3),(.26,2.45),(.26,2.65)],m,x,y,0,n=18,caps=False); p.lathe([(.3,2.6),(.3,2.85),(0,2.88)],'tmar',x,y,0,n=12,caps=False); [p.lathe([(.86,k),(.92,k+.05),(.86,k+.1)],m,x,y,0,n=18,caps=False) for k in(.5,1.2)]; p.box(x,y+1.0,-.87,.7,.5,.03,'paper',b=0)
@prop(tex=1024,seed=66)
def TonCylR(p):            # 9.6 x 4.8 x 6.8, centre x -.8: two ton containers on a cradle, tail pipes
    [p.box(-.9,.3,z,9.0,.6,.5,'dsteel',b=.03) for z in(-2.9,0,2.9)]; [p.box(x,.3,0,.4,.5,6.2,'dsteel',b=.02) for x in(-4.6,2.8)]
    for z in(-1.5,1.55):
        p.lathe([(1.05,-3.7),(1.32,-3.68),(1.36,-3.2),(1.36,3.2),(1.32,3.68),(1.05,3.7),(1.05,3.35),(0,3.25)],'tmust' if z>0 else 'tcreamR',-1.0,2.15,z,axis='x',n=36,caps=False); p.cyl(-4.35,2.15,z,1.06,.1,'tgreyR','x',30); [p.lathe([(1.35,x-.12),(1.45,x-.08),(1.45,x+.08),(1.35,x+.12)],'dsteel',-1.0,2.15,z,axis='x',n=36,caps=False) for x in(-2.2,2.2)]
        [p.box(x,.85,z+s*.8,.4,.6,.5,'dsteel',b=.03) for x in(-3.2,1.2) for s in(-1,1)]; [p.cyl(2.45,2.15+q*.5,z,.13,.4,'brass','x',10) for q in(-1,1)]; p.tube([(2.6,2.65,z),(3.2,2.8,z),(3.5,3.6,z),(3.5,4.3,z)],.07,'copper',7)
    pipe(p,[(3.5,4.35,-3.1),(3.5,4.35,3.1)],.16,'tmust',12); [p.box(3.5,2.2,z,.2,4.4,.2,'dsteel',b=0) for z in(-2.95,2.95)]; [fpl(p,3.5,z,.5) for z in(-2.95,2.95)]; rmeter(p,3.5,4.05,-3.1,.24,'g1') if False else None
@prop(tex=512,seed=67)
def BundTrayR(p):          # 6 x .55 x 4 spill tray with grating
    p.box(0,.04,0,6.0,.08,4.0,'tmust',b=0); [p.box(0,.28,z,6.0,.54,.08,'tmust',b=0) for z in(-1.96,1.96)]; [p.box(x,.28,0,.08,.54,3.84,'tmust',b=0) for x in(-2.96,2.96)]; [p.box(-2.8+i*.35,.44,0,.06,.12,3.84,'galv',b=0) for i in range(17)]; [p.box(0,.40,z,5.8,.08,.05,'galv',b=0) for z in(-1.2,0,1.2)]
@prop(tex=1024,seed=68)
def DosingSkidR(p):        # 6.1 x 3.65 x 3.0: tank, two plunger pumps, pipe bridge on a tray. Front -Z
    p.box(0,.18,0,6.1,.36,3.0,'dsteel',b=.04); p.box(0,.38,0,5.9,.04,2.8,'galv',b=0)
    p.lathe([(1.12,.4),(1.15,.5),(1.15,2.95),(1.0,3.2),(.5,3.32),(.5,3.5),(.55,3.5),(.55,3.65),(0,3.65)],'tubew',-1.8,0,.15,n=30,caps=False); [p.lathe([(1.14,y-.05),(1.2,y),(1.14,y+.05)],'tubew',-1.8,0,.15,n=30,caps=False) for y in(1.2,2.2)]
    for x in(.45,2.0): p.box(x,.65,.1,.9,.5,1.9,'tnavy',b=.05); motor(p,x,1.35,.55,.42,1.0,'y','tmar') if False else None; p.push(x,1.3,.55,ry=90); motor(p,0,0,0,.4,1.1,'x','tmar'); p.pop(); p.box(x,1.2,-.35,.7,.8,.6,'tnavy',b=.06); p.cyl(x,1.2,-.85,.34,.4,'tcream','z',18,b=.04); hwheel(p,x,1.2,-1.15,.28,'z'); pipe(p,[(x,1.6,-.35),(x,2.6,-.35)],.09,'tgreyR',10)
    pipe(p,[(-.7,2.6,-.35),(2.8,2.6,-.35)],.11,'tgreyR',10); [p.box(q,1.5,-.35,.12,2.2,.12,'dsteel',b=0) for q in(-.55,2.75)]; rmeter(p,1.2,2.95,-.42,.24,'g1'); pipe(p,[(1.2,2.6,-.35),(1.2,2.8,-.35)],.05,'brass',6); pipe(p,[(-.8,.75,.1),(.1,.75,.1)],.12,'tgreyR',10)
@prop(tex=1024,seed=69)
def DosingBoard(p):        # 4.4 x 6.6 x 2.6: two small dosing pumps under a pipe board with glass tubes
    p.box(0,.2,0,4.4,.4,2.5,'dsteel',b=.03); [p.box(s*2.05,3.4,.9,.2,6.2,.2,'tnavy',b=.02) for s in(-1,1)]; p.box(0,4.6,.78,4.2,3.6,.12,'tcream',b=.03)
    for x in(-1.1,1.1): p.box(x,.75,-.2,1.2,.7,1.4,'tnavy',b=.06); p.push(x,1.5,.1,ry=90); motor(p,0,0,0,.38,1.0,'x','tmar'); p.pop(); p.cyl(x,1.25,-.75,.34,.5,'tubew','z',16,b=.04); pipe(p,[(x,1.6,-.75),(x,2.5,-.75),(x,2.75,-.6),(x,2.85,-.2),(x,2.95,.4),(x,3.3,.55),(x,6.0,.55)],.09,'tgreyR',10); p.cyl(x,4.7,.5,.18,1.2,'glass','y',12); [p.cyl(x,y,.52,.22,.14,'brass','y',12) for y in(4.0,5.4)]; gvL(p,x,3.55,.52,.13)
    pipe(p,[(-1.1,6.0,.55),(1.1,6.0,.55)],.1,'tgreyR',10); rmeter(p,0,5.0,.70,.34,'g1'); [lampL(p,-.25+.5*i,4.1,.71,('lampg','lampr')[i],.10) for i in(0,1)]; tag(p,0,3.4,.71,.8,.4)
@prop(tex=1024,seed=71)
def FloorScaleR(p):        # 8.55 x 5.2 x 7.1, centre x .73: drum scale, plate in a frame, round dial on a column
    p.box(0,.18,0,7.0,.34,7.0,'dsteel',b=.04); p.box(0,.38,0,6.5,.08,6.5,'galv',b=0); [p.box(0,.36,z,7.1,.1,.2,'tmust',b=0) for z in(-3.45,3.45)]; [p.box(-3.05+i*.87,.43,0,.05,.03,6.4,'dsteel',b=0) for i in range(8)]
    p.box(4.3,.2,0,1.4,.4,1.8,'dsteel',b=.04); p.box(4.35,1.9,0,.7,3.2,.9,'tgrey',b=.05); p.push(4.35,4.15,0,ry=60); p.cyl(0,0,0,1.02,.5,'tgrey','z',32,b=.05); out(p,[(.92,.26),(.92,.29),(0,.29)],'dialw',0,0,0,30,False); [p.box(.78*sn(q*15),.78*cs(q*15),-.297,.02 if q%3 else .04,.12,.012,'slate',b=0,rz=-q*15) for q in range(-11,12)]; p.box(.12,.22,-.31,.03,.75,.012,'tmar',b=0,rz=-28); p.cyl(0,0,-.31,.07,.05,'slate','z',10); p.pop()
@prop(tex=512,seed=72)
def PalletTruck(p):        # 2.5 x 4.3 x 6.1 hand pallet truck, forks towards +z? fork tips at z +2.5, handle at -z
    for s in(-1,1): p.box(s*.78,.42,.75,.62,.2,4.4,'tmust',b=.03); p.box(s*.78,.38,2.85,.45,.12,.3,'tmust',b=.03); p.cyl(s*.78,.17,2.4,.17,.4,'rubber','x',14)
    p.box(0,.7,-1.6,2.2,.9,.5,'tmust',b=.05); p.box(0,.9,-1.95,.9,1.1,.5,'dsteel',b=.05); p.cyl(0,1.4,-1.95,.2,.9,'steelp','y',12); [p.cyl(s*.24,.33,-2.05,.33,.26,'rubber','x',18,b=.03) for s in(-1,1)]; p.cyl(0,.33,-2.05,.08,.9,'steelp','x',8)
    p.tube([(0,1.0,-2.15),(0,1.5,-2.35),(0,3.5,-3.1)],.09,'tmust',9); p.tube([(0,3.5,-3.1),(-.5,3.75,-3.2),(-.5,4.15,-3.35),(0,4.2,-3.37),(.5,4.15,-3.35),(.5,3.75,-3.2),(0,3.5,-3.1)],.07,'black',8)
@prop(tex=1024,seed=73)
def JibCraneR(p):          # pillar at 0,0, arm to x -7.3; 12 high
    p.cyl(0,.1,0,.95,.2,'dsteel','y',24,b=.02); [p.bolt(.75*cs(i*45),.2,.75*sn(i*45),'+y',.09) for i in range(8)]; p.lathe([(.5,.2),(.4,.5),(.4,11.4),(.46,11.42),(.46,11.9),(0,12.0)],'tmust',n=22,caps=False)
    p.box(-3.6,10.6,0,7.2,.7,.14,'tmust',b=0); [p.box(-3.6,10.6+s*.38,0,7.2,.12,.6,'tmust',b=0) for s in(-1,1)]; [p.lathe([(.4,y-.2),(.56,y-.2),(.56,y+.2),(.4,y+.2)],'dsteel',n=20,caps=False) for y in(10.6,8.4)]; p.tube([(-.4,8.4,0),(-3.2,10.2,0)],.12,'tmust',8); p.box(-7.22,10.6,0,.1,1.0,.7,'dsteel',b=0)
    p.push(-5.4,0,0); [p.box(0,9.9,z,.7,.9,.08,'dsteel',b=0) for z in(-.36,.36)]; p.box(0,9.2,0,.9,.7,.8,'tmar',b=.06); p.cyl(0,9.2,-.5,.34,.24,'tmar','z',16,b=.03); p.tube([(0,8.9,0),(0,4.9,0)],.045,'steelp',6); [p.tube([(q,9.1,-.5),(q,3.6,-.5)],.025,'steelp',5) for q in(-.28,.28)]; p.tube([(-.28,3.6,-.5),(0,3.4,-.5),(.28,3.6,-.5)],.025,'steelp',5); p.box(0,4.7,0,.4,.4,.26,'tmar',b=.04); p.tube([(0,4.5,0),(0,4.2,0),(.18,4.0,0),(.18,3.8,0),(0,3.66,0),(-.2,3.78,0),(-.24,3.98,0)],.06,'steelp',7); p.pop()
@prop(tex=512,seed=74)
def PartsWasherR(p):       # 3.2 x 6 x 2.3 solvent wash tub with lid up, drum under it
    p.box(0,3.0,0,3.2,1.0,2.0,'tmar',b=.05); p.box(0,3.53,0,2.9,.04,1.7,'dark',b=0); [p.box(0,3.56,z,3.2,.10,.12,'tmar',b=.02) for z in(-.94,.94)]; [p.box(x,3.56,0,.12,.10,1.8,'tmar',b=.02) for x in(-1.54,1.54)]; [p.box(i*1.45,1.25,j*.85,.16,2.5,.16,'dsteel',b=.02) for i in(-1,1) for j in(-1,1)]; p.push(0,3.6,1.0,rx=8); p.box(0,1.15,0,3.2,2.2,.08,'tmar',b=.02); p.pop(); p.cyl(0,1.15,0,.75,2.2,'tnavy','y',24,b=.04); [p.lathe([(.75,y-.05),(.8,y),(.75,y+.05)],'tnavy',n=24,caps=False) for y in(.8,1.5)]; p.tube([(-1.0,3.5,.6),(-1.0,4.6,.6),(-.8,4.9,.4),(-.5,4.8,0),(-.45,4.4,-.2)],.05,'steelp',7); p.box(0,.45,0,2.9,.08,1.7,'dsteel',b=0) if False else None; dhandle(p,0,3.0,-1.0,.8)
@prop(tex=1024,seed=75)
def FanSet(p):             # 10.5 x 8.7 x 5.6, centre x .35: centrifugal fan, volute r 3, belt drive
    [p.box(.3,.25,z,10.2,.5,.5,'dsteel',b=.03) for z in(-1.9,1.9)]; [p.box(x,.25,0,.5,.44,3.6,'dsteel',b=.02) for x in(-4.4,0,5.0)]
    p.push(-1.0,0,0); p.cyl(0,3.9,0,2.95,3.2,'tpowR','z',40,b=.03); p.box(-1.72,6.2,0,2.4,4.6,3.16,'tpowR',b=.02); p.box(-1.72,8.55,0,2.75,.24,3.5,'dsteel',b=.02); [p.lathe([(2.93,z-.06),(3.03,z-.06),(3.03,z+.06),(2.93,z+.06)],'tpowR',0,3.9,0,axis='z',n=40,caps=False) for z in(-1.5,1.5)]
    p.lathe([(1.5,-.05),(1.5,.3),(1.75,.55),(1.85,.55),(1.85,.6),(1.6,.6),(1.4,.3)],'tpowR',0,3.9,-1.6,n=30,caps=False) if False else out(p,[(1.45,0),(1.45,.3),(1.8,.62),(1.88,.62),(1.88,.68),(1.75,.68),(1.36,.3),(1.36,.05),(0,.05)],'tpowR',0,3.9,-1.6,30,False); out(p,[(.5,.1),(.5,.3),(0,.45)],'dsteel',0,3.9,-1.6,18,False); [p.box(.95*cs(i*30),3.9+.95*sn(i*30),-1.74,.8,.05,.12,'dsteel',b=0,rz=i*30+20) for i in range(12)]; p.pop()
    p.cyl(1.4,3.9,1.0 if False else 0,.16,3.2,'steelp','x',10) if False else None; p.box(2.6,1.7,1.0,.9,2.6,1.2,'dsteel',b=.04) if False else None
    p.box(-1.0,1.0,0,3.0,1.2,2.8,'dsteel',b=.04); motor(p,3.6,1.6,-.2,.85,2.2,'x','tmar'); p.box(3.6,.7,-.2,1.8,.5,1.8,'dsteel',b=.03)
    p.push(1.9,2.7,.0); p.box(0,0,1.95,3.6,3.0,.7,'tmust',b=.12) if False else None; p.pop(); p.box(1.95,2.6,-.2,.55,3.6,2.4,'tmust',b=.12); p.louvres(1.95,2.6,-1.4,.42,2.6,8,'tmust')
@prop(tex=1024,seed=76)
def DuctBoxA(p):           # silencer 7 x 9.7 x 4: long insulated box on legs, flanged ends
    [p.box(i*3.0,1.6,j*1.6,.24,3.2,.24,'dsteel',b=.02) for i in(-1,1) for j in(-1,1)]; [fpl(p,i*3.0,j*1.6,.6) for i in(-1,1) for j in(-1,1)]; p.box(0,3.3,0,6.6,.24,3.8,'dsteel',b=.02); p.box(0,6.55,0,6.4,6.2,3.8,'galvO',b=.05); [p.box(s*3.3,6.55,0,.24,6.35,4.02,'dsteel',b=.02) for s in(-1,1)]; [p.box(x,6.55,0,.10,6.3,3.94,'galvO',b=0) for x in(-1.6,0,1.6)]; [p.bolt(s*3.3-.0,3.7+i*.8,-2.01,'-z',.05) for s in(-1,1) for i in range(8)]; [p.box(-3.44 if s<0 else 3.44,6.55,-1.2+i*.8,.06,5.6,.3,'lag',b=0) for s in(-1,1) for i in range(4)]; tag(p,-.8,6.8,-1.98,.8,.5)
fam('galvO','868d8e','747b7c',.2,.26,.6)
@prop(tex=1024,seed=77)
def DuctBoxB(p):           # damper section 3.6 x 9.7 x 4.3: blades in a frame, linkage and motor at the front
    [p.box(i*1.4,1.6,j*1.6,.24,3.2,.24,'dsteel',b=.02) for i in(-1,1) for j in(-1,1)]; [fpl(p,i*1.4,j*1.6,.5) for i in(-1,1) for j in(-1,1)]; [p.box(0,y,0,3.3,.24,3.9,'dsteel',b=.02) for y in(3.35,9.6)]; [p.box(s*1.62,6.5,0,.24,6.2,4.0,'dsteel',b=.02) for s in(-1,1)]; [p.box(0,6.5,z,3.0,6.1,.1,'galvO',b=0) for z in(-1.86,1.86)]
    [p.box(s*1.70,3.95+i*.85,0,.06,.8,3.5,'galvO',b=0,rz=s*20) for s in(-1,1) for i in range(7)]; p.box(-.7,3.95,-2.05,.12,.1,.3,'dsteel',b=0) if False else None; [p.cyl(-.8,4.0+i*.85,-2.0,.09,.3,'steelp','z',8) for i in range(7)]; [p.box(-.65,4.0+i*.85,-2.12,.4,.1,.05,'steelp',b=0) for i in range(7)]; p.box(-.48,6.55,-2.17,.08,5.5,.04,'steelp',b=0); p.box(.75,4.6,-2.1,1.0,1.5,.5,'tcream',b=.05); p.tube([(.3,4.6,-2.2),(-.45,4.6,-2.2)],.04,'steelp',6)
@prop(tex=1024,seed=78)
def CoilUnit(p):           # 6.4 x 16 x 2.8: finned cooler, header pipes up to the ceiling. Floor 0, ceiling 16
    [p.box(s*2.6,1.4,0,.26,2.8,2.0,'dsteel',b=.02) for s in(-1,1)]; [fpl(p,s*2.6,0,.8) for s in(-1,1)]; [p.box(0,y,0,5.6,.24,2.3,'dsteel',b=.02) for y in(2.9,8.1)]; [p.box(s*2.7,5.5,0,.24,5.0,2.3,'dsteel',b=.02) for s in(-1,1)]; p.box(0,5.5,0,5.2,5.0,1.5,'dark',b=0); [p.box(-2.5+i*.125,5.5,0,.03,4.9,1.8,'galvO',b=0) for i in range(41)]
    for x,m in((-2.95,'tnavy'),(-2.45,'tmar')): z=-1.15 if x<-2.7 else -1.15; pipe(p,[(x,3.6,-1.15),(x,15.95,-1.15)],.2,m,14); [pipe(p,[(x,3.9+i*.9+(.4 if x>-2.7 else 0),-1.15),(x,3.9+i*.9+(.4 if x>-2.7 else 0),-.7)],.08,'copper',8) for i in range(4)]; [fl(p,x,y,-1.15,.2,'y') for y in(9.2,12.6)]; p.lathe([(.22,15.88),(.34,15.93),(.34,16.0)],'dsteel',x,0,-1.15,n=16,caps=False)
    gvL(p,-2.45,10.6,-1.15,.2); p.box(0,2.5,-.2,5.6,.3,2.4,'galvO',b=.02); pipe(p,[(1.8,2.4,-.6),(1.8,.0,-.6)],.12,'tgreyR',10)
@prop(tex=1024,seed=79)
def FilterFrame(p):        # 5 x 5.4 x 3.2: bag filter frame, 6 pockets, dial
    [p.box(i*2.2,.5,j*1.3,.24,1.0,.24,'dsteel',b=.02) for i in(-1,1) for j in(-1,1)]; [fpl(p,i*2.2,j*1.3,.5) for i in(-1,1) for j in(-1,1)]; [p.box(0,y,0,5.0,.2,3.0,'tpowR',b=.02) for y in(1.05,5.3)]; [p.box(s*2.42,3.18,0,.16,4.1,3.0,'tpowR',b=.02) for s in(-1,1)]; p.box(0,3.18,1.3,4.7,4.1,.1,'tpowR',b=0)
    for i in range(3):
        for j in range(2): x=-1.55+1.55*i; y=2.12+2.08*j; p.box(x,y,-1.0,1.42,1.95,.12,'dsteel',b=0); p.box(x,y,-1.08,1.22,1.75,.12,'cloth',b=.04); [p.box(x-.45+k*.3,y,-1.16,.05,1.7,.06,'cloth',b=0) for k in range(4)]
    rmeter(p,1.6,5.0 if False else 4.9,-1.3,.01,'g1') if False else None; p.box(2.0,3.2,-1.42,.5,.7,.16,'tcream',b=.03); p.cyl(2.0,3.3,-1.51,.15,.03,'dialw','z',14)
@prop(tex=2048,seed=80)
def AirHandlerBig(p):      # 18.4 x 13 x 7.4: four bolted sections on a frame, access doors, louvred end, duct up at x 6
    p.box(0,.25,0,18.2,.5,7.0,'dsteel',b=.04)
    for i in range(4):
        x=-6.75+4.5*i; p.box(x,4.75,0,4.4,8.5,6.9,'tgreyR',b=.06); [p.box(x+s*2.22,4.75,0,.12,8.6,7.05,'dsteel',b=0) for s in(-1,1)]
        if i<3: p.box(x,4.6,-3.5,3.2,6.6,.14,'tgreyR',b=.04); [p.hinge(x+1.5,y,-3.58,.4) for y in(2.2,7.0)]; [p.box(x-1.35,y,-3.62,.14,.5,.14,'black',b=.02) for y in(2.6,6.6)]; out(p,[(.5,0),(.5,.12),(.42,.16),(.4,.08),(0,.08)],'dsteel',x,6.4,-3.56,20,False); p.cyl(x,6.4,-3.65,.38,.04,'glass','z',18); tag(p,x,4.4,-3.57,.9,.5)
        else: p.louvres(x,4.7,-3.45,3.6,7.0,14,'tgreyR',d=.12)
    p.box(5.8,10.2,0,4.0,2.4,4.0,'galvO',b=.03); p.box(5.8,9.15,0,4.4,.24,4.4,'dsteel',b=.02); p.box(5.8,11.5,0,4.3,.2,4.3,'dsteel',b=.02); p.box(5.8,12.3,0,4.0,1.4,4.0,'galvO',b=.03)
    pipe(p,[(-9.0,3.0,-1.8),(-9.4 if False else -8.9,3.0,-1.8)],.3,'tnavy') if False else None; p.box(-6.75,9.4,0,2.2,.8,1.6,'dsteel',b=.04); motor(p,-6.75,10.3,0,.6,1.8,'x','tmar')
@prop(tex=512,floor=False,seed=81)
def PipeRackR(p):          # 15.5 x 19 x 1.5: portal frame, floor y 0, beams at 9.5 and 18.6 carry the runs
    for s in(-1,1): p.box(s*7.2,9.4,0,.16,18.8,.9,'tnavyS',b=0); [p.box(s*7.2+q*.38,9.4,0,.12,18.8,1.1,'tnavyS',b=0) for q in(-1,1)]; p.box(s*7.2,.1,0,1.5,.2,1.5,'dsteel',b=.02); [p.bolt(s*7.2+i*.55,.2,j*.55,'+y',.09) for i in(-1,1) for j in(-1,1)]; [p.tube([(s*6.9,y-2.0,0),(s*4.9,y-.3,0)],.13,'tnavyS',7) for y in(18.4,)]
    y=18.5; p.box(0,y,0,14.6,.7,.14,'tnavyS',b=0); [p.box(0,y+q*.41,0,15.5 if q>0 else 14.6,.14,.9,'tnavyS',b=0) for q in(-1,1)]
fam('tnavyS','3b4349','30373c',.4,.4)
@prop(tex=1024,seed=82)
def ValveTreeR(p):         # 5 x 16.9 x 4.9, centre x .56: header with two risers and four wheels
    pipe(p,[(-1.4,0,0),(-1.4,16.8,0)],.55,'tgreyR',22); pipe(p,[(2.2,0,0),(2.2,16.8,0)],.42,'tnavy',20); collar(p,-1.4,0,.55); collar(p,2.2,0,.42); [fl(p,-1.4,y,0,.55,'y') for y in(3.4,9.4,16.75)]; [fl(p,2.2,y,0,.42,'y') for y in(3.0,9.6,16.75)]
    for y in(5.6,12.4): pipe(p,[(-1.4,y,0),(2.2,y,0)],.34,'tgreyR',16); gv(p,.5,y,0,.32,'x',(0,0,-1)); 
    gv(p,-1.4,7.4,0,.52,'y'); gv(p,2.2,7.8,0,.4,'y',(0,0,-1),'tnavy','tmar'); rmeter(p,-1.4,10.6,-.54,.28,'g1'); [p.box(x,1.4,1.0,.3,2.8,.3,'dsteel',b=.02) for x in()]
# ---------------- small fittings
@prop(tex=256,seed=83)
def BollardR(p): p.cyl(0,.05,0,.6,.1,'dsteel','y',18); [p.bolt(.46*cs(45+i*90),.1,.46*sn(45+i*90),'+y',.05) for i in range(4)]; p.lathe([(.4,.08),(.4,3.6),(.3,3.85),(0,3.95)],'tmust',n=22,caps=False); [p.lathe([(.395,y),(.41,y+.02),(.41,y+.38),(.395,y+.4)],'black',n=22,caps=False) for y in(2.0,2.9)]
@prop(tex=512,floor=False,seed=84)
def TrenchGrateR(p):       # 8 x .09 x 2.4 floor grate, lies on the floor
    p.box(0,.005,0,7.9,.01,2.3,'dark',b=0); [p.box(0,.05,z,8.0,.10,.14,'dsteel',b=0) for z in(-1.13,1.13)]; [p.box(x,.05,0,.12,.10,2.14,'dsteel',b=0) for x in(-3.94,0,3.94)]; [p.box(-3.72+i*.24,.045,0,.09,.08,2.12,'galv',b=0) for i in range(32) if abs(-3.72+i*.24)>.12]; [p.box(0,.03,z,7.7,.05,.06,'galv',b=0) for z in(-.5,.5)]
@prop(tex=256,floor=False,seed=85)
def RedLampR(p):           # 1 x .7 x .38 wall lamp back plate and guard; the live red lens stays inside
    p.box(0,.35,-.05,1.0,.7,.10,'dsteel',b=.02); [p.box(x,.35,-.40,.035,.66,.035,'dsteel',b=0) for x in(-.3,0,.3)]; [p.box(0,y,-.40,.76,.035,.035,'dsteel',b=0) for y in(.08,.62)]; [p.box(x,y,-.22,.035,.035,.36,'dsteel',b=0) for x in(-.36,.36) for y in(.08,.62)]; [p.bolt(x,.35,-.10,'-z',.035) for x in(-.44,.44)]
@prop(tex=256,floor=False,seed=86)
def WallLampBase(p):       # .9 round bulkhead: base ring and guard round the live lens at 0,.45,-.35
    out(p,[(.45,0),(.45,.12),(.42,.16),(.36,.16),(.34,.10),(0,.10)],'dsteel',0,.45,0,22,False); [p.tube([(.38*cs(a),.45+.38*sn(a),-.14),(.33*cs(a),.45+.33*sn(a),-.46),(0,.45,-.50)],.022,'dsteel',5) for a in(0,90,180,270)]; p.ring(0,.45,-.30,.37,.022,'dsteel','z',20,5); p.cyl(0,.93,-.09,.08,.14,'dsteel','y',10)
@prop(tex=512,floor=False,seed=87)
def SignFrameL(p):         # 10.2 x 8.1 hanging sign: two rods from y 0 and a steel tray round the board (board 10 x 2 at y -7.1). Boards and words stay live
    [p.cyl(s*3.6,-2.7,0,.06,5.4,'dsteel','y',8) for s in(-1,1)]; [p.box(s*3.6,-.05,0,.44,.1,.44,'dsteel',b=0) for s in(-1,1)]; [p.box(0,y,0,10.2,.14,.40,'dsteel',b=.02) for y in(-5.43,-7.97)]; [p.box(s*5.04,-6.7,0,.12,2.4,.40,'dsteel',b=0) for s in(-1,1)]; p.box(0,-6.7,0,9.96,2.40,.34,'tbone',b=0); [p.box(s*3.6,-5.30,0,.34,.2,.3,'galv',b=.02) for s in(-1,1)]
@prop(tex=512,floor=False,seed=91)
def SignBoxS(p):           # 5.2 x 1.6 wall sign tray, board face at z -.51; back z 0; the live words float .06 in front
    p.box(0,0,-.23,5.0,1.4,.46,'dsteel',b=.02); p.box(0,0,-.48,4.9,1.3,.06,'tbone',b=0); [p.box(0,s*.73,-.26,5.2,.14,.52,'dsteel',b=.02) for s in(-1,1)]; [p.box(s*2.53,0,-.26,.14,1.32,.52,'dsteel',b=0) for s in(-1,1)]
@prop(tex=1024,seed=88)
def BatteryLow(p):         # 6.6 x 4 x 1.9: two-step rack of glass cells
    for y,z in((.95,.35),(2.35,.45)): [p.box(0,y,z+q*.42,6.4,.14,.12,'tnavy',b=0) for q in(-1,1)]
    [p.box(x,1.25,z,.16,2.5,.16,'tnavy',b=0) for x in(-3.1,0,3.1) for z in(-.12,.88)]; [p.box(x,.05,.38,.3,.1,1.4,'dsteel',b=0) for x in(-3.1,0,3.1)]
    for y,z in((1.03,.35),(2.43,.45)):
        for i in range(10): x=-2.9+.644*i; p.box(x,y+.52,z,.52,1.02,.72,'smoke',b=.03); p.box(x,y+.32,z,.47,.6,.735,'liq',b=0) if False else None; p.box(x,y+1.08,z,.54,.10,.74,'black',b=.02); [p.cyl(x+q*.13,y+1.18,z,.05,.14,'lampr' if q>0 else 'steelp','y',7) for q in(-1,1)]; p.box(x+.32,y+1.24,z,.4,.03,.07,'copper',b=0) if i<9 else None
@prop(tex=512,floor=False,seed=89)
def Tray10(p):             # 10 x .45 x 1.48 cable tray along x, hangs from y 0
    [p.box(0,-.22,s*.71,10.0,.42,.05,'galv',b=0) for s in(-1,1)]; [p.box(0,q,s*.66,10.0,.04,.14,'galv',b=0) for s in(-1,1) for q in(-.02,-.42)]; [p.box(-4.75+i*.5,-.40,0,.12,.05,1.4,'galv',b=0) for i in range(20)]
    for k,(z,r,m) in enumerate(((-.45,.11,'cable'),(-.20,.13,'cable'),(.06,.09,'tgrey'),(.24,.10,'cable'),(.46,.11,'tnavy'))): p.tube([(-5,-.375+r,z),(-2.5,-.375+r,z+.04*(k%2)),(0,-.375+r,z-.03),(2.6,-.375+r,z+.03*(k%3)),(5,-.375+r,z)],r,m,8,caps=False)
@prop(tex=512,floor=False,seed=90)
def KeyBoardR(p):          # 1.4 x 1.2 x .34 key board with eight hooks and a few keys
    p.box(0,.6,-.05,1.4,1.2,.10,'dwoodx',b=.02); g=p.rng
    for i in range(4):
        for j in(0,1): x=-.48+.32*i; y=.9-.5*j; p.tube([(x,y,-.09),(x,y,-.17),(x,y+.05,-.21)],.018,'brass',5); 
        if i%2==0 or i==3: p.box(x,.9-.18,-.17,.09,.2,.02,'steelp',b=0,rz=g.uniform(-9,9)); p.box(x,.62,-.17,.13,.09,.02,('tmar','tmust','tnavy','tbone')[i],b=0)
