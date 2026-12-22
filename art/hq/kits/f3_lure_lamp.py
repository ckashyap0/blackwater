# kit-requires: works_finish.py
"""Local Floor 3 bulkhead and isolator. Dimensions in metres."""
KIT='F3_Lure'
SURF_W={'Iron':1.,'Guard':1.,'Seal':.9,'Porcelain':1.,'Oxide':1.12,'Lens':1.,'Steel':.92}
HINGE=(0,-.117,-.043)


def bulkhead():
    p=Prop('F3LureLamp','wall',texture_set=KIT,density_class='machine')
    p.tri_limit=3001
    p.notes['']='Wall plane Y=0. Keep existing light and attach lens independently.'
    p.box('Iron',(.193,.043,.432),(0,-.0215,0),bevel=.015)
    p.box('Seal',(.172,.014,.374),(0,-.046,0),bevel=.005,seg=1)
    # Four projecting fixing ears and exposed hex heads.
    for s in (-1,1):
        for h in (-1,1):
            p.box('Iron',(.065,.019,.054),(s*.104,-.01,h*.16),bevel=.008,seg=1)
            p.cyl('Steel',.013,.011,(s*.115,-.024,h*.16),axis='Y',seg=6,bevel=0)
        # Stepped cast caps with a gasket on the glass side.
        profile=[(0,.138),(.106,.138),(.113,.145),(.113,.157),(.097,.164),(.086,.192),(.075,.199),(0,.199)]
        p.lathe('Iron',[(r,z*s) for r,z in profile[::s]],(0,-.125,0),seg=20)
        p.cyl('Seal',.092,.012,(0,-.125,.135*s),seg=20,bevel=0)
        p.lathe('Guard',[(.109,-.0045),(.114,-.0045),(.114,.0045),(.109,.0045)],(0,-.125,.149*s),seg=20)
    for r,h,z,mat in [(.038,.024,.209,'Steel'),(.029,.029,.234,'Seal'),(.021,.019,.254,'Steel')]:
        p.cyl(mat,r,h,(0,-.125,z),seg=20,bevel=0)
    # Cage uprights seated in the two cast lips. Hoop welds touch the rods.
    for a in np.linspace(-1.44,1.44,7):
        p.cyl('Guard',.005,.288,(.099*math.sin(a),-.125-.099*math.cos(a),0),seg=7,bevel=0)
    for z in (-.076,.076):
        pts=[(.105*math.sin(a),-.125-.105*math.cos(a),z) for a in np.linspace(-2.4,2.4,18)]
        p.sweep('Guard',pts,.005,seg=6)
    p.detail=((0,-.211,.131),.206,28,15)
    return p


def lens_shell():
    p=Prop('F3LureLamp','wall')
    p.part('_Lens','Independent frosted diffuser. Retain existing lit and dead semantics.')
    p.lathe('Lens',[(0,-.132),(.075,-.132),(.082,-.121),(.086,-.108),(.086,.108),(.082,.121),(.075,.132),(0,.132)],(0,-.125,0),seg=24)
    p.detail=((0,-.211,.131),.206,28,15)
    return p


def isolator():
    p=Prop('F3LureSwitch','wall',texture_set=KIT,density_class='machine')
    p.tri_limit=1501
    p.notes['']='Wall plane Y=0. Upper face reserved for original plate.'
    for mat,w,d,h,y,b in [('Iron',.214,.078,.33,-.039,.014),('Seal',.219,.009,.334,-.08,.004),
                          ('Iron',.223,.022,.338,-.094,.009)]:
        p.box(mat,(w,d,h),(0,y,0),bevel=b,seg=2 if mat=='Iron' else 1,
              cull=((0,-1,0),(0,1,0)) if mat=='Seal' else ((0,-1 if d>.05 else 1,0),))
    for s in (-1,1):
        for t in (-1,1):
            x,z=s*.087,t*.144
            p.cyl('Steel',.009,.005,(x,-.107,z),axis='Y',seg=12,bevel=0)
            p.box('Seal',(.013,.001,.002),(x,-.1096,z),rot=(0,.49*s*t,0),bevel=0)
        p.box('Seal',(.031,.006,.122),(s*.052,-.106,-.043),bevel=.002,seg=1)
        p.box('Iron',(.026,.046,.091),(s*.052,-.124,-.043),bevel=.01,seg=1)
        p.cyl('Steel',.013,.013,(s*.068,-.117,-.043),axis='X',seg=8,bevel=0)
    for z,r,h,slot in [(.177,.033,.022,'Steel'),(.195,.026,.016,'Seal'),(.211,.03,.018,'Steel'),(.233,.018,.03,'Guard')]:
        p.cyl(slot,r,h,(0,-.04,z),seg=10,bevel=0)
    p.cyl('Seal',.031,.081,HINGE,axis='X',seg=16,bevel=.003)
    # I / O marks stay visible beside the lever.
    p.box('Porcelain',(.006,.002,.022),(.082,-.1058,.011),bevel=.0006,seg=1)
    p.torus('Porcelain',.009,.0025,(.082,-.106,-.098),axis='Y',seg=12,side=5)
    p.part('_Lever','Rotate around local X at (0,-.117,-.043) metres. Roblox +38 up, -38 down. Blender signs reversed.')
    p.box('Steel',(.039,.098,.021),(0,-.174,-.043),bevel=.005,seg=1)
    p.box('Oxide',(.118,.046,.048),(0,-.223,-.043),bevel=.012)
    for z in (-.052,-.043,-.034):
        p.box('Oxide',(.091,.005,.005),(0,-.246,z),bevel=.0015,seg=1)
    p.detail=((0,-.19,-.043),.223,28,20)
    return p

def export_lens():
    # Dedicated untextured FBX. No atlas binding or light belongs in this file.
    name='F3LureLamp_Lens'
    path=os.path.join(OUT,name+'.fbx')
    if '--review-only' not in ARGS:
        bm=lens_shell().parts['_Lens']
        bmesh.ops.triangulate(bm,faces=list(bm.faces))
        bm.normal_update()
        mesh=bpy.data.meshes.new(name)
        bm.to_mesh(mesh)
        bm.free()
        mesh.transform(Matrix.Scale(S,4))
        while mesh.uv_layers:
            mesh.uv_layers.remove(mesh.uv_layers[0])
        obj=bpy.data.objects.new(name,mesh)
        SCN.collection.objects.link(obj)
        bpy.ops.object.select_all(action='DESELECT')
        obj.select_set(True)
        bpy.context.view_layer.objects.active=obj
        bpy.ops.export_scene.fbx(filepath=path,use_selection=True,object_types={'MESH'},
            apply_unit_scale=True,axis_forward='-Z',axis_up='Y',mesh_smooth_type='OFF',
            use_tspace=False,use_mesh_modifiers=False,bake_anim=False,path_mode='RELATIVE')
        bpy.data.objects.remove(obj,do_unlink=True)
    bpy.ops.import_scene.fbx(filepath=path,use_custom_normals=True,use_image_search=False)
    lens=SCN.objects[name]
    lens.data.transform(Matrix.Scale(STUD,4) @ lens.matrix_world)
    lens.matrix_world=Matrix.Identity(4)
    assert len(lens.data.materials)==0 and len(lens.data.polygons)==288
    assert all(len(p.vertices)==3 and p.area>0 for p in lens.data.polygons)
    print('Detached lens checked:',len(lens.data.polygons),'triangles')
    return lens


def state_views():
    # Independent review scene only. No light or camera in the exported FBX.
    sc=SCN
    sc.render.engine='CYCLES'
    sc.cycles.samples=4
    sc.cycles.use_denoising=True
    def place(data):
        ob=bpy.data.objects.new(data.name,data)
        sc.collection.objects.link(ob)
        return ob
    panel=place(bpy.data.meshes.new('Test wall'))
    panel.data.from_pydata([(-14,0,-10),(14,0,-10),(14,0,10),(-14,0,10)],[],[(0,1,2,3)])
    wall=bpy.data.materials.new('Slate')
    wall.diffuse_color=(.075,.094,.109,1)
    panel.data.materials.append(wall)
    key=place(bpy.data.lights.new('Work light','AREA'))
    key.location=(-.55,-.62,.7)
    key.rotation_euler=(-key.location).to_track_quat('-Z','Y').to_euler()
    key.data.energy=14
    key.data.size=.55
    fill=place(bpy.data.lights.new('Rim','AREA'))
    fill.location=(.51,-.4,.13)
    fill.rotation_euler=(-fill.location).to_track_quat('-Z','Y').to_euler()
    fill.data.energy=4
    fill.data.color=(.6,.81,1.)
    fill.data.size=.38
    cam=place(bpy.data.cameras.new('Observer'))
    sc.camera=cam
    cam.data.sensor_fit='VERTICAL'
    cam.data.clip_start=.01
    lens=sc.objects['F3LureLamp_Lens']
    lever=sc.objects['F3LureSwitch_Lever']
    glow=bpy.data.materials.new('Preview only - untextured diffuser')
    glow.use_nodes=True
    lens.data.materials.append(glow)
    def linear(rgb):
        return tuple(((v/255+.055)/1.055)**2.4 for v in rgb)+(1.,)
    bs=next(n for n in glow.node_tree.nodes if n.type=='BSDF_PRINCIPLED')
    bs.inputs['Emission Color'].default_value=linear((255,206,140))
    for lamp in [True,False]:
        for ob in sc.objects:
            if ob.name.startswith('F3Lure'):
                ob.hide_render=ob.name.startswith('F3LureLamp')!=lamp
        for live in [False,True]:
            pivot=Matrix.Translation(Vector(HINGE))
            lever.matrix_world=pivot @ Matrix.Rotation(math.radians(-38 if live else 38),4,'X') @ pivot.inverted()
            bs.inputs['Emission Strength'].default_value=16 if live and lamp else 0
            state=('lit' if live else 'dead') if lamp else ('on' if live else 'off')
            bs.inputs['Base Color'].default_value=linear((255,206,140) if live else (70,64,54))
            bs.inputs['Roughness'].default_value=.23
            if live and not lamp:
                bpy.context.view_layer.update()
                high=max((lever.matrix_world@v.co).z for v in lever.data.vertices)
                print('Label flat width and height below screw line, studs:',(.223-2*.009)/STUD,(.144-.009-high)/STUD,'raised top',high/STUD)
            for shot in ([0,8,28,'dark'] if lamp else [0,8,28,'front'] if live else [0,8,28]):
                dark=shot=='dark'
                d=28 if dark else 0 if shot=='front' else shot
                key.data.energy=.014 if dark else 14
                fill.data.energy=.004 if dark else 4
                sc.world.node_tree.nodes['Background'].inputs['Strength'].default_value=.02 if dark else 1
                target=Vector((0,-.115,.018 if lamp else .03))
                offset=Vector((.35,-.91,.16)).normalized()*(.91 if lamp else .735) if not d else Vector((0,-d*STUD,0))
                if shot=='front':
                    offset=Vector((0,-.735,0))
                cam.location=target+offset
                cam.rotation_euler=(-offset).to_track_quat('-Z','Y').to_euler()
                cam.data.angle_y=math.radians(70 if d else 38)
                sc.render.resolution_x,sc.render.resolution_y=(844,390) if d else (800,800)
                sc.render.filepath=os.path.join(PREV,state+'_'+str(shot)+'.png')
                bpy.ops.render.render(write_still=True)

def main():
    specs={'Iron':(paint,dict(base=(.113,.245,.234),chips=.72,grime=.84,rust=.46)),
           'Guard':(metal,dict(base=(.396,.326,.209),rough=.45,tarnish=.82,rust=.43,pit=.52)),
           'Porcelain':(enamel,dict(base=(.94,.89,.71),chips=.15)),
           'Seal':(rubber,dict(base=(.05,.045,.04))),
           'Steel':(metal,dict(base=(.49,.47,.42),rough=.39,tarnish=.72,pit=.38)),
           'Oxide':(paint,dict(base=(.78,.168,.041),chips=.43,grime=.53))}
    if '--review-only' in ARGS:
        review_export(KIT,[bulkhead(),isolator()])
    else:
        works_kit(KIT,[bulkhead(),isolator()],specs,resolutions={KIT:(2048,1024)})
    export_lens()
    if not NORENDER:
        state_views()


if not os.environ.get('BW_NOMAIN'):
    main()

