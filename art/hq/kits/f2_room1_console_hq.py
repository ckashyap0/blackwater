"""BlackWater | Clearwell instruments, BW Works drawing CW/2, 1962.

Build with art/hq/assemble.py. Parts in an assembly share the R50 floor/wall
datum, including in subset exports. Only the moving spindles have local origins.

Use --cycles-review for the inspection rig. Add --review-only --shift-review
to photograph both assemblies together on the same tiled backing. In the
normal review each mesh has three shared assembly views and one unique detail.
For a re-review, --details Name1,Name2 refreshes only those close-ups and
fills in missing ones. Assembly views and both sheets always regenerate.
Use --only for tests in a separate folder. A normal build always bakes every set.
"""
from math import sin, cos, pi, radians

KIT = 'F2_Room1_Console_HQ'
ANGLE = math.atan2(.29, .55)
DECK = Matrix.Rotation(ANGLE, 3, 'X')
WALL = Matrix.Rotation(pi/2, 3, 'X')
UP = Matrix.Identity(3)
NORMAL = DECK.col[2].copy()
RUN = math.hypot(.55, .29)
METER_X = [(i - 2.5)*.36 for i in range(6)]
SWITCH_X = [(i - 7.5)*.13 for i in range(16)]
READINGS = [1.86, 3.6, 5.4, 6.7, 4.2, 5.8]
UNITS = ['LEVEL  m', 'FLOW  ML/d', 'PRESS  psi'] * 2
LAMP_COLOURS = ['Ruby', 'Opal', 'Amber', 'Emerald'] * 4
PILOTS = [(750,120,'Ruby'), (750,225,'Emerald'), (750,330,'Emerald'),
          (520,140,'Amber'), (520,310,'Opal'), (820,225,'Emerald'),
          (380,140,'Ruby'), (380,310,'Emerald'), (980,285,'Amber'), (230,90,'Opal')]
PIVOTS = {}
BIG = {'ConsoleBody', 'ConsoleLedge', 'ConsoleHardware', 'MimicBoard'}
SURF_W = {'Inside': .16, 'Deck': 1.57, 'Diagram': 1.28, 'Band': .32,
          'Lino': 1.3, 'Nose': .57, 'Stamp': 1.4, 'Seal': .92, 'Screw': 1.4}


def on(x, s, h=0):
    return Vector((x, .25 - .55*s, 1.15 - .29*s)) + h*NORMAL


def part(name, note, grade='hand'):
    p = Prop(name, 'wall' if name.startswith('Mimic') else 'floor',
             texture_set=name, density_class=grade)
    p.notes[''] = note
    p.tri_limit = 10000
    return p

# The 5.2 framework's bake_set only accepts 512/1024. Use the same emission
# sockets, attribute, padding, normal convention and area reduction at 4096.
# Keep the built-in path for all 1024 sets.
standard_bake = bake_set
standard_review = review_kit
standard_record = mesh_record


def mesh_record(o, prop, set_name):
    entry = standard_record(o,prop,set_name)
    entry['assembly'] = 'MimicBoard' if prop.kind == 'wall' else 'Console'
    if prop.name in PIVOTS:
        j = int(prop.name[-1])-1
        pivot = roblox_studs(PIVOTS[prop.name])
        centre = entry['bbox_centre_from_origin_roblox_studs']
        # Preserve verify.py's common-datum fields as well as the local
        # animation centre a bounds-centred MeshPart actually needs.
        entry['spindle'] = dict(
            fbx_origin_blender_metres=list(PIVOTS[prop.name]),
            pivot_roblox_studs=pivot,
            pivot_from_bbox_centre_roblox_studs=[round(x-y,6) for x,y in zip(pivot,centre)],
            axis_blender=list(NORMAL), axis_roblox=[0.,NORMAL.z,NORMAL.y],
            label=UNITS[j], reading=READINGS[j], limits=[0,10],
            degrees_per_unit=-10, angle_from_up_deg=50-10*READINGS[j])
    if prop.name == 'MeterCovers':
        entry['roblox'] = dict(Transparency=.91,CastShadow=False,DoubleSided=False)
    if prop.name in ('ConsoleLenses','MimicLenses'):
        jewels = ([(on(x,.5,.012),c) for x,c in zip(SWITCH_X,LAMP_COLOURS)]
                  if prop.kind != 'wall' else
                  [(((ix/1024-.5)*2.4,-.06,(.5-iy/512)*1.2),c) for ix,iy,c in PILOTS])
        entry['jewels'] = [dict(base_roblox_studs=roblox_studs(pos),colour=c) for pos,c in jewels]
    return entry


def large_set(objects, name, bake, output):
    log('texture set', name, bake, '->', output)
    unwrap_and_pack(objects, output, bake)
    o, = objects
    mesh = o.data
    if name == 'ConsoleBody':
        open_trim_uv(o,output)
    density = face_density(mesh, output)
    if not np.isfinite(density).all() or density.min() <= 0:
        raise ValueError('Degenerate UVs: ' + name)
    for m, mat in enumerate(mesh.materials):
        group = density[[poly.index for poly in mesh.polygons if poly.material_index == m]]
        if group.size:
            log(mat.name,'px/stud minimum, median, max', np.round([group.min(),np.median(group),group.max()],1))
    attr = mesh.attributes.new('BakePPM','FLOAT','FACE')
    attr.data.foreach_set('value',(density*(bake/output/STUD)).astype(np.float32))
    SCN.render.engine = 'CYCLES'
    SCN.render.bake.target = 'IMAGE_TEXTURES'
    SCN.cycles.samples = 1 if bake > output else 2
    set_mode(objects, 'OBJECT')
    graphs = [MATNB[m.name] for m in mesh.materials]
    for nb in graphs:
        for node in nb.N:
            if node.type == 'AMBIENT_OCCLUSION':
                node.samples = 6
            elif node.type == 'BEVEL':
                node.samples = 4
        s = nb.mat_sockets
        if 'ppm' not in s:
            s['ppm'] = nb.n('ShaderNodeAttribute','Fac',_attribute_name='BakePPM')
            s['packed'] = nb.n('ShaderNodeCombineXYZ', X=s['rough'], Y=s['metal'], Z=s['height'])

    def emit(channel):
        target = bpy.data.images.new('Bake',bake,bake,float_buffer=True,alpha=False)
        target.colorspace_settings.name = 'Non-Color'
        for nb in graphs:
            em = next(n for n in nb.N if n.type == 'EMISSION')
            nb.Lk.new(nb.mat_sockets[channel], em.inputs[0])
            nb.tgt.image = target
            nb.N.active = nb.tgt
        bpy.ops.object.bake(type='EMIT', margin=2*bake//output,margin_type='EXTEND',use_clear=True)
        pixels = image_pixels(target)
        bpy.data.images.remove(target)
        if not np.isfinite(pixels).all():
            raise ValueError('Non-finite bake: '+name)
        log(name,'baked',channel)
        return pixels

    paths = {}
    def write(channel, data):
        rgb = reduce_map(data,output,normal=channel=='Normal',color=channel=='Color')
        paths[channel] = name+'_'+channel+'.png'
        to_bpy(name+'_'+channel,np.flipud(rgb).squeeze(),
               'sRGB' if channel=='Color' else 'Non-Color',save=os.path.join(OUT,paths[channel]))

    ppm = emit('ppm')[:,:,:1].copy()
    mask = ppm[:,:,0] > .01
    if not mask.any():
        raise ValueError('No coverage: '+name)
    write('Color', pushpull(emit('color')[:,:,:3],mask))
    packed = pushpull(emit('packed')[:,:,:3],mask)
    for i,key in enumerate(('Rough','Metal')):
        write(key,packed[:,:,i:i+1])
    write('Normal',normal_pixels(packed[:,:,2:3],ppm,.1,strength=2.1)[:,:,:3])
    mesh.attributes.remove(mesh.attributes['BakePPM'])
    mesh.materials.clear()
    mesh.materials.append(atlas_material(name))
    mesh.uv_layers.remove(mesh.uv_layers['Design'])
    return paths, {o.name:density}


def bake_set(objects, name, bake_size, output_size):
    # Explicit, opt-in reuse only for unchanged sets during review iterations.
    o, = objects
    if name in REUSE:
        cache = np.load(os.path.join(TMP,name+'_uv.npz'))
        mesh = o.data
        if bake_size != cache['size'] or not np.array_equal(cache['xyz'],np.array([v.co[:] for v in mesh.vertices])):
            raise ValueError('Rebuild changed geometry: '+name)
        # Blender can permute faces when bevelled pieces are welded. Restore
        # UVs and visibility by vertex identity, never by old polygon number.
        corners = cache['corners']
        hidden = set(cache['hidden'])
        by_face = {}
        offset = 0
        for index,count in enumerate(cache['counts']):
            loop = range(offset,offset+count)
            verts = {int(corners[i]):i for i in loop}
            by_face[tuple(sorted(verts))] = (index,verts)
            offset += count
        if len(by_face) != len(mesh.polygons):
            raise ValueError('Rebuild changed topology: '+name)
        order,covered = [],[]
        for face in mesh.polygons:
            index,lookup = by_face[tuple(sorted(face.vertices))]
            order.extend(lookup[v] for v in face.vertices)
            if index in hidden:
                covered.append(face.index)
        uv = cache['uv'].reshape(-1,2)[order]
        mesh.uv_layers['Atlas'].data.foreach_set('uv',uv.ravel())
        mesh.uv_layers.remove(mesh.uv_layers['Design'])
        mesh.materials.clear()
        mesh.materials.append(atlas_material(name))
        o['hidden_faces'] = covered
        result = ({k:name+'_'+k+'.png' for k in ('Color','Rough','Metal','Normal')},
                  {name:face_density(mesh,output_size)})
    else:
        fn = large_set if output_size > 1024 else standard_bake
        result = fn(objects,name,bake_size,output_size)
        uv = np.empty(len(o.data.loops)*2,np.float32)
        o.data.uv_layers['Atlas'].data.foreach_get('uv',uv)
        np.savez(os.path.join(TMP,name+'_uv.npz'),uv=uv,size=bake_size,
                 corners=[l.vertex_index for l in o.data.loops],
                 counts=[p.loop_total for p in o.data.polygons],
                 xyz=np.array([v.co[:] for v in o.data.vertices]),hidden=list(o.get('hidden_faces',[])))
    if name in PIVOTS:
        # run_kit has already recorded the assembly-space bounds. It scales
        # mesh data by S at export, but copies object translations verbatim.
        o.data.transform(Matrix.Translation(-PIVOTS[name]))
        o.location = PIVOTS[name]*S
        o.data.update()
    return result


def review_kit(kit, props, groups):
    for name in PIVOTS:
        if name in groups and '--shape' not in ARGS and '--review-only' not in ARGS:
            groups[name][0].location = PIVOTS[name]
    for ob in groups.get('MeterCovers',[]):
        if '--shape' in ARGS:
            ob.hide_render = 'MeterFaces' in groups
        else:
            shader = ob.data.materials[0].node_tree.nodes['Principled BSDF']
            shader.inputs['Alpha'].default_value = .09
    if '--shift-review' in ARGS:
        return shift_review(kit,groups)
    assemblies = {}
    for label in ('Console','Mimic'):
        members = [ob for key in groups if key.startswith('Mimic') == (label=='Mimic')
                   for ob in groups[key] if not ob.hide_render]
        if members:
            assemblies[label] = members
    views = []
    for label in assemblies:
        wall = label=='Mimic'
        p = Prop(label,'wall' if wall else 'floor')
        p.views = [(0,0),(-43,16),(53,-12)] if wall else [(0,32),(-48,22),(69,12)]
        p.detail = ((.51,-.05,.092),.765,-27,6) if wall else (on(-.82,.435),.55,-21,53)
        views.append(p)
    def review_settings(scene):
        if '--shape' in ARGS:
            scene.render.resolution_percentage = 50
            scene.cycles.samples = 1
        else:
            scene.cycles.samples = 3
            scene.cycles.max_bounces = 2
            scene.view_settings.exposure = -.34
    SCN.render.use_persistent_data = True
    bpy.app.handlers.render_init.append(review_settings)
    try:
        standard_review(kit, views, assemblies)
    finally:
        bpy.app.handlers.render_init.remove(review_settings)
    if '--shape' not in ARGS:
        inspections(kit,props,groups)


def inspections(kit, props, groups):
    """Full-assembly elevations are shared by the parts they show. Frame each
    inspection separately, in situ: check clearances, registration and glare."""
    import shutil
    sc = SCN
    sc.render.resolution_x = sc.render.resolution_y = 1024
    sc.render.resolution_percentage = 100
    sc.cycles.samples = 3
    sc.cycles.max_bounces = 2
    sc.cycles.transparent_max_bounces = 4
    sc.cycles.use_denoising = True
    sc.view_settings.exposure = -.35
    def link(data):
        ob = bpy.data.objects.new(data.name,data)
        sc.collection.objects.link(ob)
        return ob
    def area(name,colour,width,height):
        lamp = link(bpy.data.lights.new(name,'AREA'))
        lamp.data.color = colour
        lamp.data.shape = 'RECTANGLE'
        lamp.data.size = width
        lamp.data.size_y = height
        return lamp
    def aim(ob,where,target):
        ob.location = where
        ob.rotation_euler = (Vector(target)-ob.location).to_track_quat('-Z','Y').to_euler()

    camera = link(bpy.data.cameras.new('Inspection'))
    sc.camera = camera
    camera.data.type = 'ORTHO'
    camera.data.clip_start = .004
    key = area('Batten',(1,.739,.48),1.22,.23)
    fill = area('Window bounce',(.54,.705,1),1.64,1.23)
    focus = {
        'ConsoleBody': ((-.82,-.39,.433),.845,-29,5),
        'ConsoleLedge': ((-.83,-.49,.801),.486,16,64),
        'ConsoleHardware': (on(1,.65),.254,24,38),
        'ConsoleLenses': (on(.69,.592),.345,9,42),
        'ConsoleLegends': (on(-.277,.76),.54,-6,60),
        'MeterFaces': (on(-.721,.247),.596,-5,65),
        'MeterCovers': (on(.179,.198),.272,43,27),
        'MimicBoard': ((-.65,-.05,.119),1.09,-12,1),
        'MimicLenses': ((.583,-.058,.269),.301,26,-11),
    }
    for j,x in enumerate(METER_X):
        focus['MeterNeedle%d'%(j+1)] = (on(x,.21),.234,(-14,9,0,-5,18,-9)[j],(53,70,62,60,54,63)[j])
    sheet = np.full((((len(props)+2)//3)*524+12,3*524+12,3),.062,np.float32)
    selected = set(ARGS[ARGS.index('--details')+1].split(',')) if '--details' in ARGS else set()
    if selected and ('--review-only' not in ARGS or not selected <= set(groups)):
        raise ValueError('--details requires --review-only and valid mesh names')
    for i,p in enumerate(props):
        name = p.name
        wall = p.kind == 'wall'
        family = 'Mimic' if wall else 'Console'
        for direction in ('front','left','right'):
            origin = os.path.join(PREV,family+'_'+direction+'.png')
            shutil.copyfile(origin,os.path.join(PREV,name+'_'+direction+'.png'))
        for label,objects in groups.items():
            for ob in objects:
                ob.hide_render = label.startswith('Mimic') != wall
        point,width,az,el = focus[name]
        target = Vector(point)
        a,b = radians(az),radians(el)
        camera.data.ortho_scale = width
        aim(camera,target+Vector((sin(a)*cos(b),-cos(a)*cos(b),sin(b)))*2.6,target)
        aim(key,target+Vector((-.69,-.88,.985)),target)
        aim(fill,target+Vector((1.1,-.35,.36)),target)
        key.data.energy,fill.data.energy = 59,16
        path = os.path.join(PREV,name+'_detail.png')
        if not selected or name in selected or not os.path.isfile(path):
            sc.render.filepath = path
            bpy.ops.render.render(write_still=True)
            log('inspection',name)
        y,x = 12+(i//3)*524,12+(i%3)*524
        sheet[y:y+512,x:x+512] = reduce_map(from_file(path)[:,:,:3],512)
    to_bpy('Details',sheet,save=os.path.join(OUT,kit+'_details.png'))
    for ob in (camera,key,fill):
        bpy.data.objects.remove(ob,do_unlink=True)
    for objects in groups.values():
        for ob in objects:
            ob.hide_render = False


def cap(p, pts, surf, uv=None):
    b = p.bm()
    f = b.faces.new([b.verts.new(v) for v in pts])
    f.normal_update()
    p._finish_faces([f], surf, uv, False)
    return f


def skin(p, centre, basis, outlines, surfaces, end=None, uv=None):
    """An open-backed pressing. Each outline is (width, height, radius, lift, subdivisions)."""
    centre = Vector(centre)
    rings = [[centre + basis @ Vector((x, y, z)) for x,y in roundrect(w,h,r,k)]
             for w,h,r,z,k in outlines]
    faces = loft(p, surfaces[0], rings)
    n = len(rings[0])
    for j, mat in enumerate(surfaces):
        if mat != surfaces[0]:
            p._finish_faces(faces[j*n:(j+1)*n], mat)
    if end:
        cap(p, rings[-1], end, uv)
    return faces


def press(p, mat, centre, basis, w,h,r,d, bevel, k=2, end=None, uv=None):
    return skin(p, centre, basis,
                [(w,h,r,0,k),(w,h,r,d-bevel,k),
                 (w-2*bevel,h-2*bevel,r-bevel,d,k)], [mat,mat], end or mat, uv)


def turn(p, origin, basis, profile, materials, sides, angle=0):
    """One continuous turning. Material per interval, dimensions in mm."""
    fs = p.lathe(materials[0], [(r*.001, z*.001) for r,z in profile],
                 origin, rot=basis, seg=sides, a0=angle, a1=TAU+angle)
    for i, m in enumerate(materials):
        if m != materials[0]:
            p._finish_faces(fs[i*sides:(i+1)*sides], m)
    return fs


def fastener(p, pos, basis, radius, seed, mat='Screw', sides=10):
    # Slotted cheese head, including an actual recess in the height bake.
    twist = basis @ Matrix.Rotation(seed*2.39 + .37, 3, 'Z')
    centre = Vector(pos)
    fs = p.lathe(mat, [(radius,0),(.81*radius,.36*radius),(0,.37*radius)],
                 centre, rot=twist, seg=sides)
    def local(v):
        q = twist.transposed() @ (v-centre)
        return (.5 + .5*q.x/radius, .5 + .5*q.y/radius)
    p._finish_faces(fs, mat, local)


def section(p, mat, bounds, yz, bevel=.004):
    fs = p.sweep(mat, [(x,0,0) for x in bounds], prof=prof_yz_alongX(chamfer(yz, bevel)))
    p._finish_faces(fs[-2:], 'Inside')
    return fs


def cheeks(p, side):
    # Wrap the perimeter back around a sunk, bolted end plate. The narrow return
    # follows even the two re-entrant corners at the desk overhang.
    path = [(-.385,0),(.425,0),(.425,1.155),(.25,1.155),(-.305,.865),
            (-.305,.80),(-.665,.80),(-.665,.755),(-.405,.755),(-.405,.06)]
    def inset(i, offset):
        v = Vector(path[i])
        a = (v-Vector(path[i-1])).normalized()
        b = (Vector(path[(i+1)%len(path)])-v).normalized()
        return v + Vector((-a.y-b.y,a.x+b.x))*offset/(1+a.dot(b))
    def outline(x, d):
        pts = chamfer([inset(i,d) for i in range(len(path))], .009-.36*d)
        return [(side*x,y,z) for y,z in pts[::side]]
    rings = [outline(x,d) for x,d in ((1.17,.004),(1.174,0),(1.195,0),(1.199,.002),
                                       (1.2,.005),(1.2,.014),(1.198,.017),(1.195,.018))]
    loft(p,'Bottle',rings)
    cap(p,rings[-1],'Side')
    cap(p,rings[0][::-1],'Inside')
    basis = Matrix.Rotation(side*pi/2,3,'Y')
    for j,(y,z) in enumerate([(-.335,.046),(.37,.046),(-.36,.41),(.37,.41),
                              (-.357,.72),(.37,.72),(-.261,.838),(.17,1.061),(.371,1.107)]):
        fastener(p,(1.195*side,y,z),basis,.009,j+side,'Oxide' if j in (0,3,6) else 'Screw')


def access(p, x, index):
    # Flush door flange and return. A raised louvre is a folded hood over
    # the dark punched slot. The pull bridges a black dished escutcheon.
    base = Vector((x,-.38,.404))
    skin(p,base,WALL,[(.566,.634,.014,0,3),(.566,.634,.014,.014,3),
                      (.562,.630,.012,.018,3),(.554,.622,.008,.020,3)],
         ['Shadow','Grey','Grey'],'Grey')
    for i in range(6):
        z = .54 + .023*i
        skin(p,(x,-.4,z),WALL,[(.315,.017,.007,0,1),(.307,.013,.005,.001,1)],
             ['Shadow'],'Void')
        # Gently pressed ends turn down at the ends of the slit.
        path = [(x+a,-.400-b,z) for a,b in [(-.16,0),(-.15,.005),(-.138,.007),
                                              (.138,.007),(.15,.005),(.16,0)]]
        p.sweep('Grey',path,prof=[(-.007,-.008),(.002,-.008),(.0025,-.005),
                                  (.002,.002),(-.001,.003),(-.003,-.004)],ref=(0,0,1))
    sign = (-1)**index
    h = x+.209*sign
    press(p,'Shadow',(h,-.4,.425),WALL,.063,.20,.019,.002,.001,end='Recess')
    for s in (-1,1):
        fastener(p,(h,-.402,.425+s*.083),WALL,.0055,index+s)
        # Hinge knuckles.
        p.lathe('Steel',[(0,0),(.007,.001),(.008,.004),(.008,.077),(.006,.08),(0,.08)],
                (x-.269*sign,-.398,.364+.21*s),seg=10)
    path = [(h,-.4-d,.425+dz) for d,dz in ((.002,-.062),(.026,-.062),(.036,-.059),
                                           (.041,-.052),(.042,-.046),(.042,.046),
                                           (.041,.052),(.036,.059),(.026,.062),(.002,.062))]
    p.sweep('Steel',path,.008,seg=10,ref=(1,0,0),caps=False)
    turn(p,(h,-.4,.245),WALL,[(16,0),(16,2),(14,4),(9,4),(8,5),(0,5)],
         ['Shadow','Steel','Steel','Shadow','Brass'],16)
    p.quad('Void',.0025,.011,(h,-.40525,.245),rot=(0,index*.21,0))


def console_body():
    p = part('ConsoleBody','Floor datum. Operator faces +Y in Blender. Writing height 0.8006 m.', 'machine')
    # Recessed toe rail and inset cabinet carcass. Leave out mutually buried
    # sheet backs so the area goes to the doors, cheeks and instrument deck.
    p.box('Shadow',(2.307,.759,.06),(0,.002, .03),bevel=.006,cull=((0,0,1),))
    fs = p.box('Grey',(2.34,.794,.70),(0,.017,.41),bevel=.009,
               cull=((1,0,0),(-1,0,0),(0,0,1),(0,0,-1)))
    p._finish_faces([f for f in fs if abs(f.normal.y) > .99], 'Inside')
    for i in range(4):
        x = (i-1.5)*.573
        access(p,x,i)
        press(p,'Side',(x,.414,.406),Matrix.Rotation(-pi/2,3,'X'),
              .564,.621,.013,.006,.002)
    # Separate sill, desk pan and rear electronics housing with a removable lid.
    pan = section(p,'Grey',(-1.17,1.17),[(-.66,.76),(.42,.76),(.42,.8),(-.66,.8)])
    # Split the pan at the cabinet shoulders. The covered span takes only
    # lining texels, leaving the exposed rolled edge at full resolution.
    for f in pan:
        if abs(f.normal.z) > .999 and f.calc_area() > 1:
            low = f.normal.z < 0
            stop = -.38 if low else -.30
            z = .76 if low else .80
            bmesh.ops.delete(p.bm(),geom=[f],context='FACES_ONLY')
            for a,b,surf in [(-.656,stop,'Grey'),(stop,.416,'Inside')]:
                cap(p,[(x,y,z) for x,y in [(-1.17,a),(1.17,a),(1.17,b),(-1.17,b)][::-1 if low else 1]],surf)
    back = section(p,'Side',(-1.17,1.17),[(-.275,.801),(.42,.801),(.42,1.123),(.246,1.123),(-.275,.835)])
    p._finish_faces([f for f in back if abs(f.normal.z) > .8], 'Inside')
    section(p,'Grey',(-1.17,1.17),[(.25,1.123),(.42,1.123),(.42,1.15),(.25,1.15)])
    section(p,'Grey',(-1.17,1.17),[(-.30,.80),(-.275,.80),(-.275,.861),(-.30,.86)])
    # Dark underfold visible only in the joints between removable panels.
    p.quad('Recess',.018,RUN,on(0,.5,-.010),rot=(ANGLE-pi/2,0,0))
    for side in (-1,1):
        cheeks(p,side)
        fs = p.box('Grey',(1.166,RUN,.010),on(.585*side,.5,-.005),rot=DECK,
                   bevel=.003,cull=((0,0,-1),))
        def desk_uv(v):
            q = DECK.transposed() @ (v-on(0,.5))
            return (q.x/2.34+.5,q.y/RUN+.5)
        p._finish_faces([f for f in fs if f.normal.dot(NORMAL) > .999], 'Deck', desk_uv)
        for i,s in enumerate((.042,.35,.65,.958)):
            fastener(p,on(side*1.138,s),DECK,.0065,i+side)
        for j,x in enumerate((.027,.58)):
            for s in (.035,.965):
                fastener(p,on(side*x,s),DECK,.0057,j+side+9*s)
    # Smart Project can join a broad hidden return to a visible fold. Give the
    # return its own developed pattern, so that it actually gets lining weight.
    # Riveted manufacturer's plate on the service end, inside the envelope
    # of the return. The back of this pressing rests on the inset cheek.
    badge = Vector((1.195,.167,.885))
    side_basis = Matrix(((0,0,1),(1,0,0),(0,1,0)))
    press(p,'Brass',badge,side_basis,.264,.098,.009,.002,.0008,
          end='Badge',uv=lambda v: (.5+(v.y-.167)/.2624,.5+(v.z-.885)/.0964))
    for s in (-1,1):
        fastener(p,badge+Vector((.002,s*.111,0)),side_basis,.0055,s,'Oxide')
    p.patterns = {'Badge':.2624/.0964}
    SURF_W['Badge'] = 2.45
    b = p.bm()
    b.normal_update()
    lining = p._mat('Inside')
    for face in b.faces:
        if face.material_index != lining or face.calc_area() < .25:
            continue
        name = 'Return%02d' % len(p.patterns)
        axis = face.normal.orthogonal().normalized()
        up = face.normal.cross(axis)
        p._finish_faces([face],name,lambda v: (v.dot(axis),v.dot(up)))
        p.patterns[name] = 1.
        SURF_W[name] = .16
    return p


def console_ledge():
    p = part('ConsoleLedge','Lino surface at 2.668667 studs. Keep pad and mug on the inset.', 'furniture')
    press(p,'CorkEdge',(0,-.48,.800),UP,2.30,.33,.009,.0006,.00028,3,end='Lino',
          uv=lambda v: (.5+v.x/2.3,.5+(v.y+.48)/.33))
    skin(p,(0,-.48,.800),UP,[(2.315,.345,.0165,0,3),(2.313,.343,.0155,.0006,3),
                            (2.302,.332,.010,.0006,3),(2.300,.330,.009,.00015,3)],
         ['Steel','Steel','Shadow'])
    return p


def touch_masks():
    # RGBA-like mask in true panel coordinates. Seat contact, finger soil and
    # polish are independent. Only fixed fittings cast baked contact shadows.
    w,h = 3510,933
    v,u = np.ogrid[:h,:w]
    x,y = (u-w*.5)/1500, v/1500
    dx = np.abs((x+.13*8)%.13-.065)
    mx = np.abs((x+1.08)%.36-.18)
    edge = np.maximum(np.maximum(mx-.098,np.abs(y-.2*RUN)-.083),np.abs(x)-1)
    seat = sm(edge,.014,-.002)
    for dist,rad in ((np.maximum(dx-.015,np.abs(y-.72*RUN)-.022),0),
                     (np.hypot(dx,y-.5*RUN),.018),
                     (np.hypot(np.abs(x)-1,y-.62*RUN),.04)):
        seat = np.maximum(seat,sm(dist-rad,.009,-.002)*sm(np.abs(x),1.052,1.04))
    for s in (.36,.86):
        seat = np.maximum(seat,sm(np.maximum(np.abs(x)-1.10,np.abs(y-RUN*s)-.0175),.006,-.003))
    deposit = sm(np.hypot(dx*1.5,y-.72*RUN),.058,.012)*sm(np.abs(x),1.06,1.01)
    deposit *= (.54+.24*np.cos(x*15)+.16*np.sin(x*27))
    polish = sm(np.hypot((x+.21)*.26,y-.64),.128,.03)
    polish = np.maximum(polish,sm(np.hypot(x-1,y-.62*RUN),.079,.035))
    return to_bpy('ContactWear',np.stack([seat,deposit,polish],-1),'Non-Color')


def stove(nb, base, deck=None):
    x,y,z = nb.xyz()
    cloud = nb.noise(5,5,.66,seed=10.2)
    fleck = nb.noise(45,4,.65,seed=7.2)
    tooth = nb.noise(219,2,.58)
    edge = nb.edge(.005,.004,.12)
    soil = nb.sub(1,nb.ao(.041))
    scuff = nb.smooth(nb.noise(122,3,stretch=(.1,1,1.5),seed=3.2),.64,.76)
    d = nb.math('ABSOLUTE',nb.add(x,.188))
    forearm = nb.mul(nb.smooth(y,-.564,-.646),nb.smooth(d,.54,.18))
    polish = nb.mul(forearm,nb.smooth(z,.73,.79))
    if deck:
        contact,prints,rub = nb.xyz(nb.img(deck))
        soil = nb.add(nb.mul(contact,.8),nb.mul(prints,nb.smooth(fleck,.25,.65)))
        polish = nb.mul(rub,nb.smooth(cloud,.26,.68,.58,1))
    damage = nb.add(nb.mul(edge,.68),nb.mul(polish,.21))
    damage = nb.add(damage,nb.mul(nb.sub(fleck,.5),1.05))
    damage = nb.add(damage,nb.mul(scuff,nb.smooth(cloud,.51,.7,0,.39)))
    # Glaze polished through to primer on the lip at the operator's left elbow.
    lip = nb.mul(polish,nb.smooth(y,-.635,-.658))
    nick = nb.smooth(nb.noise(68,3,.65,stretch=(.32,1,1)),.54,.71)
    damage = nb.add(damage,nb.mul(lip,nb.mul(nick,.57)))
    primer = nb.smooth(damage,.744,.805)
    bare = nb.smooth(damage,.828,.877)
    stain = nb.mul(nb.smooth(z,.26,.005),nb.smooth(cloud,.25,.76,.15,.65))
    streak = nb.noise(52,4,.62,stretch=(1,1,.125))
    stain = nb.mul(stain,nb.add(.41,streak))
    # Uneven foot scuffs and oil wiped down from the latch plates.
    if not deck:
        front = nb.smooth(y,-.31,-.39)
        boot = nb.mul(front,nb.smooth(z,.236,.087))
        scuffed = nb.mul(boot,nb.smooth(nb.add(cloud,scuff),.49,.86))
        stain = nb.add(stain,nb.mul(scuffed,.44))
        strip = nb.smooth(nb.math('ABSOLUTE',nb.sub(nb.math('PINGPONG',
                         nb.add(x,1.146),.573),.496)),.095,.022)
        below = nb.smooth(nb.math('ABSOLUTE',nb.sub(z,.393)),.238,.092)
        stain = nb.add(stain,nb.mul(nb.mul(strip,below),nb.mul(front,nb.mul(streak,.59))))
    else:
        # Smears follow the knob arcs, dark specks only where fingers touch.
        rubs = nb.mul(nb.smooth(y,-.05,-.131),nb.smooth(y,-.264,-.17))
        dust = nb.mul(rubs,nb.smooth(nb.add(cloud,fleck),1.095,1.35))
        stain = nb.add(stain,nb.mul(dust,.32))
    tint = nb.mixc(cloud,[v*.72 for v in base],[v*1.115 for v in base])
    tint = nb.mixc(nb.mul(polish,.55),tint,[v*1.22 for v in base])
    tint = nb.mixc(nb.add(stain,nb.mul(soil,.74)),tint,(.074,.051,.027))
    tint = nb.mixc(primer,tint,(.15,.081,.039))
    tint = nb.mixc(bare,tint,(.32,.305,.274))
    rr = nb.add(.28,nb.add(nb.mul(fleck,.15),nb.mul(tooth,.086)))
    rr = nb.mixf(nb.add(stain,soil),rr,.75)
    rr = nb.mixf(polish,rr,.225)
    rr = nb.mixf(primer,rr,.74)
    height = nb.sub(nb.mul(tooth,.093),nb.add(nb.mul(primer,.14),nb.mul(scuff,.028)))
    return tint,nb.mixf(bare,rr,.31),bare,height


def slotted(nb, worn=False):
    c,r,m,h = metal(nb,(.45,.355,.22) if worn else (.57,.56,.49),rough=.33,
                    tarnish=.66 if worn else .29, pit=.31)
    x,y,_ = nb.duv()
    slot = nb.mul(nb.smooth(nb.math('ABSOLUTE',nb.sub(y,.5)),.088,.055),
                  nb.smooth(nb.math('ABSOLUTE',nb.sub(x,.5)),.411,.36))
    return nb.mixc(slot,c,(.021,.018,.014)),nb.mixf(slot,r,.82),m,nb.sub(h,nb.mul(slot,.22))


def lino_mask():
    w,h = 4600,660
    yy,xx = np.ogrid[:h,:w]
    tea = np.zeros((h,w),np.float32)
    pen,cut = tea.copy(),tea.copy()
    rr = random.Random(96)
    speck = fnoise(h,w,.86,18).astype(np.float32)
    for x,y,r in ((564,363,84),(588,350,83),(902,236,78),(3534,384,80)):
        a = np.arctan2(yy-y,xx-x)
        run = np.hypot(xx-x,yy-y)-r+1.3*sin(x)*np.sin(a*5)+6*(speck-.5)
        tide = sm(.45+.32*np.sin(3*a+x)+.18*np.cos(16*a)+speck-.5,.28,.69)
        ring = (.68*sm(np.abs(run),5,1)+.18*sm(np.abs(run+3),12,2))*tide
        tea = np.maximum(tea,ring+sm(run,1,-3)*.086)
        for _ in range(15):
            t,dr = rr.random()*TAU,rr.uniform(r-16,r+27)
            cx,cy = int(x+cos(t)*dr),int(y+sin(t)*dr)
            drop = tea[cy-9:cy+9,cx-9:cx+9]
            disc(drop,9,9,rr.uniform(.9,4.9),rr.uniform(.19,.64))
    # The cup and the logbook both drag. Isolated nicks sit between groups
    # of parallel tracks that break up along the grain.
    for i in range(72):
        x,y = rr.randrange(w),rr.randrange(h)
        angle = rr.gauss(.03,.42)
        length = rr.uniform(18,138)
        for strand in range(rr.choice([1,1,1,2,4])):
            y += rr.uniform(2,9)
            a = angle+rr.gauss(0,.03)
            end = (x+length*cos(a),y+length*sin(a))
            draw_line(cut,(x,y),end,rr.uniform(.6,2.5),rr.uniform(.14,.74))
            x += rr.uniform(-12,12)
            length *= .83
    cut *= sm(speck,.31,.58)
    for i in range(13):
        a = 2680+i*5
        draw_line(pen,(a,398+rr.gauss(0,2)),(a+13,374+rr.gauss(0,4)),2.1)
    for i in range(4):
        draw_line(pen,(1755+i*12,165-i*3),(1764+i*12,194-i*3),2.6)
    draw_line(pen,(1755,193),(1800,162),2.1)
    return to_bpy('LedgeTraces',np.stack([tea,pen,cut],axis=-1),'Non-Color')


def linoleum(nb, mask):
    tea,pen,cut = nb.xyz(nb.img(mask))
    x,y,z = nb.xyz()
    grain = nb.noise(154,3,.6)
    streak = nb.noise(54,4,.58,stretch=(.28,1,1),dist=.47)
    wipe = nb.mul(nb.smooth(nb.math('ABSOLUTE',nb.add(.16,x)),.68,.18),nb.smooth(y,-.44,-.608))
    tint = nb.mixc(streak,(.076,.107,.093),(.177,.197,.16))
    tint = nb.mixc(nb.smooth(grain,.65,.77,0,.39),tint,(.38,.347,.24))
    tint = nb.mixc(nb.mul(wipe,.35),tint,(.212,.236,.19))
    scratch = nb.mul(cut,nb.smooth(grain,.18,.56))
    tint = nb.mixc(scratch,tint,(.37,.32,.227))
    tint = nb.mixc(tea,tint,(.064,.028,.008))
    tint = nb.mixc(pen,tint,(.009,.021,.048))
    r = nb.mixf(wipe,nb.add(.408,nb.mul(streak,.22)),.28)
    return tint,nb.mixf(nb.add(tea,cut),r,.78),0,nb.sub(nb.mul(grain,.125),nb.mul(cut,.152))


def finishes(names):
    specs = {
        'Grey': (stove,dict(base=(.447,.489,.421))),
        'Side': (stove,dict(base=(.171,.215,.20))),
        'Bottle': (stove,dict(base=(.079,.123,.113))),
        'Inside': (flat,dict(c=(.068,.071,.059))),
        'Void': (flat,dict(c=(.009,.011,.009))),
        'Shadow': (stove,dict(base=(.055,.065,.064))),
        'Recess': (flat,dict(c=(.024,.032,.029))),
        'Screw': (slotted,{}), 'Oxide': (slotted,dict(worn=True)),
        'Steel': (metal,dict(base=(.55,.55,.51),rough=.32,brushed=1,tarnish=.52,pit=.18)),
        'Brass': (metal,dict(base=(.57,.33,.106),rough=.29,tarnish=.52)),
        'CorkEdge': (cork,{}),
    }
    if 'ConsoleBody' in names:
        specs['Badge'] = (traction,dict(im=maker_plate()))
        for label in SURF_W:
            if label.startswith('Return'):
                specs[label] = specs['Inside']
        specs['Deck'] = (stove,dict(base=(.584,.608,.523),deck=touch_masks()))
    if 'ConsoleLedge' in names:
        specs['Lino'] = (linoleum,dict(mask=lino_mask()))
    specs.update(hardware_specs())
    if 'MimicBoard' in names:
        specs['Diagram'] = (diagram_enamel,dict(im=diagram()))
    if 'MeterFaces' in names:
        for j,im in enumerate(dial_sheet()):
            specs['Scale%d'%j] = (imagesurf,dict(im=im,rough=.56,grime=0))
    if 'ConsoleLegends' in names:
        for j,im in enumerate(legend_prints()):
            for i in range(4):
                specs['Legend%d%d'%(j,i)] = (traction,dict(im=im))
    return specs


def lamp_socket(p, q, frame, wall=False):
    if wall:
        turn(p,q,frame,[(24,0),(24,2),(23,3),(22,3),(22,8),(20.5,10),(17.4,10),
                        (16.6,9.3),(15.8,10)],
             ['Seal','Seal','Seal','Chrome','Chrome','Steel','Chrome','Seal'],24)
    else:
        turn(p,q,frame,[(18,0),(17.3,3),(17.3,10),(15.7,12),(13,12),(12.5,11)],
             ['Seal','Chrome','Chrome','Steel','Seal'],16)


def lamp_glass(p, q, frame, colour, wall=False):
    profile = ([(16,0),(16,3),(15.2,5),(12,8),(7,10.2),(0,11)] if wall else
               [(13,0),(13,4),(12,6.7),(9,10),(5,11.45),(0,12)])
    # Local radius in Design for the internal prismatic bull's eye.
    d = 2*profile[0][0]*.001
    def radial(v):
        x,y,z = frame.transposed() @ (v-q)
        return (.5+x/d,.5+y/d)
    p.lathe(colour,[(r*.001,z*.001) for r,z in profile],q,rot=frame,seg=24 if wall else 20,design=radial)


def meter_case(p, x, j):
    # Lower return steps around the top of the engraved rail.
    q = on(x,.2)
    skin(p,q,DECK,[(.198,.163,.012,0,2),(.198,.163,.012,.003,2),
                   (.200,.170,.012,.004,2),(.200,.170,.012,.012,2),
                   (.196,.166,.010,.015,2),(.180,.150,.008,.015,2),
                   (.175,.145,.006,.014,2),(.170,.140,.005,.0125,2),
                   (.170,.140,.005,.006,2)],
         ['Seal','Steel','Resin','Chrome','Chrome','Steel','Seal','Recess'])
    for a in (-1,1):
        for b in (-1,1):
            fastener(p,on(x+a*.093,.2,.015)+DECK.col[1]*(b*.077),DECK,.0041,
                     9*j+a+3*b,'Oxide' if (a+3*b+j)%7==0 else 'Screw',8)


def toggle(p, x, i):
    q = on(x,.72)
    skin(p,q,DECK,[(.030,.045,.004,0,1),(.030,.045,.004,.0038,1),
                   (.0276,.0426,.0028,.005,1),(.022,.037,.002,.0042,1)],
         ['Seal','Chrome','Steel'],'Stamp')
    for s in (-1,1):
        fastener(p,q+DECK @ Vector((0,s*.0148,.0042)),DECK,.00285,3*i+s,sides=7)
    # Lock nut, black gaiter and turned, tapered toggle. The centre of the
    # grip obeys the original +/- .03 throw on the inclined datum.
    nut = turn(p,q,DECK,[(10,4.2),(10,7.4),(8.5,8.5),(6.9,8.5)],
               ['Steel','Chrome','Steel'],6,i*.74)
    for f in nut:
        f.smooth = False
    turn(p,q,DECK,[(7.4,8.5),(6.9,10.9),(4.4,12.4)],['Seal','Resin'],10)
    tip = on(x,.72+(.03 if i%3==1 else -.03),.032)
    delta = tip-on(x,.72,.0105)
    axis = Vector((0,0,1)).rotation_difference(delta.normalized()).to_matrix()
    turn(p,tip,axis,[(3.7,-delta.length*1000),(3.1,-7),(5,-5.5),(5.9,4.8),(4.7,7.2),(0,8)],
         ['Chrome','Steel','Chrome','Chrome','Steel'],9)


def selector(p, x, alpha):
    q = on(x,.62)
    frame = DECK @ Matrix.Rotation(radians(alpha),3,'Z')
    turn(p,q,frame,[(40,0),(40,3),(38,5),(34,5),(34,9)],
         ['Seal','Steel','Chrome','Resin'],28)
    # Twelve rounded scallops in the mould. Shallow skirt flares over the detent plate.
    rings = []
    for r,z,a in ((35,7,.6),(38,10,1),(37,26,1),(34,29,.4),(30,30,0)):
        ring = []
        for k in range(48):
            t = k*TAU/48
            rad = (r+a*1.9*cos(12*t))*.001
            ring.append(q+frame @ Vector((rad*cos(t),rad*sin(t),z*.001)))
        rings.append(ring)
    fs = loft(p,'Resin',rings)
    p._finish_faces(fs[48:144],'Grip')
    cap(p,rings[-1],'Resin')
    fastener(p,on(x,.62,.03),frame,.007,alpha,'Oxide',14)
    press(p,'Ivory',q+frame @ Vector((0,.020,.03)),frame,.005,.021,.0015,.0014,.0005,1)


def console_hardware():
    p = part('ConsoleHardware','Fixed instruments on the deck and brushed front lip.','machine')
    # True bullnose roll ending level with the two cheek folds.
    section(p,'Nose',(-1.17,1.17),[(-.659,.784),(-.667,.784),(-.670,.786),
                                    (-.671,.789),(-.671,.791),(-.670,.794),(-.667,.796),(-.659,.796)],.0007)
    for j,x in enumerate(METER_X):
        meter_case(p,x,j)
    for i,x in enumerate(SWITCH_X):
        lamp_socket(p,on(x,.5),DECK)
        toggle(p,x,i)
    selector(p,-1,29)
    selector(p,1,-16)
    return p


def instruments():
    p = part('MeterFaces','Zero to ten over 100 degrees. No printed needles.')
    cover = part('MeterCovers','Set MeshPart.Transparency to 0.91, CastShadow false. Single clear sheet per dial.')
    moving = []
    for j,x in enumerate(METER_X):
        q = on(x,.2)
        p.quad('Scale'+str(j),.171,.141,q+.006*NORMAL,rot=(ANGLE-pi/2,0,0))
        skin(cover,q,DECK,[(.170,.140,.005,.0124,3),(.169,.139,.0045,.0133,3),
                           (.165,.135,.0035,.0133,3),(.163,.133,.003,.012,3)],
             ['Clear','Clear','Clear'],'Clear')
        pivot = q - .056*DECK.col[1] + .0076*NORMAL
        arm = part('MeterNeedle'+str(j+1),'Local origin on spindle. Rotate about the manifest axis.')
        PIVOTS[arm.name] = pivot
        a = radians(140-10*READINGS[j])
        # Broad root, hairline tip, folded brass retaining cap over the hub.
        blade = DECK @ Matrix.Rotation(a-pi/2,3,'Z')
        plan = [(-.0016,.003),(.0016,.003),(.00057,.100),(-.00057,.100)]
        rings = [[pivot+blade @ Vector((*pt,z)) for pt in plan] for z in (-.00033,.00033)]
        loft(arm,'Pointer',rings)
        cap(arm,rings[0][::-1],'Pointer')
        cap(arm,rings[-1],'Pointer')
        turn(arm,pivot,DECK,[(8,-1.6),(8,.6),(6.8,1.7),(4,1.7),(3.5,2.35),(0,2.35)],
             ['Resin','Resin','Resin','Brass','Brass'],16)
        moving.append(arm)
    return [p,*moving,cover]


def strips():
    p = part('ConsoleLegends','Printed Traffolyte. Upper meter and annunciator rail, lower switch rail.')
    p.patterns = {}
    for row,s in enumerate((.36,.86)):
        # A single physical strip. Four butted print fields on the same face
        # make much better use of a square atlas than a 63:1 island.
        skin(p,on(0,s),DECK,[(2.2,.035,.002,0,1),(2.2,.035,.002,.0024,1),
                               (2.198,.033,.001,.003,1)],['Band','Band'])
        cuts = [-1.099,-.65,0,.65,1.099]
        for i,(a,b) in enumerate(zip(cuts,cuts[1:])):
            x = (a+b)*.5
            surface = 'Legend%d%d' % (row,i)
            p.patterns[surface] = 2.198/.033
            p.quad(surface,b-a,.033,on(x,s,.003),rot=(ANGLE-pi/2,0,0),
                   design=lambda u,v: (.5+(a+(b-a)*u)/2.198,v))
        for i,x in enumerate((-1.084,1.084)):
            fastener(p,on(x,s,.003),DECK,.004,2*row+i)
    return p


def lenses():
    p = part('ConsoleLenses','Sixteen jewels in one glow group. Match aperture centres on the console deck.')
    for x,colour in zip(SWITCH_X,LAMP_COLOURS):
        lamp_glass(p,on(x,.5,.012),DECK,colour)
    return p


def mimic():
    p = part('MimicBoard','Separate assembly. Wall plane Y=0. Centre the backing at the legacy wall datum.', 'machine')
    bulbs = part('MimicLenses','Shared glow group, ten jewels. Use the same wall datum as MimicBoard.')
    # Mitred rolled channels, hairline inset and enamel panel. Leave rear open flush to wall.
    skin(p,(0,0,0),WALL,[(2.43,1.23,.013,0,3),(2.43,1.23,.013,.059,3),
                         (2.427,1.227,.011,.063,3),(2.42,1.22,.008,.065,3),
                         (2.401,1.201,.006,.065,3),(2.39,1.19,.005,.061,3),
                         (2.39,1.19,.005,.052,3),(2.382,1.182,.004,.05,3)],
         ['Side','Steel','Chrome','Steel','Chrome','Shadow','Seal'])
    p.quad('Diagram',2.4,1.2,(0,-.05,0))
    for sx in (-1,1):
        for sz in (-1,1):
            pos = Vector((sx*1.17,-.05,sz*.57))
            turn(p,pos,WALL,[(12,0),(12,1.3),(10,2.3),(6,2.3)],
                 ['Seal','Steel','Steel'],18)
            fastener(p,pos+Vector((0,-.0023,0)),WALL,.006,sx+3*sz,'Oxide',14)
    for ix,iy,colour in PILOTS:
        q = Vector(((ix/1024-.5)*2.4,-.05,(.5-iy/512)*1.2))
        lamp_socket(p,q,WALL,True)
        lamp_glass(bulbs,q+Vector((0,-.010,0)),WALL,colour,True)
    return [p,bulbs]


def resin(nb, grip=False):
    n = nb.noise(52,4,seed=5.2)
    shine = nb.smooth(n,.2,.8)
    edge = nb.edge(.0016,.003,.1)
    stain = nb.mul(edge,shine)
    c = nb.mixc(n,(.014,.010,.008),(.044,.028,.022))
    c = nb.mixc(stain,c,(.087,.059,.038))
    return c,nb.mixf(stain,nb.mixf(shine,.17 if grip else .265,.37),.18),0,nb.mul(n,.017)


def jewel(nb, colour):
    # Rear silvering seen through pressed concentric ribs, deep at the skirt.
    u,v,_ = nb.duv()
    x,y = nb.sub(u,.5),nb.sub(v,.5)
    r = nb.mul(nb.math('SQRT',nb.add(nb.mul(x,x),nb.mul(y,y))),2)
    ridge = nb.math('SINE',nb.mul(r,42))
    core = nb.smooth(r,.81,.13)
    glass = nb.mixc(nb.smooth(r,.66,1),colour,[t*.20 for t in colour])
    glow = nb.add(nb.mul(core,.58),nb.mul(nb.smooth(ridge,-1,1),.14))
    c = nb.mixc(glow,glass,[min(.94,t*1.52+.05) for t in colour])
    return c,nb.mixf(core,.235,.134),0,nb.mul(ridge,.009)


def clear_coat(nb):
    return nb.rgb((.92,.96,.995)),.08,0,0


def hardware_specs():
    result = {
        'Resin': (resin,{}),'Grip': (resin,dict(grip=True)),
        'Clear': (clear_coat,{}),
        'Ivory': (flat,dict(c=(.767,.706,.512),rough=.31)),
        'Pointer': (flat,dict(c=(.009,.011,.012),rough=.37)),
        'Seal': (rubber,dict(base=(.012,.014,.014))),
        'Chrome': (metal,dict(base=(.725,.706,.641),rough=.202,tarnish=.45,pit=.19,grime=.46)),
        'Nose': (metal,dict(base=(.592,.60,.575),rough=.29,brushed=1,tarnish=.46,pit=.29)),
        'Stamp': (metal,dict(base=(.325,.313,.263),rough=.362,brushed=1,tarnish=.62)),
        'Band': (metal,dict(base=(.35,.336,.282),rough=.32,brushed=1)),
    }
    for key,col in [('Ruby',(.63,.021,.013)),('Emerald',(.027,.412,.084)),
                    ('Opal',(.76,.695,.535)),('Amber',(.86,.329,.021))]:
        result[key] = (jewel,dict(colour=col))
    return result


def lettering(w,h,items,scale):
    # All type is Arial. Positions and cap heights are in drawing units.
    jobs = [(s,x*scale,y*scale,height*scale/.71,FONTB if bold else FONT,0,0,'CENTER')
            for s,x,y,height,bold in items]
    return text_raster(w,h,jobs)


def dial_sheet():
    # Draw in millimetres. The needle pivot is 56 mm down from centre. The
    # blade ends 100 mm away, crossing the short ticks without hitting the rim.
    k = 5
    w,h = 171*k,141*k
    ticks = np.zeros((h,w),np.float32)
    warn = ticks.copy()
    def polar(a,r):
        return (85.5+cos(radians(a))*r,126.5-sin(radians(a))*r)
    def line(arr,a,b,width):
        draw_line(arr,np.multiply(a,k),np.multiply(b,k),width*k)
    data = []
    for i in range(51):
        a = 140 - i*2
        main = i%5 == 0
        line(ticks,polar(a,103.6),polar(a,92 if main else 98),1.27 if main else .68)
        if i%10 == 0:
            data.append((str(i//5),*polar(a,82),7.9,True))
        if i:
            line(ticks,polar(a+2,103.6),polar(a,103.6),.61)
        if i > 40:
            line(warn,polar(a+2,106),polar(a,106),3.5)
    line(ticks,(116,117),(151,117),.51)
    jobs = []
    for j,label in enumerate(UNITS):
        for word,x,y,ht,b in data+[(label,40,110,7.4,True),('ALDER',133.5,111,6,True),
                                   ('ENGLAND',133.5,122,3.4,False),
                                   ('No. 62 / '+str(731+j),40,123,3.65,False)]:
            jobs.append((word,x+(j%3)*171,y+(j//3)*141,ht,b))
    letters = lettering(w*3,h*2,jobs,k)
    images = []
    yy,xx = np.ogrid[:h,:w]
    shade = sm(np.minimum(np.minimum(xx,w-1-xx),np.minimum(yy,h-1-yy)),0,48)
    for j in range(6):
        stock = paper(h,w,620+j,(.927,.909,.823),.21)
        marks = letters[j//3*h:(j//3+1)*h,j%3*w:(j%3+1)*w]
        stock = ink(stock,np.maximum(marks,ticks),(.041,.044,.039))
        stock = ink(stock,warn,(.669,.098,.049))
        images.append(to_bpy('Instrument%d'%j,stock*(.68+.32*shade[...,None])))
    return images


def legend_prints():
    # Two-line upper strip: the six meter names point up, the sixteen pilot
    # names below the rule point down. Switch commands below use the same pitch.
    meters = ('C.W. 1    LEVEL','No. 1    DELIVERY','No. 1    SUCTION',
              'C.W. 2    LEVEL','No. 2    DELIVERY','No. 2    SUCTION')
    states = ['TRIP','MAINS','STANDBY','RUNNING','LOW','OPEN','HIGH','OPEN',
              'FAULT','SUPPLY','STANDBY','RUNNING','LOW','OPEN','HIGH','OPEN']
    actions = ['PUMP 1','MAINS','PUMP 2','PUMP 3','C.W. 1','INLET 1','C.W. 2','INLET 2',
               'ALARM','CHLORINE','CHANGEOVER','DOSING','SUCTION','OUTLET 1','TOWN MAIN','OUTLET 2']
    k = 4
    w,h = 2198*k,33*k
    jobs = []
    for x,text in zip(METER_X,meters):
        jobs.append((text,1099+x*1000,8.3,8.65,True))
    for i,x in enumerate(SWITCH_X):
        centre = 1099+x*1000
        jobs += [(states[i],centre,24,8.6,True),(actions[i],centre,49.5,11.2,True)]
    letters = lettering(w,2*h,jobs,k)
    ims = []
    for j in (0,1):
        rule = np.zeros((h,w),np.float32)
        def stroke(x,y,u,v,weight=.65):
            draw_line(rule,(x*k,y*k),(u*k,v*k),k*weight)
        for x in range(189,2010,130):
            stroke(x,17 if not j else 4,x,30)
        if not j:
            stroke(46,16.5,2152,16.5,.85)
            for x in range(379,1820,360):
                stroke(x,3,x,16.5)
        else:
            for y in (3,30):
                stroke(46,y,2152,y,.64)
        stock = fnoise(h,w,1.24,112+j).astype(np.float32)
        base = (.079+stock[...,None]*.093)*np.array([.89,1,.969])
        base = ink(base,rule,(.747,.654,.452))
        base = ink(base,letters[h*j:h*(j+1)],(.971,.940,.818))
        ims.append(to_bpy('Engraving%d'%j,base))
    return ims


def traction(nb, im):
    col = nb.img(im)
    incised = nb.n('ShaderNodeSeparateColor',0,Color=col)
    return col,nb.mixf(incised,.36,.64),0,nb.mul(incised,-.085)


def diagram():
    # Original 1024 x 512 drawing coordinates. Pilot seats are NOT printed
    # dots: the ten actual fittings land at their old centres.
    k = 3
    w,h = 1024*k,512*k
    water,dose,ivory,fine,erase = [np.zeros((h,w),np.float32) for _ in range(5)]
    def route(layer,width,*pts):
        for a,b in zip(pts,pts[1:]):
            draw_line(layer,np.multiply(a,k),np.multiply(b,k),width*k)
    def arrow(x,y):
        route(water,4,(x-12,y-8),(x,y),(x-12,y+8))
    def box(layer,x1,y1,x2,y2,width=2):
        route(layer,width,(x1,y1),(x2,y1),(x2,y2),(x1,y2),(x1,y1))
    def circle(layer,x,y,r,width):
        route(layer,width,*[(x+r*cos(a),y+r*sin(a)) for a in np.linspace(0,TAU,65)])
    def valve(x,y):
        route(erase,9,(x-7,y),(x+7,y))
        route(ivory,2.1,(x-11,y-8),(x+11,y+8),(x+11,y-8),(x-11,y+8),(x-11,y-8))
    labels = [('BLACKWATER   WATERWORKS',207,36,17,True),
              ('CLEARWELLS   &   HIGH LIFT PUMPS',803,36,14,True),
              ('CHLORINE',370,91,10,True), ('FROM',49,216,9,True),
              ('FILTERS',49,232,9,True),('TO TOWN',938,235,12,True),
              ('MAIN',781,226,9,True),
              ('LOW PRESS.',924,286,8.6,True), ('DELIVERY',931,344,9,True),
              ('PUMPS',700,409,10,True), ('SUCTION',506,404,10,True),
              ('DOSING ROOM',918,91,10,True)]
    route(fine,1.3,(31,58),(993,58))
    route(fine,1.2,(31,437),(993,437))
    route(fine,.7,(31,441),(993,441))
    # The dosing main serves both filter branches just before their inlet valves.
    route(dose,4,(848,90),(428,90))
    route(dose,4,(314,90),(117,90),(117,170))
    route(dose,4,(117,170),(117,340))
    route(fine,1.3,(832,225),(849,225))
    route(fine,1.3,(980,272),(980,262))
    route(dose,2.6,(832,84),(822,90),(832,96))
    route(water,6,(35,255),(85,255),(85,170),(160,170))
    route(water,6,(85,255),(85,340),(160,340))
    arrow(61,255)
    for j,y in enumerate((170,340)):
        circle(dose,117,y,4,4)
        box(ivory,160,y-44,353,y+44,3.3)
        route(water,6,(353,y),(565,y),(565,255))
        route(fine,1.3,(380,y-18),(380,y-6))
        route(fine,1.3,(520,y-18),(520,y-10))
        for dy in (21,27):
            route(water,1.5,*[(174+n,y+dy+1.4*sin(n*.26)) for n in range(0,166,2)])
        labels += [('CLEARWELL  '+str(j+1),257,y-6,14,True),
                   ('LOW' if j==0 else 'FULL',416,y-29,8.5,True),
                   ('GATE  '+str(j+1),476,y+26,8.5,False)]
        valve(520,y)
        arrow(465,y)
    route(water,6,(565,255),(614,255))
    route(water,6,(614,150),(614,360))
    route(water,6,(855,150),(855,360))
    for i,y in enumerate((150,255,360)):
        route(water,6,(614,y),(671,y))
        route(water,6,(729,y),(855,y))
        circle(ivory,700,y,29,3.1)
        route(ivory,2,(681,y-21),(716,y),(681,y+21))
        labels.append((str(i+1),694,y,11,True))
        route(fine,1.2,(750,y-18),(750,y-5))
        valve(790,y)
        arrow(651,y)
    route(water,6,(855,255),(981,255))
    arrow(982,255)
    valve(903,255)
    # An engraved key and works drawing revision, as on the log sheets.
    route(water,6,(40,469),(88,469))
    route(dose,4,(208,469),(256,469))
    valve(415,469)
    labels += [('WATER',133,470,10,True),('CHLORINE',318,470,10,True),
               ('SLUICE VALVE',503,470,10,True),('DWG.   CW / 2',731,470,10,True),
               ('ISSUE   B',850,470,10,False),('JUNE  1962',947,470,10,False)]
    for x in (630,796,899):
        route(fine,1,(x,454),(x,483))
    letters = lettering(w,h,labels,k)
    dust = fnoise(h,w,1.28,627).astype(np.float32)
    base = np.array([.207,.283,.271],np.float32)*(.82+.31*dust[...,None])
    for layer,colour in ((fine,(.677,.721,.646)),(water*(1-erase),(.32,.714,.848)),
                         (dose,(.988,.757,.242)),(ivory,(.928,.903,.763)),(letters,(.986,.96,.848))):
        coverage = layer[...,None]*(.87+.13*dust[...,None])
        base += coverage*(np.array(colour,np.float32)-base)
    # Washer ghosts with restrained oxidised tears below the two top fixings.
    yy,xx = np.ogrid[:h,:w]
    for x in (13,1011):
        rust = sm(np.abs(xx/k-x-1.2*np.sin(yy/113)),6,1)*sm(yy/k,72,14)*sm(yy/k,13,18)
        base += (.59*rust*dust)[...,None]*(np.array([.38,.18,.073])-base)
    return to_bpy('ClearwellMimic',base)


def diagram_enamel(nb, im):
    col = nb.img(im)
    grain = nb.noise(152,3,.63)
    age = nb.noise(8,5,.6)
    cavity = nb.sub(1,nb.ao(.032))
    lift = nb.smooth(nb.n('ShaderNodeSeparateColor',1,Color=col),.135,.35)
    c = nb.mixc(nb.mul(cavity,.78),col,(.028,.022,.013))
    r = nb.add(.301,nb.mul(age,.188))
    return c,nb.mixf(lift,r,.51),0,nb.add(nb.mul(grain,.063),nb.mul(lift,.082))


def open_trim_uv(o, size):
    """Lift the few foreshortened fold/handle faces into unused atlas space.
    Keep their exact UV rotation, winding and shape. Four empty pixels on
    either side protect the original islands and leave room for dilation."""
    mesh = o.data
    density = face_density(mesh,size)
    hidden = set(o.get('hidden_faces',[]))
    uv = mesh.uv_layers['Atlas'].data
    occupied = np.zeros((size//4,size//4),bool)
    trims = []
    for face in mesh.polygons:
        q = np.array([uv[i].uv[:] for i in face.loop_indices])*size
        (x,y),(u,v) = (np.floor(q.min(0)/4).astype(int),np.ceil(q.max(0)/4).astype(int))
        occupied[y:v,x:u] = True
        d = density[face.index]
        if face.index not in hidden and d < 128.1:
            local = (q-q.min(0))*(154/d)
            w,h = np.ceil(local.max(0)/4).astype(int)+2
            trims.append((w,h,face,local))
    for w,h,face,coords in sorted(trims,key=lambda t: -max(t[:2])):
        # Scan horizontal strips, skipping every column containing a used cell.
        for y in range(len(occupied)-h+1):
            row = occupied[y:y+h].any(0).astype(np.int32)
            sums = np.cumsum(np.r_[0,row])
            free = np.flatnonzero(sums[w:]==sums[:-w])
            if len(free):
                x = free[0]
                occupied[y:y+h,x:x+w] = True
                for i,q in zip(face.loop_indices,coords):
                    uv[i].uv = (q+4*np.array([x+1,y+1]))/size
                break
        else:
            log('No free pocket for trim',face.index)
    log('Body trim faces',len(trims))


def maker_plate():
    w,h = 1280,464
    labels = [('A L D E R',640,119,94,True),('INSTRUMENTS   LTD',640,239,58,True),
              ('CW 2      No. 041      1962',640,351,52,False)]
    marks = lettering(w,h,labels,1)
    for y in (32,h-32):
        draw_line(marks,(50,y),(w-50,y),5)
    for x in (50,w-50):
        draw_line(marks,(x,32),(x,h-32),5)
    draw_line(marks,(207,296),(1073,296),4)
    stock = fnoise(h,w,1.2,26)
    base = (.07+.145*stock[...,None])*np.array([1,.97,.9])
    return to_bpy('WorksMark',ink(base,marks,(.90,.79,.56),.97))


def shift_review(kit,groups):
    """An additional dim, operator-height view. The wall mount and lights
    belong only to the camera rig. Neither datum is changed in the FBX."""
    sc = SCN
    sc.render.engine = 'CYCLES'
    sc.cycles.device = 'CPU'
    sc.cycles.samples = 5
    sc.cycles.use_denoising = True
    sc.cycles.max_bounces = 2
    sc.render.resolution_x,sc.render.resolution_y = 1600,1120
    sc.render.resolution_percentage = 100
    sc.render.image_settings.file_format = 'PNG'
    sc.view_settings.view_transform = 'AgX'
    sc.view_settings.exposure = -.36
    sc.world = bpy.data.worlds.new('Night')
    sc.world.node_tree.nodes['Background'].inputs['Color'].default_value = (.018,.022,.027,1)
    rig = []
    def place(data,where,target=None):
        ob = bpy.data.objects.new(data.name,data)
        sc.collection.objects.link(ob)
        ob.location = where
        if target is not None:
            ob.rotation_euler = (Vector(target)-Vector(where)).to_track_quat('-Z','Y').to_euler()
        rig.append(ob)
        return ob
    def support(wall):
        mesh = bpy.data.meshes.new('Support')
        coords = [(-6,-6,0),(6,-6,0),(6,6,0),(-6,6,0)]
        mesh.from_pydata(coords,[],[(0,1,2,3)])
        ob = place(mesh,(0,.5 if wall else 0,0))
        if wall:
            ob.rotation_euler.x = pi/2
        nb = NB('Glazed tile' if wall else 'Quarry tile')
        x,y,z = nb.xyz()
        def joint(t,pitch):
            return nb.smooth(nb.math('PINGPONG',t,pitch),.001,.003)
        tile = nb.mul(joint(x,.30),joint(y,.15 if wall else .30))
        light = nb.mixc(nb.noise(5,5,.6),(.25,.238,.182),(.40,.365,.256))
        dark = nb.mixc(nb.noise(4,6,.59),(.019,.044,.031),(.059,.093,.065))
        col = nb.mixc(nb.smooth(y,1.048,1.052),dark,light) if wall else dark
        surface = nb.mixc(tile,(.064,.06,.049),col)
        bump = nb.n('ShaderNodeBump',Height=nb.add(tile,nb.mul(nb.noise(92),.115)),
                    Distance=.0016,Strength=.54)
        mat = nb.n('ShaderNodeBsdfPrincipled',Base__Color=surface,Normal=bump,
                   Roughness=nb.mixf(tile,.92,.385 if wall else .54))
        nb.n('ShaderNodeOutputMaterial',None,Surface=mat)
        mesh.materials.append(nb.mat)
    support(True)
    support(False)
    sc.camera = place(bpy.data.cameras.new('Shift'),(1.92,-3.99,2.20),(0,-.02,1.19))
    sc.camera.data.lens = 35
    for pos,target,power,colour,shape in (
            ((-.58,-.69,2.93),(0,0,1.26),129,(1,.765,.512),(1.21,.135)),
            ((1.21,-.96,1.42),(.6,.2,1.0),20,(.56,.763,.94),(1.1,.69)),
            ((-.88,-1.35,.45),(-.45,0,.38),9,(.96,.713,.45),(1.04,.72))):
        lamp = place(bpy.data.lights.new('Practical','AREA'),pos,target)
        lamp.data.shape = 'RECTANGLE'
        lamp.data.energy = power
        lamp.data.color = colour
        lamp.data.size,lamp.data.size_y = shape
    shift = Vector((0,.5,1.937))
    for name,objects in groups.items():
        if name.startswith('Mimic'):
            for ob in objects:
                ob.location += shift
    try:
        sc.render.filepath = os.path.join(OUT,kit+'_shift.png')
        bpy.ops.render.render(write_still=True)
    finally:
        for ob in rig:
            bpy.data.objects.remove(ob,do_unlink=True)
        for name,objects in groups.items():
            if name.startswith('Mimic'):
                for ob in objects:
                    ob.location -= shift


# Iteration only. List explicitly the sets whose geometry, UVs AND finishes
# have not changed since their last 2x bake in the same delivery folder.
REUSE = set(ARGS[ARGS.index('--reuse')+1].split(',')) if '--reuse' in ARGS else set()


def main():
    props = [console_body(),console_ledge(),console_hardware(),*instruments(),strips(),lenses(),*mimic()]
    if '--only' in ARGS:
        wanted = ARGS[ARGS.index('--only')+1].split(',')
        props = [p for p in props if p.name in wanted]
    if '--review-only' in ARGS:
        return review_export(KIT,props)
    names = {p.name for p in props}
    sizes = {name:(4096,2048) for name in BIG & names}
    specs = {s:(flat,dict(c=(.4,.4,.4))) for p in props for s in p.slots['']}
    if '--shape' not in ARGS and names - REUSE:
        specs.update(finishes(names - REUSE))
    run_kit(KIT,props,specs,resolutions=sizes)


if not os.environ.get('BW_NOMAIN'):
    main()
