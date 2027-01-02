# R104: the reservoir pieces (arcade, grating, stains, roots, drips, hatches, boat) and the new jobs (samples, cracks). Same axes as kit.py
import random
import kit
from geo import *
R={}
def item(f): R[f.__name__]=f; return f
def nz(a,s,k=3): return sum(sin(a*(i*2+1)+s*(i+1.7))/(i+1) for i in range(k))
def arc(r,cy,n=20): return [(-r*cos(pi*i/n),cy+r*sin(pi*i/n)) for i in range(n+1)]
@item
def Arcade():
    # one bay of blind arches, 24 wide: stands in front of a wall (back at z=0). Opening 17 wide, springs at 19, crown 27.5
    I=Item('Arcade'); D=3.4; A=arc(8.5,19)
    # the wall over and beside the opening, as strips, so no face is one huge n-gon
    V=[];F=[]
    top=35.7
    for z in (D,):
        pts=[(-12,0),(-8.5,0)]
    def quad(k,a,b,c,d): I._add(k,[a,b,c,d],[(0,1,2,3)])
    for s in (-1,1): I.box('Conc',min(s*8.5,s*12),max(s*8.5,s*12),0,19,0,D,.0)
    for i in range(len(A)-1):
        (x0,y0),(x1,y1)=A[i],A[i+1]
        quad('Conc',(x0,y0,D),(x1,y1,D),(x1,top,D),(x0,top,D)); quad('Conc',(x0,y0,0),(x1,y1,0),(x1,y1,D),(x0,y0,D))
    for s in (-1,1): quad('Conc',(s*8.5,19,D),(s*12,19,D),(s*12,top,D),(s*8.5,top,D))
    # ring of the arch, imposts, plinths, a string course
    ring=[(x*1.0,y,D) for x,y in A]; I.sweep('Trim',[(-.0,-.1),(1.1,-.1),(1.1,.28),(.95,.36),(0,.36)],[(x,y) for x,y in A],caps=True,M=T(0,0,D))
    for s in (-1,1):
        I.box('Trim',min(s*8.1,s*12),max(s*8.1,s*12),18.5,19.4,0,D+.4,.0); I.box('Trim',min(s*8.15,s*12),max(s*8.15,s*12),0,1.7,0,D+.35,.0)
    I.box('Trim',-12,12,30.2,30.9,D,D+.45,.08)
    # stained up to where the water stood
    for s in (-1,1):
        n=14
        for i in range(n):
            x0=s*8.5+(s*3.5)*i/n; x1=s*8.5+(s*3.5)*(i+1)/n; h=lambda x:13.5+.22*sin(x*2.1+1)+.13*sin(x*5.3)+.1*cos(x*pi/6)
            quad('Tide',(x0,1.72,D+.03),(x1,1.72,D+.03),(x1,h(x1),D+.03),(x0,h(x0),D+.03))
    return I
@item
def ColumnTide():
    I=Item('ColumnTide'); n=28; V=[]; lv=[1.32,6,10.5]
    for y in lv: V+=[(1.535*sin(2*pi*i/n),y,1.535*cos(2*pi*i/n)) for i in range(n)]
    V+=[(1.53*sin(2*pi*i/n),13.5+.22*sin(4*pi*i/n)+.16*sin(10*pi*i/n+1)+.1*sin(22*pi*i/n),1.53*cos(2*pi*i/n)) for i in range(n)]
    I._add('Tide',V,[(j*n+i,j*n+(i+1)%n,(j+1)*n+(i+1)%n,(j+1)*n+i) for j in range(3) for i in range(n)])
    V=[]
    for y,r,s in ((0,1.555,0),(1,1.56,3)):
        V+=[(r*sin(2*pi*i/n),(1.33 if y==0 else 3.3+.5*sin(4*pi*i/n+1)+.3*sin(10*pi*i/n)+.15*sin(18*pi*i/n)),r*cos(2*pi*i/n)) for i in range(n)]
    I._add('Moss',V,[(i,(i+1)%n,n+(i+1)%n,n+i) for i in range(n)]); return I
@item
def Grate():
    # see-through deck, 8 along x, 10 along z (z -5..5), top at 0
    I=Item('Grate')
    for i in range(21): x=-3.92+i*7.84/20; I.box('Steel',x-.035,x+.035,-.34,0,-5,5,0)
    for i in range(14): z=-4.7+i*9.4/13; I.box('Steel',-4,4,-.12,-.05,z-.03,z+.03,0)
    for z in (-4.95,4.95): I.box('Dark',-4,4,-.45,.01,z-.05,z+.05,0)
    for x in (-3.97,3.97): I.box('Dark',x-.03,x+.03,-.45,.01,-5,5,0)
    return I
@item
def Hatch():
    # ceiling access shaft: opening 5x5, top at 9. y=0 is the ceiling's underside
    I=Item('Hatch')
    for a in (0,180): I.box('Conc',-3.1,3.1,-.6,9,2.5,3.1,.0,M=RY(a))
    for a in (90,270): I.box('Conc',-2.5,2.5,-.6,9,2.5,3.1,.0,M=RY(a))
    I.box('Rust',-2.6,1.7,8.6,8.8,-2.6,2.6,.04); I.box('Glow',1.75,2.45,8.72,8.78,-2.45,2.45,0)
    for x in (-.8,.8): I.tube('Rust',[(x,8.4,-2.2),(x,-9,-2.2)],.09,8)
    for i in range(16): I.tube('Rust',[(-.8,8-i*1.05,-2.2),(.8,8-i*1.05,-2.2)],.06,6,cap=False)
    return I
@item
def Roots():
    I=Item('Roots'); r=random.Random(5)
    def grow(p,d,L,t,depth):
        P=[p]; n=6
        for i in range(n):
            d=(d[0]*.8+r.uniform(-.25,.25),-1,d[2]*.8+r.uniform(-.25,.25)); q=P[-1]; P.append((q[0]+d[0]*L/n*.6,q[1]-L/n,q[2]+d[2]*L/n*.6))
            if depth>0 and r.random()<.45: grow(P[-1],(r.uniform(-1.4,1.4),-1,r.uniform(-1.4,1.4)),L*.5,t*.55,depth-1)
        m=len(P); 
        for i in range(m-1): I.tube('Root',[P[i],P[i+1]],[t*(1-i/m)+.012,t*(1-(i+1)/m)+.012] if False else max(t*(1-i/m),.015),5,cap=False)
    for _ in range(9): grow((r.uniform(-1.6,1.6),.1,r.uniform(-.7,.7)),(r.uniform(-.6,.6),-1,r.uniform(-.6,.6)),r.uniform(3,8.5),r.uniform(.05,.12),2)
    return I
@item
def Drips():
    I=Item('Drips'); r=random.Random(9)
    for _ in range(17):
        x,z,L=r.gauss(0,1.5),r.gauss(0,.9),r.uniform(.4,2.6); w=.07+L*.055
        I.lathe('Lime',[(0,-L),(w*.25,-L*.86),(w*.5,-L*.5),(w*.8,-L*.2),(w*1.7,0),(0,.02)],8,c=(x,0,z))
    I.lathe('Lime',[(2.4,.0),(1.5,-.07),(.6,-.1),(0,-.11)],18); return I
@item
def Boat():
    # the inspector's punt, left where the water left it
    I=Item('Boat'); L,W,H=6.2,2.2,1.7; n=14
    def sec(u,k): # half section
        w=W*max(1-abs(u)**2.6,.012)**.62; r=.28*u*u
        return [(-w*k,H+r),(-w*.93*k,.75+r*.6),(-w*.66*k,.12+r*.3),(0,r*.3),(w*.66*k,.12+r*.3),(w*.93*k,.75+r*.6),(w*k,H+r)]
    for k,o,b in ((1,0,'Boat'),(.94,.09,'BoatIn')):
        V=[(x,y+o,(-.97+1.94*i/n)*L) for i in range(n+1) for x,y in sec(-.97+1.94*i/n,k)]
        I._add(b,V,[(i*7+j,i*7+j+1,(i+1)*7+j+1,(i+1)*7+j) for i in range(n) for j in range(6)])
    for s in (0,6): I.tube('Boat',[(sec(-.97+1.94*i/n,.97)[s][0],sec(-.97+1.94*i/n,1)[s][1]+.03,(-.97+1.94*i/n)*L) for i in range(n+1)],.1,6)
    for q in (0,n): u=-.97+1.94*q/n; I._add('Boat',[(x,y,u*L) for x,y in sec(u,1)],[tuple(range(7))])
    for z in (-3,.2,3.2): I.box('BoatIn',-1.85,1.85,1.15,1.28,z-.42,z+.42,.02)
    I.tube('Wood',[(-1.2,1.45,-4),(1.5,1.75,4.6)],.07,8); I.box('Wood',1.3,1.95,1.7,1.78,4.5,6.1,.03,M=None)
    I.tube('Rope',[(0,1.9,5.6),(.4,1.2,6.4),(1.2,.15,7.2),(2.6,.06,7.6),(3.5,.06,6.8),(2.7,.06,6.1),(2.1,.06,6.9)],.06,6); return I
@item
def Rubble():
    I=Item('Rubble'); r=random.Random(3)
    for _ in range(16):
        s=r.uniform(.25,1.1); M=T(r.gauss(0,1.7),s*.3,r.gauss(0,1.3))@RY(r.uniform(0,360))@RX(r.uniform(-25,25))@RZ(r.uniform(-25,25)); I.box('Conc',-s,s,-s*.45,s*.45,-s*.7,s*.7,.09,M=M)
    for _ in range(5): x,z=r.gauss(0,1.2),r.gauss(0,1); I.tube('Rust',[(x,.2,z),(x+r.uniform(-.4,.4),1.4,z+.2),(x+r.uniform(-1,1),2.3,z+.7)],.05,6)
    return I
@item
def Silt():
    I=Item('Silt'); 
    def f(u,v):
        a=2*pi*u; q=v; w=1+.22*nz(a,1.1); return (4.2*w*q*cos(a),.42*(1-q*q)**1.4*(1+.2*q*sin(5*a+q*4)),2.7*w*q*sin(a))
    I.grid('Silt',f,26,7); return I
@item
def SamplePost():
    # stands at a pool's edge: a pole, a rack with three bottles, a reel with a line down into the water (front = +z = the water)
    I=Item('SamplePost'); I.lathe('Dark',[(0,0),(.55,0),(.55,.12),(.12,.2),(.12,3.6),(0,3.6)],14); I.box('Yellow',-1,1,3.1,3.25,-.35,.35,.03); I.box('Yellow',-1,1,3.6,3.68,-.32,.32,.02)
    for x in (-1,1): I.box('Yellow',x-.04,x+.04,3.1,3.9,-.35,.35,.02)
    I.lathe('Red',[(.5,-.06),(.56,-.06),(.56,.06),(.5,.06)],20,M=T(0,2.3,.32)@RX(90)); I.lathe('Steel',[(0,-.16),(.3,-.16),(.3,.16),(0,.16)],16,M=T(0,2.3,.3)@RX(90)); I.tube('Steel',[(.0,2.3,.45),(.38,2.55,.55),(.38,2.55,.85)],.05,6)
    I.tube('Rope',[(.3,2.3,.3),(.3,1.4,1.4),(.3,-.6,2.3)],.025,5); return I
@item
def Bottles():
    I=Item('Bottles')
    for x in (-.6,0,.6): I.lathe('Glass',[(0,0),(.17,0),(.17,.5),(.07,.64),(.07,.74),(0,.74)],12,c=(x,3.26,0)); I.lathe('Dark',[(0,.72),(.09,.72),(.09,.86),(0,.86)],10,c=(x,3.26,0))
    return I
@item
def Tester():
    # a steel lab bench unit: cabinet, a rack that takes three bottles, a lamp behind each, a dial and a paper roll
    I=Item('Tester'); I.box('Grey',-2.6,2.6,0,3.2,-1.1,1.1,.06,2)
    for x in (-1.3,1.3): I.box('Cream',x-1.2,x+1.2,.35,2.95,1.08,1.15,.03); I.box('Steel',x-(.95 if x>0 else -.8),x-(.8 if x>0 else -.95),1.4,2,1.15,1.28,.02)
    I.box('Steel',-2.7,2.7,3.2,3.36,-1.2,1.25,.03); I.box('Cream',-2.4,2.4,3.36,6.6,-1.05,-.35,.08,2)
    I.box('Dark',-2.1,.75,3.7,5.2,-.4,.35,.05)
    for x in (-1.6,-.68,.24): I.box('Steel',x-.32,x+.32,5.2,5.26,-.35,.3,.01); I.box('Steel',x-.36,x-.3,3.75,5.2,.3,.4,.0); I.box('Steel',x+.3,x+.36,3.75,5.2,.3,.4,.0)
    I.lathe('Brass',[(0,0),(.55,0),(.55,.14),(.47,.14),(.47,.05),(0,.05)],24,M=T(1.55,5.6,-.35)@RX(90)); I.box('Dark',1.52,1.58,5.55,5.98,-.29,-.26,0)
    I.lathe('Cream',[(0,-.6),(.26,-.6),(.26,.6),(0,.6)],16,M=T(1.55,4.35,-.2)@RZ(90)); I.box('Cream',1.05,2.05,3.4,4.3,.0,.03,0)
    I.tube('Steel',[(2.1,6.6,-.7),(2.1,13.6,-.7)],.12,8); return I
@item
def Crack():
    # a split in a column (r 1.5), front = +z. Dark and thin
    I=Item('Crack'); r=random.Random(12)
    def run(a,y,da,dy,n,w):
        P=[]
        for i in range(n+1): P.append((a,y,w*(1-abs(2*i/n-1)**2)+.01)); a+=da+r.uniform(-.09,.09); y+=dy+r.uniform(-.12,.12)
        V=[]; 
        for a_,y_,w_ in P: V+=[(1.56*sin(a_-w_),y_,1.56*cos(a_-w_)),(1.56*sin(a_+w_),y_+.05,1.56*cos(a_+w_))]
        I._add('Void',V,[(2*i,2*i+1,2*i+3,2*i+2) for i in range(n)]); return P
    P=run(-.35,1.6,.06,.42,11,.085); run(P[5][0],P[5][1],.1,.18,6,.045); run(P[7][0],P[7][1],-.1,.2,6,.04); run(P[3][0],P[3][1],-.11,-.06,5,.035); return I
@item
def Clamp():
    I=Item('Clamp')
    for y in (3.1,4.9): I.lathe('Steel',[(1.57,y-.42),(1.72,y-.42),(1.72,y+.42),(1.57,y+.42)],28); 
    I.lathe('Rubber',[(1.56,2.75),(1.63,2.75),(1.63,5.25),(1.56,5.25)],28)
    for y in (3.1,4.9):
        I.box('Steel',-.5,.5,y-.42,y+.42,1.6,2.05,.04)
        for x in (-.28,.28): I.lathe('Dark',[(0,0),(.13,0),(.13,.2),(0,.2)],6,M=T(x,y,2.05)@RX(90))
    return I
@item
def Chain():
    I=Item('Chain')
    for i in range(18):
        M=T(0,-.28-i*.42,0)@RY(90*(i%2)); I.tube('Rust',[(.13*sin(a),.26*cos(a),0) for a in [2*pi*j/10 for j in range(11)]],.035,5,M=M,cap=False)
    I.tube('Rust',[(0,-7.7,0),(0,-8.1,0),(.3,-8.6,0),(.05,-9,0),(-.3,-8.7,0)],.09,8); return I
