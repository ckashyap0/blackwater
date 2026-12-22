# kit-requires: works_finish.py
"""Landing rail. Room 2 hat FBX is a read-only render reference only."""
KIT='F3_HatRail'
SURF_W={'Rail':.92,'Brass':1.,'Steel':1.,'Hook':1.24,'Dark':.9,
        **{'No'+str(i):1.95 for i in range(1,6)}}
PITCH=.372
PIN=(0,-.039,0)
HAT_DIR=os.environ.get('BW_HAT_DIR',os.path.expanduser('~/Downloads/BlackWaterModels/BW2/room2_b'))


def board():
    p=Prop('F3HatRail','wall',texture_set=KIT,density_class='furniture')
    p.notes['']='Rear origin on wall, middle pin at local (0,0,-.13) studs. Slot pitch 1.24 studs.'
    p.box('Rail',(1.86,.032,.206),(0,-.016,.013),bevel=.008)
    # Folded upper and lower returns with a worn rolled edge.
    for z in (-.081,.106):
        p.box('Rail',(1.854,.021,.015),(0,-.031,z),bevel=.005,seg=1)
    for x in (-.892,.892):
        for z in (-.043,.067):
            p.cyl('Brass',.021,.004,(x,-.033,z),axis='Y',seg=14,bevel=0)
            p.cyl('Steel',.014,.01,(x,-.039,z),axis='Y',seg=6,bevel=0)
    for i in range(5):
        x=PITCH*(i-2)
        p.box('Brass',(.108,.006,.054),(x,-.034,.063),bevel=.002,seg=1,
              front_surf='No'+str(i+1))
        for dx in (-.044,.044):
            p.cyl('Steel',.004,.003,(x+dx,-.038,.063),axis='Y',seg=8,bevel=0)
        p.cyl('Brass',.029,.009,(x,-.035,0),axis='Y',seg=18,bevel=.002)
    p.detail=((0,-.033,.045),.302,18,9)
    return p


def hanger():
    p=Prop('F3HatHook','wall',weight=2.3,texture_set=KIT)
    p.notes['']='Origin on pin centre. Swing about local Roblox Z. Keep Pin separate.'
    # Forged drop, swept up into a blunt return beneath the hat suspension.
    p.cyl('Hook',.023,.017,(0,-.009,0),axis='Y',seg=20,bevel=.003)
    pts=[(0,-.011,-.012),(0,-.012,-.054)]
    for a in np.linspace(0,math.pi/2,7):
        pts.append((0,-.034+.022*math.cos(a),-.068-.022*math.sin(a)))
    pts.append((0,-.086,-.09))
    for a in np.linspace(0,math.pi/2,7):
        pts.append((0,-.095-.019*math.sin(a),-.071-.019*math.cos(a)))
    pts.append((0,-.114,-.052))
    p.sweep('Hook',pts,.009,seg=12)
    p.lathe('Brass',[(0,-.061),(.011,-.061),(.013,-.057),(.013,-.048),
                     (.01,-.043),(.006,-.041),(0,-.041)],(0,-.114,0),seg=14)
    p.part('_Pin','Rename Pin. Centre on pivot line, Z along wall normal.')
    p.cyl('Steel',.012,.025,(0,-.01,0),axis='Y',seg=16,bevel=.002)
    p.box('Dark',(.016,.001,.0028),(0,-.0225,0),rot=(0,.45,0),bevel=0)
    p.detail=((0,-.098,-.068),.12,47,10)
    p.views=[(20,7),(-52,14),(74,-8)]
    return p


def number(i):
    w,h=512,256
    surface=paper(h,w,721+i,(.92,.858,.69),.33)
    mask=text_raster(w,h,[(str(i).zfill(2),w//2,h//2,175,FONTB,0,0,'CENTER')])
    for y in (14,241):
        draw_line(mask,(14,y),(497,y),5)
    for x in (14,497):
        draw_line(mask,(x,14),(x,241),5)
    return to_bpy('Shift '+str(i),ink(surface,mask,(.026,.071,.063),.98))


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
    fixed=[tree(ob) for ob in (hook,pin,sc.objects['F3HatRail'])]
    def seat(y,z):
        hat.matrix_world=Matrix.Translation((-(hi[0]+lo[0])/2,y-hi[1],z-hi[2]))@rot.to_4x4()
        shell=tree(hat)
        return [len(b.overlap(shell)) for b in fixed]
    solutions=[]
    for depth in (.069,.072,.075,.078,.081,.084):
        if solutions: break
        for i in range(60):
            top=.06-i*.002
            counts=seat(-depth,top)
            if sum(counts):
                if i>0 and counts[0] and not sum(counts[1:]):
                    solutions.append((depth,top+.002))
                break
    print('Supported positions',solutions)
    assert solutions,'check hook contact'
    depth,top=solutions[0]
    assert sum(seat(-depth,top))==0
    print('Hat pose, metres',hat.matrix_world)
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
    hats=[hat]
    for i in (-2,-1,1,2):
        for ob in (hook,pin,hat):
            inst=ob.copy()
            sc.collection.objects.link(inst)
            inst.matrix_world=Matrix.Translation((i*PITCH,0,0))@ob.matrix_world
            if ob==hat:
                hats.append(inst)
                inst.hide_render=i>0
    hat.data=hat.data.copy()
    cam=place(bpy.data.cameras.new('Landing eye'))
    sc.camera=cam
    cam.data.sensor_fit='VERTICAL'
    cam.data.clip_start=.01
    sc.render.engine='CYCLES'
    sc.cycles.samples=4
    sc.cycles.use_denoising=True
    for state in ('dry','wet','empty'):
        hat.hide_render=state=='empty'
        hat.data.materials[0]=wet if state=='wet' else dry
        for d in (0,8,18):
            target=Vector((0,-.085,-.094))
            off=Vector((.165,-.78,.025)) if not d else Vector((0,-STUD*d,0))
            cam.location=target+off
            cam.rotation_euler=(-off).to_track_quat('-Z','Y').to_euler()
            cam.data.angle_y=math.radians(70 if d else 39)
            sc.render.resolution_x,sc.render.resolution_y=(844,390) if d else (720,720)
            sc.render.filepath=os.path.join(PREV,state+'_'+str(d)+'.png')
            bpy.ops.render.render(write_still=True)


def main():
    props=[board(),hanger()]
    if '--review-only' in ARGS:
        review_export(KIT,props)
    else:
        specs={'Rail':(paint,dict(base=(.079,.228,.195),chips=.72,rust=.53,grime=.8)),
               'Hook':(metal,dict(base=(.29,.274,.223),rough=.39,tarnish=.78,rust=.37)),
               'Steel':(metal,dict(base=(.49,.46,.389),rough=.38,tarnish=.75)),
               'Brass':(metal,dict(base=(.57,.394,.162),rough=.42,tarnish=.85,pit=.39)),
               'Dark':(rubber,dict(base=(.046,.038,.031)))}
        for i in range(1,6):
            specs['No'+str(i)]=(imagesurf,dict(im=number(i),rough=.61,grime=.18))
        works_kit(KIT,props,specs,resolutions={KIT:(2048,1024)})
    if not NORENDER:
        story_views()


if not os.environ.get('BW_NOMAIN'):
    main()

