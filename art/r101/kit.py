# Floor 2 kit (R101, the Clearwell). Roblox axes, studs. Every item: y=0 is the floor (or z=0 the wall), front = +Z.
from geo import *
R={}
def item(f): R[f.__name__]=f; return f
def ring(I,k,r,t,y,c=(0,0),seg=28,rs=8,axis='y'):
    P=[]
    for i in range(seg+1):
        a=2*pi*i/seg
        P.append((c[0]+r*sin(a),y,c[1]+r*cos(a)) if axis=='y' else (c[0]+r*sin(a),c[1]+r*cos(a),y))
    I.tube(k,P,t,rs,cap=False)
def bolts(I,k,r,n,z,s=.09,c=(0,0),d=.08):
    for i in range(n):
        a=2*pi*(i+.5)/n; M=T(c[0]+r*sin(a),c[1]+r*cos(a),z)@RX(90); I.lathe(k,[(0,0),(s,0),(s,d),(0,d)],6,M=M)
def cyl(I,k,prof,M,seg=28): I.lathe(k,prof,seg,M=M)
def pipeflange(I,k,b,r,M,seg=28):
    I.lathe(k,[(r,-.16),(r*1.32,-.16),(r*1.32,.16),(r,.16)],seg,M=M)
    for i in range(8):
        a=2*pi*(i+.5)/8; I.lathe(b,[(0,-.24),(.07,-.24),(.07,.24),(0,.24)],6,M=M@T(r*1.17*sin(a),0,r*1.17*cos(a)))
@item
def Column():
    I=Item('Column')
    I.lathe('Conc',[(2.3,0),(2.3,.5),(2.1,.8),(1.6,1.1),(1.5,1.3)]+[p for y in (6,12,18,24) for p in ((1.5,y-.04),(1.44,y),(1.5,y+.04))]+[(1.5,29.6),(1.58,29.8),(1.58,30.1),(1.7,30.7),(2.1,31.9),(2.9,33.2),(4.2,34.4),(4.6,34.6),(4.6,34.9)],28)
    I.box('Conc',-5,5,34.9,36,-5,5,.06); return I
@item
def Headstock():
    I=Item('Headstock')
    I.lathe('Green',[(1.0,0),(1.0,.18),(.62,.3),(.42,.7),(.36,1.8),(.44,2.3),(.7,2.5),(.7,3.0),(.5,3.2),(.3,3.25),(0,3.25)],24)
    for i in range(8):
        a=2*pi*(i+.5)/8; I.lathe('Steel',[(0,.18),(.08,.18),(.08,.28),(0,.28)],6,c=(.86*sin(a),0,.86*cos(a)))
    I.lathe('Steel',[(0,3.2),(.13,3.2),(.13,5.2),(0,5.25)],12)
    I.box('Brass',-.28,.28,2.55,2.95,.66,.74,.02); return I
@item
def Wheel():
    I=Item('Wheel'); ring(I,'Red',1.15,.1,0); I.lathe('Red',[(0,-.18),(.26,-.18),(.26,.18),(0,.18)],16)
    for i in range(5):
        a=2*pi*i/5; I.tube('Red',[(.2*sin(a),0,.2*cos(a)),(1.12*sin(a),0,1.12*cos(a))],.075,8,cap=False)
    I.lathe('Steel',[(0,.18),(.12,.18),(.12,.32),(0,.34)],6); return I
@item
def BigWheel():
    I=Item('BigWheel'); ring(I,'Red',1.7,.13,0,seg=36); I.lathe('Red',[(0,-.24),(.36,-.24),(.36,.24),(0,.24)],18)
    for i in range(6):
        a=2*pi*i/6; I.tube('Red',[(.3*sin(a),0,.3*cos(a)),(1.66*sin(a),0,1.66*cos(a))],.1,8,cap=False)
    I.tube('Steel',[(1.7,0,0),(1.7,.75,0)],.11,10); return I
@item
def LampSwitch():
    I=Item('LampSwitch'); I.box('Grey',-.55,.55,-.8,.8,0,.5,.07,2); I.box('Grey',-.45,.45,-.7,.7,.5,.58,.03)
    for x in (-.4,.4):
        for y in (-.64,.64): I.lathe('Steel',[(0,0),(.05,0),(.05,.05),(0,.05)],6,M=T(x,y,.58)@RX(90))
    I.tube('Steel',[(0,.8,.25),(0,9.4,.25)],.1,10); I.tube('Steel',[(0,-.8,.25),(0,-1.1,.25)],.13,10)
    for y in (3,6,9): I.box('Steel',-.22,.22,y-.06,y+.06,0,.38,.02)
    I.box('Dark',-.12,.12,-.32,.32,.56,.62,.02); return I
@item
def Lever():
    I=Item('Lever'); I.box('Steel',-.07,.07,0,.55,-.05,.05,.02); I.lathe('Red',[(0,.5),(.11,.52),(.14,.66),(.09,.8),(0,.84)],14); return I
@item
def Bulkhead():
    I=Item('Bulkhead'); I.lathe('Grey',[(0,0),(.62,0),(.62,.22),(.5,.3)],24,M=RX(90))
    I.lathe('Glow',[(.46,.24),(.44,.5),(.3,.74),(0,.82)],20,M=RX(90))
    for i in range(4):
        a=pi*i/4; I.tube('Dark',[(.55*cos(a),.55*sin(a),.26),(.52*cos(a),.52*sin(a),.6),(.3*cos(a),.3*sin(a),.86),(0,0,.92),(-.3*cos(a),-.3*sin(a),.86),(-.52*cos(a),-.52*sin(a),.6),(-.55*cos(a),-.55*sin(a),.26)],.035,6)
    ring(I,'Dark',.5,.035,.62,axis='z',seg=24,rs=6); return I
@item
def Batten():
    I=Item('Batten'); I.box('Grey',-2.6,2.6,-.28,0,-.34,.34,.05)
    for z in (-.16,.16): I.tube('Glow',[(-2.4,-.4,z),(2.4,-.4,z)],.1,10)
    for x in (-2.5,2.5): I.box('Grey',x-.09,x+.09,-.55,-.05,-.32,.32,.04)
    return I
@item
def Intercom():
    I=Item('Intercom'); I.box('Grey',-.8,.8,-1.15,1.15,0,.42,.1,2); I.box('Dark',-.62,.62,.05,.9,.4,.46,.02)
    for i in range(7): I.box('Steel',-.56,.56,.13+i*.11,.18+i*.11,.44,.5,.01)
    I.lathe('Red',[(0,.42),(.2,.42),(.2,.54),(.14,.58),(0,.58)],18,M=T(.3,-.6,0)@RX(90)); ring(I,'Steel',.25,.035,.45,c=(.3,-.6),axis='z',seg=20,rs=6)
    I.lathe('Lamp',[(0,.42),(.12,.42),(.12,.52),(0,.6)],14,M=T(-.35,-.6,0)@RX(90)); I.tube('Steel',[(0,1.15,.2),(0,7.8,.2)],.09,8); return I
@item
def Rail():
    I=Item('Rail')
    for x in (-4,0,4): I.tube('Yellow',[(x,0,0),(x,3.4,0)],.1,10); I.box('Steel',x-.26,x+.26,0,.08,-.26,.26,.02)
    for y in (1.85,3.4): I.tube('Yellow',[(-4,y,0),(4,y,0)],.1,10)
    I.box('Yellow',-4,4,.05,.55,-.04,.04,.01); return I
@item
def Stair():
    # climbs 17.7 over 24 along -z -> foot at z=0,y=0; head at z=24,y=17.7
    I=Item('Stair'); H,L=17.7,24.; n=20
    for s in (-3,3):
        k=.95
        I._add('Steel',[(s-.1,-.0,-.2),(s-.1,k,-.2),(s-.1,H,L),(s-.1,H-k*1.1,L),(s+.1,0,-.2),(s+.1,k,-.2),(s+.1,H,L),(s+.1,H-k*1.1,L)],[(0,1,2,3),(7,6,5,4),(0,4,5,1),(1,5,6,2),(2,6,7,3),(3,7,4,0)])
        P=[(s,3.5+H*t,L*t) for t in (0,.25,.5,.75,1)]; I.tube('Yellow',P,.1,10); I.tube('Yellow',[(p[0],p[1]-1.6,p[2]) for p in P],.08,8)
        for p in P: I.tube('Yellow',[(p[0],p[1]-3.1,p[2]),p],.09,8)
    for i in range(1,n):
        y=H*i/n; z=L*i/n; I.box('Tread',-2.9,2.9,y-.12,y,z-.6,z+.62,.03); I.box('Yellow',-2.9,2.9,y-.02,y+.02,z-.62,z-.5,.01)
    return I
@item
def Cylinder():
    # chlorine ton container lying along z, on a cradle; valve end at +z
    I=Item('Cylinder'); r=1.45; M=T(0,2.35,0)@RX(90)
    I.lathe('Tank',[(0,-3.55),(.9,-3.6),(1.3,-3.75),(r,-3.9),(r,-3.4),(r,3.4),(r,3.9),(1.3,3.75),(.9,3.6),(0,3.55)],32,M=M)
    for y in (-2.2,0,2.2): I.lathe('Yellow' if y==0 else 'Tank',[(r,y-.22),(r+.06,y-.2),(r+.06,y+.2),(r,y+.22)],32,M=M)
    for z in (-2.4,2.4):
        I.box('Steel',-1.7,1.7,0,.35,z-.3,z+.3,.03)
        for x in (-1.3,1.3): I.box('Steel',x-.25,x+.25,.35,1.55,z-.25,z+.25,.04)
    for x in (-.0,): I.lathe('Brass',[(0,0),(.16,0),(.16,.5),(.22,.52),(.22,.75),(0,.78)],12,M=T(x,2.95,3.5)@RX(90))
    I.tube('Copper',[(0,2.95,4.1),(0,3.3,4.6),(0,4.6,4.7),(0,6.2,4.7),(0,6.6,4.7)],.07,8); return I
@item
def ValveKey():
    I=Item('ValveKey'); ring(I,'Red',.42,.06,0,axis='z',seg=20)
    for a in (0,pi/2): I.tube('Red',[(-.4*cos(a),-.4*sin(a),0),(.4*cos(a),.4*sin(a),0)],.05,6)
    I.lathe('Brass',[(0,-.12),(.12,-.12),(.12,.14),(0,.16)],10,M=RX(90)); return I
@item
def Chlorinator():
    I=Item('Chlorinator'); I.box('Cream',-2.2,2.2,0,7,0,1.5,.12,2); I.box('Grey',-1.95,1.95,3.1,6.7,1.5,1.6,.04)
    for x in (-1.2,0,1.2):
        I.lathe('Glass',[(0,3.6),(.2,3.6),(.2,5.9),(0,5.9)],14,c=(x,0,1.85)); I.lathe('Brass',[(0,3.35),(.27,3.35),(.27,3.62),(0,3.62)],14,c=(x,0,1.85)); I.lathe('Brass',[(0,5.88),(.27,5.88),(.27,6.15),(0,6.15)],14,c=(x,0,1.85))
    I.box('Dark',-.75,.75,.9,2.7,1.48,1.62,.05)
    for x in (-1.6,1.6): I.tube('Copper',[(x,7,.7),(x,13.5,.7)],.12,8)
    return I
@item
def BigLever():
    I=Item('BigLever'); I.box('Steel',-.12,.12,0,1.7,-.08,.08,.03); I.lathe('Red',[(0,1.6),(.17,1.62),(.2,1.9),(.17,2.3),(0,2.34)],16); I.lathe('Steel',[(0,-.2),(.24,-.2),(.24,.2),(0,.2)],16,M=RZ(90)@T(0,0,0)@RX(0)); return I
@item
def Shower():
    I=Item('Shower'); I.tube('Yellow',[(0,0,.35),(0,10.2,.35),(0,10.6,.6),(0,10.7,1.4),(0,10.7,2.2)],.16,12)
    I.lathe('Yellow',[(.12,10.7),(.2,10.5),(.75,10.2),(.8,10.05),(0,10.05)],24,c=(0,0,2.2)); I.box('Steel',-.5,.5,0,.1,-.1,.8,.02)
    for y in (3,7): I.box('Steel',-.3,.3,y-.1,y+.1,0,.4,.02)
    I.box('Conc',-2.4,2.4,0,.35,-.0,.25,.04); I.box('Conc',-2.4,2.4,0,.35,4.35,4.6,.04); I.box('Conc',-2.4,-2.15,0,.35,.25,4.35,.04); I.box('Conc',2.15,2.4,0,.35,.25,4.35,.04)
    I.lathe('Steel',[(0,0),(.4,0),(.4,.06),(0,.06)],16,c=(0,0,2.2)); return I
@item
def Pump():
    # split-case pump: shaft along z, motor at -z, suction/discharge along x
    I=Item('Pump'); I.box('Conc',-2.6,2.6,0,1.1,-5.6,3.4,.08); I.box('Dark',-2,2,1.1,1.4,-5.2,3,.04); y=3.5
    I.lathe('Blue',[(0,-1.5),(.9,-1.5),(1.25,-1.2),(1.9,-.8),(2.1,-.35),(2.1,.35),(1.9,.8),(1.25,1.2),(.9,1.5),(0,1.5)],32,M=T(0,y,1)@RX(90))
    I.box('Blue',-2.45,2.45,y-.16,y+.16,-.1,2.1,.04)
    for x in (-1.6,1.6): I.box('Blue',x-.35,x+.35,1.35,y,0,2,.06)
    for s in (-1,1): I.lathe('Blue',[(1.0,1.7),(1.0,2.6)],24,M=T(0,y-.5,1)@RZ(-90*s)); pipeflange(I,'Blue','Steel',1.0,T(0,y-.5,1)@RZ(-90*s)@T(0,2.6,0),24)
    I.lathe('Steel',[(0,-3.5),(.26,-3.5),(.26,3.6),(0,3.6)],14,M=T(0,y,0)@RX(90))
    I.lathe('Yellow',[(.62,-.95),(.62,.95)],20,a0=-pi*.6,a1=pi*.6,M=T(0,y,-1.35)@RX(90)@RY(180))
    I.lathe('Grey',[(0,-1.7),(1.2,-1.7),(1.45,-1.5),(1.45,1.3),(1.5,1.35),(1.5,1.9),(1.2,2.05),(0,2.05)],32,M=T(0,y,-3.9)@RX(-90))
    for i in range(22):
        a=2*pi*i/22; I.box('Grey',-.05,.05,1.4,1.68,-1.4,1.2,.01,M=T(0,y,-3.9)@RZ(360*i/22))
    I.box('Grey',1.1,2.0,y+.1,y+1.2,-4.4,-3.2,.08); 
    for z in (-5,-2.9): I.box('Grey',-1.3,1.3,1.35,y-1.1,z-.25,z+.25,.05)
    I.lathe('Brass',[(0,0),(.12,0),(.12,.5),(.3,.8),(.34,1.0),(.28,1.0),(0,.7)],14,c=(0,y+2,1)); return I
@item
def Starter():
    I=Item('Starter'); I.box('Grey',-1.1,1.1,0,6.2,-.6,.6,.08,2); I.box('Grey',-.95,.95,.5,5.9,.6,.7,.04); I.box('Dark',-.6,.6,4.2,5.3,.68,.75,.03)
    ring(I,'Steel',.27,.04,.76,c=(0,3.2),axis='z',seg=20,rs=6); I.tube('Steel',[(0,6.2,0),(0,15.7,0)],.16,10); I.box('Steel',.8,.9,2.6,3.3,.7,.82,.02); return I
@item
def Button():
    I=Item('Button'); I.lathe('Lamp',[(0,0),(.24,0),(.24,.14),(.18,.2),(0,.2)],20,M=RX(90)); return I
@item
def Inlet():
    I=Item('Inlet'); M=RX(90)
    I.lathe('Rust',[(5.2,-1),(5.2,1.2),(6.1,1.2),(6.1,1.9),(4.6,1.9),(4.4,1.2),(4.4,-1)],40,M=M)
    for i in range(20):
        a=2*pi*(i+.5)/20; I.lathe('Steel',[(0,1.9),(.2,1.9),(.2,2.15),(0,2.15)],6,M=M@T(5.6*sin(a),0,5.6*cos(a)))
    for x in (-3,-1.5,0,1.5,3):
        h=(4.4**2-x*x)**.5; I.tube('Rust',[(x,-h,.6),(x,h,.6)],.13,8)
    I.tube('Rust',[(-4.4,0,.6),(4.4,0,.6)],.13,8); return I
@item
def Door():
    I=Item('Door')
    I.box('Dark',-3.5,-3,0,9.5,-.65,.65,.05); I.box('Dark',3,3.5,0,9.5,-.65,.65,.05); I.box('Dark',-3.5,3.5,9,9.5,-.65,.65,.05); return I
@item
def Gauge():
    I=Item('Gauge'); I.box('Cream',-.7,.7,0,13.6,0,.12,.02)
    for i in range(28): w=.62 if i%4==0 else .32; I.box('Dark',-.62,-.62+w,.25+i*.48,.35+i*.48,.1,.16,0)
    return I
@item
def Lifebuoy():
    I=Item('Lifebuoy'); r=.95
    for i in range(8):
        P=[]
        for j in range(7):
            a=2*pi*(i+j/6)/8; P.append((r*sin(a),r*cos(a),.3))
        I.tube('Red' if i%2 else 'Cream',P,.27,12,cap=False)
    I.tube('Rope',[(1.27*sin(2*pi*j/32)*(1+.05*cos(8*pi*j/32)),1.27*cos(2*pi*j/32)*(1+.05*cos(8*pi*j/32)),.3) for j in range(33)],.045,6,cap=False); I.box('Steel',-.12,.12,.75,1.2,0,.35,.03); return I
@item
def Bench():
    I=Item('Bench')
    for z in (-.55,0,.55): I.box('Wood',-3,3,1.75,1.95,z-.24,z+.24,.04)
    for x in (-2.4,2.4): I.tube('Dark',[(x,0,-.7),(x,1.75,-.55),(x,1.75,.55),(x,0,.7)],.09,8)
    return I
@item
def Extinguisher():
    I=Item('Extinguisher'); I.lathe('Red',[(0,0),(.36,0),(.4,.08),(.4,1.7),(.3,1.95),(.12,2.05),(0,2.05)],22,c=(0,0,.5)); I.box('Dark',-.08,.08,2.0,2.3,.3,.9,.03); I.tube('Dark',[(.1,2.15,.6),(.42,2.0,.75),(.46,1.2,.8),(.4,.6,.78)],.06,8); I.box('Steel',-.3,.3,1.2,1.35,0,.14,.02); return I
@item
def WallPipe():
    I=Item('WallPipe'); I.tube('Blue',[(-8,0,1.1),(8,0,1.1)],.62,18,cap=False)
    for x in (-8,8): pipeflange(I,'Blue','Steel',.62,T(x,0,1.1)@RZ(90),20)
    for x in (-4,4): I.box('Steel',x-.15,x+.15,-.95,-.65,0,1.5,.03); I.box('Steel',x-.2,x+.2,-1.3,.9,0,.12,.02); I.lathe('Steel',[(.62,-.12),(.7,-.12),(.7,.12),(.62,.12)],18,M=T(x,0,1.1)@RZ(90))
    return I
@item
def PipeRise():
    I=Item('PipeRise'); I.tube('Blue',[(0,0,0),(0,9.5,0)],1.0,20,cap=False); pipeflange(I,'Blue','Steel',1.0,T(0,.2,0),24); pipeflange(I,'Blue','Steel',1.0,T(0,9.3,0),24); return I

@item
def FloodDoor():
    I=Item('FloodDoor'); I.box('Dark',-7.4,7.4,0,11,-.25,.25,.05)
    for z,a,b in ((1,.25,.55),(-1,-.55,-.25)):
        for y in (.35,2.9,5.5,8.1,10.65): I.box('Grey',-7.3,7.3,y-.22,y+.22,a,b,.05)
        for x in (-7.1,-3.6,0,3.6,7.1): I.box('Grey',x-.2,x+.2,.1,10.9,a,b-.04 if z>0 else b,.05)
        for x in (-5.3,-1.8,1.8,5.3):
            for y in (1.6,4.2,6.8,9.4):
                for q in (-1.2,1.2): I.lathe('Steel',[(0,0),(.12,0),(.1,.1),(0,.13)],8,M=T(x+q,y,.25*z)@RX(90*z))
    I.box('Rubber',-7.3,7.3,-.12,.06,-.2,.2,.03); I.box('Yellow',-7.35,7.35,.62,1.25,.25,.29,.0); I.box('Yellow',-7.35,7.35,.62,1.25,-.29,-.25,.0); return I
@item
def DoorGear():
    # on a wall (z=0), wheel axis = z
    I=Item('DoorGear'); I.box('Grey',-1,1,-1.2,1.2,0,.7,.1,2); I.lathe('Steel',[(0,.6),(.3,.6),(.3,.95),(.16,1.0),(.16,1.75),(0,1.8)],16,M=RX(90))
    I.tube('Steel',[(-1,0,.35),(-2.6,0,.35)],.16,10); I.box('Brass',-.5,.5,.75,1.0,.69,.74,.01); return I
