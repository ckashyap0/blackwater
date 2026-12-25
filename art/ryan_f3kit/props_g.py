from f5lib import *
from props_f import gland
R={}
def prop(**k):
    def d(f): R[f.__name__]=(f,k); return f
    return d
# ---------------- electrical family for the fuse and cubicle slots. Floor y 0, footprint centred, back flat, front -Z (viewer's right is -x)
F.update({'copper':('a2643f','87502f',.9,.38,.3,'c48a5e',1,.0,None),'ceramic':('c9c4b4','bcb6a4',0,.24,.0,'8c8576',0,.0,None),'jar':('b3b39c','a3a48e',0,.34,.0,'8a8a78',0,.0,None),
 'lead':('70757a','5c6166',.6,.55,.2,'92979b',.8,.0,None),'lampg':('4f8c6a','447a5c',0,.2,.0,'447a5c',0,.0,None),'lampa':('c9983f','b98a35',0,.2,.0,'b98a35',0,.0,None),'lampr':('9a4238','873a31',0,.2,.0,'873a31',0,.0,None),
 'bakelite':('33291f','292019',0,.38,.2,'4d3f31',0,.0,None),'dialw':('c9c4b2','c2bca9',0,.4,.0,'b0a990',0,.0,None)})
def out(p,prof,mat,x,y,z,n=16,caps=True):      # turned part standing out of a front face, heights go towards the viewer
    p.push(x,y,z,rx=-90); p.lathe(prof,mat,n=n,caps=caps); p.pop()
def lamp(p,x,y,z,mat='lampg',r=.085):
    out(p,[(r*1.55,-.005),(r*1.55,.035),(r*1.0,.06)],'bolt',x,y,z,12,False); out(p,[(r*1.06,.03),(r*1.06,.085),(r*.7,.14),(0,.158)],mat,x,y,z,12,False)
def button(p,x,y,z,mat='black',r=.085):
    out(p,[(r*1.6,-.005),(r*1.6,.05),(r*1.0,.065)],'galv',x,y,z,12,False); out(p,[(r,.03),(r,.10),(0,.115)],mat,x,y,z,12,False)
def meter(p,x,y,z,s,img):                      # square flush meter
    p.box(x,y,z-.045,s,s,.11,'black',b=.03); p.plate(x,y,z-.098,s*.84,s*.84,img,t=.002,back=None)
def rmeter(p,x,y,z,r,img):                     # round meter
    out(p,[(r*1.22,-.01),(r*1.22,.05),(r*1.12,.08)],'dsteel',x,y,z,30,False); out(p,[(r*1.13,.06),(r*1.13,.15),(r*1.05,.19),(r*.95,.19),(r*.93,.13)],'black',x,y,z,30,False)
    out(p,[(r*.95,.10),(r*.95,.135),(0,.135)],'dialw',x,y,z,28,False); p.disc(x,y,z-.139,r*.935,img)
def isolator(p,x,y,z,s=.6,on=True):            # rotary handle: up = OFF, across to the viewer's right = ON
    p.box(x,y,z-.02,s,s,.05,'dsteel',b=.015); p.plate(x,y,z-.045,s*.95,s*.95,'iso',t=.002,back=None)
    out(p,[(s*.21,.03),(s*.21,.09),(s*.17,.12),(0,.12)],'black',x,y,z,18,False); p.push(x,y,z-.115,rz=0 if not on else 90); p.box(0,s*.10,0,s*.17,s*.62,.07,'black',b=.025); p.box(0,s*.33,-.036,s*.05,s*.12,.012,'yellow',b=0); p.pop()
def dhandle(p,x,y,z,w,o=.14,r=.032,vert=False,mat='galv'):
    p.push(x,y,z,rz=90 if vert else 0); h=w/2; p.tube([(-h,0,.01),(-h,0,-o*.6),(-h+.05,0,-o+r),(h-.05,0,-o+r),(h,0,-o*.6),(h,0,.01)],r,mat,7,caps=False)
    for s in(-1,1): out(p,[(r*2,-.005),(r*2,.03),(r*.9,.04)],'bolt',s*h,0,0,8,False)
    p.pop()
def eye(p,x,y,z): p.cyl(x,y+.03,z,.09,.07,'galv','y',12,b=.015); p.ring(x,y+.17,z,.085,.026,'galv','z',14,5)
def lever(p,x,y,z,s=1):                        # cabinet door handle on a backplate
    p.box(x,y,z-.015,.15*s,.62*s,.04,'dsteel',b=.012); p.cyl(x,y+.14*s,z-.06,.055*s,.08,'galv','z',12); p.box(x,y-.03*s,z-.105,.075*s,.46*s,.05,'black',b=.018); p.cyl(x,y-.22*s,z-.045,.03,.03,'brass','z',10) if s<0 else None
def prism(p,prof,x0,x1,mat):                   # closed (z,y) outline swept along x
    n=len(prof); v=[(x,y,z) for x in(x0,x1) for z,y in prof]; p._add(v,[tuple(range(n)),tuple(range(n,2*n))]+[(i,(i+1)%n,n+(i+1)%n,n+i) for i in range(n)],mat)
def loom(p,pts,r,ties=(),mat='cable'):
    p.tube(pts,r,mat,9,caps=False)
    for x,y,z,ax in ties: p.cyl(x,y,z,r*1.12,.035,'rope',ax,8)

@prop(tex=1024)
def RelayRack(p):          # fuse slot 6.0 x 7.1 x 3.2: open rack, mesh door over the relays, open cable bay on the right
    p.box(0,.15,.10,5.7,.30,2.86,'dsteel',b=.03)
    for s in(-1,1): p.box(s*2.87,3.52,.14,.12,6.46,2.90,'grey',b=.025); p.bolts([(s*2.93,y,z) for y in(.6,6.4) for z in(-1.0,1.3)],'%sx'%('-' if s<0 else '+'),.05)
    p.box(0,3.52,1.54,5.76,6.46,.10,'grey',b=.02); p.box(0,.36,.14,5.74,.10,2.88,'grey',b=0); p.box(0,6.80,.12,5.98,.12,2.96,'green',b=.03)
    p.box(0,3.5,.03,5.70,6.1,.06,'dgreen',b=0)                                     # mounting plate
    for y in(1.0,6.0):
        for x in(-2.6,2.6): p.box(x,y,.8,.14,.14,1.46,'dsteel',b=0)
    p.box(-.92,3.55,-1.22,.16,5.92,.15,'green',b=.02); p.box(0,6.62,-1.22,5.72,.24,.16,'green',b=.03); p.box(0,.50,-1.22,5.72,.20,.16,'green',b=.03)
    # relay rows
    X=lambda i,n,w=3.42: .97+w/2-w*(i+.5)/n
    for y,kind in((5.78,'a'),(4.86,'b'),(3.94,'a')):
        p.box(.97,y,-.025,3.55,.60,.05,'galv',b=0)
        for i in range(7):
            x=X(i,7); p.box(x,y,-.09,.38,.62,.10,'bakelite',b=0)
            if kind=='a': p.box(x,y+.03,-.36,.34,.46,.46,'black',b=.035); p.box(x,y+.10,-.593,.22,.11,.008,'dialw',b=0); p.box(x,y-.10,-.593,.12,.05,.012,'brass',b=0)
            else:
                p.cyl(x,y-.05,-.27,.12,.34,'copper','y',14); [p.box(x,y+k,-.27,.29,.03,.29,'bakelite',b=0) for k in(-.23,.13)]; p.box(x,y+.21,-.28,.24,.03,.32,'galv',b=0); p.box(x-.0,y+.21,-.44,.20,.16,.03,'galv',b=0); [p.box(x+k*.07,y+.27,-.36,.05,.08,.18,'brass',b=0) for k in(-1,1)]
            p.tube([(x,y-.30,-.10),(x,y-.44,-.14)],.018,'cable',4,caps=False)
        yy=y-.455; loom(p,[(2.55,yy,-.14),(-1.05,yy,-.14),(-1.22,yy-.03,-.14),(-1.32,yy-.16,-.16)],.055,[(x,yy,-.14,'x') for x in(2.2,1.2,.2,-.6)])
    y=2.86; p.box(.97,y,-.03,3.55,.86,.06,'galv',b=0)                              # contactors
    for i in range(4):
        x=X(i,4); p.box(x,y,-.24,.70,.84,.38,'bakelite',b=.03); p.box(x,y+.0,-.50,.58,.36,.18,'black',b=.03); p.box(x,y,-.60,.30,.12,.02,'dialw',b=0)
        for k in(-1,0,1):
            for s in(-1,1): p.box(x+k*.2,y+s*.31,-.445,.13,.16,.05,'brass',b=0); p.box(x+k*.2,y+s*.31,-.475,.06,.06,.03,'bolt',b=0)
    y=2.05; p.box(.97,y,-.04,3.5,.36,.08,'black',b=0)                              # terminal strip
    for i in range(18): x=X(i,18,3.4); p.box(x,y,-.13,.15,.30,.12,'dialw' if i%6 else 'yellow',b=0); p.box(x,y,-.195,.055,.20,.02,'brass',b=0)
    loom(p,[(2.55,1.70,-.16),(-1.05,1.70,-.16),(-1.32,1.55,-.18)],.075,[(x,1.70,-.16,'x') for x in(2.2,1.2,.2,-.6)])
    # cable bay
    loom(p,[(-1.32,6.55,-.20),(-1.32,4,-.20),(-1.32,1.35,-.20)],.125,[(-1.32,y,-.20,'y') for y in(6.2,5.6,5.05,4.6,4.15,3.7,3.1,2.6,2.1)])
    for x,m in((-1.95,'dialw'),(-2.5,'dialw')):
        p.box(x,4.1,-.05,.36,4.7,.10,'black',b=0)
        for i in range(22):
            y=6.25-i*.205; p.box(x,y,-.14,.28,.165,.10,m if i%8 else 'yellow',b=0); p.box(x,y,-.195,.18,.05,.02,'brass',b=0)
    for i in range(9): y=6.05-i*.5; p.tube([(-1.36,y-.12,-.26),(-1.52,y-.02,-.27),(-1.80,y,-.19)],.032,('cable','rope','lead')[i%3],6)
    for i in range(6): y=5.85-i*.75; p.tube([(-1.36,y-.16,-.30),(-1.62,y-.10,-.42),(-2.12,y-.10,-.42),(-2.36,y,-.19)],.028,('lead','cable')[i%2],6)
    p.box(-1.88,.98,-.42,1.66,.78,.86,'grey',b=.04); isolator(p,-1.55,.98,-.85,.52); p.plate(-2.28,.98,-.85,.58,.40,'danger',t=.012)
    p.tube([(-2.5,1.72,-.10),(-2.5,1.36,-.10)],.07,'galv',10,caps=False); p.tube([(-1.95,1.72,-.10),(-1.95,1.36,-.10)],.07,'galv',10,caps=False)
    # mesh door
    z=-1.36; x0,x1=-.80,2.80; xc=(x0+x1)/2; w=x1-x0
    for x in(x0+.09,x1-.09): p.box(x,3.56,z,.18,5.72,.09,'green',b=.02)
    for y,h in((6.33,.18),(2.18-.27,.18),(.79,.18)): p.box(xc,y,z,w-.02,h,.085,'green',b=.02)
    p.box(xc,1.35,z+.01,w-.30,1.0,.04,'green',b=0); p.louvres(xc,1.18,z-.01,1.7,.52,4,'green',.05); p.plate(xc,1.66,z-.01,.90,.28,'relays',t=.012)
    k=11
    for i in range(1,k): p.cyl(x0+.18+(w-.36)*i/k,4.12,z,.014,4.3,'galv','y',5)
    for i in range(1,14): p.cyl(xc,2.0+4.24*i/14,z-.014,.014,w-.3,'galv','x',5)
    for y in(1.3,3.6,5.9): p.hinge(x1+.03,y,z-.05,.36)
    lever(p,x0+.09,3.55,z-.045,.95)
    for x in(-2.4,-1.9,-1.4): gland(p,x,6.86,.7,.15)
    for x in(-2.4,2.4): eye(p,x,6.84,-.9)

@prop(tex=1024)
def MotorStarter(p):       # fuse slot: eight-way starter board, one drawer racked part out, cable way on the right
    p.box(0,.15,.20,5.76,.30,2.76,'dsteel',b=.03); p.box(0,3.52,.24,5.90,6.46,2.72,'grey',b=.05)
    p.box(0,6.92,.45,5.5,.36,1.9,'green',b=.05); p.bolts([(x,6.92,-.50) for x in(-2.5,-1.25,0,1.25,2.5)],'-z',.05)
    # cable way
    p.box(-2.44,3.54,-1.15,.84,6.24,.10,'green',b=.03); [p.hinge(-2.89,y,-1.20,.36) for y in(1.0,3.5,6.0)]; lever(p,-2.14,3.5,-1.20,.95); p.plate(-2.50,5.9,-1.20,.52,.35,'danger',t=.012); p.louvres(-2.5,1.0,-1.19,.5,.6,4,'green',.05)
    n=0
    for c,xc in enumerate((1.68,-.76)):
        for r_ in range(4):
            y=5.88-r_*1.56; n=c*4+r_+1; outb=.17 if n==6 else 0; z=-1.27-outb
            p.box(xc,y,-1.115,2.38,1.50,.03,'dark',b=0); p.box(xc,y,-1.10-outb/2+.0,2.26,1.38,.10+outb,'dsteel',b=0); p.box(xc,y,z+.06,2.34,1.46,.12,'green',b=.035)
            for sx in(-1,1): p.cyl(xc+sx*1.05,y+.60,z-.012,.045,.035,'bolt','z',6); p.cyl(xc+sx*1.05,y-.60,z-.012,.045,.035,'bolt','z',6)
            if n==4: p.plate(xc,y+.42,z,.62,.25,'spare',t=.012); p.louvres(xc,y-.12,z,1.5,.5,4,'green',.05)
            else:
                isolator(p,xc+.70,y+.13,z,.60,n not in(3,6)); meter(p,xc+.02,y+.20,z,.50,'ma' if n not in(3,6) else 'ma0')
                p.plate(xc+.02,y-.24,z,.52,.26,'pu%d'%n,t=.012,screws=False)
                lamp(p,xc-.50,y+.32,z,'lampg'); lamp(p,xc-.84,y+.32,z,'lampr'); button(p,xc-.50,y-.02,z,'lampg'); button(p,xc-.84,y-.02,z,'black')
            dhandle(p,xc,y-.53,z,.80,.13)
    for x in(-2.6,2.6): eye(p,x,6.72,.0)

def cell(p,x,y,z,flip,w=.58,h=1.06,d=1.5):     # lead-acid jar: cloudy jar, black lid, two posts, vent plug
    p.box(x,y+h/2,z,w,h,d,'jar',b=.045); p.box(x,y+h+.04,z,w*1.0,.10,d*.99,'black',b=.025); p.box(x,y+h*.80,z-d/2-.002,w*.72,.018,.008,'black',b=0); p.box(x,y+h*.62,z-d/2-.002,w*.72,.018,.008,'black',b=0)
    p.lathe([(.075,0),(.075,.06),(0,.08)],'dialw',x,y+h+.085,z,n=10,caps=False)
    for s in(-1,1): p.cyl(x,y+h+.11,z+s*.44,.10,.05,'lampr' if (s<0)==flip else 'black','y',10); p.lathe([(.06,0),(.06,.16),(0,.165)],'lead',x,y+h+.12,z+s*.44,n=10,caps=False)
@prop(tex=1024)
def BatteryCharger(p):     # fuse slot: two tiers of cells on a stand, charger cabinet above
    for sx in(-1,1):
        for z in(-1.42,1.42): p.box(sx*2.86,2.12,z,.16,4.24,.16,'dsteel',b=.02); p.box(sx*2.86,.03,z,.26,.06,.26,'dsteel',b=.012)
        for y in(.42,2.36,4.16): p.box(sx*2.86,y,0,.12,.16,2.72,'dsteel',b=.015)
    for y in(.42,2.36):
        for z in(-1.42,1.42): p.box(0,y,z,5.58,.18,.12,'dsteel',b=.02); p.bolts([(s*2.86,y,z+(-.08 if z<0 else .0)) for s in(-1,1)] if z<0 else [],'-z',.05)
        for z in(-.62,0,.62): p.box(0,y+.02,z,5.60,.14,.40,'wood',b=.02)
        p.box(0,y+.30,-.80,5.60,.12,.05,'wood',b=.012); p.box(0,y+.30,.80,5.60,.12,.05,'wood',b=.012)
        for s in(-1,1):
            for z in(-.80,.80): p.box(s*2.74,y+.18,z,.06,.36,.07,'dsteel',b=0)
        yy=y+.09
        for i in range(8):
            x=2.31-i*.66; cell(p,x,yy,0,(i%2==0)==(y>1))
            if i<7: p.box(x-.33,yy+1.06+.235,(-.44 if i%2 else .44),.80,.05,.13,'lead',b=0)
    for z in(-1.42,1.42): p.box(0,4.16,z,5.58,.16,.14,'dsteel',b=.02)
    p.box(0,4.27,.15,5.86,.07,2.86,'dsteel',b=.015)
    # inter-tier and charger leads (first cell front post, last cell back/front post)
    yt=2.36+.09+1.06; yb=.42+.09+1.06
    p.tube([(2.31,yt+.20,-.44),(2.31,yt+.36,-.44),(2.37,yt+.52,-.42),(2.39,4.25,-.40)],.05,'cable',8)
    p.tube([(-2.31,yt+.20,-.44),(-2.34,yt+.32,-.47),(-2.62,yt+.30,-.78),(-2.66,yt-.1,-1.02),(-2.66,yb+.75,-1.05),(-2.60,yb+.42,-.80),(-2.33,yb+.34,-.48),(-2.31,yb+.18,-.44)],.05,'cable',8)
    p.tube([(2.31,yb+.18,-.44),(2.34,yb+.34,-.47),(2.62,yb+.42,-.78),(2.66,yb+.75,-1.05),(2.66,3.72,-1.05),(2.64,3.95,-.90),(2.61,4.10,-.55),(2.60,4.25,-.40)],.05,'cable',8); [p.cyl(x,4.20,-.40,.085,.08,'brass','y',6) for x in(2.39,2.60)]
    # charger
    p.box(0,5.60,.42,5.30,2.56,2.32,'green',b=.07); p.box(0,6.92,.40,5.44,.08,2.40,'green',b=.025); p.box(0,5.64,-.755,4.92,2.20,.05,'green',b=.022)
    for y in(4.9,6.4): p.hinge(2.50,y,-.80,.34)
    lever(p,-2.22,5.62,-.78,.95)
    meter(p,1.55,5.95,-.78,1.0,'ma'); meter(p,.30,5.95,-.78,1.0,'mv'); p.plate(.92,5.16,-.78,.90,.25,'charger',t=.012)
    isolator(p,-1.10,6.0,-.78,.72); lamp(p,-.82,5.22,-.78,'lampg',.095); lamp(p,-1.38,5.22,-.78,'lampa',.095)
    p.louvres(.92,4.82,-.77,2.6,.36,3,'green',.05)
    p.plate(-2.02,4.86,-.78,.62,.50,'noflame',t=.012)
    for x in(-1.8,1.8): p.cyl(x,6.99,.4,.09,.08,'galv','y',12,b=.015)
    for s in(-1,1): p.push(s*2.655,5.6,.42,ry=s*-90); p.louvres(0,0,0,1.5,1.0,6,'green',.05); p.pop()

@prop(tex=1024)
def SwitchgearTall(p):     # cubicle slot 6.0 x 9.0 x 2.67: stepped metal-clad panel, draw-out breaker, cable box on the right
    mx=.62; mw=4.62
    p.box(0,.15,.16,5.9,.30,2.32,'dsteel',b=.03); p.box(mx,3.95,.20,mw,7.32,2.26,'grey',b=.06); p.box(mx,7.66,.17,mw+.12,.10,2.32,'dsteel',b=.025)
    p.box(mx,8.24,.36,3.1,1.10,1.5,'grey',b=.05); p.box(mx,8.86,.33,3.36,.12,1.76,'grey',b=.035); p.louvres(mx,8.25,-.38,2.6,.80,5,'grey',.06); [p.bolt(mx+s*1.42,y,-.39,'-z',.04) for s in(-1,1) for y in(7.85,8.65)]
    # cable box
    p.box(-2.32,2.92,.36,1.26,5.24,1.94,'green',b=.06); p.box(-2.32,2.92,-.63,1.04,4.7,.06,'green',b=.022); p.bolts([(-2.32+s*.44,y,-.655) for s in(-1,1) for y in(.72,2.2,3.6,5.1)],'-z',.05)
    for i,z in enumerate((-.12,.36,.84)):
        gland(p,-2.45,5.52,z,.17); p.tube([(-2.45,5.70,z)]+p.arc((-2.0,6.15,z),.45,180,90,'xy',6)+[(-1.66,6.60,z)],.115,'cable',12); p.push(-1.69,6.60,z,rz=90); p.cyl(0,.03,0,.20,.08,'dsteel','y',14,b=.015); p.cyl(0,.10,0,.15,.08,'brass','y',6); p.pop()
    p.plate(-2.32,4.40,-.655,.72,.48,'danger',t=.012)
    # breaker compartment
    f=-.93; p.box(mx,2.22,f-.03,4.24,3.62,.10,'dsteel',b=.03); p.box(mx,2.30,f-.10,3.72,3.20,.14,'green',b=.06); z=f-.17
    p.box(mx,.60,f-.10,3.5,.10,.20,'galv',b=.02)
    for s in(-1,1): dhandle(p,mx+s*1.50,2.75,z,1.05,.215,.045,True,'black'); p.bolts([(mx+s*1.62,y,z) for y in(.95,3.68)],'-z',.06); p.cyl(mx+s*1.25,.76,f-.18,.13,.12,'dsteel','x',16,b=.015)
    p.box(mx+.42,2.98,z-.02,1.16,.92,.07,'dsteel',b=.025); p.box(mx+.42,2.98,z-.06,.96,.72,.02,'glass',b=0); p.plate(mx+.42,2.98,z-.07,.62,.31,'tin',t=.006,screws=False); 
    # closing handle in its slot
    p.box(mx-.64,2.78,z-.02,.46,1.45,.07,'dsteel',b=.025); p.box(mx-.64,2.78,z-.055,.16,1.18,.012,'dark',b=0); p.push(mx-.64,3.05,z-.05,rx=0); p.cyl(0,0,-.03,.10,.09,'galv','z',16,b=.015); p.box(0,-.30,-.085,.11,.66,.06,'galv',b=.018); p.box(0,-.60,-.10,.17,.34,.10,'yellow',b=.035); p.pop()
    out(p,[(.20,-.01),(.20,.05),(.13,.07),(.13,.03)],'galv',mx+.75,1.75,z,20,False); p.cyl(mx+.75,1.75,z-.022,.135,.02,'dark','z',16); p.box(mx+.75,1.75,z-.035,.13,.13,.04,'bolt',b=.01)
    button(p,mx+.22,1.75,z,'lampg',.10); button(p,mx-.12,1.75,z,'black',.10); p.louvres(mx,1.18,z+.01,2.2,.42,3,'green',.05)
    # instrument door
    p.box(mx,5.18,f-.03,4.24,2.08,.10,'grey',b=.035); z=f-.08; rmeter(p,mx+1.22,5.30,z,.58,'g1'); [p.hinge(mx+2.16,y,z,.34) for y in(4.5,5.9)]
    p.plate(mx-.06,5.18,z,.50,1.66,'mimicv',t=.015); lamp(p,mx-.70,5.72,z,'lampr',.10); lamp(p,mx-1.08,5.72,z,'lampg',.10); lamp(p,mx-1.46,5.72,z,'lampa',.10)
    isolator(p,mx-1.08,5.0,z,.70); p.plate(mx-1.08,4.42,z,.80,.225,'incoming',t=.012); lever(p,mx-1.92,5.18,z,.9)
    # busbar chamber cover
    p.box(mx,6.95,f-.03,4.24,1.24,.10,'grey',b=.035); [p.box(mx+x,6.95,f-.085,.10,1.0,.05,'grey',b=.02) for x in(-1.3,0,1.3)]; p.bolts([(mx+s*1.98,y,f-.08) for s in(-1,1) for y in(6.47,7.43)],'-z',.06); p.plate(mx+.65,6.95,f-.08,.70,.26,'busa',t=.012)
    for s in(-1,1): eye(p,mx+s*2.0,7.70,.3)

@prop(tex=1024)
def ControlDesk(p):        # cubicle slot, 5.2 high: sloped desk, upstand with meters and mimic
    P=[(1.30,.25),(1.30,5.0),(.72,5.0),(.32,3.52),(-1.18,2.82),(-1.18,2.58),(-.72,2.44),(-.72,.25)]
    C=[(1.335,.10),(1.335,5.07),(.66,5.07),(.26,3.57),(-1.25,2.86),(-1.25,2.50),(-.80,2.36),(-.80,.10)]
    prism(p,P,-2.86,2.86,'green'); [prism(p,C,s*2.84 if s>0 else -2.98,2.98 if s>0 else -2.84,'grey') for s in(-1,1)]
    p.box(0,.15,.32,5.64,.30,1.90,'dsteel',b=.02); p.box(0,5.10,.93,5.98,.10,.80,'grey',b=.03); p.box(0,2.72,-1.20,5.66,.16,.08,'galv',b=.025)
    # upstand: origin at its foot, y up the face
    th=math.degrees(math.atan2(.40,1.48)); p.push(0,3.52,.32,rx=th)
    for i,g in enumerate(('ma','ma','mv')): meter(p,2.30-i*.86,.98,0,.72,g)
    p.box(-1.55,.98,-.03,2.10,.74,.08,'black',b=.025)                              # alarm windows
    for i in range(6):
        for j in range(2): p.box(-.70-i*.34,1.15-j*.34,-.075,.30,.30,.03,'lampa' if (i,j)==(4,0) else ('lampr' if (i,j)==(1,1) else 'dialw'),b=.01)
    p.plate(0,.33,0,3.0,.5625,'mimich',t=.015); [button(p,s*2.2-.0,.33,0,m,.09) for s,m in((-1,'black'),(1,'lampg'))]; p.pop()
    # desk top
    tz,ty=1.50,.70; L=math.hypot(tz,ty); p.push(0,2.82,-1.18,rx=math.degrees(math.atan2(tz,ty)))
    for i in range(6):
        x=2.25-i*.62; lamp(p,x+.13,1.38,0,'lampg',.075); lamp(p,x-.13,1.38,0,'lampr',.075); p.plate(x,1.12,0,.28,.14,'pu%d'%(i+1),t=.008,screws=False)
        out(p,[(.20,-.01),(.20,.03),(.17,.045)],'galv',x,.78,0,20); out(p,[(.13,.04),(.12,.12),(.10,.14),(0,.14)],'black',x,.78,0,18,False); p.push(x,.78,-.15,rz=(90 if i in(1,4) else 0)); p.box(0,.02,0,.07,.26,.06,'black',b=.02); p.box(0,.10,-.032,.02,.08,.008,'dialw',b=0); p.pop()
        button(p,x+.13,.38,0,'lampg',.075); button(p,x-.13,.38,0,'black',.075)
    p.box(-2.10,.92,-.02,1.10,1.10,.06,'dsteel',b=.02); isolator(p,-2.10,1.02,-.05,.70); p.plate(-2.10,.52,-.05,.60,.17,'pumps',t=.008,screws=False)
    p.box(0,.10,-.035,5.4,.05,.09,'galv',b=.015); p.pop()
    # pedestal: two doors and a recessed knee space panel
    for s in(-1,1):
        p.box(s*1.94,1.34,-.74,1.66,1.98,.07,'green',b=.025); p.louvres(s*1.94,.78,-.765,1.1,.5,4,'green',.05); lever(p,s*1.30,1.60,-.775,.75); [p.hinge(s*2.76,y,-.79,.28) for y in(.75,1.95)]
    p.box(0,1.34,-.73,2.0,1.98,.05,'dsteel',b=.02); p.bolts([(x,y,-.755) for x in(-.86,.86) for y in(.48,2.2)],'-z',.045); p.box(0,.62,-.80,2.0,.06,.14,'galv',b=.015) 

@prop(tex=1024)
def FusePanelV2(p):        # fuse slot: the three-fuse panel again, turned ceramic fuses in sprung copper clips
    p.box(0,.14,.16,5.80,.28,2.80,'dsteel',b=.03)
    for s in(-1,1):
        x=s*1.98; p.box(x,3.46,.22,1.94,6.40,2.76,'green',b=.06); p.box(x,3.46,-1.19,1.84,6.24,.10,'green',b=.035); z=-1.24
        [p.hinge(s*2.93,y,z-.0,.42) for y in(1.0,3.5,6.0)]; lever(p,s*1.30,3.45,z,1.1); p.cyl(s*1.30,2.94,z-.02,.05,.05,'brass','z',12,b=.01)
        p.louvres(x,1.02,z+.01,1.40,.85,6,'green',.055)
    p.plate(1.98,5.55,-1.24,.90,.60,'danger',t=.015); p.plate(-1.98,5.62,-1.24,.70,.28,'fp2',t=.015)
    p.box(0,3.46,.95,2.06,6.40,1.28,'green',b=0); p.box(0,3.46,-.06,2.04,5.70,.05,'bakelite',b=0)              # recess
    p.box(0,6.44,-.40,2.02,.42,1.44,'green',b=.03); p.box(0,.52,-.40,2.02,.48,1.44,'green',b=.03); p.plate(0,.52,-1.12,1.76,.36,'stripe',t=.012,screws=False)
    p.box(0,6.72,.20,5.96,.12,2.80,'green',b=.03)
    for s in(-1,1): p.box(s*.92,3.48,-.95,.10,5.44,.08,'galv',b=.015)
    p.box(0,6.80,.30,2.6,.05,.62,'dsteel',b=.012); [p.lathe([(.12,0),(.12,.05),(.085,.08),(.075,.20),(.0,.20)],m,x,6.82,.3,n=16,caps=False) for x,m in((-.9,'lead'),(-.3,'lead'),(.3,'lead'),(.9,'lead'))]; [eye(p,x,6.77,.3) for x in(-2.4,2.4)]
    p.push(0,0,-.35)
    for k in range(3):
        y=5.16-k*1.70
        if k: p.box(0,y+.85,-.18,1.80,.06,.92,'bakelite',b=.015)
        # body: one turned ceramic barrel, 32 sides
        p.lathe([(.27,-.50),(.315,-.46),(.34,-.36),(.34,.36),(.315,.46),(.27,.50)],'ceramic',0,y,-.42,n=30,caps=False)
        for s in(-1,1):
            c=[(.0,.62),(.235,.62),(.27,.585),(.27,.43)]; p.lathe([(r,h*s) for r,h in c],'copper',0,y,-.42,n=30,caps=False)
            yc=y+s*.555; p.push(0,yc,-.42,ry=24); p.lathe([(.268,-.06),(.315,-.06),(.315,.06),(.268,.06),(.268,-.06)],'copper',n=22,caps=False,arc=.63); p.pop()
            for t in(-1,1): p.push(0,yc,-.42,ry=0); p.box(t*.295,0,-.16,.055,.13,.14,'copper',b=.012,ry=t*18); p.pop()
            p.box(0,yc,-.05,.26,.12,.16,'copper',b=.012); p.box(0,yc,.03,1.10,.15,.05,'copper',b=.015); p.bolts([(t*.42,yc,.0) for t in(-1,1)],'-z',.05,'brass')
            for t in(-1,1): p.push(t*.42,yc,.055,rx=90); p.lathe([(.10,0),(.125,.06),(.09,.11),(.11,.21)],'ceramic',n=12,caps=False); p.pop()
    for t in(-1,1): p.tube([(t*.72,6.2,.12),(t*.72,.8,.12)],.045,'cable',8,caps=False); [p.box(t*.62,5.16-k*1.70+t*.555,.075,.26,.07,.05,'copper',b=.01) for k in range(3)]
    p.pop()
