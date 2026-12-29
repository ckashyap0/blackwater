import re
def pose(arm,weights,jawk=.55):
    txt=open('/tmp/ss/ReplicatedStorage/Game/Shared/Config/MartyFacePoses.luau').read();P={}
    for m in re.finditer(r'\n\t(\w+)=\{\n(.*?)\n\t\}',txt,re.S):
        P[m[1]]={b:[float(x) for x in v.split(',')] for b,v in re.findall(r'(\w+)=\{([^}]*)\}',m[2])}
    J={'Jaw','LowerTeeth','LowerLipL','LowerLipR','LipCornerL','LipCornerR'}
    for pb in arm.pose.bones:pb.matrix_basis=Matrix()
    bpy.context.view_layer.update();tgt={}
    from mathutils import Quaternion
    for n,w in weights.items():
        for b,v in P[n].items():
            k=w*(jawk if n=='roar' and b in J else 1)
            q=Quaternion((v[3],v[0],v[1],v[2]));m=q.to_matrix().to_4x4();m.translation=v[4:]
            q=Quaternion().slerp(q,min(1,k));mm=q.to_matrix().to_4x4()
            # pivot-true blend: lerp the bone's own origin
            h=arm.data.bones[b].head_local if b in arm.data.bones else None
            if h is None:continue
            mm.translation=h.lerp(m@h,k)-(q.to_matrix()@h);tgt[b]=mm@tgt.get(b,Matrix()) if b not in tgt else mm
    order=sorted(tgt,key=lambda b:len(arm.data.bones[b].parent_recursive))
    for b in order:arm.pose.bones[b].matrix=tgt[b]@arm.data.bones[b].matrix_local;bpy.context.view_layer.update()
def shot(path,cam,look,lens=70,res=(900,900),samples=24,mats=None,energy=3):
    S=bpy.context.scene
    for o in list(bpy.data.objects):
        if o.type in('LIGHT','CAMERA'):bpy.data.objects.remove(o)
    c=bpy.data.cameras.new('c');c.lens=lens;c.clip_start=.001;C=bpy.data.objects.new('c',c);C.location=cam;C.rotation_euler=(Vector(look)-Vector(cam)).to_track_quat('-Z','Y').to_euler();S.collection.objects.link(C);S.camera=C
    for loc,e,sz in(((-.35,-.75,2.15),energy,.25),((.5,-.6,1.95),energy*.45,.4),((0,-.45,1.72),energy*.10,.1)):
        l=bpy.data.lights.new('l','AREA');l.energy=e;l.size=sz;x=bpy.data.objects.new('l',l);x.location=loc;x.rotation_euler=(Vector((0,-.13,1.87))-Vector(loc)).to_track_quat('-Z','Y').to_euler();S.collection.objects.link(x)
    S.render.engine='CYCLES';S.cycles.samples=samples;S.cycles.use_denoising=False;S.render.resolution_x,S.render.resolution_y=res;S.render.resolution_percentage=100;S.view_settings.view_transform='Standard'
    S.world=bpy.data.worlds.new('w');S.world.use_nodes=True;S.world.node_tree.nodes['Background'].inputs[0].default_value=(.10,.10,.11,1)
    S.render.filepath=path;bpy.ops.render.render(write_still=True)
