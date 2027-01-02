# R86 (Dec 28, Ryan: 'make his eyebrows much more realistic'). They were a painted smudge. These are hairs: some 200 a side, each a thin tapering ribbon
# that grows out of his face where a real one does (up at the nose, out along the bone, down at the tail), weighted to the same bones as the skin
# under its root, so they move with his brow. usage: marty_brows.py src.blend out.fbx [preview.png]. Our own work: no scan, no stock.
import bpy,sys,math,numpy as np
from mathutils import Vector
from mathutils.bvhtree import BVHTree
src,dst=sys.argv[1:3];rng=np.random.default_rng(8)
bpy.ops.wm.open_mainfile(filepath=src)
f=bpy.data.objects['Face'];arm=bpy.data.objects['MartyScreamRig'];me=f.data;me.calc_loop_triangles()
co=[v.co.copy() for v in me.vertices];no=[v.normal.copy() for v in me.vertices];tris=[t.vertices[:] for t in me.loop_triangles];bv=BVHTree.FromPolygons(co,tris)
names={g.index:g.name for g in f.vertex_groups};W=[{names[g.group]:g.weight for g in v.groups if g.weight>.02 and not names[g.group].startswith('Lip')} for v in me.vertices]
def hit(x,z):
    h=bv.ray_cast(Vector((x,-1,z)),Vector((0,1,0)))
    if h[2] is None:return None
    a,b,c=tris[h[2]];p=h[0];A,B,C=co[a],co[b],co[c];n=(B-A).cross(C-A);d=n.dot(n)
    u=(C-B).cross(p-B).dot(n)/d;v=(A-C).cross(p-C).dot(n)/d;w=1-u-v
    nn=(no[a]*u+no[b]*v+no[c]*w).normalized();ww={}
    for k,q in((a,u),(b,v),(c,w)):
        for m,x_ in W[k].items():ww[m]=ww.get(m,0)+x_*q
    return p,nn,ww
def lerp(xs,ys,t):return float(np.interp(t,xs,ys))
V,Fc,Nr,Wt,Cl=[],[],[],[],[]
def hair(s,t,v,fine):
    # t 0 at the nose .. 1 at the tail, v -1 under edge .. 1 upper edge
    x=.0165+.0535*t;mid=1.9617+lerp([0,.35,.68,1],[-.0008,.0016,.0036,-.0046],t);half=lerp([0,.12,.45,.75,1],[.0031,.0043,.0042,.0027,.0006],t)
    x+=rng.normal(0,.0007);z=mid+half*v+rng.normal(0,.0004)
    r=hit(s*x,z)
    if not r:return
    p,n,w=r
    # which way it lies: up at the nose, then along; the ones above the middle come down to meet the ones below it
    ang=lerp([0,.1,.28,.6,1],[80,60,30,12,-16],t)-v*lerp([0,.2,.6,1],[4,20,24,8],t)+rng.normal(0,7)
    a=math.radians(ang);L=lerp([0,.15,.6,1],[.0068,.0092,.0092,.0068],t)*rng.uniform(.72,1.12)*(.7 if fine else 1);wd=rng.uniform(.00058,.00086)*(.75 if fine else 1)
    seg=4;prev=None;bend=math.radians(rng.normal(-10,9));q=p.copy();b0=len(V);tone=rng.uniform(.62,1)
    for i in range(seg+1):
        k=i/seg;aa=a+bend*k;d=Vector((s*math.cos(aa),0,math.sin(aa)))
        if i>0:
            g=q+d*(L/seg);h=hit(g.x,g.z)
            if h:q=h[0];n=h[1]
            else:q=g
        d=(d-n*d.dot(n)).normalized();side=n.cross(d).normalized();c=q+n*(.0003+.0015*math.sin(k*1.5)*(1 if not fine else .6));ww=wd*(1-.86*k**1.6)/2
        for e in(-1,1):V.append(c+side*ww*e);Nr.append((n+d*.15+side*.35*e).normalized());Wt.append(w);Cl.append(tone*(.72+.4*k))
        if i:j=b0+2*i;Fc.append((j-2,j-1,j+1,j));
for s in(1,-1):
    for _ in range(250):hair(s,rng.beta(1.12,1.1),np.clip(rng.normal(0,.55),-1.15,1.15),False)
    for _ in range(30):hair(s,rng.uniform(-.03,.12),rng.uniform(-1.15,1.2),True) # thin ones at the nose end, so it has no edge
    for _ in range(30):hair(s,rng.uniform(.2,.95),rng.choice([-1,1])*rng.uniform(1,1.3),True)
m=bpy.data.meshes.new('Brows');m.from_pydata([v[:] for v in V],[],Fc);o=bpy.data.objects.new('Brows',m);bpy.context.scene.collection.objects.link(o)
bones=sorted({b for w in Wt for b in w});gr={b:o.vertex_groups.new(name=b) for b in bones}
for i,w in enumerate(Wt):
    top=sorted(w.items(),key=lambda x:-x[1])[:4];t=sum(x[1] for x in top)
    for b,x in top:gr[b].add([i],x/t,'REPLACE')
uv=m.uv_layers.new(name='UVMap');cl=m.color_attributes.new('Col','BYTE_COLOR','CORNER')
for l in m.loops:
    c=Cl[l.vertex_index];cl.data[l.index].color=(c,c*.97,c*.94,1);uv.data[l.index].uv=((l.vertex_index%2),.5)
for p in m.polygons:p.use_smooth=True
# seen from both sides: every ribbon must face out of his face
flip=[p for p in m.polygons if p.normal.dot(Nr[p.vertices[0]])<0]
for p in flip:p.flip()
m.normals_split_custom_set_from_vertices([n[:] for n in Nr])
o.parent=arm;md=o.modifiers.new('Armature','ARMATURE');md.object=arm
mat=bpy.data.materials.new('Brows');mat.use_nodes=True;mat.node_tree.nodes['Principled BSDF'].inputs['Base Color'].default_value=(.035,.021,.014,1);mat.node_tree.nodes['Principled BSDF'].inputs['Roughness'].default_value=.6;m.materials.append(mat)
print('verts',len(V),'quads',len(Fc),'flipped',len(flip),bones,'dims',[round(x*3.57,4) for x in o.dimensions])
if len(sys.argv)>3:
    S=bpy.context.scene
    for q in bpy.data.objects:
        if q.type=='MESH':q.hide_render=q.name not in('Face','Brows','Eyes','Hair')
        if q.type=='LIGHT':q.hide_render=True
    c=bpy.data.cameras.new('c');c.lens=110;C=bpy.data.objects.new('c',c);C.location=(.12,-.85,1.98);C.rotation_euler=(math.pi/2,0,math.atan2(.12,.7));S.collection.objects.link(C);S.camera=C
    l=bpy.data.lights.new('l','AREA');l.energy=9;l.size=.5;x=bpy.data.objects.new('l',l);x.location=(-.5,-.9,2.4);x.rotation_euler=(math.radians(60),0,math.radians(-30));S.collection.objects.link(x)
    S.render.engine='CYCLES';S.cycles.samples=24;S.cycles.use_denoising=False;S.render.resolution_x=1000;S.render.resolution_y=640;S.render.resolution_percentage=100;S.render.filepath=sys.argv[3];S.view_settings.view_transform='Standard'
    S.world=bpy.data.worlds.new('w');S.world.use_nodes=True;S.world.node_tree.nodes['Background'].inputs[0].default_value=(.25,.25,.27,1);bpy.ops.render.render(write_still=True)
m.materials.clear()
bpy.ops.object.select_all(action='DESELECT');o.select_set(True);arm.select_set(True);bpy.context.view_layer.objects.active=arm
bpy.ops.export_scene.fbx(filepath=dst,use_selection=True,apply_unit_scale=True,apply_scale_options='FBX_SCALE_UNITS',axis_forward='-Z',axis_up='Y',object_types={'ARMATURE','MESH'},use_mesh_modifiers=False,mesh_smooth_type='OFF',bake_space_transform=True,add_leaf_bones=False,use_armature_deform_only=True,bake_anim=False,colors_type='SRGB')
