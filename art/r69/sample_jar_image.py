import bpy,math
from mathutils import Vector
bpy.ops.wm.read_factory_settings(use_empty=True); sc=bpy.context.scene
def M(n,f):
    m=bpy.data.materials.new(n); m.use_nodes=True; t=m.node_tree; b=t.nodes['Principled BSDF']; f(t,b); return m
def g(t,b): b.inputs['Base Color'].default_value=(.93,.97,.95,1); b.inputs['Roughness'].default_value=.02; b.inputs['IOR'].default_value=1.47; b.inputs['Transmission Weight'].default_value=1
def w(t,b):
    b.inputs['Base Color'].default_value=(.95,.95,.9,1); b.inputs['Roughness'].default_value=0; b.inputs['IOR'].default_value=1.33; b.inputs['Transmission Weight'].default_value=1
    v=t.nodes.new('ShaderNodeVolumeAbsorption'); v.inputs['Color'].default_value=(.50,.50,.28,1); n=t.nodes.new('ShaderNodeTexNoise'); n.inputs['Scale'].default_value=1.3; n.inputs['Detail'].default_value=5; n.inputs['Distortion'].default_value=2.2
    mr=t.nodes.new('ShaderNodeMapRange'); mr.inputs[1].default_value=.35; mr.inputs[2].default_value=.7; mr.inputs[3].default_value=.25; mr.inputs[4].default_value=1.25; t.links.new(n.outputs[0],mr.inputs[0]); t.links.new(mr.outputs[0],v.inputs['Density']); t.links.new(v.outputs[0],t.nodes['Material Output'].inputs['Volume'])
def lathe(prof,m,n=96):
    me=bpy.data.meshes.new('l'); V=[];F=[]
    for r,z in prof:
        for k in range(n): a=2*math.pi*k/n; V.append((r*math.cos(a),r*math.sin(a),z))
    for i in range(len(prof)-1):
        for k in range(n): F.append((i*n+k,i*n+(k+1)%n,(i+1)*n+(k+1)%n,(i+1)*n+k))
    F.append(tuple(range(n))[::-1]); 
    if prof[-1][0]>.01: F.append(tuple((len(prof)-1)*n+k for k in range(n)))
    me.from_pydata(V,[],F); me.update(); o=bpy.data.objects.new('l',me); sc.collection.objects.link(o); o.data.materials.append(m)
    for p in me.polygons: p.use_smooth=len(p.vertices)<5
    import bmesh; bm=bmesh.new(); bm.from_mesh(me); bmesh.ops.recalc_face_normals(bm,faces=bm.faces); bm.to_mesh(me); bm.free(); return o
G=M('g',g); Wm=M('w',w)
lathe([(1.0,-1.55),(1.10,-1.5),(1.16,-1.4),(1.16,1.35),(1.12,1.5),(.95,1.66),(.86,1.74),(.86,2.2),(.78,2.2),(.78,1.72),(.87,1.60),(1.03,1.45),(1.06,1.35),(1.06,-1.38),(1.0,-1.44),(0.005,-1.44)],G)
lathe([(.96,-1.43),(1.055,-1.36),(1.055,1.12),(0.005,1.12)],Wm)
# the lamp it is held up to, and a dim room
L=bpy.data.objects.new('l',bpy.data.lights.new('l','AREA')); L.data.shape='DISK'; L.data.size=3.4; L.data.energy=560; L.data.color=(1,.86,.62); L.location=(.2,6,.25); L.rotation_euler=(math.radians(-90),0,0); sc.collection.objects.link(L)
bpy.ops.mesh.primitive_plane_add(size=60,location=(0,9,0),rotation=(math.pi/2,0,0)); p=bpy.context.object
def wall(t,b):
    for n in list(t.nodes): 
        if n.type!='OUTPUT_MATERIAL': t.nodes.remove(n)
    e=t.nodes.new('ShaderNodeEmission'); c=t.nodes.new('ShaderNodeTexCoord'); gr=t.nodes.new('ShaderNodeVectorMath'); gr.operation='LENGTH'; t.links.new(c.outputs['Object'],gr.inputs[0]); mr=t.nodes.new('ShaderNodeMapRange'); mr.interpolation_type='SMOOTHERSTEP'; mr.inputs[1].default_value=0; mr.inputs[2].default_value=7.5; mr.inputs[3].default_value=1; mr.inputs[4].default_value=0; t.links.new(gr.outputs['Value'],mr.inputs[0]); mu=t.nodes.new('ShaderNodeMath'); mu.operation='POWER'; mu.inputs[1].default_value=1.6; t.links.new(mr.outputs[0],mu.inputs[0]); e.inputs[0].default_value=(1,.83,.56,1); m2=t.nodes.new('ShaderNodeMath'); m2.operation='MULTIPLY_ADD'; m2.inputs[1].default_value=.9; m2.inputs[2].default_value=.006; t.links.new(mu.outputs[0],m2.inputs[0]); t.links.new(m2.outputs[0],e.inputs[1]); t.links.new(e.outputs[0],next(n for n in t.nodes if n.type=='OUTPUT_MATERIAL').inputs[0])
p.data.materials.append(M('wall',wall))
L.data.energy=60; L.visible_camera=False; L.visible_transmission=False; L.visible_glossy=False
R=bpy.data.objects.new('r',bpy.data.lights.new('r','AREA')); R.data.size=.7; R.data.size_y=4; R.data.shape='RECTANGLE'; R.data.energy=45; R.data.color=(.75,.85,1); R.location=(-4,-3,1.5); R.rotation_euler=(Vector((0,0,0))-R.location).to_track_quat('-Z','Y').to_euler(); sc.collection.objects.link(R)
c=bpy.data.objects.new('c',bpy.data.cameras.new('c')); sc.collection.objects.link(c); sc.camera=c; c.data.lens=70; c.location=(0,-9.3,.05); c.rotation_euler=(math.pi/2,0,0)
sc.world=bpy.data.worlds.new('w'); sc.render.engine='CYCLES'; sc.cycles.samples=40; sc.cycles.use_denoising=True; sc.cycles.max_bounces=14; sc.cycles.transmission_bounces=12; sc.cycles.caustics_refractive=True
sc.render.resolution_x=1144; sc.render.resolution_y=624; sc.view_settings.view_transform='AgX'; sc.render.filepath='/tmp/mf/jar.png'; bpy.ops.render.render(write_still=True)
