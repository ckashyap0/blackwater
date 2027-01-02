import bpy,numpy as np,math,sys
from mathutils import Vector,Matrix
from mathutils.bvhtree import BVHTree
from mathutils.kdtree import KDTree
U='/mnt/user-data/uploads/BlackWater/Assets/'
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.fbx(filepath=U+'Models/F3/BW_MartyOutfit_fix.fbx'); out=bpy.data.objects['Outfit']
bpy.ops.import_scene.fbx(filepath=U+'Models/BW_Marty_BodyHeadless.fbx'); sk=bpy.data.objects['SkinBody']; arm=bpy.data.objects['MartyScreamRig']
out.parent=arm; [setattr(m,'object',arm) for m in out.modifiers if m.type=='ARMATURE']
def W(o): 
    n=[g.name for g in o.vertex_groups]; return [{n[g.group]:g.weight for g in v.groups if g.weight>1e-4} for v in o.data.vertices]
wo,ws=W(out),W(sk); M=lambda o:np.array([o.matrix_world@v.co for v in o.data.vertices]); co,cs=M(out),M(sk); cs0=cs.copy()
def headpos(b): return np.array(arm.matrix_world@arm.data.bones[b].head_local)
new={}; KILL=set()
# 1) the shirt: one smooth weight per place, so its outer and inner cloth bend together instead of cutting through each other
gn=['UpperTorso','LeftUpperArm','RightUpperArm','LeftLowerArm','RightLowerArm','LowerTorso','Head']; A=np.array([[w.get(g,0) for g in gn] for w in wo]); keep=co[:,2]>1.18
other=np.array([sum(x for g,x in w.items() if g not in gn) for w in wo]); reg=np.zeros(len(co),bool)
for S in ('Left','Right'):
    a=headpos(S+'UpperArm'); b=headpos(S+'LowerArm'); ax=(b-a)/np.linalg.norm(b-a); reg|=(np.linalg.norm(co-a,axis=1)<.24)&(np.sign(a[0])*co[:,0]>.10)&(co[:,2]>1.36)
reg&=other<.01; ids=np.where(reg)[0]; kd0=KDTree(len(co)); [kd0.insert(co[i],i) for i in range(len(co))]; kd0.balance(); nb={i:[(j,1-d/.034) for _,j,d in kd0.find_range(Vector(co[i]),.034)] for i in ids}
# only places that already belong together are averaged (the sleeve never takes the side of the chest with it)
adj=[set() for _ in range(len(co))]
for e in out.data.edges: adj[e.vertices[0]].add(e.vertices[1]); adj[e.vertices[1]].add(e.vertices[0])
B=A.copy(); arm0=A[:,1]+A[:,2]
for it in range(7):
    N_=B.copy()
    for i in ids:
        j=np.array([x for x,_ in nb[i]]+list(adj[i])); k=np.array([y for _,y in nb[i]]+[1.]*len(adj[i])); da=np.abs(arm0[j]-arm0[i]); k=k*np.exp(-(da/.35)**2); k[len(nb[i]):]=np.maximum(k[len(nb[i]):],.25)
        N_[i]=(B[j]*k[:,None]).sum(0)/k.sum()
    B=N_
for i in ids:
    S='Left' if co[i][0]*headpos('LeftUpperArm')[0]>0 else 'Right'; k=min(1,max(0,(.24-np.linalg.norm(co[i]-headpos(S+'UpperArm')))/.09)); k=max(k,min(1,arm0[i]*1.5)); B[i]=B[i]*k+A[i]*(1-k)
for i in ids: v=B[i]/max(B[i].sum(),1e-6); wo[i]={g:float(x) for g,x in zip(gn,v) if x>.004}
og={g.name:g for g in out.vertex_groups}
SAVE_OUT=[int(i) for i in ids]
for S in ('Left','Right'):
    a,b=headpos(S+'UpperArm'),headpos(S+'LowerArm'); ax=(b-a); L=np.linalg.norm(ax); ax/=L
    side=np.sign(a[0]); ts=(co-a)@ax; sl=[i for i in range(len(co)) if wo[i].get(S+'UpperArm',0)>.3 and co[i][2]>1.0]; hem=np.percentile(ts[sl],99)
    kd=KDTree(len(sl)); [kd.insert(co[i],i) for i in sl]; kd.balance()
    print(S,'shoulder',a.round(3),'elbow',b.round(3),'len',round(L,3),'hem t',round(hem,3),'sleeve verts',len(sl))
    n=0
    for i in range(len(cs)):
        w=ws[i]; t=(cs[i]-a)@ax
        if w.get(S+'UpperArm',0)+w.get(S+'LowerArm',0)<.05 or t>hem+.004 or side*(cs[i][0])<0.05: continue
        near=kd.find_n(Vector(cs[i]),4); tot={}; 
        for c,j,d in near:
            k=1/(d+1e-3)
            for g,x in wo[j].items(): tot[g]=tot.get(g,0)+x*k
        s=sum(tot.values()); tot={g:x/s for g,x in tot.items()}
        u=min(1,max(0,(hem+.004-t)/.03)) # 0 at the hem .. 1 three centimetres up
        mix={g:tot.get(g,0)*u+w.get(g,0)*(1-u) for g in set(tot)|set(w)}
        r=cs[i]-(a+ax*t); f=1-.52*u
        if t<0: r=cs[i]-a; cs[i]=a+r*f
        else: cs[i]=a+ax*t+r*f
        new[i]=mix; n+=1; KILL.add(i) if u>=1 else None
    print(' moved',n)
bb=lambda c:(c.min(0).round(4),c.max(0).round(4)); print(bb(cs0),bb(cs))
def poke(label):
    dg=bpy.context.evaluated_depsgraph_get(); eo,es=out.evaluated_get(dg),sk.evaluated_get(dg); mo,ms=eo.to_mesh(),es.to_mesh()
    vo=[eo.matrix_world@v.co for v in mo.vertices]; bv=BVHTree.FromPolygons(vo,[tuple(p.vertices) for p in mo.polygons]); c=0; worst=0
    for i in new:
        if len(new[i])==0: continue
        p=es.matrix_world@ms.vertices[i].co; q,nn,j,d=bv.find_nearest(p)
        s=(p-q).dot(nn)
        if s>.001: c+=1; worst=max(worst,s)
    print(label,'verts outside',c,'worst cm',round(worst*100,2)); eo.to_mesh_clear(); es.to_mesh_clear()
def pose(ang):
    for S,sg in(('Left',1),('Right',-1)):
        pb=arm.pose.bones[S+'UpperArm']; pb.rotation_mode='QUATERNION'; R=arm.matrix_world.to_3x3()@pb.bone.matrix_local.to_3x3()
        q=Matrix.Rotation(math.radians(ang[0]),3,'X')@Matrix.Rotation(math.radians(ang[1]*sg),3,'Y'); pb.rotation_quaternion=(R.inverted()@q@R).to_quaternion()
    bpy.context.view_layer.update()
P=[(0,0),(60,0),(100,0),(150,0),(90,-40),(120,-50),(60,-60),(-40,0)]

for i in SAVE_OUT:
    for g in list(out.data.vertices[i].groups): out.vertex_groups[g.group].remove([i])
    for g,x in wo[i].items(): og[g].add([i],x,'REPLACE')
inv=sk.matrix_world.inverted(); gi={g.name:g for g in sk.vertex_groups}
for i,m in new.items():
    sk.data.vertices[i].co=inv@Vector(cs[i])
    for g in list(sk.data.vertices[i].groups): sk.vertex_groups[g.group].remove([i])
    top=sorted(m.items(),key=lambda x:-x[1])[:4]; s=sum(x for _,x in top)
    for g,x in top:
        if g not in gi: gi[g]=sk.vertex_groups.new(name=g)
        gi[g].add([i],x/s,'REPLACE')

for i in range(len(cs)):
    if abs(cs0[i][0])>.105 and cs0[i][2]<1.76 and ws[i].get('UpperTorso',0)>.5: KILL.add(i)
import bmesh
bm=bmesh.new(); bm.from_mesh(sk.data); bm.verts.ensure_lookup_table(); fs=[f for f in bm.faces if all(v.index in KILL for v in f.verts)]; print('faces removed',len(fs),'of',len(bm.faces)); bmesh.ops.delete(bm,geom=fs,context='FACES'); bm.to_mesh(sk.data); bm.free()
z=np.array([v.co for v in sk.data.vertices]); print('bounds kept',z.min(0),z.max(0))
CX,CY=.5,-1.9
def shot(name,p):
    pose(p); sc=bpy.context.scene
    if not sc.camera:
        c=bpy.data.objects.new('c',bpy.data.cameras.new('c')); sc.collection.objects.link(c); sc.camera=c; c.location=(CX,CY,2.1); c.rotation_euler=(Vector((0,0,1.45))-c.location).to_track_quat('-Z','Y').to_euler(); c.data.lens=50
        l=bpy.data.objects.new('l',bpy.data.lights.new('l','SUN')); l.data.energy=3; l.rotation_euler=(.9,.2,.5); sc.collection.objects.link(l)
        for o,col in((out,(.05,.13,.35,1)),(sk,(.8,.4,.28,1))): m=bpy.data.materials.new(o.name); m.use_nodes=True; m.node_tree.nodes['Principled BSDF'].inputs[0].default_value=col; o.data.materials.clear(); o.data.materials.append(m)
        for o in bpy.data.objects:
            if o.name.startswith('FaceCards'): o.hide_render=True
        sc.render.engine='CYCLES'; sc.cycles.samples=12; sc.render.resolution_x=sc.render.resolution_y=480; sc.world=bpy.data.worlds.new('w'); sc.world.use_nodes=True; sc.world.node_tree.nodes['Background'].inputs[0].default_value=(.4,.4,.4,1)
    sc.render.filepath='/tmp/mf/%s.png'%name; bpy.ops.render.render(write_still=True)
shot('p0',(0,0));shot('p1',(100,0)); shot('p2',(120,-50)); shot('p3',(150,0)); shot('p4',(60,-30)); c=bpy.context.scene.camera; c.location=(.6,1.6,2.3); c.rotation_euler=(Vector((0,0,1.5))-c.location).to_track_quat('-Z','Y').to_euler(); shot('p5',(100,0)); shot('p6',(120,-50)); pose((0,0))
for p in arm.pose.bones: p.rotation_quaternion=(1,0,0,0)
for m in (out.data,sk.data): m.materials.clear()
bpy.ops.object.select_all(action='DESELECT'); arm.select_set(True); sk.select_set(True); sk.name='Skin'; out.select_set(True); bpy.context.view_layer.objects.active=arm
bpy.ops.export_scene.fbx(filepath='/mnt/user-data/outputs/f3packs/BW_Marty_Body_Dec25b.fbx',use_selection=True,apply_unit_scale=True,apply_scale_options='FBX_SCALE_UNITS',axis_forward='-Z',axis_up='Y',object_types={'ARMATURE','MESH'},use_mesh_modifiers=False,mesh_smooth_type='OFF',bake_space_transform=True,add_leaf_bones=False,use_armature_deform_only=True,bake_anim=False)
