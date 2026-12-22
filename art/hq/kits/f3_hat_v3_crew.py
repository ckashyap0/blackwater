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
    # Original hat local X grows toward the visor. Rasterize vertical rivulets in mesh space.
    size=512
    uv=np.array([tuple(i.uv) for i in hat.data.uv_layers[0].data])*size-.5
    rough=np.full((size,size),np.nan)
    for tri in hat.data.loop_triangles:
        a,b,c=uv[list(tri.loops)]
        u,v=b-a,c-a
        det=u[0]*v[1]-u[1]*v[0]
        if abs(det)<1e-8: continue
        x0,y0=np.maximum(0,np.floor(np.minimum(np.minimum(a,b),c))).astype(int)
        x1,y1=np.minimum(size-1,np.ceil(np.maximum(np.maximum(a,b),c))).astype(int)
        y,x=np.mgrid[y0:y1+1,x0:x1+1]
        s=((x-a[0])*v[1]-(y-a[1])*v[0])/det
        t=((y-a[1])*u[0]-(x-a[0])*u[1])/det
        ok=(s>=0)&(t>=0)&(s+t<=1)
        if not ok.any():continue
        q=coords[list(tri.vertices)]
        pts=q[0]+s[ok,None]*(q[1]-q[0])+t[ok,None]*(q[2]-q[0])
        h=(pts[:,0]-coords[:,0].min())/.315
        across=pts@np.array(rot)[0]
        phase=across*275+.46*np.sin(h*9+across*43)+1.6*np.sin(across*56)
        trails=np.clip((np.cos(phase)-.67)*3,0,1)
        rough[y[ok],x[ok]]=np.clip(.38-.28*h-.23*trails+.045*np.cos(phase*.32+h*13),.075,.47)
    for _ in range(6):
        for axis in (0,1):
            for k in (-1,1):
                rough=np.where(np.isnan(rough),np.roll(rough,k,axis),rough)
    rough=np.nan_to_num(rough,nan=.25)
    im=bpy.data.images.new('HatWet_Rough',size,size,alpha=False)
    im.colorspace_settings.name='Non-Color'
    im.pixels.foreach_set(np.stack([rough]*3+[np.ones_like(rough)],axis=2).astype(np.float32).ravel())
    im.filepath_raw=os.path.join(DEST,'HatWet_Rough.png');im.file_format='PNG';im.save()
    tex=nt.nodes.new('ShaderNodeTexImage');tex.image=im
    nt.links.new(tex.outputs[0],bs.inputs['Roughness'])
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
    import json
    basis=np.array([[-1,0,0],[0,0,1],[0,1,0]])
    table=[]
    shapes=[]
    mid=Vector((coords.max(0)+coords.min(0))/2)
    for i,angles in enumerate([(18,-5,3),(24,-8,-4),(22,-6,4),(16,-4,-3),(26,-7,6)]):
        m=pose(*angles)
        assert m is not None
        offset=Matrix.Translation(((i-2)*PITCH,0,0))
        for ob in (hook,pin,hat):
            copy=ob.copy()
            sc.collection.objects.link(copy)
            copy.matrix_world=offset@(m if ob==hat else ob.matrix_world)
            if ob==hat:
                copy.data=hat.data.copy()
                copy.data.materials[0]=wet if i==4 else dry
                M=copy.matrix_world
                shapes.append(tree(copy))
                pos=np.round(basis@np.array(M@mid)/STUD,6)
                R=np.round(basis@np.array(M.to_3x3())@basis.T,7)
                check=((coords-np.array(mid))@basis.T/STUD)@R.T+pos
                truth=(coords@np.array(M.to_3x3()).T+np.array(M.translation))@basis.T/STUD
                err=float(np.linalg.norm(check-truth,axis=1).max())
                assert err<.005 and truth[:,2].max()<0
                table.append(dict(slot=i+1,center=pos.tolist(),rotation=R.flatten().tolist(),error=err,
                    top=float(truth[:,1].max()),bottom=float(truth[:,1].min())))
    for i,b in enumerate(shapes):
        for a in shapes[:i]:assert not a.overlap(b)
    for obj in (hook,pin,hat):obj.hide_render=True
    with open(os.path.join(DEST,'placements.json'),'w') as file:json.dump(table,file,indent=2)
    print('PASS five seats, wall, neighbours and placement',max(v['error'] for v in table),flush=True)
    if NORENDER:return
    for d in (8,18):shot('crew_'+str(d),844,390,.3*d,70)
    shot('crew_detail',1500,480,1.7,22)
story_views()

