# R86 (Dec 28, Ryan: 'the hands still look weird banging on the glass, research real people banging on glass'). His own body mesh with both hands shut
# into fists (the rig has no finger bones). From art/r83/grip_hands.py. usage: fists.py in.fbx out.fbx [preview.png]
import bpy,sys,numpy as np,collections
from mathutils import Matrix,Vector
src,dst=sys.argv[1:3]
bpy.ops.wm.read_factory_settings(use_empty=True); bpy.ops.import_scene.fbx(filepath=src)
sk=bpy.data.objects['Skin']; ARM=bpy.data.objects['MartyScreamRig']; bpy.data.objects.remove(bpy.data.objects['Outfit'])
def ramp(u): u=np.clip(u,0,1); return u*u*(3-2*u)
def rot(ax,deg): return np.array(Matrix.Rotation(np.radians(deg),3,Vector(ax)))
# finger: y at the knuckle, y at the tip, z of tip, spread
FING=[(-.133,-.135,.917,7),(-.099,-.092,.906,2),(-.068,-.056,.922,-4),(-.044,-.037,.956,-10)]
WEB=[-.115,-.0785,-.0475]
def grip(side,o=None):
    if o is None: o=sk.copy(); o.data=sk.data.copy(); bpy.context.collection.objects.link(o); o.name='SkinFists'
    sg=1 if side=='Left' else -1
    M=np.array(o.matrix_world); Mi=np.linalg.inv(M)
    co=np.array([o.matrix_world@v.co for v in o.data.vertices]); gi=o.vertex_groups[side+'Hand'].index
    hand=np.array([any(g.group==gi and g.weight>.3 for g in v.groups) for v in o.data.vertices])
    p=co*[sg,1,1]; R=np.tile(np.eye(3),(len(p),1,1))
    # which finger: joined below the webs, by y above them
    f=np.full(len(p),-1); f[hand]=np.digitize(p[hand][:,1],WEB)
    key={}; w=np.array([key.setdefault(tuple(np.round(c,5)),len(key)) for c in co]); adj=collections.defaultdict(set)
    for e in o.data.edges: a,b=w[e.vertices[0]],w[e.vertices[1]]; adj[a].add(b); adj[b].add(a)
    first={}
    for i,k in enumerate(w): first.setdefault(k,i)
    thumb0=hand&(p[:,2]<1.02)&(p[:,1]<-.15)
    low={w[i] for i in np.where(hand&(p[:,2]<.968))[0]}; lab={}
    while low:
        st=[low.pop()]; c=list(st)
        while st:
            for n in adj[st.pop()]:
                if n in low: low.remove(n); st.append(n); c.append(n)
        y=np.mean([p[first[k]][1] for k in c]); j=int(np.argmin([abs(y-a[1]) for a in FING]))
        for k in c: lab[k]=j
    for i,k in enumerate(w):
        if k in lab: f[i]=lab[k]
    # thumb: everything in front of the index finger that hangs off the root of it
    root=np.array([.300,-.128,1.052]); tip=np.array([.250,-.170,.988]); ax=(tip-root)/np.linalg.norm(tip-root); L=np.linalg.norm(tip-root)
    rel=p-root; t=rel@ax; off=np.linalg.norm(rel-np.outer(t,ax),axis=1)
    th=np.zeros(len(p)); m=hand&(p[:,2]>.98)&(p[:,1]<-.118)&((p[:,1]<-.147)|(p[:,2]>1.012))&(off<.032); th[m]=ramp((t[m]/L-.02)/.45)
    def turn(sel,k,pv,A,deg):
        nonlocal p,R
        for i in np.where(sel&(k>0))[0]:
            q=rot(A,deg*k[i]); p[i]=pv+q@(p[i]-pv); R[i]=q@R[i]
    P0=p.copy()
    for j,(y0,y1,zt,spread) in enumerate(FING):
        sel=hand&(f==j)&(th<=0); zk=1.012
        s=(zk-P0[:,2])/(zk-zt)
        c=lambda u:np.median(P0[sel&(abs(s-u)<.13)],axis=0)
        # last joint first, so each one turns about where it still is
        for u,wd,deg in ((.74,.10,66),(.44,.12,84),(.07,.17,60)):
            pv=c(max(u,.12)).copy(); pv[2]=zk-u*(zk-zt); pv[0]=c(max(u,.12))[0]-.002
            turn(sel,ramp((s-u+wd)/(2*wd)),pv,(0,1,0),deg)
        pv=c(.12).copy(); pv[2]=zk; turn(sel,ramp((s+.05)/.35),pv,(1,0,0),-spread*.2)
    turn(th>0,th,root,(0,0,1),TH[0]); turn(th>0,th,root,(0,1,0),TH[1]); turn(th>0,th,root,(1,0,0),TH[2])
    q=p*[sg,1,1]; F=np.diag([sg,1,1]); Rw=np.array([F@r@F for r in R])
    loops=[l.vertex_index for l in o.data.loops]; N3=np.linalg.inv(M[:3,:3]).T
    old=np.array([o.data.corner_normals[i].vector[:] for i in range(len(loops))])
    for v,c in zip(o.data.vertices,q): v.co=(Mi@np.append(c,1))[:3]
    W=M[:3,:3]; nn=[]
    for i,vi in enumerate(loops):
        n=np.linalg.inv(W)@(Rw[vi]@(W@old[i])); nn.append((n/np.linalg.norm(n)).tolist())
    o.data.normals_split_custom_set(nn); o.data.update()
    lo=q[hand]; print(o.name,'bbox',q.min(0).round(4),q.max(0).round(4),'fingertips palm depth',(p[hand&(f>=0)][:,0].min()).round(4),'moved',int((np.linalg.norm(q-co,axis=1)>1e-5).sum()))
    return o
TH=(-62,18,34)
A=grip('Left'); A=grip('Right',A); B=A; co=np.array([sk.matrix_world@v.co for v in sk.data.vertices]); print('skin bbox',co.min(0).round(4),co.max(0).round(4))
if len(sys.argv)>3:
    sc=bpy.context.scene; sc.render.engine='CYCLES'; sc.cycles.samples=12; sc.cycles.device='CPU'; sc.render.resolution_x=sc.render.resolution_y=420
    mt=bpy.data.materials.new('m'); mt.use_nodes=True; mt.node_tree.nodes['Principled BSDF'].inputs[0].default_value=(.6,.42,.33,1)
    for o in (A,B,sk): o.data.materials.clear(); o.data.materials.append(mt); [setattr(x,'use_smooth',True) for x in o.data.polygons]
    wd=bpy.data.worlds.new('w'); sc.world=wd; wd.use_nodes=True; wd.node_tree.nodes['Background'].inputs[0].default_value=(.35,.35,.4,1)
    sun=bpy.data.objects.new('s',bpy.data.lights.new('s','SUN')); sun.data.energy=2.5; sun.rotation_euler=(.6,.8,0); sc.collection.objects.link(sun)
    cam=bpy.data.objects.new('c',bpy.data.cameras.new('c')); sc.collection.objects.link(cam); sc.camera=cam; cam.data.lens=60; ims=[]
    n=0
    for obj in (sk,A):
        for x in (sk,A): x.hide_render=x!=obj
        for d in ((1,0,0),(-1,0,.1),(.2,-1,0),(0,.1,-1)):
            c=Vector((.30,-.09,1.0)); d=Vector(d).normalized(); cam.location=c+d*.42; cam.rotation_euler=(-d).to_track_quat('-Z','Y').to_euler(); sc.render.filepath=f'/tmp/gh_{n}.png'; bpy.ops.render.render(write_still=True); n+=1
    A.data.materials.clear(); B.data.materials.clear()
# the same bounding box as the open hands (a part keeps its size when a mesh is put on it, so a shorter mesh would be stretched): two specks nobody can see
import bmesh
bm=bmesh.new(); bm.from_mesh(A.data); dl=bm.verts.layers.deform.verify(); Mi=A.matrix_world.inverted(); gi=A.vertex_groups['LowerTorso'].index
for corner,sg in ((co.min(0),1),(co.max(0),-1)):
    vs=[]
    for d in ((0,0,0),(1e-4*sg,0,0),(0,0,1e-4*sg)):
        v=bm.verts.new(Mi@Vector(corner+np.array(d))); v[dl][gi]=1; vs.append(v)
    bm.faces.new(vs)
bm.to_mesh(A.data); bm.free(); A.data.update()
q=np.array([A.matrix_world@v.co for v in A.data.vertices]); print('final bbox',q.min(0).round(4),q.max(0).round(4),'normals kept',A.data.has_custom_normals)
bpy.data.objects.remove(sk)
bpy.ops.object.select_all(action='DESELECT'); [x.select_set(True) for x in (ARM,A)]; bpy.context.view_layer.objects.active=ARM
for x in (A,B): x.hide_render=False
bpy.ops.export_scene.fbx(filepath=dst,use_selection=True,apply_unit_scale=True,apply_scale_options='FBX_SCALE_UNITS',axis_forward='-Z',axis_up='Y',object_types={'ARMATURE','MESH'},use_mesh_modifiers=False,mesh_smooth_type='OFF',bake_space_transform=True,add_leaf_bones=False,use_armature_deform_only=True,bake_anim=False)
