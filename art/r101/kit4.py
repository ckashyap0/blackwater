# R105: the hook job, the fuse, the pumps' wheels. Same axes as kit.py
import random
from geo import *
R={}
def item(f): R[f.__name__]=f; return f
@item
def Flywheel():
    # turns about its own z axis, origin at the hub
    I=Item('Flywheel'); I.lathe('Red',[(1.02,-.16),(1.3,-.16),(1.34,-.1),(1.34,.1),(1.3,.16),(1.02,.16)],36,M=RX(90)); I.lathe('Steel',[(0,-.24),(.3,-.24),(.34,-.16),(.34,.16),(.3,.24),(0,.24)],24,M=RX(90))
    for a in range(0,360,60): I.extrude('Red',[(-.06,.25),(.06,.25),(.05,1.06),(-.05,1.06)],-.1,.1,M=RZ(a))
    for a in range(30,390,60): I.lathe('Dark',[(0,.22),(.045,.22),(.045,.28),(0,.28)],6,M=RZ(a)@T(.2,0,0)@RX(90))
    return I
@item
def FuseBox():
    # on a wall or a pillar: open steel box, two spare fuses in clips (front = +z)
    I=Item('FuseBox'); I.box('Grey',-.85,.85,-1.05,1.05,0,.08,.02)
    for x in (-.85,.79): I.box('Grey',x,x+.06,-1.05,1.05,0,.5,.0)
    for y in (-1.05,.99): I.box('Grey',-.85,.85,y,y+.06,0,.5,.0)
    I.box('Grey',-.03,1.68,-1.05,1.05,-.03,.03,.01,M=T(-.85,0,.5)@RY(-118))
    for y in (-.45,.45):
        for x in (-.42,.42): I.box('Brass',x-.06,x+.06,y-.12,y+.12,.08,.3,.02)
    for y in (-.5,.5): I.lathe('Steel',[(0,0),(.06,0),(.06,.14),(0,.14)],8,M=T(-.88,y,.44)@RX(0))
    return I
def fuse(I,y,z): 
    I.lathe('Cream',[(0,-.34),(.13,-.34),(.13,.34),(0,.34)],16,M=T(0,y,z)@RZ(90)); 
    for s in (-1,1): I.lathe('Brass',[(0,-.12),(.15,-.12),(.15,.12),(0,.12)],16,M=T(s*.42,y,z)@RZ(90))
@item
def Fuse():
    I=Item('Fuse'); fuse(I,.45,.26); return I
@item
def HookStand():
    # stands at a pool's edge: a frame, a hand winch and a rope going down into the water (front = +z = the water)
    I=Item('HookStand')
    for x in (-1.1,1.1):
        I.tube('Yellow',[(x,0,-1.1),(x,3.6,.2),(x,0,1.0)],.11,10); I.box('Dark',x-.35,x+.35,0,.08,-1.4,-.8,.02); I.box('Dark',x-.35,x+.35,0,.08,.7,1.25,.02)
    I.tube('Yellow',[(-1.1,3.6,.2),(1.1,3.6,.2)],.12,10); I.tube('Yellow',[(-1.1,1.5,-.55),(1.1,1.5,-.55)],.08,8)
    I.tube('Steel',[(-1.1,2.2,-.3),(1.1,2.2,-.3)],.1,10)
    I.tube('Yellow',[(0,3.6,.2),(0,4.3,1.5),(0,4.35,2.9)],.13,10); I.lathe('Steel',[(0,-.08),(.12,-.08),(.26,-.12),(.26,.12),(.12,.08),(0,.08)],18,M=T(0,4.2,2.95)@RZ(90))
    return I
@item
def Winch():
    # the drum and its crank, origin on the axle, turns about x
    I=Item('Winch'); I.lathe('Rope',[(0,-.6),(.34,-.6),(.38,-.3),(.34,0),(.38,.3),(.34,.6),(0,.6)],20,M=RZ(90))
    for x in (-.68,.68): I.lathe('Steel',[(0,-.05),(.5,-.05),(.5,.05),(0,.05)],22,M=T(x,0,0)@RZ(90))
    I.box('Steel',1.2,1.32,-.12,.95,-.09,.09,.02); I.lathe('Red',[(0,0),(.12,0),(.14,.25),(.11,.55),(0,.55)],12,M=T(1.32,.85,0)@RZ(-90)); I.lathe('Dark',[(0,-.1),(.16,-.1),(.16,.1),(0,.1)],12,M=T(1.22,0,0)@RZ(90))
    return I
@item
def Clog():
    # what comes up: branches, a net, sacking, rope. Nothing in it is anything
    I=Item('Clog'); r=random.Random(21)
    for _ in range(26):
        a=r.uniform(0,6.28); l=r.uniform(.9,2); y=r.uniform(-.7,.7); p=(cos(a)*r.uniform(0,.5),y,sin(a)*r.uniform(0,.5)); d=(cos(a+r.uniform(-1,1))*l,r.uniform(-.8,.6),sin(a+r.uniform(-1,1))*l)
        q=[(p[0]+d[0]*k,p[1]+d[1]*k+.12*sin(k*5),p[2]+d[2]*k) for k in (0,.35,.7,1)]; I.tube('Root',q,r.uniform(.03,.09),5)
    def f(u,v): a=2*pi*u; b=pi*v; q=1+.16*sin(3*a+2*b)+.1*sin(7*b+a); return (1.05*q*sin(b)*cos(a),.85*q*cos(b)-.05,.95*q*sin(b)*sin(a))
    I.grid('Silt',f,20,10)
    for k in range(5): h=-.7+k*.35; I.tube('Rope',[(1.14*cos(t*.5)*(1-.25*h*h),h+.08*sin(t*1.7),1.04*sin(t*.5)*(1-.25*h*h)) for t in range(14)],.05,5)
    I.tube('Rope',[(0,.75,0),(.05,1.4,0),(0,2.2,0)],.06,6); return I
