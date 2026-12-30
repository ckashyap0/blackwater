# Floor 2 architecture (R106): brick reservoir, mushroom piers, pool rims, roof fall. Roblox axes, y 0 = tank floor, H = 35.7 to the roof.
# Colour comes from a MaterialVariant in the game; the DIRT (tide lines, runs, corners) is painted on the vertices by dirt().
import sys; sys.path.insert(0,'.')
from geo import *
from mathutils import noise as mn
import random
H=35.7; SP=17.0; TOPW=27.0; RISE=8.3
R={}
def item(f): R[f.__name__]=f; return f
def ell(half,sp,rise,x): q=max(0,1-(x/half)**2); return sp+rise*math.sqrt(q)
def archwall(i,w0,w1,half,sp,rise,top,z0,z1,y0,k='Brick',ring='Ring',c=0,ny=6,back=True,jamb=True,caps=(True,True)):
    """wall from w0 to w1 with an arched opening of half-width `half` about x=c; solid beside it from y0 up"""
    n=22; xs=[c+half*sin(-pi/2+pi*j/n) for j in range(n+1)]
    def face(z,flip):
        V=[];F=[]
        for x in xs:
            b=ell(half,sp,rise,x-c)
            for r in range(ny+1): V.append((x,b+(top-b)*r/ny,z))
        m=ny+1
        for a in range(n):
            for r in range(ny): F.append((a*m+r,(a+1)*m+r,(a+1)*m+r+1,a*m+r+1)[::-1 if flip else 1])
        i._add(k,V,F)
        for a,b in((w0,c-half),(c+half,w1)):
            if b-a>.02:
                yy=sorted(set([y0+(top-y0)*q/max(1,round((top-y0)/1.7)) for q in range(max(1,round((top-y0)/1.7))+1)]+[sp])); nx=max(1,round((b-a)/1.6))
                V=[(a+(b-a)*u/nx,y,z) for y in yy for u in range(nx+1)]; F=[]
                for r in range(len(yy)-1):
                    for u in range(nx): F.append((r*(nx+1)+u,r*(nx+1)+u+1,(r+1)*(nx+1)+u+1,(r+1)*(nx+1)+u)[::-1 if flip else 1])
                i._add(k,V,F)
    face(z1,False)
    if back: face(z0,True)
    nz=max(1,round((z1-z0)/1.2)); V=[(x,ell(half,sp,rise,x-c),z0+(z1-z0)*q/nz) for x in xs for q in range(nz+1)]; F=[]
    for a in range(n):
        for q in range(nz): F.append((a*(nz+1)+q,(a+1)*(nz+1)+q,(a+1)*(nz+1)+q+1,a*(nz+1)+q+1)[::-1])
    i._add(k,V,F)
    if jamb and sp-y0>.05:
        ns=max(1,round((sp-y0)/1.7))
        for s in(-1,1):
            V=[(c+s*half,y0+(sp-y0)*r/ns,z0+(z1-z0)*q/nz) for r in range(ns+1) for q in range(nz+1)]
            i._add(k,V,[(r*(nz+1)+q,r*(nz+1)+q+1,(r+1)*(nz+1)+q+1,(r+1)*(nz+1)+q)[::1 if s<0 else -1] for r in range(ns) for q in range(nz)])
    if ring:   # two courses of voussoirs, a finger proud
        for z,s in((z1,1),(z0,-1)) if back else((z1,1),):
            V=[];F=[]
            for a in range(n+1):
                t=-pi/2+pi*a/n; X,Y=half*sin(t),rise*cos(t); nx,ny_=sin(t)/half,cos(t)/rise; L=math.hypot(nx,ny_); nx/=L; ny_/=L
                for d,e in((-.02,0),(-.02,.16),(1.15,.16),(1.15,0)): V.append((c+X+nx*d,sp+Y+ny_*d,z+s*e))
            for a in range(n):
                for q in range(3): F.append((a*4+q,(a+1)*4+q,(a+1)*4+q+1,a*4+q+1))
            i._add(ring,V,F)
def octa(i,k,ap,y0,y1,rows,ap1=None):
    ap1=ap1 or ap; V=[];F=[]
    for r in range(rows+1):
        u=r/rows; q=(ap+(ap1-ap)*u)/cos(pi/8); y=y0+(y1-y0)*u
        for j in range(8): a=pi/8+j*pi/4; V.append((q*sin(a),y,q*cos(a)))
    for r in range(rows):
        for j in range(8): F.append((r*8+j,r*8+(j+1)%8,(r+1)*8+(j+1)%8,(r+1)*8+j))
    F.append(tuple(range(8))[::-1]); F.append(tuple(rows*8+j for j in range(8))); i._add(k,V,F)
def octaloft(i,k,P):    # one closed skin through (apothem, y) pairs: no slab floats over the next
    V=[];F=[]
    for ap,y in P:
        q=ap/cos(pi/8)
        for j in range(8): a=pi/8+j*pi/4; V.append((q*sin(a),y,q*cos(a)))
    for r in range(len(P)-1):
        for j in range(8): F.append((r*8+j,r*8+(j+1)%8,(r+1)*8+(j+1)%8,(r+1)*8+j))
    F.append(tuple(range(8))[::-1]); F.append(tuple((len(P)-1)*8+j for j in range(8))); i._add(k,V,F)
def ngon(i,k,n,ap,y0,y1,rows):    # n flat sides, one facing each axis
    q=ap/cos(pi/n); V=[(q*sin(pi/n+j*2*pi/n),y0+(y1-y0)*r/rows,q*cos(pi/n+j*2*pi/n)) for r in range(rows+1) for j in range(n)]
    i._add(k,V,[(r*n+j,r*n+(j+1)%n,(r+1)*n+(j+1)%n,(r+1)*n+j) for r in range(rows) for j in range(n)])
def mould(cx,cy,r,a0,a1,k=5): return [(cx+r*cos(math.radians(a0+(a1-a0)*q/k)),cy+r*sin(math.radians(a0+(a1-a0)*q/k))) for q in range(k+1)]
@item
def BPier(i):         # round again (Ryan, Dec 30): sixteen courses-wide brick drum on a turned stone base, under a turned stone head
    i.lathe('Stone',[(0,0),(2.62,0),(2.62,.7)]+mould(2.42,.9,.2,0,90)+mould(2.42,1.3,.2,-90,90,7)+[(2.3,1.52),(2.14,1.75),(2.0,1.78)],32)
    ngon(i,'Brick',16,2.08,1.7,15.45,9)
    i.lathe('Stone',[(2.0,15.05),(2.14,15.05)]+mould(2.14,15.2,.15,-90,90,6)+[(2.2,15.42),(2.28,15.7),(2.5,15.98),(2.72,16.12)]+[(2.78,16.16),(2.78,16.95),(2.72,SP+.03),(0,SP+.03)],32)
@item
def BCorner(i):       # where two arcades meet at an outside corner: one solid brick pier up to the roof, banded like the walls
    i.box('Brick',-1.57,1.57,SP,H,-1.57,1.57,bev=0)
    for y0,y1,e in((30.6,31.3,2.02),(34.9,H,2.24)): i.box('Stone',-e,e,y0,y1,-e,e,bev=.1)
    i.box('Stone',-1.6,1.98,TOPW-.52,TOPW+.17,-1.6,1.98,bev=.08)     # the band of the side arcade goes round the corner and stops against the front
@item
def Split(i):         # the crack in a round pillar (r 1.5), front +z: 2.6 high, so a repair clamp covers all of it (y 2.55 to 5.45)
    r=random.Random(12)
    def run(a,y,da,dy,n,w):
        P=[]
        for q in range(n+1): P.append((a,y,w*(1-abs(2*q/n-1)**2)+.008)); a+=da+r.uniform(-.07,.07); y+=dy+r.uniform(-.05,.05)
        V=[]
        for a_,y_,w_ in P: V+=[(1.555*sin(a_-w_),y_,1.555*cos(a_-w_)),(1.555*sin(a_+w_),y_+.03,1.555*cos(a_+w_))]
        i._add('Void',V,[(2*q,2*q+1,2*q+3,2*q+2) for q in range(n)]); return P
    P=run(-.24,2.78,.05,.245,10,.075); run(*P[4][:2],.09,.07,5,.036); run(*P[6][:2],-.1,.09,5,.034); run(*P[2][:2],-.08,-.03,4,.028)
@item
def BArcade(i):       # pier to pier, along x, 3 thick
    archwall(i,-12,12,9.9,SP,8.0,TOPW,-1.5,1.5,SP,ny=5)
    for s in(-1,1): i.box('Stone',-12,12,TOPW-.5,TOPW+.15,1.5*s-.0 if s>0 else -1.95,1.95 if s>0 else -1.5,bev=.08)
@item
def BArcadeOpen(i):   # one that has lost its crown: fallen in
    n=22
    for s in(-1,1):
        rn=random.Random(3+s); xs=[9.9,9.6,9.0,8.1,7.0,5.9,4.8]
        for z,f in((1.5,1),(-1.5,-1)):
            V=[];F=[]
            for a,x in enumerate(xs):
                b=ell(9.9,SP,8.0,x); t=TOPW-(0 if a<3 else (a-2)*.45+rn.uniform(0,.5)); t=max(t,b+.05)
                for r in range(5): V.append((s*x,b+(t-b)*r/4,z))
            for a in range(len(xs)-1):
                for r in range(4): F.append((a*5+r,(a+1)*5+r,(a+1)*5+r+1,a*5+r+1)[::1 if s*f<0 else -1])
            i._add('Brick',V,F); i._add('Brick',[(s*9.9,SP,z),(s*12,SP,z),(s*12,TOPW,z),(s*9.9,TOPW,z)],[(0,1,2,3)[::1 if s*f>0 else -1]])
        rn=random.Random(3+s); T_=[]
        for a,x in enumerate(xs): b=ell(9.9,SP,8.0,x); T_.append((x,b))
        V=[(s*x,b,z) for x,b in T_ for z in(-1.5,1.5)]; i._add('Brick',V,[(a*2,a*2+1,a*2+3,a*2+2)[::1 if s>0 else -1] for a in range(len(T_)-1)])
        i.box('Brick',min(s*4.7,s*5.3),max(s*4.7,s*5.3),23.9,25.1,-1.45,1.45,bev=.1); i.box('Brick',min(s*5.2,s*6.6),max(s*5.2,s*6.6),24.6,25.6,-1.4,1.2,bev=.1); i.box('Brick',min(s*6.4,s*12),max(s*6.4,s*12),25.4,TOPW+.05,-1.49,1.49,bev=.12)
def vault(i,hw,z0,z1,hole=None,rise=RISE,nz=14,nx=20):
    ts=[-pi/2+pi*a/nx for a in range(nx+1)]; V=[];F=[]
    for q in range(nz+1):
        z=z0+(z1-z0)*q/nz
        for t in ts: V.append((hw*sin(t),TOPW+rise*cos(t),z))
    m=nx+1; gone=set()
    for q in range(nz):
        for a in range(nx):
            cx,cz=hw*sin((ts[a]+ts[a+1])/2),z0+(z1-z0)*(q+.5)/nz
            if hole and math.hypot(cx*1.0,cz)<hole+1.1*mn.noise(Vector((cx*.6,cz*.6,3))): gone.add((q,a)); continue
            F.append((q*m+a,(q+1)*m+a,(q+1)*m+a+1,q*m+a+1))
    i._add('Brick',V,F)
    if hole:   # the broken edge shows the thickness and the fill over it, up to the roof slab
        E=[]
        for q,a in gone:
            for (dq,da,p0,p1) in((-1,0,(q,a),(q,a+1)),(1,0,(q+1,a+1),(q+1,a)),(0,-1,(q+1,a),(q,a)),(0,1,(q,a+1),(q+1,a+1))):
                if (q+dq,a+da) not in gone: E.append((p0,p1))
        for p0,p1 in E:
            A,B=V[p0[0]*m+p0[1]],V[p1[0]*m+p1[1]]; k=1.0
            i._add('Brick',[A,B,(B[0],B[1]+k,B[2]),(A[0],A[1]+k,A[2])],[(0,1,2,3)]); i._add('Stone',[(A[0]*1.06,A[1]+k,A[2]*1.06),(B[0]*1.06,B[1]+k,B[2]*1.06),(B[0]*1.06,H,B[2]*1.06),(A[0]*1.06,H,A[2]*1.06)],[(0,1,2,3)])
            i._add('Brick',[(A[0],A[1]+k,A[2]),(B[0],B[1]+k,B[2]),(B[0]*1.06,B[1]+k,B[2]*1.06),(A[0]*1.06,A[1]+k,A[2]*1.06)],[(0,1,2,3)])
def rib(i,hw,rise,zc):
    n=20;V=[];F=[]
    for a in range(n+1):
        t=-pi/2+pi*a/n
        for d,z in((0,-1.15),(-.75,-1.15),(-.75,1.15),(0,1.15)): V.append(((hw+d)*sin(t),TOPW+(rise+d)*cos(t),zc+z))
    for a in range(n):
        for q in range(3): F.append((a*4+q,(a+1)*4+q,(a+1)*4+q+1,a*4+q+1))
    i._add('Ring',V,F)
    for s in(-1,1): i.box('Stone',min(s*(hw-1.0),s*(hw+.05)),max(s*(hw-1.0),s*(hw+.05)),TOPW-1.5,TOPW-.02,zc-1.4,zc+1.4,bev=.14); i.box('Stone',min(s*(hw-.6),s*(hw+.05)),max(s*(hw-.6),s*(hw+.05)),TOPW-2.4,TOPW-1.5,zc-1.0,zc+1.0,bev=.14)
@item
def BVault(i): vault(i,10.5,-12,12); rib(i,10.5,RISE,12)
@item
def BVaultHole(i): vault(i,10.5,-12,12,4.6,nz=20,nx=26); rib(i,10.5,RISE,12)
@item
def BVaultEdge(i): vault(i,7.55,-12,12,nx=16); rib(i,7.55,RISE,12)
@item
def BFront(i): archwall(i,-12,12,9.9,SP,9.4,H,-1.5,1.5,SP,ny=7); [i.box('Stone',-12,12,30.6,31.3,1.5,1.98,bev=.1),i.box('Stone',-12,12,34.9,H,1.5,2.2,bev=.12)]
@item
def BFrontEdge(i): archwall(i,-10,10,7.55,SP,9.0,H,-1.5,1.5,SP,ny=7,c=.93); [i.box('Stone',-10,10,30.6,31.3,1.5,1.98,bev=.1),i.box('Stone',-10,10,34.9,H,1.5,2.2,bev=.12)]
@item
def BBlind(i):        # against a wall, z 0 = the wall
    archwall(i,-12,12,8.4,13.5,8.4,H,.05,3.4,0,ny=7,back=False); V=[(x,y,.06) for y in [22.2*r/13 for r in range(14)] for x in [-8.6+17.2*u/8 for u in range(9)]]
    i._add('Back',V,[(r*9+u,r*9+u+1,(r+1)*9+u+1,(r+1)*9+u) for r in range(13) for u in range(8)]); i.box('Stone',-12,12,TOPW-.5,TOPW+.15,3.4,3.85,bev=.08)
    for s in(-1,1): i.box('Stone',min(s*8.25,s*12),max(s*8.25,s*12),0,1.7,.05,3.75,bev=.12); i.box('Stone',min(s*8.2,s*12),max(s*8.2,s*12),12.9,13.6,.05,3.7,bev=.1)
@item
def CPier(i):         # round concrete pier that opens like a mushroom under a square drop panel
    i.lathe('Conc',[(0,0),(2.05,0),(2.05,.95)]+mould(1.9,1.0,.15,0,80,4)+[(1.72,1.35),(1.65,1.5)]+[(1.65,1.5+q*2.2) for q in range(1,12)]+[(1.72,27.0),(1.95,28.6),(2.45,30.4),(3.3,32.3),(4.3,33.8),(4.6,34.2),(4.6,34.4),(0,34.4)],32); i.box('Conc',-6,6,34.4,H,-6,6,bev=.12)
@item
def NPier(i):         # the middle hall: a plain round shaft, three shutter bands, a stepped round head under a square slab
    P=[(0,0),(1.95,0),(1.95,.55)]+mould(1.8,.6,.15,0,80,4)+[(1.56,.95),(1.5,1.05)]
    for y in(8.6,17.2,25.8): P+=[(1.5,y-.16),(1.44,y-.12),(1.44,y+.12),(1.5,y+.16)]
    P+=[(1.5,31.6),(1.62,31.7),(1.62,32.1),(1.9,32.5),(2.35,32.9),(2.35,33.4),(2.7,33.8),(2.7,34.3),(0,34.3)]
    i.lathe('Conc',P,32); i.box('Conc',-3.1,3.1,34.3,H,-3.1,3.1,bev=.12)
@item
def CDrop(i):         # the same flared head for the round pillars (r 1.5)
    i.lathe('Conc',[(1.5,26.5),(1.62,27.6),(2.2,30.2),(3.4,32.8),(4.4,34.2),(4.4,34.4)],32); i.box('Conc',-6,6,34.4,H,-6,6,bev=.12)
@item
def CJacket(i):       # steel jacket bolted round a round pillar
    for y in(3.0,9.6): i.lathe('Rust',[(1.52,y),(1.66,y),(1.66,y+5.6),(1.52,y+5.6)],32)
    for y in(3.2,5.7,8.2,9.8,12.3,14.8): i.lathe('Rust',[(1.66,y),(1.84,y+.04),(1.84,y+.26),(1.66,y+.3)],32)
    for s in(-1,1):
        for y in(3.0,9.6):
            i.box('Rust',min(s*1.6,s*2.15),max(s*1.6,s*2.15),y,y+5.6,-.16,.16,bev=.03)
            for q in range(6): i.lathe('Bolt',[(0,-.3),(.12,-.3),(.12,.3),(0,.3)],6,M=T(s*1.95,y+.45+q*.94,0)@RX(90))
@item
def PoolRim(i):       # nosing round an 18 x 18 pool, top just proud of the floor (y 0)
    i.frame('Rim',-9,-9,9,9,[(-.02,.9),(-.02,-.02),(.10,-.14),(.55,-.14),(.70,-.01),(.70,.05),(.05,.9),(-.02,.9)],M=RX(90))
@item
def Fall(i):          # a piece of the roof came down: earth, slabs, bars. about 15 x 6 x 13
    rn=random.Random(11); N=22
    def h(x,z):
        d=math.hypot(x/8.2,z/7.2); return max(-.25,(5.6*(1-d)**1.25 if d<1 else -.25)+.55*mn.noise(Vector((x*.35,z*.35,1)))+.22*mn.noise(Vector((x*1.1,z*1.1,7))))
    V=[((u/N*2-1)*8.6,h((u/N*2-1)*8.6,(w/N*2-1)*7.6),(w/N*2-1)*7.6) for w in range(N+1) for u in range(N+1)]; i._add('Earth',V,[(w*(N+1)+u,(w+1)*(N+1)+u,(w+1)*(N+1)+u+1,w*(N+1)+u+1) for w in range(N) for u in range(N)])
    for q in range(26):
        a=rn.uniform(0,6.28); r=rn.uniform(.2,.95); x,z=8.0*r*cos(a),7.0*r*sin(a); s=rn.uniform(.5,1.5)*(1.5 if q<7 else .8); sx,sy,sz=s*rn.uniform(.8,1.8),s*rn.uniform(.35,.6),s*rn.uniform(.8,1.5)
        M=T(x,max(0,h(x,z))+sy*.1,z)@RY(rn.uniform(0,360))@RX(rn.uniform(-32,32))@RZ(rn.uniform(-28,28)); i.box('Conc' if q%3 else 'Brick',-sx/2,sx/2,-sy/2,sy/2,-sz/2,sz/2,bev=.1,M=M)
        if q<7:
            for b in range(3): i.tube('Rust',[M@Vector((sx/2-.3,0,-.3+b*.3)),M@Vector((sx/2+.7,.1,-.3+b*.32)),M@Vector((sx/2+1.3+rn.random(),.5+rn.random()*.6,-.35+b*.4))],.05,6)
    M=T(-2.2,3.6,1.0)@RZ(27)@RX(-14); i.box('Conc',-3.6,3.6,-.45,.45,-2.4,2.4,bev=.14,M=M)
    for b in range(8): i.tube('Rust',[M@Vector((3.4,0,-2+b*.57)),M@Vector((4.5,.1,-2+b*.6)),M@Vector((5.0+rn.random(),.6+rn.random(),-2.1+b*.63))],.055,6)
@item
def RoofEdge(i):      # ragged edge of the hole over the fall: hangs under the roof (y H) round a 6 x 6 shaft
    rn=random.Random(4)
    for s in range(4):
        for q in range(4):
            w=rn.uniform(1.2,2.2); d=rn.uniform(.6,1.7); i.box('Conc',-3.4+q*1.7,-3.4+q*1.7+w,H-rn.uniform(.5,1.3),H+.02,2.7,2.7+d,bev=.16,M=RY(s*90+rn.uniform(-4,4)))
            i.tube('Rust',[(-2.8+q*1.6,H-.5,3.0),(-2.7+q*1.6,H-1.4,2.2),(-2.5+q*1.6+rn.uniform(-.4,.4),H-2.6-rn.random(),1.7)],.05,6)
@item
def GalleryBracket(i):    # cast bracket under the gallery deck: wall at z 0, deck 10 deep, top at y 0
    prof=[(0,0),(10,0),(10,-.9),(8.6,-1.05),(4.2,-2.2),(1.6,-4.6),(.55,-7.6),(0,-7.6)]; i.extrude('Iron',prof,-.14,.14)
    i.sweep('Iron',[(0,-.45),(.16,-.45),(.16,.45),(0,.45)],[(10,-.9),(8.6,-1.05),(4.2,-2.2),(1.6,-4.6),(.55,-7.6)],M=RY(-90)); i.box('Iron',-.5,.5,-.18,0,0,10,bev=.04); i.box('Iron',-.75,.75,-8.2,-.1,-.0,.22,bev=.05)
    for y in(-1.4,-4.2,-7.4):
        for s in(-1,1): i.lathe('Bolt',[(0,0),(.17,0),(.17,.14),(0,.14)],6,M=T(s*.48,y,.22)@RX(90))
    for z,y,r in((2.0,-1.55,.62),(3.9,-1.05,.42)): i.lathe('Iron',[(r,-.2),(r+.1,-.2),(r+.1,.2),(r,.2),(r,-.2)],24,M=T(0,y,z)@RZ(90))
def dirt(name,k,p,n):
    """vertex dirt 0..1 per channel. p, n in Roblox axes"""
    x,y,z=p; nz=lambda s,o=0: mn.noise(Vector((x*s+o,y*s,z*s))); st=mn.noise(Vector((x*.9+4,y*.05,z*.9))); g=1-.10*(nz(.35)+.3)-.10*max(0,nz(1.1,9))
    c=[g,g,g]
    def mul(t,a):
        for j in range(3): c[j]*=1-a+a*t[j]
    if name in('Fall','RoofEdge','GalleryBracket'): 
        if name=='Fall': mul((.55,.52,.46),max(0,min(1,(1.2-y)/1.6))*.7)
        return c
    if name=='PoolRim': mul((.55,.58,.50),.35+.4*nz(.5,3)); return c
    e=13.7+.55*nz(.45,5)      # where the water stood for sixty years
    if y<e: mul((.60,.62,.53),.55+.25*nz(.3,2)); 
    mul((.34,.33,.27),math.exp(-((y-e+.2)/.55)**2)*.75); mul((.50,.55,.40),max(0,min(1,(3.2+2*nz(.3,7)-y)/2.6))*.8)
    mul((.42,.40,.35),max(0,st-.12)*1.5*min(1,max(0,(H-y)/20+.25)))
    if name.startswith('BVault'): mul((.42,.40,.36),max(0,min(1,(30.5-y)/3.5))*.6); mul((.45,.43,.38),max(0,nz(.16,20)-.05)*1.6)
    elif y>24: mul((.50,.48,.43),max(0,min(1,(y-27)/8))*.6)
    if n[1]<-.5: mul((.6,.58,.52),.35)
    return [max(.12,min(1,q)) for q in c]
