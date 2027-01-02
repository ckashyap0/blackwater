# R113 "He helps you": shared maths, set and timeline. Lengths in studs from the middle of the cap's top: r right, u up, b back to the player.
import bpy,math
from mathutils import Vector as V,Matrix as M,Quaternion as Q
PRESS,LAMPS,HAND,STOP,PUSH,BOTTOM,FACE,BREATH,EYES,RELEASE,END=0,.40,.80,1.60,1.95,2.04,2.05,2.20,2.60,2.95,3.40
FPS=30
def cl(x): return max(0.,min(1.,x))
def sm(t,a,b): u=cl((t-a)/(b-a)); return u*u*(3-2*u)
def mj(t,a,b): u=cl((t-a)/(b-a)); return u*u*u*(10-15*u+6*u*u)          # smallest jerk: how a calm arm moves
def mix(a,b,k): return a+(b-a)*k
class Space:
    def __init__(s,height): s.k=height/7.5                                # Blender metres for one stud
    def p(s,r,u,b): return V((-r*s.k,b*s.k,(u+4.0)*s.k))
    def d(s,r,u,b): return V((-r,b,u)).normalized()
def frame(y,xhint):                                                       # a turn whose Y is `y` and whose X is as near as it gets to xhint
    y=y.normalized(); x=(xhint-y*xhint.dot(y)).normalized(); z=x.cross(y); return M((x,y,z)).transposed()
def bez(ps,u):
    ps=list(ps)
    while len(ps)>1: ps=[a.lerp(b,u) for a,b in zip(ps,ps[1:])]
    return ps[0]
# ---------------------------------------------------------------- grey set, sizes from art/ryan_f3kit/props_r.py RebootDeskR
def mat(name,rgb,rough=.6,emit=None,power=0):
    m=bpy.data.materials.new(name); m.use_nodes=True; b=next(n for n in m.node_tree.nodes if n.type=='BSDF_PRINCIPLED')
    b.inputs['Base Color'].default_value=(*rgb,1); b.inputs['Roughness'].default_value=rough
    if emit: b.inputs['Emission Color'].default_value=(*emit,1); b.inputs['Emission Strength'].default_value=power
    return m
def box(S,c,r,u,b,wr,wu,wb,m,name='box',bev=.03):
    bpy.ops.mesh.primitive_cube_add(size=1,location=S.p(r,u,b)); o=bpy.context.object; o.name=name; o.scale=(wr*S.k,wb*S.k,wu*S.k)
    bpy.ops.object.transform_apply(location=False,rotation=False,scale=True)
    if bev: w=o.modifiers.new('b','BEVEL'); w.width=bev*S.k; w.segments=2
    o.data.materials.append(m); return o
def lathe(S,prof,m,name,n=56):
    import bmesh
    bm=bmesh.new(); rows=[[bm.verts.new((r*S.k*math.cos(i*2*math.pi/n),r*S.k*math.sin(i*2*math.pi/n),u*S.k)) for i in range(n)] for r,u in prof if r>0]
    for a,b in zip(rows,rows[1:]):
        for i in range(n): bm.faces.new((a[i],a[(i+1)%n],b[(i+1)%n],b[i]))
    bm.faces.new(rows[-1]); me=bpy.data.meshes.new(name); bm.to_mesh(me); bm.free()
    o=bpy.data.objects.new(name,me); bpy.context.collection.objects.link(o); me.materials.append(m)
    for f in me.polygons: f.use_smooth=True
    return o
def build_set(S):
    g1,g2,g3=mat('SetMid',(.20,.20,.20)),mat('SetLight',(.32,.32,.31)),mat('SetDark',(.07,.07,.07),.45)
    box(S,0,0,-4.1,3,60,.2,60,g3,'floor',0); box(S,0,0,3,-2.55,60,14.2,.2,g1,'wall',0)
    box(S,0,0,-2.36,-.46,6.16,2.96,2.8,g1,'body'); box(S,0,0,-.70,-.05,6.6,.30,3.36,g2,'top',.05); box(S,0,0,-3.85,-.45,6.3,.34,2.92,g3,'plinth')
    for s in(-1,1):
        box(S,0,s*1.98,-2.5,.94,1.84,2.3,.08,g1,'door'); box(S,0,s*6.02,2,-2.235,.5,12.06,.49,g1,'post'); box(S,0,s*2.45,-.33,-1.05,1.1,.5,.8,g1,'meter',.08)
        for i in range(3): box(S,0,s*2.45+.3-.3*i,-.5,.35,.15,.1,.15,g3,'key',.03)
    for y in(.96,1.25,5.9-2+.0): pass
    box(S,0,0,2.96,-2.24,11.7,.34,.44,g1,'rail'); box(S,0,0,3.25,-2.1,12.1,.36,.38,g2,'rim'); box(S,0,0,7.75,-2.1,12.1,.36,.38,g2,'rim2')
    for x in(-.45,0,.45): box(S,0,x,1.2,-1.84,.15,3.4,.15,g3,'cable',.06)
    base=lathe(S,[(1.35,-.62),(1.35,-.48),(1.28,-.40),(1.20,-.38),(1.18,-.34),(.01,-.34)],mat('Base',(.42,.33,.10)),'base'); base.location=S.p(0,0,0)
    cm=mat('Cap',(.55,.035,.02),.35,(1,.05,.02),.0); cap=lathe(S,[(.86,-.41),(.90,-.25),(1.06,-.23),(1.15,-.18),(1.15,-.12),(1.10,-.06),(.95,-.02),(.55,-.005),(.01,0)],cm,'cap'); cap.location=S.p(0,0,0)
    sc=mat('Screen',(.004,.004,.004),.15,(1,.86,.55),.0); scr=box(S,0,0,5.5,-2.1,11.35,4.15,.04,sc,'screen',0)
    return dict(cap=cap,capmat=cm,screen=scr,screenmat=sc)
# ---------------------------------------------------------------- the rig: own forward maths, every bone as a turn away from its rest
class Rig:
    def __init__(s,arm):
        s.a=arm; s.w=arm.matrix_world.copy(); s.b=arm.data.bones; s.rest={b.name:b.matrix_local.copy() for b in s.b}; s.D={}; s.P={}
        s.order=[]; todo=[b for b in s.b if not b.parent]
        while todo: x=todo.pop(0); s.order.append(x.name); todo+=list(x.children)
    def begin(s): s.P={}
    def head(s,n):                                                        # where the bone starts, from its parent as posed
        p=s.b[n].parent; r=s.rest[n]
        return (s.P[p.name]@s.rest[p.name].inverted()@r).translation if p else r.translation.copy()
    def put(s,n,turn,at=None): s.P[n]=M.Translation(at if at is not None else s.head(n))@(turn@s.rest[n].to_3x3()).to_4x4(); return s.P[n]
    def turn(s,n): return s.P[n].to_3x3()@s.rest[n].to_3x3().inverted()
    def rj(s,n): return s.rest[n].translation
    def fill(s):                                                          # every bone not set follows its parent
        for n in s.order:
            if n not in s.P: p=s.b[n].parent; s.P[n]=(s.P[p.name]@s.rest[p.name].inverted()@s.rest[n]) if p else s.rest[n].copy()
    def key(s,f):
        for n in s.order:
            p=s.b[n].parent; loc=(s.rest[p.name].inverted()@s.rest[n]) if p else s.rest[n]; par=s.P[p.name] if p else M.Identity(4)
            pb=s.a.pose.bones[n]; pb.rotation_mode='QUATERNION'; B=loc.inverted()@par.inverted()@s.P[n]
            q=B.to_quaternion(); l=s.D.get(n)
            if l and l.dot(q)<0: q.negate()
            s.D[n]=q; pb.location=B.translation; pb.rotation_quaternion=q; pb.scale=(1,1,1)
            pb.keyframe_insert('location',frame=f); pb.keyframe_insert('rotation_quaternion',frame=f)
    def limb(s,up,low,tip,to,pole,tipturn=None,twist=.5):                # shoulder to wrist or hip to ankle so that the end is on `to`
        A=s.head(up); a=(s.rj(low)-s.rj(up)).length; b=(s.rj(tip)-s.rj(low)).length; d=to-A; L=min(max(d.length,abs(a-b)+.001),(a+b)*.998); dr=d.normalized()
        bend=(pole-dr*pole.dot(dr)).normalized(); c=max(-1,min(1,(a*a+L*L-b*b)/(2*a*L))); E=A+dr*a*c+bend*a*math.sqrt(1-c*c); W=A+dr*L
        ru,rl=s.rj(low)-s.rj(up),s.rj(tip)-s.rj(low); rp=ru.normalized().cross(rl.normalized())
        if rp.length<.02: rp=ru.normalized().cross(s.restpole[up])
        pin=(E-A).cross(W-E).normalized(); rp.normalize()
        s.put(up,frame(E-A,pin)@frame(ru,rp).transposed()); tl=frame(W-E,pin)@frame(rl,rp).transposed()
        if tipturn is not None and twist:                                 # the forearm takes part of the hand's turn
            ax=(W-E).normalized(); q=(tipturn@tl.transposed()).to_quaternion(); v=V((q.x,q.y,q.z)).dot(ax); an=2*math.atan2(v,q.w); an=(an+math.pi)%(2*math.pi)-math.pi
            tl=M.Rotation(max(-1.9,min(1.9,an))*twist,3,ax)@tl
        s.put(low,tl); s.put(tip,tipturn if tipturn is not None else tl)
        return d.length/(a+b)
