# kit-requires: works_finish.py
# kit-requires: f3_hat_rail.py
# Assemble with art/hq/assemble.py. OUT holds the cropped v3 files.
DEST=OUT
review_kit=lambda *args:None
review_export(KIT,[board(),hanger()])
def story_views():
    global OUT
    from mathutils.bvhtree import BVHTree
    sc=SCN
    old=set(sc.objects)
    bpy.ops.import_scene.fbx(filepath=os.path.join(HAT_DIR,'F2_Room2_Clearwell_B.fbx'),
        use_custom_normals=True,use_image_search=False)
    hat=sc.objects['HardHat']
    for ob in set(sc.objects)-old-{hat}:
        ob.hide_render=True
    hat.data.transform(Matrix.Scale(STUD,4) @ hat.matrix_world)
    hat.matrix_world=Matrix.Identity(4)
    hat.data.uv_layers[0].name='Atlas'
    hat.data.materials.clear()
    previous=OUT
    try:
        OUT=HAT_DIR
        dry=atlas_material('HardHat')
    finally:
        OUT=previous
    hat.data.materials.append(dry)
    wet=dry.copy()
    nt=wet.node_tree
    bs=nt.nodes['Principled BSDF']
    mul=nt.nodes.new('ShaderNodeVectorMath')
    mul.operation='SCALE'
    mul.inputs['Scale'].default_value=.38
    nt.links.new(bs.inputs['Base Color'].links[0].from_socket,mul.inputs[0])
    nt.links.new(mul.outputs[0],bs.inputs['Base Color'])
    nt.links.remove(bs.inputs['Roughness'].links[0])
    bs.inputs['Roughness'].default_value=.13
    # Undo the original tank-floor rest rotation by fitting the brim plane.
    coords=np.array([tuple(v.co) for v in hat.data.vertices])
    hat.data.calc_loop_triangles()
    assert len(hat.data.loop_triangles)==6884
    def unroll(a):
        return Matrix.Rotation(math.radians(-a),3,'X') @ Matrix.Rotation(math.pi,3,'Z')
    def score(a):
        h=coords@np.array(unroll(a))[2]
        return max(np.histogram(h,bins=700)[0])
    tilt=max(np.arange(90.,138.,.025),key=score)
    rot=Matrix.Rotation(math.pi/2,3,'X') @ Matrix.Rotation(math.pi/2,3,'Z') @ unroll(tilt)
    aligned=coords@np.array(rot).T
    lo,hi=aligned.min(0),aligned.max(0)
    print('Room 2 tilt',tilt,'local size',hi-lo)
    # Brim at back. Set the folded suspension against the inside of the crook.
    hook=sc.objects['F3HatHook']
    pin=sc.objects['F3HatHook_Pin']
    hook.location=pin.location=PIN
    sc.view_layers[0].update()
    def tree(ob):
        mesh_tree=BVHTree.FromPolygons([ob.matrix_world@v.co for v in ob.data.vertices],
            [tuple(poly.vertices) for poly in ob.data.polygons])
        return mesh_tree
    def pose(yaw,pitch,swing):
        R=Matrix.Rotation(math.radians(swing),3,'Y')@Matrix.Rotation(math.radians(yaw),3,'Z')@Matrix.Rotation(math.radians(pitch),3,'X')@rot
        co=coords@np.array(R).T
        low,high=co.min(0),co.max(0)
        shell=BVHTree.FromPolygons([R@v.co for v in hat.data.vertices],[tuple(p.vertices) for p in hat.data.polygons])
        def contact(t):
            return [len(shell.overlap(BVHTree.FromPolygons([ob.matrix_world@v.co-t for v in ob.data.vertices],[tuple(p.vertices) for p in ob.data.polygons]))) for ob in (hook,pin,sc.objects['F3HatRail'])]
        for depth in [.069,.056,.046,.078,.09,.105]:
            for i in range(63):
                t=Vector((-(low[0]+high[0])/2,-depth-high[1],.068-i*.002-high[2]))
                hits=contact(t)
                if sum(hits):
                    if i>0 and hits[0] and not sum(hits[1:]):
                        t.z+=.002
                        assert not sum(contact(t))
                        print('pose',yaw,pitch,swing,depth,t.z+high[2],flush=True)
                        return Matrix.Translation(t)@R.to_4x4()
                    break
        print('unsupported',yaw,pitch,swing,flush=True)
        return None
    def place(data):
        obj=bpy.data.objects.new(data.name,data)
        sc.collection.objects.link(obj)
        return obj
    wall=place(bpy.data.meshes.new('Landing backing'))
    wall.data.from_pydata([(-10,0,-6),(10,0,-6),(10,0,6),(-10,0,6)],[],[(0,1,2,3)])
    mat=bpy.data.materials.new('Concrete')
    mat.node_tree.nodes['Principled BSDF'].inputs['Base Color'].default_value=(.086,.094,.092,1)
    wall.data.materials.append(mat)
    for pos,energy,size,color in [((-.69,-.65,.88),23,.66,(1.,.83,.64)),((1,-.48,.15),7,.46,(.61,.82,1.))]:
        light=place(bpy.data.lights.new('Work light','AREA'))
        light.location=pos
        light.rotation_euler=(-light.location).to_track_quat('-Z','Y').to_euler()
        light.data.energy=energy
        light.data.size=size
        light.data.color=color
    sc.world=bpy.data.worlds.new('Wall')
    sc.world.node_tree.nodes['Background'].inputs['Strength'].default_value=.13
    cam=place(bpy.data.cameras.new('Eye'))
    sc.camera=cam
    cam.data.sensor_fit='VERTICAL'
    sc.render.engine='CYCLES'
    sc.cycles.samples=4
    sc.cycles.use_denoising=True
    def shot(name,w,h,dist,fov):
        target=Vector((0,-.085,-.094))
        cam.location=target+Vector((0,-dist,0))
        cam.rotation_euler=(target-cam.location).to_track_quat('-Z','Y').to_euler()
        cam.data.angle_y=math.radians(fov)
        sc.render.resolution_x,sc.render.resolution_y=w,h
        sc.render.filepath=os.path.join(DEST,name+'.png')
        bpy.ops.render.render(write_still=True)
    options=[pose(*a) for a in [(0,0,0),(22,-6,4),(-32,-10,-7),(14,-4,4),(-20,-2,-3)]]
    choices=[v for v in options if v is not None]
    assert len(choices)>=3
    for i,mat in zip([0,-1,1],choices):
        for ob in (hook,pin,hat):
            copy=ob if not i else ob.copy()
            if i: sc.collection.objects.link(copy)
            copy.matrix_world=Matrix.Translation((i*PITCH,0,0))@(mat if ob==hat else ob.matrix_world)
    shot('pose_comparison',1080,450,1.28,24)
story_views()
