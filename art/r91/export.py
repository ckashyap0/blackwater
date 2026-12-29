import bpy
from mathutils import Matrix
bpy.ops.wm.open_mainfile(filepath='BW_MartyMouth.blend')
arm=bpy.data.objects['MartyScreamRig'];o=bpy.data.objects['Teeth']
for b in arm.pose.bones:b.matrix_basis=Matrix()
bpy.context.view_layer.update()
for q in list(bpy.data.objects):
    if q not in(arm,o):bpy.data.objects.remove(q)
o.data.materials.clear()
for a in list(o.data.attributes):
    if a.name=='A':o.data.attributes.remove(a)
import bmesh;b=bmesh.new();b.from_mesh(o.data);bmesh.ops.triangulate(b,faces=b.faces[:]);b.to_mesh(o.data);b.free()
# raise the lip side of the upper gum, so from below you never look over its edge
import numpy as np
me=o.data;par=list(range(len(me.vertices)))
def fnd(a):
    while par[a]!=a:par[a]=par[par[a]];a=par[a]
    return a
for e in me.edges:par[fnd(e.vertices[0])]=fnd(e.vertices[1])
top=max((v for v in me.vertices),key=lambda v:v.co.z);comp=fnd(top.index);C=[v for v in me.vertices if fnd(v.index)==comp]
print('gum verts',len(C));ss=lambda a,b,x:(lambda t:t*t*(3-2*t))(min(1,max(0,(x-a)/(b-a))))
# rows of 17+ across: use the outer face = the first 9 of every row
idx=sorted(v.index for v in C);W=len(C)//91;print('row',W,len(C)%91)
for k,i in enumerate(idx):
    c=k%W
    if c<=4:
        v=me.vertices[i];w=(1,.72,.42,.18,.05)[c];fr=1-ss(.026,.039,abs(v.co.x))
        v.co.z+=.011*w*fr;v.co.y-=.0085*w*fr
print('tris',len(o.data.polygons),'dims',[x*3.57 for x in o.dimensions],'groups',[g.name for g in o.vertex_groups])
vs=[v.co for v in o.data.vertices];print([ (min(v[i] for v in vs),max(v[i] for v in vs)) for i in range(3)])
bpy.ops.object.select_all(action='DESELECT');o.select_set(True);arm.select_set(True);bpy.context.view_layer.objects.active=arm
bpy.ops.export_scene.fbx(filepath='BW_MartyMouth.fbx',use_selection=True,apply_unit_scale=True,apply_scale_options='FBX_SCALE_UNITS',axis_forward='-Z',axis_up='Y',object_types={'ARMATURE','MESH'},use_mesh_modifiers=False,mesh_smooth_type='OFF',bake_space_transform=True,add_leaf_bones=False,use_armature_deform_only=True,bake_anim=False)
