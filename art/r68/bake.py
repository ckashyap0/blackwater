# bake the three meshes to one map set each, export fbx with the maps inside
import bpy,os,math
d=os.path.expanduser('~/Downloads/BlackWater/Assets/')
sc=bpy.data.scenes['R68_Key']; bpy.context.window.scene=sc
sc.render.engine='CYCLES'; sc.cycles.samples=24; sc.render.bake.margin=8; sc.render.bake.use_clear=True
out={}
for n,res in(('Key',512),('Stand',1024)):
    o=bpy.data.objects['BW5_R68_'+n]; o.location=(0,0,0); o.rotation_euler=(0,0,0); o.scale=(1,1,1)
    for q in sc.objects: q.hide_render=(q!=o)
    bpy.ops.object.select_all(action='DESELECT'); o.select_set(True); bpy.context.view_layer.objects.active=o
    while o.data.uv_layers: o.data.uv_layers.remove(o.data.uv_layers[0])
    o.data.uv_layers.new(name='UVMap')
    bpy.ops.object.mode_set(mode='EDIT'); bpy.ops.mesh.select_all(action='SELECT'); bpy.ops.uv.smart_project(angle_limit=math.radians(60),island_margin=.006); bpy.ops.object.mode_set(mode='OBJECT')
    im={}
    for i in list(bpy.data.images):
        if i.name.startswith('R68_'+n+'_'): bpy.data.images.remove(i)
    for k in('Color','Normal','Rough','Metal'):
        i=bpy.data.images.new('R68_%s_%s'%(n,k),res,res); 
        if k!='Color': i.colorspace_settings.name='Non-Color'
        im[k]=i
    mats=[s.material for s in o.material_slots]
    def target(i):
        for m in mats:
            t=m.node_tree; x=t.nodes.get('BK') or t.nodes.new('ShaderNodeTexImage'); x.name='BK'; x.image=i; t.nodes.active=x; x.select=True
    def emit(sock):
        keep=[]
        for m in mats:
            t=m.node_tree; b=next(x for x in t.nodes if x.type=='BSDF_PRINCIPLED'); ou=next(x for x in t.nodes if x.type=='OUTPUT_MATERIAL')
            e=t.nodes.new('ShaderNodeEmission'); s=b.inputs[sock]
            if s.links: t.links.new(s.links[0].from_socket,e.inputs[0])
            else:
                v=s.default_value; e.inputs[0].default_value=(v,v,v,1) if isinstance(v,float) else v
            t.links.new(e.outputs[0],ou.inputs[0]); keep.append((t,b,ou,e))
        return keep
    def undo(keep):
        for t,b,ou,e in keep: t.links.new(b.outputs[0],ou.inputs[0]); t.nodes.remove(e)
    for k,s in(('Color','Base Color'),('Rough','Roughness'),('Metal','Metallic')):
        target(im[k]); q=emit(s); bpy.ops.object.bake(type='EMIT'); undo(q)
    target(im['Normal']); bpy.ops.object.bake(type='NORMAL')
    for k,i in im.items():
        i.filepath_raw=d+'Textures/R68_%s_%s.png'%(n,k); i.file_format='PNG'; i.save()
    # one material with the maps, as glb (Open Cloud makes the SurfaceAppearance from it)
    c=o.copy(); c.data=o.data.copy(); c.name='R68_'+n; sc.collection.objects.link(c)
    m=bpy.data.materials.new('R68G_'+n); m.use_nodes=True; t=m.node_tree; b=next(x for x in t.nodes if x.type=='BSDF_PRINCIPLED')
    def tex(k):
        x=t.nodes.new('ShaderNodeTexImage'); x.image=im[k]; return x
    for k,q in(('Color','Base Color'),('Rough','Roughness'),('Metal','Metallic')): t.links.new(tex(k).outputs[0],b.inputs[q])
    nm=t.nodes.new('ShaderNodeNormalMap'); t.links.new(tex('Normal').outputs[0],nm.inputs['Color']); t.links.new(nm.outputs[0],b.inputs['Normal'])
    c.data.materials.clear(); c.data.materials.append(m)
    for p in c.data.polygons: p.material_index=0
    bpy.ops.object.select_all(action='DESELECT'); c.select_set(True); bpy.context.view_layer.objects.active=c
    bpy.ops.export_scene.gltf(filepath=d+'Models/R68_%s.glb'%n,export_format='GLB',use_selection=True,export_yup=True,export_apply=True)
    vs=[v.co for v in c.data.vertices]; out[n]=[[round(min(v[k] for v in vs),4),round(max(v[k] for v in vs),4)] for k in range(3)]; bpy.data.objects.remove(c)
bpy.ops.wm.save_as_mainfile(filepath=d+'Blender/BW5_R68_KeySwitch.blend',copy=True)
result=out
