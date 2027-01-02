import sys; sys.path.insert(0,'/tmp/mf'); from lib import *
path,tag=sys.argv[sys.argv.index('--')+1:][:2]; want=sys.argv[sys.argv.index('--')+3:] or list(PO)
out,sk=load(path); off=fit(out); objs=[(out,(.05,.16,.4)),(sk,(.8,.42,.28))]
data=[(o,toR(verts(o),off),W(o,BN)) for o,_ in objs]
for o,col in objs:
    m=bpy.data.materials.new(o.name); m.use_nodes=True; nt=m.node_tree; b=nt.nodes['Principled BSDF']; b.inputs['Roughness'].default_value=.8
    g=nt.nodes.new('ShaderNodeNewGeometry'); mix=nt.nodes.new('ShaderNodeMix'); mix.data_type='RGBA'; mix.inputs[7].default_value=(1,0,1,1); nt.links.new(g.outputs['Backfacing'],mix.inputs[0])
    if o is out:
        uv=nt.nodes.new('ShaderNodeUVMap'); im=nt.nodes.new('ShaderNodeTexChecker'); im.inputs['Scale'].default_value=1
        sys.argv=['x']; from fix import weld,comps
        c=o.data.color_attributes.new('P','FLOAT_COLOR','CORNER'); base=verts(o); pid,n=weld(base); cp=comps(o.data,pid,n); mn=np.bincount(cp).argmax()
        for p in o.data.polygons:
            u=np.mean([o.data.uv_layers[0].data[l].uv[:] for l in p.loop_indices],0); z=base[list(p.vertices)].mean(0)[2]
            q=(.05,.16,.4,1) if z>1.05 else (.3,.2,.1,1)
            if cp[p.vertices[0]]!=mn and z>.3: q=(.6,.5,.0,1)
            for l in p.loop_indices: c.data[l].color=q
        at=nt.nodes.new('ShaderNodeAttribute'); at.attribute_name='P'; nt.links.new(at.outputs['Color'],mix.inputs[6])
    else: mix.inputs[6].default_value=(*col,1)
    nt.links.new(mix.outputs[2],b.inputs['Base Color']); o.data.materials.clear(); o.data.materials.append(m)
    for p in o.data.polygons: p.use_smooth=True
    for md in list(o.modifiers): o.modifiers.remove(md)
    o.parent=None; o.matrix_world=Matrix.Identity(4)
    for x in list(o.data.shape_keys.key_blocks) if o.data.shape_keys else []: pass
sc=bpy.context.scene; cam=bpy.data.objects.new('c',bpy.data.cameras.new('c')); sc.collection.objects.link(cam); sc.camera=cam; cam.data.lens=45
for e,r in((3,(.7,.3,.5)),(1.2,(-.8,-.4,2.5))):
    l=bpy.data.objects.new('l',bpy.data.lights.new('l','SUN')); l.data.energy=e; l.rotation_euler=r; sc.collection.objects.link(l)
sc.render.engine='BLENDER_WORKBENCH' if False else 'CYCLES'; sc.cycles.samples=6; sc.cycles.max_bounces=1; sc.render.resolution_x=sc.render.resolution_y=420
sc.world=bpy.data.worlds.new('w'); sc.world.use_nodes=True; sc.world.node_tree.nodes['Background'].inputs[0].default_value=(.45,.45,.45,1)
for p in want:
    allv=[]
    for o,R,w in data:
        v=toB(skin(R,w,p)); o.data.vertices.foreach_set('co',v.astype('f').ravel()); o.data.update(); allv.append(v)
    V=allv[0]; c=(V.min(0)+V.max(0))/2; r=np.linalg.norm(V.max(0)-V.min(0))/2
    for k,d in enumerate(((1,-.5,.6),(-1,.9,.7),(.2,-1,-.35))):
        d=Vector(d).normalized(); cam.location=Vector(c)+d*r*2.5; cam.rotation_euler=(-d).to_track_quat('-Z','Y').to_euler(); sc.render.filepath=f'/tmp/mf/{tag}_{p}_{k}.png'; bpy.ops.render.render(write_still=True)
