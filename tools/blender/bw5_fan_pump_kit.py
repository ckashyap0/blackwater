# BlackWater R75: extract fan, fan starter, header priming pump. Coordinates are Studio's (authored), 1 unit = 1 stud.
import bpy,bmesh,math,sys
from mathutils import Vector as V, Matrix, Quaternion
B={}
bpy.ops.wm.read_factory_settings(use_empty=True)
def P(v): return V((v[0],-v[2],v[1]))
def bm(k):
    if k not in B: B[k]=bmesh.new()
    return B[k]
def add(k,src,mat=None):
    me=bpy.data.meshes.new('t')
    if mat: src.transform(mat)
    bmesh.ops.recalc_face_normals(src,faces=src.faces); src.to_mesh(me); src.free(); bm(k).from_mesh(me); bpy.data.meshes.remove(me)
def basis(a,b):
    a,b=P(a),P(b); d=b-a; return Matrix.Translation(a)@d.to_track_quat('Z','Y').to_matrix().to_4x4(), d.length
def box(k,c,s,bev=.02,rot=None,seg=2):
    t=bmesh.new(); bmesh.ops.create_cube(t,size=1); bmesh.ops.scale(t,verts=t.verts,vec=(s[0],s[2],s[1]))
    if bev: bmesh.ops.bevel(t,geom=t.edges[:],offset=min(bev,min(s)*.45),segments=seg,profile=.5,affect='EDGES')
    M=Matrix.Translation(P(c))
    if rot: M=M@Matrix.Rotation(rot[1],4,P(rot[0]))
    add(k,t,M)
def lathe(k,a,b,prof,seg=32):
    # prof: (radius, 0..1 along a->b) ; closed at ends when radius 0
    M,L=basis(a,b); t=bmesh.new(); rings=[]
    for r,h in prof:
        if r<1e-5: rings.append([t.verts.new((0,0,h*L))])
        else: rings.append([t.verts.new((r*math.cos(2*math.pi*i/seg),r*math.sin(2*math.pi*i/seg),h*L)) for i in range(seg)])
    for x,y in zip(rings,rings[1:]):
        for i in range(seg):
            j=(i+1)%seg
            if len(x)==1 and len(y)==1: continue
            if len(x)==1: t.faces.new((x[0],y[i],y[j]))
            elif len(y)==1: t.faces.new((x[i],x[j],y[0]))
            else: t.faces.new((x[i],x[j],y[j],y[i]))
    add(k,t,M)
def cyl(k,a,b,r,seg=24,c=.02):
    L=(V(b)-V(a)).length; c=min(c,r*.4,L*.4); lathe(k,a,b,[(0,0),(r-c,0),(r,c/L),(r,1-c/L),(r-c,1),(0,1)],seg)
def torus(k,c,ax,R,r,seg=48,m=8,arc=None):
    a=V(c); M,_=basis(a,a+V(ax)); t=bmesh.new(); g=[]
    for i in range(seg):
        u=2*math.pi*i/seg; g.append([t.verts.new(((R+r*math.cos(2*math.pi*j/m))*math.cos(u),(R+r*math.cos(2*math.pi*j/m))*math.sin(u),r*math.sin(2*math.pi*j/m))) for j in range(m)])
    for i in range(seg):
        for j in range(m): t.faces.new((g[i][j],g[(i+1)%seg][j],g[(i+1)%seg][(j+1)%m],g[i][(j+1)%m]))
    add(k,t,M)
def pipe(k,pts,r,bend=.35,seg=16):
    pts=[V(p) for p in pts]; path=[pts[0]]
    for a,b,c in zip(pts,pts[1:],pts[2:]):
        u=(a-b).normalized(); w=(c-b).normalized(); d=min(bend,(a-b).length*.49,(c-b).length*.49)
        for i in range(7):
            s=i/6; path.append((b+u*d)*(1-s)**2+b*2*s*(1-s)+(b+w*d)*s*s)
    path.append(pts[-1]); path=[P(p) for p in path]; t=bmesh.new(); prev=None; n=None; first=None
    for i,p in enumerate(path):
        d=((path[min(i+1,len(path)-1)]-p).normalized()+(p-path[max(i-1,0)]).normalized()).normalized()
        if n is None: n=d.orthogonal().normalized()
        n=(n-d*n.dot(d)).normalized(); q=d.cross(n)
        ring=[t.verts.new(p+n*r*math.cos(2*math.pi*j/seg)+q*r*math.sin(2*math.pi*j/seg)) for j in range(seg)]
        if prev:
            for j in range(seg): t.faces.new((prev[j],prev[(j+1)%seg],ring[(j+1)%seg],ring[j]))
        else: first=ring
        prev=ring
    t.faces.new(first); t.faces.new(prev); add(k,t)
def bolts(k,c,ax,R,n,r=.05,h=.06,off=0):
    a=V(ax).normalized(); o=a.orthogonal().normalized(); q=a.cross(o)
    for i in range(n):
        u=2*math.pi*i/n+off; p=V(c)+o*R*math.cos(u)+q*R*math.sin(u); lathe(k,p,p+a*h,[(0,0),(r,0),(r,.75),(r*.8,1),(0,1)],6)
def flange(k,kb,c,ax,R,t=.12,n=8):
    a=V(ax).normalized(); c=V(c); cyl(k,c-a*t/2,c+a*t/2,R,28,.02); bolts(kb,c+a*t/2,a,R*.82,n)

# ---------------------------------------------------------------- 1 EXTRACT FAN  (hub -199.25,-268,-58 ; faces +X)
H=V((-199.25,-268,-58)); X=V((1,0,0))
def plate(k,half,R,x0,x1,seg=64):
    # square plate with a round, rolled-in mouth
    t=bmesh.new()
    def sq(u,h):
        c,s=math.cos(u),math.sin(u); m=max(abs(c),abs(s)); return (h*c/m,h*s/m)
    prof=[(None,x0,half),(None,x1-.05,half),(None,x1,half-.05),('r',x1,R+.42),('r',x1-.04,R+.26),('r',x1-.14,R+.12),('r',x1-.3,R+.03),('r',x1-.5,R),('r',x0-.55,R)]
    rings=[]
    for kind,x,r in prof:
        g=[]
        for i in range(seg):
            u=2*math.pi*(i+.0)/seg; y,z=(sq(u,r) if kind is None else (r*math.cos(u),r*math.sin(u))); g.append(t.verts.new(P((x,H.y+y,H.z+z))))
        rings.append(g)
    for a,b in zip(rings,rings[1:]):
        for i in range(seg): j=(i+1)%seg; t.faces.new((a[i],a[j],b[j],b[i]))
    add(k,t)
plate('FanFrame__PaintGreen',3.3,2.72,-199.36,-198.86)
for y in(-1,1):
    for z in(-1,1):
        for f in((3.02,3.02),(3.02,1.0),(1.0,3.02)):
            c=V((-198.86,H.y+y*f[0],H.z+z*f[1])); cyl('FanFrame__Galv',c-X*.01,c+X*.02,.12,20,.01); lathe('FanFrame__Galv',c,c+X*.09,[(0,0),(.075,0),(.075,.75),(.06,1),(0,1)],6)
# motor on a four-arm spider, in front of the blades
cyl('FanMotor__PaintGrey',H+X*.42,H+X*1.12,.56,32,.06)
for i in range(20):
    u=2*math.pi*i/20; box('FanMotor__PaintGrey',H+X*.77+V((0,.6*math.cos(u),.6*math.sin(u))),(.6,.14,.035),.008,((1,0,0),u),1)
lathe('FanMotor__DarkSteel',H+X*1.08,H+X*1.36,[(0,0),(.6,0),(.6,.45),(.52,.85),(.4,1),(0,1)],32)
for r in(.15,.27,.39): torus('FanMotor__Galv',H+X*1.36,X,r,.016,28,6)
cyl('FanMotor__DarkSteel',H+X*.3,H+X*.44,.36,24,.03)
box('FanMotor__PaintGrey',H+V((.78,.72,0)),(.42,.26,.4),.03); box('FanMotor__DarkSteel',H+V((.78,.86,0)),(.46,.05,.44),.015)
box('FanMotor__Brass',H+V((.77,.0,.655)),(.3,.2,.02),.005)
for u in(.785,2.356,3.927,5.498):
    d=V((0,math.cos(u),math.sin(u))); a=H+X*.6+d*.5; b=H+X*.45+d*2.95
    cyl('FanMotor__DarkSteel',a,b,.055,10,.01); cyl('FanMotor__DarkSteel',a+X*.34,b,.04,10,.01)
    box('FanMotor__DarkSteel',b-X*.02,(.1,.34,.34),.02,((1,0,0),u))
# guard: wire rings on ribs, slightly domed
def gx(r): return 1.52-.78*(r/2.95)**4
for r in[.42+.23*i for i in range(12)]: torus('FanGuard__Galv',H+X*gx(r),X,r,.0165,56,6)
for i in range(8):
    u=2*math.pi*i/8; d=V((0,math.cos(u),math.sin(u))); pipe('FanGuard__Galv',[H+d*(.4+.255*j)+X*(gx(.4+.255*j)-.03) for j in range(11)]+[H+d*2.98+X*.4],.024,.03,6)
    c=H+d*2.98+X*.4; cyl('FanGuard__Galv',c-X*.02,c+X*.03,.1,14,.01); lathe('FanGuard__DarkSteel',c+X*.03,c+X*.08,[(0,0),(.055,0),(.055,1),(0,1)],6)
# flexible conduit from the motor to the wall plate, then rigid conduit down to the starter
pipe('FanMotor__Rubber',[H+V((.78,.72,-.2)),H+V((.78,.72,-.75)),H+V((.95,.2,-1.6)),H+V((.9,-1.6,-2.3)),H+V((.62,-2.7,-2.4)),H+V((.42,-2.95,-2.4))],.07,.5,10)
# rotor: hub, spinner, six twisted aerofoil blades
lathe('Rotor__DarkSteel',H-X*.32,H+X*.3,[(0,0),(.4,.02),(.5,.12),(.5,.85),(.42,.97),(0,1)],32)
bolts('Rotor__Galv',H+X*.28,X,.36,6,.045,.05)
def blade(u0):
    t=bmesh.new(); N=12; g=[]
    for i in range(N+1):
        f=i/N; r=.42+f*2.16; ch=.62+.62*math.sin(min(f*1.25,1)*math.pi/2)-.18*max(0,f-.8)/.2; tw=math.radians(52-30*f); sw=-.16*f*f
        ring=[]; M=10
        for side in(1,-1):
            for j in range(M):
                s=j/M if side==1 else 1-j/M; xc=(s-.5)*ch+sw; cam=.11*ch*4*s*(1-s); th=.05*(1-.4*f)*math.sqrt(max(s*(1-s)*4,0)); w=cam+side*th
                a=xc*math.sin(tw)+w*math.cos(tw); b=xc*math.cos(tw)-w*math.sin(tw)
                ring.append(t.verts.new(P(H+X*(a*.62)+V((0,math.cos(u0)*r-math.sin(u0)*b,math.sin(u0)*r+math.cos(u0)*b)))))
        g.append(ring)
    n=len(g[0])
    for a,b in zip(g,g[1:]):
        for j in range(n): t.faces.new((a[j],a[(j+1)%n],b[(j+1)%n],b[j]))
    t.faces.new(g[0]); t.faces.new(g[-1]); add('Rotor__Galv',t)
for i in range(6): blade(2*math.pi*i/6)

# ---------------------------------------------------------------- 2 FAN STARTER (box face +X, wall x=-199.5)
W=-199.5; F=-198.62; cy,cz=-275.5,-50
box('StarterBox__PaintGreen',((W+F)/2-.04,cy,cz),(F-W-.1,3.3,2.3),.07,None,3)
box('StarterBox__Rubber',(F-.06,cy,cz),(.05,3.14,2.14),.01); box('StarterBox__PaintGreen',(F+.0,cy,cz),(.09,3.2,2.2),.045,None,3)
box('StarterBox__PaintGreen',(F+.05,cy-.98,cz),(.03,.8,1.75),.012)     # pressed panel
box('StarterBox__Galv',(W+.52,cy+1.72,cz),(1.12,.05,2.55),.012,((0,0,1),-.09))   # rain hood
for y in(-1.05,1.05): cyl('StarterBox__DarkSteel',(F+.02,cy+y-.2,cz-1.13),(F+.02,cy+y+.2,cz-1.13),.075,14,.015); box('StarterBox__DarkSteel',(F-.02,cy+y,cz-1.08),(.12,.34,.1),.01)
box('StarterBox__DarkSteel',(F+.07,cy+.1,cz+1.0),(.06,.5,.13),.02); lathe('StarterBox__Galv',(F+.08,cy+.1,cz+1.0),(F+.2,cy+.1,cz+1.0),[(0,0),(.05,0),(.05,.6),(.09,.7),(.09,1),(0,1)],16); box('StarterBox__Galv',(F+.2,cy-.03,cz+1.0),(.05,.4,.08),.02) # door handle
for y in(-1.5,1.5):
    for z in(-.98,.98): lathe('StarterBox__Galv',(F+.04,cy+y,cz+z),(F+.08,cy+y,cz+z),[(0,0),(.055,0),(.05,.7),(.03,1),(0,1)],14)
for i in range(5): box('StarterBox__DarkSteel',(F+.075,cy-.78-.1*i,cz-.0),(.05,.035,1.3),.012,((0,0,1),.5))
# round pressure gauge: bezel, card, ticks; needle stays separate (its old pivot math)
G=V((-198.41,-274.9,-50)); g0=V((F+.03,G.y+.0,G.z))
lathe('StarterBox__Brass',g0,g0+X*.17,[(0,0),(.55,0),(.55,.25),(.5,.4),(.5,.8),(.46,1),(.42,1),(.42,.55),(0,.55)],40)
cyl('StarterBox__PaintCream',g0+X*.09,g0+X*.105,.425,36,.002)
for i in range(13):
    u=math.radians(-120+20*i); r=.36; L=.1 if i%3==0 else .055; c=g0+X*.108+V((0,math.cos(u)*(r-L/2+.03),-math.sin(u)*(r-L/2+.03)))
    box('StarterBox__PaintRed' if i>=10 else 'StarterBox__DarkSteel',c,(.006,L,.022),0,((1,0,0),-u))
# pilot lamp with a cage
q=V((F+.04,-275.62,-49.38)); lathe('StarterBox__DarkSteel',q,q+X*.1,[(0,0),(.2,0),(.2,.6),(.17,1),(.13,1),(.13,.6),(0,.6)],24)
for i in range(4): u=math.pi*i/2+.785; d=V((0,math.cos(u),math.sin(u))); pipe('StarterBox__Galv',[q+d*.16+X*.08,q+d*.16+X*.3,q+X*.36],.014,.09,6)
torus('StarterBox__Galv',q+X*.2,X,.165,.013,24,6)
# primer pump: brass barrel with gland nut on the door, T-handle plunger (Grip, Face move)
p=V((F+.04,-275.79,-50.16)); lathe('StarterBox__DarkSteel',p,p+X*.06,[(0,0),(.36,0),(.36,.7),(.32,1),(0,1)],32); bolts('StarterBox__Galv',p+X*.05,X,.28,6,.032,.04)
lathe('StarterBox__Brass',p+X*.05,p+X*.36,[(0,0),(.2,0),(.2,.6),(.16,.62),(.16,.7),(.22,.72),(.22,.95),(.18,1),(0,1)],24); lathe('StarterBox__Brass',p+X*.27,p+X*.345,[(.2,0),(.25,.05),(.25,.95),(.2,1)],6)
g=p+X*.3; cyl('Grip__Galv',g,g+X*.42,.055,16,.01)
cyl('Grip__Rubber',g+X*.44+V((0,0,-.36)),g+X*.44+V((0,0,.36)),.085,18,.03)
for z in(-.33,-.11,.11,.33): torus('Grip__Rubber',g+X*.44+V((0,0,z)),(0,0,1),.083,.016,18,6)
lathe('Grip__Brass',g+X*.33,g+X*.54,[(0,0),(.09,.05),(.12,.4),(.1,.9),(0,1)],18)
# conduits: two down to the floor, one up to the fan
for z in(-.55,.55):
    cyl('StarterBox__DarkSteel',(W+.4,cy-1.82,cz+z),(W+.4,cy-1.6,cz+z),.17,18,.03); cyl('StarterBox__Galv',(W+.4,-280,cz+z),(W+.4,cy-1.7,cz+z),.085,16,.005)
    for y in(-278.3,-279.4): box('StarterBox__DarkSteel',(W+.2,y,cz+z),(.42,.09,.09),.01); torus('StarterBox__DarkSteel',(W+.4,y,cz+z),(0,1,0),.095,.022,20,6)
cyl('StarterBox__DarkSteel',(W+.3,cy+1.6,cz-.8),(W+.3,cy+1.95,cz-.8),.16,18,.03)
pipe('StarterBox__Galv',[(W+.3,cy+1.8,cz-.8),(W+.3,-271.9,cz-.8),(W+.3,-271.9,-60.4),(W+.3,-270.95,-60.4)],.085,.45,14)
for a in((W+.3,-273,cz-.8),): box('StarterBox__DarkSteel',a,(.5,.1,.3),.02)
for z in(-52.5,-55,-57.5,-59.4): box('StarterBox__DarkSteel',(W+.2,-271.9,z),(.4,.28,.1),.02)
box('StarterBox__DarkSteel',(W+.35,-270.9,-60.4),(.5,.5,.5),.05)

# ---------------------------------------------------------------- 3 HEADER PRIMING PUMP (centre 20,-280.75,-279; front +Z; wall z=-280)
O=V((20,-280.75,-279)); Y=V((0,1,0)); Z=V((0,0,1))
def o(x,y,z): return O+V((x,y,z))
box('Pump__DarkSteel',o(0,.2,0),(3.5,.4,1.96),.05,None,3); box('Pump__PaintBlue',o(0,.5,0),(3.1,.2,1.6),.04)
for x in(-1.62,1.62):
    for z in(-.8,.8): lathe('Pump__Galv',o(x,.4,z),o(x,.54,z),[(0,0),(.12,0),(.12,.2),(.075,.22),(.075,.8),(.04,.85),(.04,1),(0,1)],6)
c=-.9 # barrel under the lever (x 19.1)
lathe('Pump__PaintBlue',o(c,.6,0),o(c,3.1,0),[(0,0),(.62,0),(.62,.05),(.5,.09),(.46,.14),(.46,.44),(.5,.47),(.5,.5),(.46,.53),(.46,.86),(.5,.9),(.62,.94),(.62,1),(0,1)],36)
bolts('Pump__Galv',o(c,.72,0),Y,.54,8,.055,.07); lathe('Pump__PaintBlue',o(c,3.1,0),o(c,3.42,0),[(0,0),(.62,0),(.62,.35),(.5,.45),(.24,.55),(.24,1),(0,1)],36); bolts('Pump__Galv',o(c,3.21,0),Y,.55,8,.055,.07,.39)
lathe('Pump__Brass',o(c,3.4,0),o(c,3.6,0),[(0,0),(.2,0),(.2,.5),(.16,.6),(.16,1),(0,1)],6)
# fulcrum fork behind the barrel head
for x in(-.2,.2): box('Pump__PaintBlue',o(c+x,3.55,-.62),(.1,1.1,.34),.03)
box('Pump__PaintBlue',o(c,3.1,-.6),(.62,.24,.5),.04); cyl('Pump__Galv',o(c-.32,3.95,-.62),o(c+.32,3.95,-.62),.07,16,.02)
# air vessel (tall dome) and valve chest between
box('Pump__PaintBlue',o(.02,1.05,0),(1.1,.62,.72),.12,None,4); box('Pump__PaintBlue',o(.02,1.05,.4),(.66,.44,.12),.04)
for x in(-.24,.28):
    for y in(.9,1.2): lathe('Pump__Galv',o(x,y,.45),o(x,y,.52),[(0,0),(.05,0),(.05,.8),(.03,1),(0,1)],6)
a=.95
lathe('Pump__PaintBlue',o(a,.6,0),o(a,1.5,0),[(0,0),(.6,0),(.6,.12),(.4,.2),(.34,.4),(.34,.8),(.52,.88),(.52,1),(0,1)],32); bolts('Pump__Galv',o(a,.71,0),Y,.5,6,.055,.07)
lathe('Pump__CopperOx',o(a,1.5,0),o(a,3.75,0),[(0,0),(.52,0),(.52,.06),(.38,.1),(.4,.2),(.52,.36),(.56,.52),(.54,.68),(.44,.82),(.28,.92),(.12,.97),(.12,1),(0,1)],36); bolts('Pump__Galv',o(a,1.5,0),Y,.46,6,.05,.1,.5)
torus('Pump__CopperOx',o(a,2.67,0),Y,.555,.025,40,8)
# suction from the floor, delivery to the wall, both flanged
pipe('Pump__Galv',[o(.02,1.3,-.1),o(.02,1.9,-.1),o(.02,1.9,-.98)],.17,.36,18); flange('Pump__DarkSteel','Pump__Galv',o(.02,1.9,-.92),(0,0,1),.36,.12,6); flange('Pump__DarkSteel','Pump__Galv',o(.02,1.42,-.1),(0,1,0),.32,.1,6)
pipe('Pump__Galv',[o(a,1.05,-.2),o(a,1.05,-.98)],.17,.2,18); flange('Pump__DarkSteel','Pump__Galv',o(a,1.05,-.9),(0,0,1),.36,.12,6)
# stop valve on the delivery + drain cock
torus('Pump__PaintRed',o(.02,2.5,-.42),Y,.25,.03,28,8); cyl('Pump__Galv',o(.02,1.95,-.42),o(.02,2.52,-.42),.045,12,.005); cyl('Pump__DarkSteel',o(.02,1.9,-.42),o(.02,2.2,-.42),.14,18,.03)
for i in range(3): u=2.094*i; cyl('Pump__PaintRed',o(.02,2.5,-.42),o(.02+.25*math.cos(u),2.5,-.42+.25*math.sin(u)),.022,8,.002)
cyl('Pump__Brass',o(c,.95,.4),o(c,.95,.7),.06,12,.01); cyl('Pump__Brass',o(c,.95,.62),o(c,1.12,.62),.035,10,.005); cyl('Pump__Brass',o(c-.12,1.12,.62),o(c+.12,1.12,.62),.025,10,.005)
# pressure gauge on the vessel neck, tilted at you
gz=.52; gc=o(.05,3.0,.32); ax=V((0,.32,1)).normalized()
pipe('Pump__Brass',[o(.02,1.36,.1),o(.02,2.4,.1),o(.05,2.72,.24)],.045,.15,10)
lathe('Pump__Brass',gc,gc+ax*.2,[(0,0),(.44,0),(.46,.2),(.46,.85),(.42,1),(.37,1),(.37,.62),(0,.62)],40); cyl('Pump__PaintCream',gc+ax*.122,gc+ax*.135,.372,36,.002)
up=V((0,1,0)); up=(up-ax*up.dot(ax)).normalized(); rt=up.cross(ax)
for i in range(13):
    u=math.radians(-120+20*i); d=up*math.cos(u)+rt*math.sin(u); L=.09 if i%3==0 else .05; q=gc+ax*.139+d*(.335-L/2)
    cyl('Pump__PaintGreen' if i>=9 else 'Pump__DarkSteel',q-d*L/2,q+d*L/2,.011,5,.001)
# plate
box('Pump__Brass',o(c,2.05,.455),(.42,.26,.03),.008)
for x in(-.17,.17): lathe('Pump__Galv',o(c+x,2.05,.465),o(c+x,2.05,.49),[(0,0),(.02,0),(.015,1),(0,1)],8)
# lever (pivots about the fork pin 19.1,-276.8,-279.62): forged eye, tapered bar over the rod, grip
pv=o(c,3.95,-.62); tip=pv+V((0,.62,2.35)); d=(tip-pv).normalized()
cyl('Lever__DarkSteel',pv-V((.14,0,0)),pv+V((.14,0,0)),.17,20,.02)
lathe('Lever__DarkSteel',pv,pv+d*1.75,[(0,0),(.1,0),(.085,.4),(.07,1),(0,1)],16)
lathe('Lever__PaintRed',pv+d*1.7,pv+d*2.5,[(0,0),(.09,0),(.115,.06),(.1,.2),(.115,.45),(.1,.7),(.12,.92),(.08,1),(0,1)],20)
e=pv+d*.64; cyl('Lever__Galv',e-V((.16,0,0)),e+V((.16,0,0)),.055,14,.01)
for x in(-.13,.13): box('Rod__Galv',(O.x+c+x,(e.y+O.y+3.62)/2,e.z*.5+O.z*.5),(.05,abs(e.y-(O.y+3.62))+.2,.13),.02)
cyl('Rod__Galv',(O.x+c,O.y+3.45,O.z),(O.x+c,O.y+3.75,O.z),.08,14,.02)
box('Needle__PaintRed',(0,.12,0),(.022,.34,.012),.004); cyl('Needle__Brass',(0,0,-.01),(0,0,.02),.04,12,.005)
print('gauge',tuple(round(v,3) for v in gc+ax*.15),'ax',tuple(round(v,3) for v in ax),'pin',tuple(round(v,3) for v in pv),'rod',tuple(e))
# marker to check placement
box('Marker__Check',(0,0,0),(1,2,3),0)
COL={'PaintGreen':(.16,.22,.15),'Galv':(.45,.46,.46),'PaintGrey':(.3,.33,.34),'DarkSteel':(.05,.055,.06),'Brass':(.45,.3,.1),'Rubber':(.02,.02,.02),'PaintCream':(.7,.64,.48),'PaintRed':(.4,.04,.03),'PaintBlue':(.06,.12,.22),'CopperOx':(.25,.2,.12),'Check':(1,0,1)}
tot=0
for k,b in B.items():
    bmesh.ops.remove_doubles(b,verts=b.verts,dist=1e-5)
    me=bpy.data.meshes.new(k); b.to_mesh(me); me.set_sharp_from_angle(angle=math.radians(38))
    m=bpy.data.materials.get(k.split('__')[1])
    if not m:
        m=bpy.data.materials.new(k.split('__')[1]); m.use_nodes=True; s=m.node_tree.nodes['Principled BSDF']; s.inputs['Base Color'].default_value=(*COL[m.name],1); s.inputs['Roughness'].default_value=.5; s.inputs['Metallic'].default_value=.6 if m.name in('Galv','Brass','DarkSteel','CopperOx') else 0
    me.materials.append(m); ob=bpy.data.objects.new(k,me); bpy.context.scene.collection.objects.link(ob)
    # origin at the centre so MeshPart position = box centre
    v=[x.co for x in me.vertices]; c=V([(min(q[i] for q in v)+max(q[i] for q in v))/2 for i in range(3)]); me.transform(Matrix.Translation(-c)); ob.location=c
    n=sum(len(p.vertices)-2 for p in me.polygons); tot+=n; print(k,n)
print('tris',tot)
bpy.ops.export_scene.gltf(filepath='/tmp/r75m/kit.glb',export_format='GLB',export_yup=True,export_texcoords=False,export_materials='PLACEHOLDER')
if len(sys.argv)>1:
    sc=bpy.context.scene; sc.render.engine='CYCLES'; sc.cycles.samples=24; sc.cycles.use_denoising=False; sc.render.resolution_x=900; sc.render.resolution_y=640
    w=bpy.data.worlds.new('w'); sc.world=w; w.use_nodes=True; w.node_tree.nodes['Background'].inputs[0].default_value=(.6,.65,.7,1); w.node_tree.nodes['Background'].inputs[1].default_value=.7
    L=bpy.data.lights.new('l','SUN'); L.energy=3; lo=bpy.data.objects.new('l',L); lo.rotation_euler=(.7,.4,.3); sc.collection.objects.link(lo)
    cam=bpy.data.cameras.new('c'); co=bpy.data.objects.new('c',cam); sc.collection.objects.link(co); sc.camera=co; cam.lens=40
    for n,a,b in(('fan',(-190,-271,-54),(-199,-268,-58)),('starter',(-193.5,-274.5,-48),(-199,-276.2,-50)),('pump',(16.5,-275.5,-272.5),(20,-278.6,-279)),('pumpside',(25.5,-275.5,-275),(20,-278.4,-279))):
        co.location=P(a); co.rotation_euler=(P(b)-P(a)).to_track_quat('-Z','Y').to_euler(); sc.render.filepath='/tmp/r75m/%s.png'%n; bpy.ops.render.render(write_still=True)
