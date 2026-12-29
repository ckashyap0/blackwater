from props_v import *
import props_v; from props_r import _bolt
R={}
def prop(**k):
    def d(f):
        def g(p): p.bolt=types.MethodType(_bolt,p); p.box=types.MethodType(props_v._box,p); f(p)
        R[f.__name__]=(g,k); return f
    return d
# ---- SURFACE YARD batch X (Dec 29, R91): street light, signals, crane, lift portal, bollard. Front = -Z, 1 unit = 1 stud.
fam('ygalv','8a9090','747b7c',.22,.20,.35); fam('yalu','8d918e','7b807d',.24,.10,.25); fam('ycrane','b18a35','977429',.34,.24); fam('yblk','2b2d2f','222426',.30,.14); fam('ystripe','c09a3c','a98531',.40,.18); fam('yframe','4d565b','41494e',.36,.24)
F.update({'refl':('d9d4c4','cfc9b8',0,.32,.2,'8d897c',0,.1,None),'mastic':('3a3b3a','303130',0,.9,.0,'303130',0,.0,None)})
def loft(p,secs,mat,caps=True):      # rings of equal length, joined
    n=len(secs[0]); v=[q for s in secs for q in s]; f=[]
    for k in range(len(secs)-1):
        for i in range(n): j=(i+1)%n; f.append([k*n+i,k*n+j,(k+1)*n+j,(k+1)*n+i])
    if caps: f.append(list(range(n))); f.append([(len(secs)-1)*n+i for i in range(n)])
    p._add(v,f,mat)
def supr(x,yc,hy,hz,n=20,e=2.6,flat=None):    # super-ellipse ring across x; flat = cut off below this y
    o=[]
    for i in range(n):
        t=2*math.pi*i/n; c,s=math.cos(t),math.sin(t); z=hz*math.copysign(abs(c)**(2/e),c); y=yc+hy*math.copysign(abs(s)**(2/e),s)
        if flat is not None: y=max(y,flat)
        o.append((x,y,z))
    return o
LAMPY=17.42
@prop(tex=1024,seed=201)
def StreetLampR(p):         # origin: ground at the pole. Arm and head reach to -x: head from -1.72 to -3.78, glass hangs under y 17.42
    p.box(0,.03,0,1.7,.10,1.7,'concS' if 'concS' in F else 'mastic',b=.03); p.box(0,.14,0,1.24,.12,1.24,'ygalv',b=.015)
    for i in(-1,1):
        for j in(-1,1): p.cyl(i*.47,.30,j*.47,.055,.34,'bolt','y',8); p.cyl(i*.47,.25,j*.47,.11,.09,'bolt','y',6); p.cyl(i*.47,.205,j*.47,.14,.02,'galv','y',10)
    for a in range(4): p.push(0,0,0,ry=a*90); prism(p,[(-.30,.20),(-.56,.20),(-.30,.72)],-.025,.025,'ygalv'); p.pop()
    # wide lower shaft with its wiring door, shouldered down to the slim upper shaft
    p.lathe([(.36,.2),(.345,.28),(.335,5.3),(.33,5.45),(.24,5.95),(.225,6.05),(.150,16.2),(.150,16.35)],'ygalv',n=24,caps=False); p.lathe([(.365,.2),(.375,.25),(.365,.30),(.34,.33)],'dsteel',n=24,caps=False)
    for y,r in((5.36,.35),(11.0,.202)): p.lathe([(r-.02,y-.09),(r+.012,y-.07),(r+.012,y+.07),(r-.02,y+.09)],'galv',n=24,caps=False)
    p.box(0,2.5,-.325,.36,1.35,.05,'ygalv',b=.02); p.box(0,2.5,-.345,.28,1.25,.03,'yalu',b=.012); [p.cyl(0,2.5+s*.5,-.365,.035,.03,'bolt','z',6) for s in(-1,1)]; [p.cyl(-.165,2.5+s*.42,-.33,.03,.18,'bolt','y',8) for s in(-1,1)]
    p.box(0,3.8,-.340,.26,.34,.02,'refl',b=0); p.box(0,3.8,-.352,.20,.05,.01,'black',b=0); p.box(0,3.72,-.352,.14,.03,.01,'black',b=0)
    # outreach bracket: a collar clamped over the pole top, the bent arm runs straight into the lamp's socket
    p.lathe([(.155,15.5),(.215,15.53),(.215,16.25),(.19,16.32),(.155,16.33)],'ygalv',n=20,caps=False); [p.box(.225,y,0,.14,.16,.12,'galv',b=.02) for y in(15.68,16.08)]; [p.cyl(.235,y,0,.035,.24,'bolt','z',8) for y in(15.68,16.08)]
    pts=[(0,16.1,0),(0,16.45,0)]+[(-.62+.62*cs(a),16.62+.88*sn(a),0) for a in(8,22,36,50,64,78)]+[(-.85,17.53,0),(-1.15,17.565,0),(-1.98,17.60,0)]
    p.tube(pts,.118,'ygalv',14); p.tube([(-.10,15.95,0),(-.42,16.55,0),(-.72,17.42,0)],.05,'ygalv',8)
    # cast lamp body: socket, neck, belly, tail; split line, two clips, hinge, ribs, daylight cell on top
    S=[(-1.66,17.585,.145,.150),(-1.74,17.585,.175,.18),(-1.86,17.59,.185,.20),(-2.02,17.60,.215,.30),(-2.25,17.62,.255,.42),(-2.6,17.635,.285,.50),(-3.0,17.635,.285,.515),(-3.35,17.62,.255,.47),(-3.6,17.59,.20,.36),(-3.74,17.555,.13,.22),(-3.79,17.54,.06,.10)]
    loft(p,[supr(x,y,hy,hz,22,2.5,flat=LAMPY if x<-1.95 else None) for x,y,hy,hz in S],'yalu')
    p.lathe([(.16,0),(.19,.02),(.19,.09),(.16,.11)],'yalu',-1.66,17.585,0,axis='x',n=18,caps=False); [p.cyl(-1.90,17.79,s*.09,.03,.05,'bolt','y',6) for s in(-1,1)]
    rim=[(x,z) for x,z in((-2.06,.26),(-2.3,.42),(-2.6,.50),(-3.0,.52),(-3.35,.475),(-3.6,.36),(-3.72,.20))]
    loop=[(x,LAMPY+.005,z) for x,z in rim]+[(x,LAMPY+.005,-z) for x,z in rim[::-1]]; p.tube(loop,.035,'yalu',6,closed=True); p.tube([(x*1.0,LAMPY+.045,z*1.02) for x,_,z in loop],.012,'black',5,closed=True)
    [p.box(-2.35-i*.21,17.90,0,.045,.10,.56-.03*abs(i-2),'yalu',b=.012) for i in range(6)]
    p.lathe([(.13,0),(.13,.05),(.095,.06),(.095,.19),(.07,.235),(0,.245)],'refl',-2.12,17.84,0,n=16,caps=False); p.lathe([(.14,-.02),(.14,.03),(.12,.04)],'black',-2.12,17.84,0,n=16,caps=False)
    [p.box(-3.52,LAMPY+.04,s*.41,.16,.12,.05,'galv',b=.012,ry=s*28) for s in(-1,1)]; p.cyl(-2.07,LAMPY-.01,0,.035,.36,'bolt','z',8)
@prop(tex=256,floor=False,seed=202)
def StreetLensR(p):         # the glass bowl: hangs from y 0, ribbed, 1.5 x .26 x .92, middle at x 0
    n=30; S=[]
    for k,(u,h) in enumerate(((1,0),(.985,-.07),(.93,-.145),(.80,-.205),(.58,-.24),(.30,-.255))):
        r=[]
        for i in range(n):
            t=2*math.pi*i/n; c,s=math.cos(t),math.sin(t); w=1+(.012 if i%2 else -.012)*(1 if 0<k<5 else 0); r.append((.76*u*w*math.copysign(abs(c)**.82,c),h,.455*u*w*math.copysign(abs(s)**.82,s)))
        S.append(r)
    loft(p,S,'lens')
@prop(tex=1024,seed=203)
def TrafficHeadR(p):        # origin = middle of the body (.9 x 2.6). Lamp middles at y 1.0, .15, -.70; the live glass sits at z -.23
    Y=(1.0,.15,-.70)
    # backing board with rounded corners, white edge
    def rr(w,h,r,z,m,t):
        q=[]
        for cx,cy,a0 in((w/2-r,h/2-r,0),(-w/2+r,h/2-r,90),(-w/2+r,-h/2+r,180),(w/2-r,-h/2+r,270)): q+=[(cx+r*cs(a0+i*22.5),cy+r*sn(a0+i*22.5)) for i in range(5)]
        loft(p,[[(x,y,z-t/2) for x,y in q],[(x,y,z+t/2) for x,y in q]],m)
    rr(1.62,3.30,.20,.10,'refl',.03); rr(1.50,3.18,.16,.092,'yblk',.035)
    for y in Y:       # three separate boxes, each with its own door
        p.box(0,y,.04,.88,.84,.42,'yblk',b=.05); p.box(0,y,-.185,.84,.80,.05,'yblk',b=.022)
        out(p,[(.335,0),(.335,.05),(.30,.06),(.275,.045),(.262,.0),(0,.0)],'black',0,y,-.205,28,False)
        # hood: a rolled sheet, open underneath, cut back at the bottom, with a flange screwed to the door
        n=22; a0,a1=-38,218; A=[a0+(a1-a0)*i/n for i in range(n+1)]; L=lambda a:.16+.40*(max(0,sn(a))*.75+.25*(1 if a>0 and a<180 else max(0,1-min(abs(a),abs(a-180))/38)))
        for r,fl in((.318,1),(.302,-1)):
            v=[];f=[]
            for a in A: v+=[(r*cs(a),y+r*sn(a),-.21),(r*cs(a),y+r*sn(a),-.21-L(a))]
            for i in range(n): f.append((2*i,2*i+1,2*i+3,2*i+2)[::fl])
            p._add(v,f,'yblk')
        v=[];f=[]
        for a in A: v+=[(.318*cs(a),y+.318*sn(a),-.21-L(a)),(.302*cs(a),y+.302*sn(a),-.21-L(a))]
        for i in range(n): f.append((2*i,2*i+1,2*i+3,2*i+2))
        p._add(v,f,'yblk')
        [p.box(.345*cs(a),y+.345*sn(a),-.215,.07,.07,.012,'yblk',b=0) for a in(20,90,160)]; [p.cyl(.345*cs(a),y+.345*sn(a),-.225,.014,.014,'bolt','z',6) for a in(20,90,160)]
        [p.cyl(-.435,y+s*.24,-.17,.022,.13,'galv','y',8) for s in(-1,1)]; [p.box(.435,y+s*.24,-.17,.05,.07,.08,'galv',b=.012) for s in(-1,1)]
    [p.box(0,(Y[i]+Y[i+1])/2,.04,.90,.03,.44,'black',b=0) for i in(0,1)]
    # end caps, hanger clamps to the post behind, cable gland and drip loop
    for s,y in((1,1.44),(-1,-1.14)): p.cyl(0,y,.04,.20,.07,'yalu','y',18,b=.015); p.box(0,y+s*.055,.20,.20,.07,.62,'ygalv',b=.015); p.box(0,y+s*.055,.47,.34,.18,.10,'ygalv',b=.02); [p.cyl(x,y+s*.055,.41,.025,.05,'bolt','z',6) for x in(-.11,.11)]
    p.cyl(.26,-1.15,.04,.045,.10,'black','y',10); p.tube([(.26,-1.18,.04),(.27,-1.34,.08),(.24,-1.42,.22),(.17,-1.34,.40),(.13,-1.18,.48)],.022,'cable',7)
@prop(tex=256,floor=False,seed=204)
def SignalLensR(p):         # .53 across, domed, fluted glass; middle at 0,0, dome towards -z
    n=36; S=[]
    for r,h in((.265,.0),(.262,-.018),(.225,-.040),(.17,-.058),(.11,-.070),(.05,-.076)): S.append([((r)*cs(i*10),(r)*sn(i*10),h-(.006 if i%2 else 0)*(1 if .06<r<.26 else 0)) for i in range(n)])
    loft(p,S,'lens')
SEG=10.25
@prop(tex=1024,floor=False,seed=205)
def CraneSegR(p):           # 10.25 of welded box girder, middle at 0,0,0; 1.75 deep; goes six in a row
    H=.80; L=SEG
    [p.box(0,0,s*.44,L,1.56,.07,'ycrane',b=0) for s in(-1,1)]; [p.box(0,s*H,0,L,.10,1.34,'ycrane',b=.012) for s in(-1,1)]
    [p.box(0,s*(H-.075),q*.485,L,.05,.05,'ycrane',b=0,rx=45) for s in(-1,1) for q in(-1,1)]            # weld runs
    for i in range(5):
        x=-L/2+L*(i+.5)/5
        for q in(-1,1): p.box(x,0,q*.555,.05,1.50,.18,'ycrane',b=0); p.box(x,-.70,q*.60,.05,.10,.09,'ycrane',b=0,rx=q*45)
    for s in(-1,1):          # bolted splice at each end of the piece
        x=s*(L/2-.36)
        for q in(-1,1): p.box(s*(L/2-.33),0,q*.49,.66,1.16,.04,'ycrane',b=.01); [p.bolt(s*(L/2-.14-.20*k),-.45+.225*j,q*.51,'+z' if q>0 else '-z',.042) for k in range(3) for j in range(5)]
        p.box(s*(L/2-.33),H+.065,0,.66,.03,1.10,'ycrane',b=0); [p.bolt(s*(L/2-.17-.30*k),H+.08,-.42+.28*j,'+y',.04) for k in range(2) for j in range(4)]
    p.box(0,H+.12,0,L,.14,.20,'steelp',b=.02); [p.box(-L/2+.6+i*1.13,H+.07,s*.16,.20,.05,.14,'dsteel',b=0) for i in range(9) for s in(-1,1)]      # rail and clips
    p.box(0,.40,-.70,L,.10,.12,'galv',b=.012); [p.box(x,.48,-.60,.10,.22,.28,'dsteel',b=0) for x in(-4.1,-2.05,0,2.05,4.1)]                             # cable track
    for i in range(5): # festoon cable hangs in loops
        a=-L/2+L*i/5; b=a+L/5; p.tube([(a+(b-a)*t/8,.34-1.05*(1-((t-4)/4)**2),-.70) for t in range(9)],.045,'cable',6); p.box(a if i else a+.06,.33,-.70,.16,.12,.14,'black',b=.02)
@prop(tex=1024,floor=False,seed=206)
def CraneEndR(p):           # end carriage: runs along z on the runway rail. Middle under the girder end; girder comes in at +x
    p.box(0,-.62,0,.86,.92,4.3,'ycrane',b=.03); [p.box(s*.46,-.62,z,.06,.86,.16,'ycrane',b=0) for s in(-1,1) for z in(-1.3,-.45,.45,1.3)]
    for s in(-1,1):
        p.cyl(0,-1.02,s*1.62,.36,.30,'steelp','x',26,b=.04); p.cyl(0,-1.02,s*1.62,.44,.07,'steelp','x',26,b=.01) if False else [p.cyl(q*.17,-1.02,s*1.62,.44,.06,'steelp','x',26,b=.01) for q in(-1,1)]
        [p.box(q*.46,-.98,s*1.62,.08,.52,.60,'dsteel',b=.02) for q in(-1,1)]; [p.bolt(.50,-.98+a*.17,s*1.62+b*.2,'+x',.045) for a in(-1,1) for b in(-1,1)]
        p.box(0,-.62,s*2.22,.62,.62,.14,'dsteel',b=.02); p.cyl(0,-.62,s*2.40,.20,.26,'rubber','z',16,b=.05)
    p.box(.30,.0,0,1.2,1.70,1.46,'ycrane',b=.03); prism(p,[(-.73,-.2),(-1.75,-.16),(-.73,.75)],-.10,-.02,'ycrane'); prism(p,[(.73,-.2),(1.75,-.16),(.73,.75)],-.10,-.02,'ycrane')
    p.push(.66,-.98,1.62); motor(p,.62,0,0,.26,.75,'x','tnavy'); p.box(.14,0,0,.30,.56,.56,'tnavy',b=.05); p.pop()
    p.box(-.50,-.25,-.9,.16,.8,.6,'tgrey',b=.03)
@prop(tex=1024,floor=False,seed=207)
def CraneHoistR(p):         # crab and wire hoist. origin = middle of the girder (1.75 deep); hook eye at y -7.0
    for s in(-1,1):
        p.box(0,.98,s*.62,2.6,.24,.16,'tmar',b=.02); [p.cyl(x,1.02,s*.12 if False else 0,.0,.0,'dsteel','z',3) for x in()]; [p.cyl(x,1.06,s*.20,.20,.14,'steelp','z',18,b=.02) for x in(-.9,.9)]
        [p.box(x,.05,s*.98,.18,2.1,.12,'tmar',b=.02) for x in(-1.05,1.05)]; p.box(0,-1.12,s*.98,2.3,.22,.14,'tmar',b=.02); [p.cyl(x,1.06,s*.5,.05,.9,'steelp','z',8) for x in(-.9,.9)]
        [p.box(x,1.04,s*.80,.30,.14,.44,'tmar',b=.02) for x in(-1.05,1.05)]
    # rope drum below, grooved, gearbox and motor each end
    p.cyl(0,-1.75,0,.44,1.7,'steelp','x',26); [p.lathe([(.44,-.045),(.475,0),(.44,.045)],'galv',-.72+i*.11,-1.75,0,axis='x',n=22,caps=False) for i in range(11)]; [p.cyl(q*.88,-1.75,0,.60,.07,'dsteel','x',26,b=.01) for q in(-1,1)]
    p.box(1.22,-1.70,0,.56,1.0,.95,'tnavy',b=.07); [p.bolt(1.51,-1.70+a*.36,b*.34,'+x',.045) for a in(-1,1) for b in(-1,1)]; motor(p,-1.55,-1.75,0,.40,1.05,'x','tnavy')
    [p.box(x,-1.30,0,.14,.5,1.9,'tmar',b=.02) for x in(-.98,.98)]; p.box(-1.2,-.75,-1.18,.9,.95,.30,'tgrey',b=.04); p.box(-1.2,-.75,-1.34,.78,.82,.03,'tgrey',b=.01)
    # four falls of rope, block and hook
    for x in(-.24,.24): [p.tube([(x*1.4,-1.95,z*1.6),(x,-5.75,z)],.032,'steelp',6) for z in(-.13,.13)]
    [p.box(0,-6.0,z,.92,.66,.05,'ystripe',b=.012) for z in(-.24,.24)]; [p.cyl(x,-5.92,0,.26,.16,'steelp','z',20,b=.03) for x in(-.22,.22)]; [p.box(-.34+i*.27,-6.0,z,.11,.66,.012,'black',b=0,rz=24) for i in range(4) for z in(-.27,.27)] if False else None; p.box(0,-6.40,0,.5,.18,.44,'dsteel',b=.03); p.cyl(0,-6.55,0,.09,.3,'steelp','y',12)
    hk=[(0,-6.62,0),(0,-6.80,0),(.10,-6.94,0)]+[(-.02+.25*cs(a),-7.16+.25*sn(a),0) for a in(50,20,-10,-45,-80,-115,-150,-180)]+[(-.30,-7.04,0)]
    for i in range(len(hk)-1): r0=.075+.03*math.sin(math.pi*i/(len(hk)-1)); p.tube([hk[i],hk[i+1]],r0,'steelp',10)
    p.tube([(-.28,-7.02,0),(.08,-6.86,0)],.022,'galv',6); p.tube([(.9,-1.2,-.7),(.95,-3.2,-.8),(.95,-8.9,-.8)],.03,'cable',6); p.box(.95,-9.35,-.8,.26,.95,.22,'ystripe',b=.04); [p.cyl(.95,-9.05-i*.18,-.93,.05,.04,('dsteel','black','black','lampr')[i],'z',10) for i in range(4)] if 'lampr' in F else None
def chev(p,x,y0,y1,w,z,n,flip=1):      # slanted warning bars, cut square at the edges
    H=(y1-y0)/n; sl=w*.62*flip
    p.box(x,(y0+y1)/2,z+.012,w,y1-y0,.03,'ystripe',b=0)
    import itertools
    for i in range(-1,n+1):
        a=y0+H*i; q=[(-w/2,a),(w/2,a+sl),(w/2,a+sl+H/2),(-w/2,a+H/2)]
        def clip(P,k,s):
            o=[]
            for j in range(len(P)):
                A,B=P[j],P[(j+1)%len(P)]; ia=s*(A[1]-k)>=0; ib=s*(B[1]-k)>=0
                if ia: o.append(A)
                if ia!=ib: t=(k-A[1])/(B[1]-A[1]); o.append((A[0]+(B[0]-A[0])*t,k))
            return o
        q=clip(q,y0,1); q=clip(q,y1,-1) if len(q)>2 else q
        if len(q)>2: p._add([(x+u,v,z-.006) for u,v in q],[tuple(range(len(q)))],'black')
@prop(tex=1024,seed=208)
def PortalJambR(p):         # 1.62 x 12.6 x 1.42 built-up steel post for the lift opening. origin = floor, middle of the old column (z 0), front to -z
    p.box(0,.45,-.02,1.96,.90,1.60,'concS' if 'concS' in F else 'tgrey',b=.07); p.box(0,.95,-.02,1.72,.10,1.46,'dsteel',b=.02); [p.bolt(i*.70,1.0,-.02+j*.58,'+y',.07) for i in(-1,1) for j in(-1,1)]
    p.box(0,6.8,.05,1.30,11.6,1.16,'yframe',b=0); [p.box(s*.70,6.8,0,.12,11.6,1.38,'yframe',b=.02) for s in(-1,1)]
    [p.box(0,y,-.60,1.30,.09,.14,'yframe',b=0) for y in(5.0,7.4,9.8,12.0)]; [p.box(0,y,-.535,1.30,.03,.03,'yframe',b=0,rx=45) for y in(4.93,7.33,9.73)]
    [p.bolt(s*.52,y,-.535,'-z',.05) for s in(-1,1) for y in(5.4,6.0,6.6,7.0,7.8,8.4,9.0,9.4,10.2,10.8,11.4)]
    chev(p,0,1.06,4.55,1.34,-.625,4); [p.box(0,y,-.63,1.42,.08,.10,'yframe',b=.01) for y in(1.03,4.60)]
    [p.box(s*.79,2.9,-.40,.08,3.7,.66,'ystripe',b=.02) for s in(-1,1)]; [p.bolt(s*.83,y,-.40,'+x' if s>0 else '-x',.05) for s in(-1,1) for y in(1.35,2.4,3.4,4.45)]
@prop(tex=1024,seed=209,floor=False)
def PortalHeadR(p):         # half of the head beam: 9.9 long from the middle (x 0) to x 9.9, 2.12 deep, middle at y 0; the other half is turned round? no: mirrored build below
    head(p,1)
@prop(tex=1024,seed=210,floor=False)
def PortalHeadL(p): head(p,-1)
def head(p,s):
    L=9.9; m=s*L/2
    p.box(m,0,.05,L,1.88,1.16,'yframe',b=0); [p.box(m,q*1.0,0,L,.12,1.44,'yframe',b=.02) for q in(-1,1)]
    xs=[1.15,3.4,5.65,7.9]; [p.box(s*x,0,-.60,.09,1.88,.16,'yframe',b=0) for x in xs]; p.box(s*(L-.05),0,0,.10,2.12,1.44,'yframe',b=.02)
    # warning bars between the stiffeners, on a plate held by bolts
    ed=[0]+xs+[L-.1]
    for a,b in zip(ed[:-1],ed[1:]):
        w=b-a-.13; x=(a+b)/2; p.push(s*x,0,-.60,rz=90); chev(p,0,-w/2,w/2,1.50,0,max(1,round(w/1.12)),s); p.pop()
        [p.bolt(s*(x+i*(w/2-.10)),j*.84,-.545,'-z',.045) for i in(-1,1) for j in(-1,1)]
    [p.bolt(s*(.5+i*.62),q*1.06,-.45,'+y' if q>0 else '-y',.05) for i in range(15) for q in(-1,1)]
@prop(tex=512,seed=211)
def BollardY(p):            # 3.95 high, 1.5 base plate: thick steel tube, rounded cap, two bright bands, knocks and a rusty foot
    p.box(0,.05,0,1.32,.10,1.32,'dsteel',b=.02); [p.bolt(i*.50,.10,j*.50,'+y',.065) for i in(-1,1) for j in(-1,1)]; [p.cyl(i*.50,.20,j*.50,.03,.12,'bolt','y',8) for i in(-1,1) for j in(-1,1)]
    p.lathe([(.47,.10),(.44,.17),(.425,.20)],'dsteel',n=28,caps=False); p.lathe([(.42,.10),(.42,3.42),(.412,3.56),(.385,3.70),(.33,3.81),(.25,3.89),(.13,3.94),(0,3.95)],'ystripe',n=30,caps=False)
    for y in(2.05,2.85): p.lathe([(.418,y),(.432,y+.01),(.432,y+.41),(.418,y+.42)],'refl',n=30,caps=False); [p.lathe([(.432,y+q),(.437,y+q+.01),(.437,y+q+.03),(.432,y+q+.04)],'black',n=30,caps=False) for q in(.0,.38)]
    p.lathe([(.424,3.44),(.436,3.46),(.436,3.50),(.424,3.52)],'ystripe',n=30,caps=False)
@prop(tex=512,seed=212)
def ColGuardR(p):           # round a 1.2 square column, 1.76 across, 2.9 high: four pressed plates with warning bars, corner irons, straps, floor plate
    for a in range(4):
        p.push(0,0,0,ry=a*90); chev(p,0,.16,2.78,1.50,-.80,3); [p.box(0,y,-.835,1.64,.13,.05,'dsteel',b=.01) for y in(.24,1.47,2.70)]; [p.bolt(x,y,-.86,'-z',.045) for x in(-.62,.62) for y in(.24,1.47,2.70)]; p.box(-.80,1.47,-.80,.16,2.70,.16,'ystripe',b=.03); p.pop()
    p.box(0,.07,0,1.96,.14,1.96,'dsteel',b=.02); [p.bolt(i*.90,.14,j*.90,'+y',.05) for i in(-1,1) for j in(-1,1)]; p.box(0,2.80,0,1.62,.05,1.62,'dsteel',b=0)
@prop(tex=1024,seed=213)
def PumpHeaderR(p):         # pipework over the two hall pumps (BigPumpR at .8). origin: floor under the discharges, half way between them. +-2.6 along z; the main runs to -z into the wall at z -8.24
    r=.56; m='tpowR'
    for s in(-1,1):
        z=s*2.6
        p.lathe([(r,5.02),(r,5.12)],m,0,0,z,n=22,caps=False); fl(p,0,5.09,z,r*1.02,'y',nb=8); gv(p,0,6.05,z,r*.94,'y',(-1,0,0)); fl(p,0,6.98,z,r*1.02,'y',nb=8)
        pipe(p,[(0,6.9,z),(0,8.0,z)],r,m,22); p.lathe([(r,7.45),(r+.10,7.60),(r+.16,7.86)],m,0,0,z,n=22,caps=False)                                             # flared tee into the main
        # suction: out of the pump, bend, down through the floor
        x0=-1.64; y=2.72; q=.68; fl(p,x0-.05,y,z,q,'x',nb=8); pipe(p,[(x0,y,z),(x0-.42,y,z)]+[(x0-.42-1.0*sn(a),y-1.0+1.0*cs(a),z) for a in range(10,91,10)]+[(x0-1.42,.02,z)],q*.97,m,22)
        for a in(0,90): p.lathe([(q*.97,-.03),(q*1.03,0),(q*.97,.03)],m,x0-.42-1.0*sn(a),y-1.0+1.0*cs(a),z,axis='x' if a==0 else 'y',n=22,caps=False)
        collar(p,x0-1.42,z,q); p.cyl(x0-1.42,.05,z,1.02,.10,'dsteel','y',24,b=.02); [p.bolt(x0-1.42+.86*cs(a),.10,z+.86*sn(a),'+y',.06) for a in range(22,360,45)]
        rmeter(p,-.60,7.35,z,.22,'g1'); p.tube([(-.42,7.35,z),(-.62,7.35,z)],.04,'brass',7)
    R_=.66; Y=8.35; pipe(p,[(0,Y,3.75),(0,Y,-8.22)],R_,m,26); fl(p,0,Y,3.72,R_,'z',nb=10); p.cyl(0,Y,3.86,R_*1.52,.10,'dsteel','z',26,b=.02); [p.cyl(R_*1.27*cs(a),Y+R_*1.27*sn(a),3.93,.075,.09,'bolt','z',6) for a in range(18,360,36)]
    fl(p,0,Y,-1.0,R_,'z',nb=10); fl(p,0,Y,-1.14,R_,'z',nb=10); fl(p,0,Y,-6.1,R_,'z',nb=10); fl(p,0,Y,-6.24,R_,'z',nb=10); p.box(0,Y,-8.16,2.1,2.1,.10,'dsteel',b=.02); [p.bolt(i*.88,Y+j*.88,-8.11,'+z',.07) for i in(-1,1) for j in(-1,1)]
    # one stand between the pumps, a saddle and a strap; arrow bands
    p.box(0,.78,0,1.0,.10,1.0,'dsteel',b=.02); [p.bolt(i*.40,.83,j*.40,'+y',.06) for i in(-1,1) for j in(-1,1)]; p.box(0,4.1,0,.34,6.6,.34,'tmust',b=.03); [prism(p,[(s*.17,.83),(s*.46,.83),(s*.17,1.45)],-.03,.03,'tmust') for s in(-1,1)]
    p.box(0,7.50,0,1.3,.12,.5,'dsteel',b=.02); p.box(0,7.62,0,1.0,.16,.44,'dsteel',b=.02); p.lathe([(R_+.01,-.14),(R_+.045,-.13),(R_+.045,.13),(R_+.01,.14)],'dsteel',0,Y,0,axis='z',n=26,caps=False)
    for z in(1.2,-3.6): p.lathe([(R_+.004,-.35),(R_+.012,-.34),(R_+.012,.34),(R_+.004,.35)],'tmar',0,Y,z,axis='z',n=26,caps=False)
@prop(tex=1024,seed=214)
def HallColumnR(p):         # 23.4 high wide-flange post. -Z = into the hall, where the crane beam's bracket sticks out (seat at y 13.35)
    H=23.4
    [p.box(0,H/2,s*.46,1.06,H,.12,'yframe',b=0) for s in(-1,1)]; p.box(0,H/2,0,.12,H,.82,'yframe',b=0); [p.box(s*.045,H/2,q*.385,.05,H,.05,'yframe',b=0,ry=45) for s in(-1,1) for q in(-1,1)]
    for y in(3.6,8.2,12.6,13.3,17.6,21.6): [p.box(s*.29,y,0,.44,.08,.82,'yframe',b=0) for s in(-1,1)]
    # bolted splice half way, bracket with its web, cap plate
    for q in(-1,1): p.box(0,9.4,q*.545,.90,1.9,.06,'yframe',b=.012); [p.bolt(x,8.7+.35*j,q*.58,'+z' if q>0 else '-z',.055) for x in(-.30,.30) for j in range(5)]
    prism(p,[(-.52,13.26),(-1.42,13.26),(-1.42,13.02),(-.52,11.6)],-.05,.05,'yframe'); p.box(0,13.31,-.95,1.0,.10,1.0,'yframe',b=.015); p.box(0,12.4,-.55,.9,1.9,.08,'yframe',b=.012); [p.bolt(x,11.65+.38*j,-.60,'-z',.055) for x in(-.30,.30) for j in range(5)]; [p.bolt(x,13.36,-1.2,'+y',.055) for x in(-.3,.3)]
    p.box(0,H-.05,0,1.3,.10,1.2,'yframe',b=.015); p.tube([(.40,3.0,-.545),(.40,22.8,-.545)],.055,'galv',7); [p.box(.40,y,-.55,.2,.08,.10,'galv',b=0) for y in(4.6,10.9,16.0,21.0)]
@prop(tex=1024,floor=False,seed=215)
def RunwaySegR(p):          # crane beam piece, 10.375 along x, 1.3 deep with its rail (top y .65)
    L=10.375
    p.box(0,-.10,0,L,.92,.10,'yframe',b=0); [p.box(0,y,0,L,.09,.86,'yframe',b=.012) for y in(-.605,.40)]; [p.box(0,y,q*.075,L,.05,.05,'yframe',b=0,rx=45) for y in(-.55,.345) for q in(-1,1)]
    for i in range(6): x=-L/2+L*(i+.5)/6; [p.box(x,-.10,q*.23,.06,.92,.36,'yframe',b=0) for q in(-1,1)]
    p.box(0,.545,0,L,.20,.17,'steelp',b=.02); [p.box(-L/2+.5+i*1.04,.47,q*.17,.22,.07,.16,'dsteel',b=0) for i in range(10) for q in(-1,1)]; [p.bolt(-L/2+.5+i*1.04,.505,q*.18,'+y',.035) for i in range(10) for q in(-1,1)]
    for s in(-1,1): [p.box(s*(L/2-.28),-.10,q*.07,.56,.74,.05,'yframe',b=.01) for q in(-1,1)]; [p.bolt(s*(L/2-.28)+i*.13,-.10+j*.22,q*.095,'+z' if q>0 else '-z',.045) for i in(-1,1) for j in(-1,0,1) for q in(-1,1)]
