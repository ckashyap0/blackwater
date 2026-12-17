"""Floor 2, chlorine room. Assemble with art/hq/assemble.py.
Use --only with prop or finish names. Each prop owns its atlas and datum.
All setting-out dimensions are studs, converted to metres at primitive boundaries.
"""
# kit-requires: f2_room2_clearwell_a.py

KIT = 'F2_Room3_Chlorine'
TILES = dict(ChlorTile=(8,1962), ChlorDado=(1,1963), QuarryFloor=(9,1974), CreamPaint=(12,1996))
MAN = os.path.join(OUT,'manifest.json')
PROPS = {}
# Reuse Clearwell A's large-island shelf packer and metres(), with stock HQ bakes.
bake_set = standard_bake
unwrap_and_pack = standard_unwrap


def finish_maps(name):
    pitch, seed = TILES[name]
    n = 1024
    rnd = np.random.default_rng(seed)
    axis = (np.arange(n,dtype=np.float32)+.5)/n
    u,v = axis[None,:],axis[:,None]

    def field(nx, ny=None):
        def knots(count):
            p = axis*count
            k = p.astype(np.int32)
            return k,(k+1)%count,sm(p-k.astype(np.float32),0,1)
        ny = ny or nx
        a = rnd.random((ny,nx),dtype=np.float32)
        x,x1,s = knots(nx)
        y,y1,t = knots(ny)
        row = a[:,x]*(1-s)+a[:,x1]*s
        return row[y]*(1-t[:,None])+row[y1]*t[:,None]

    def dist(a,b):
        return (a-b+.5)%1-.5

    def tint(c, rgb, mask):
        return c+(np.array(rgb,np.float32)-c)*np.clip(mask,0,1)[...,None]

    grain = rnd.random((n,n),dtype=np.float32)-.5
    grit = .45*grain+.32*(field(318)-.5)+.23*(field(135)-.5)
    damp = .38*field(5)+.26*field(11)+.19*field(29)+.11*field(65)+.06*field(152)
    flow = .38*field(48,4)+.33*field(122,8)+.29*field(205,17)
    if name == 'CreamPaint':
        # Old leak boundaries, broken blisters exposing brown lime plaster.
        wet = damp+.052*grit
        tide = sm(abs(wet-.64),.014,.001)*sm(field(6),.34,.8)
        stain = sm(wet,.56,.71)+.37*tide
        peel = .53*field(9)+.29*field(43)+.18*field(131)+.14*grit
        chip = sm(peel,.823,.85)
        lip = sm(abs(peel-.816),.025,.002)
        base = np.array([.864,.818,.691],np.float32)+(.085*(damp-.5)+.051*grit)[...,None]
        c = tint(base,(.55,.426,.218),.28*stain)
        c = tint(c,(.56,.499,.382),chip)
        h = .28*damp+.12*grit+.32*lip-.86*chip
        rough = .31+.14*grit+.18*stain+.42*chip
    else:
        floor = name == 'QuarryFloor'
        dado = name == 'ChlorDado'
        count = 12 if floor else (2 if dado else 16)
        # Half-brick U phase lets the repeat cut uninterrupted glaze.
        x,y = u*count+.5,v*count+(0 if dado else .5)
        colour = rnd.random((count,count),dtype=np.float32)[y.astype(int)%count,x.astype(int)%count]-.5
        dx,dy = abs(x % 1-.5),abs(y % 1-.5)
        edge = .5-np.maximum(dx,dy)+grit*(.018 if floor else .009)
        joint = sm(edge,.041 if floor else .023,.018 if floor else .006)
        roll = sm(edge,.086 if floor else .063,.01)
        salts = sm(.69*damp+.31*flow+.13*grit,.42,.696)
        fleck = sm(.55*field(39)+.27*field(121)+.18*field(313)+.12*grit,.775,.837)
        chip = fleck*sm(edge,.112,.015)
        h = .39*colour+.18*damp-.84*roll-1.32*joint-1.04*chip+.38*joint*grit
        if floor:
            walk = sm(abs(dist(u,.39+.039*np.sin(TAU*v)))+.13*(damp-.5),.24,.036)
            d = np.hypot(dist(u,.79),dist(v,.63))+.211*(damp-.5)+.018*grit
            fall = sm(d,.289,.029)
            ring = sm(abs(d-.21),.018,.001)*salts
            val = .126*colour+.088*(damp-.5)+.141*grit+.04*walk-.101*fall
            c = np.array([.548,.269,.179],np.float32)+val[...,None]
            c = tint(c,(.31,.225,.158),joint+.5*chip)
            c = tint(c,(.91,.866,.758),.78*salts*(.7*joint+.28*roll)+.26*ring)
            rough = .67-.36*walk-.21*fall+.22*grit+.19*joint+.08*ring
            h += (.58-.39*walk)*grit+.38*joint*salts
        else:
            # Warped cellular fractures terminate in isolated patches in the glaze.
            a = u*count*2.6+.17*field(count*4)+.056*grit
            b = v*count*2.6+.18*field(count*5)+.046*grit
            # Integer lattice counts keep the distorted Voronoi cells periodic.
            m = round(count*2.6)
            a += u*(m-count*2.6)
            b += v*(m-count*2.6)
            ix,iy = a.astype(int),b.astype(int)
            sites = rnd.random((m,m,2),dtype=np.float32)*.78+.11
            first = np.full_like(damp,9)
            second = first.copy()
            for j in (-1,0,1):
                for i in (-1,0,1):
                    pt = sites[(iy+j)%m,(ix+i)%m]
                    r = (a-ix-i-pt[:,:,0])**2+(b-iy-j-pt[:,:,1])**2
                    second = np.minimum(second,np.maximum(first,r))
                    first = np.minimum(first,r)
            crack = sm(np.sqrt(second)-np.sqrt(first),.058 if not dado else .009,.0)
            crack *= sm(field(count)+.26*damp,.91,1.10)*(1-joint)
            trail = sm(flow+.1*grit,.66,.84)*sm(damp,.43,.67)
            base = np.array([.889,.883,.826],np.float32)
            if dado:
                base = np.where((v<.5)[...,None],[.125,.297,.238],[.346,.213,.144])
                h += 3.6*sm(v,.015,.135)*(v<.5)+3.6*sm(v,.635,.5)*(v>=.5)
                h += 1.52*sm(abs(v-.426),.044,.015)
                trail += .42*sm(v+.145*damp,.83,1.09)
            c = base+(.069*colour+.062*(damp-.5)+.024*grit-.035*roll)[...,None]
            c = tint(c,(.56,.488,.254),.32*trail+.14*salts*roll)
            c = tint(c,(.697,.614,.379),joint)
            c = tint(c,(.34,.285,.134),joint*salts*.77)
            c = tint(c,(.32,.206,.128),chip+.39*crack)
            h += .053*grit-.38*crack+.16*flow
            rough = .203+.131*flow+.41*joint+.31*chip+.11*crack+.13*trail+.06*grit
    # Millimetres, centred differences. Image row index increases downwards.
    scale = n/(2000*STUD*pitch)
    du = (np.roll(h,1,1)-np.roll(h,-1,1))*scale
    dv = (np.roll(h,-1,0)-np.roll(h,1,0))*scale
    inv = 1/np.sqrt(1+du*du+dv*dv)
    normal = .5+.5*np.stack((du*inv,dv*inv,inv),-1)
    item = dict(studs_per_tile=pitch,output_px=n,maps={},wrap_delta={},
                mounting='Repeat in U and V on a %d by %d stud square.' % (pitch,pitch))
    if name == 'ChlorDado':
        item.update(mounting='StudsPerTile 1. One stud high, U = X in studs, V = height from base (0..1). '
                             'Repeat along X only. Align bottom to brown skirting, green bullnose uppermost.',
                    uv=dict(u='X',v='height',wrap='U',height_studs=1))
    prefix = 'tiling/'+name+'_'
    for key,pixels in dict(Color=c,Normal=normal,Roughness=rough,Metalness=np.zeros_like(h)).items():
        assert np.isfinite(pixels).all()
        item['maps'][key] = prefix+key+'.png'
        path = os.path.join(OUT,item['maps'][key])
        to_bpy(name+key,pixels,'sRGB' if key=='Color' else 'Non-Color',save=path)
        saved = from_file(path)[:,:,:3]
        assert saved.shape == (n,n,3) and np.isfinite(saved).all()
        if key == 'Normal':
            assert np.max(abs(np.linalg.norm(2*saved-1,axis=2)-1)) < .012
        ratios = []
        for ax in ((1,) if name=='ChlorDado' else (1,0)):
            steps = abs(saved-np.roll(saved,1,axis=ax))
            ratios.append(round(float(steps.take(0,axis=ax).mean()/max(1e-8,steps.mean())),3))
        item['wrap_delta'][key] = ratios
    lit = np.clip(.63+.50*inv+(-.61*du+.44*dv)*inv,.1,1.62)
    rep = (1,2,1) if name=='ChlorDado' else (2,2,1)
    item['preview'] = prefix+('2x1' if rep[0]==1 else '2x2')+'.png'
    to_bpy(name+'Proof',np.tile(c*np.sqrt(lit[...,None]),rep),save=os.path.join(OUT,item['preview']))
    log(name,'verified maps and wrap steps',item['wrap_delta'])
    return item


def read_manifest():
    if not os.path.isfile(MAN):
        return dict(kit=KIT,meshes=[],density={},texture_sets={},normals={})
    with open(MAN,encoding='utf-8') as f:
        doc = json.load(f)
    assert doc['kit']==KIT
    return doc


def write_report(doc):
    rows = ['# Floor 2 · Chlorine room', '',
            'Dimensions and placements use studs. Blender front is -Y and up is Z. '
            'Roblox local coordinates are (-x, z, y). Use each manifest pivot offset before mounting. '
            'All submeshes share the named prop origin.','',
            '## MaterialVariants','',
            '| Finish | Maps | StudsPerTile | px/stud | Mounting |',
            '| --- | --- | ---: | ---: | --- |']
    for key,t in doc.get('tiling',{}).items():
        rows.append('| %s | 4 × 1024 | %d | %.2f | %s |' %
                    (key,t['studs_per_tile'],1024/t['studs_per_tile'],t['mounting']))
    rows += ['', 'Finish sets have no geometry. Each includes Color, Normal, Roughness and Metalness. '
             'The generator reads back each PNG and checks size, finite values and normal lengths. '
             'See tiling/ for lit repeats and manifest.json for edge step ratios.', '',
             '## FBX and surface appearances','',
             '| Prop | Tris | Visible min / median px per stud | Set and pixels |',
             '| --- | ---: | ---: | --- |']
    notes = ['', '## Installation', '']
    for key,d in doc['density'].items():
        meshes = [m for m in doc['meshes'] if m['prop']==key]
        sizes = dict.fromkeys(m['texture_set'] for m in meshes)
        sets = ', '.join('%s %d' % (k,doc['texture_sets'][k]['output_px']) for k in sizes)
        rows.append('| %s | %d | %.2f / %.2f | %s |' %
                    (key,sum(m['tris'] for m in meshes),d['visible_minimum'],d['visible_median'],sets))
        notes.extend(['### '+key,''])
        for m in meshes:
            notes.append('* '+m['name']+' — '+m['mounting'])
            if m.get('roblox'):
                notes.append('  * '+', '.join('%s = %s' % s for s in m['roblox'].items()))
        if d['warn']:
            notes.append('* Below %d px/stud on %s.' % (d['target'],', '.join(d['warn'])))
        notes.append('')
    path = os.path.join(OUT,'REPORT.md')
    flag = '## Review log'
    status = 'Gameplay and dressing pending. Studio placement, light levels, collisions and gameplay are outside this build.'
    if os.path.isfile(path):
        with open(path,encoding='utf-8') as f:
            status = f.read().split(flag)[-1].strip()
    with open(path,'w',encoding='utf-8') as f:
        f.write('\n'.join(rows+notes+[flag,'',status,'']))


def mounted_views(groups):
    """Inspect the actual exported pivots together. These transforms are preview only."""
    mounted = {}
    def place(name,items,focus,width,views,kind='floor'):
        p = Prop(name,kind)
        p.views = views
        detail(p,focus,width,-22,9)
        mounted[name] = []
        for key,pos in items:
            for o in groups[key]:
                if o.name=='ChlorContainer_Hood':
                    o.hide_render = True
                    continue
                o.data.transform(Matrix.Translation(metres(*pos)))
                o.data.update()
                mounted[name].append(o)
        return p
    origin = (0,0,0)
    pair = place('DrumOnScale',[('ContainerScale',origin),('ChlorContainer',(0,0,SEAT)),
                 ('CylinderValve',(0,-3.16,SEAT+1.58))],(.35,-3.25,SEAT+1.73),2.66,
                 [(0,0),(-54,16),(69,7)])
    stop = place('FittedLever',[('IsolatorLever',origin),('IsolatorHandle',(0,-.94,0))],
                 (.331,-.9,.624),2.24,[(0,0),(-37,18),(51,2)],'wall')
    case = place('AjarLocker',[('PPELocker',origin),('PPELockerDoor',(1.153,-.753,.334))],
                 (.36,-.913,3.069),2.04,[(0,3),(-32,12),(39,-6)])
    return [pair,stop,case],mounted


def full_sheet():
    """Reassemble the standard review grid from all completed --only renders."""
    doc = read_manifest()
    assert set(PROPS)==set(doc['density']) and set(doc['tiling'])==set(TILES)
    # Reuse exactly the reviewed images, including the below view of the well glass.
    sheet = np.full(((len(PROPS)+1)*524+12,2108,3),.062,np.float32)
    for i,name in enumerate(PROPS):
        for j,label in enumerate(('front','left','right','detail','below')):
            if j==4 and name!='WellGlassLamp':
                continue
            x,y = 12+524*(j%4),12+524*(len(PROPS) if j==4 else i)
            rgb = from_file(os.path.join(PREV,name+'_'+label+'.png'))[:,:,:3]
            assert rgb.shape==(1024,1024,3) and np.ptp(rgb)>.05
            sheet[y:y+512,x:x+512] = reduce_map(rgb,512)
    to_bpy('FullContact',sheet,save=os.path.join(OUT,KIT+'_previews.png'))
    write_report(doc)


def review_kit(kit,props,groups):
    if '--review-mounts' in ARGS:
        props,groups = mounted_views(groups)
        kit += '_Mounts'
    if '--shape' not in ARGS and '--review-only' not in ARGS:
        write_report(read_manifest())
    for p in props:
        xyz = np.array([v.co[:] for o in groups[p.name] for v in o.data.vertices])
        shift = Vector((0,-xyz[:,1].max(),-xyz[:,2].mean()) if p.kind=='wall' else (0,0,-xyz[:,2].min()))
        for o in groups[p.name]:
            o.data.transform(Matrix.Translation(shift))
            o.data.update()
        if p.detail:
            p.detail = (Vector(p.detail[0])+shift,*p.detail[1:])
    SCN.render.use_persistent_data = True
    standard_review(kit,props,groups)


# ---------------------------------------------------------------- Machinery
def part(name, note, kind='floor', px=2048, density='machine'):
    p = Prop(name,kind,texture_set=name,density_class=density)
    p.notes[''] = note
    p.px = px
    return p


def block(p, key, size, xyz, bev=.012, rot=(0,0,0), **kw):
    return p.box(key,metres(*size),metres(*xyz),rot,bevel=bev*STUD,**kw)


def turn(p, key, prof, pos=(0,0,0), axis='Z', n=32, **kw):
    return p.lathe(key,[metres(*q) for q in prof],metres(*pos),axis=axis,seg=n,**kw)


def pin(p,key,r,h,pos,axis='Z',n=24,b=.007,**kw):
    return p.cyl(key,r*STUD,h*STUD,metres(*pos),axis=axis,seg=n,bevel=b*STUD,**kw)


def wire(p,key,pts,r=.018,n=12,**kw):
    return p.sweep(key,[metres(*q) for q in pts],r*STUD,seg=n,**kw)


def nut(p,pos,axis='Y',r=.041,key='Iron'):
    turn(p,key,[(r*1.37,-.004),(r*1.37,r*.19),(r*1.2,r*.26),(r*.91,r*.26)],
         pos,axis,16,rot=(pi,0,0) if axis=='Y' else (0,0,0))
    turn(p,key,[(r,r*.22),(r,r*.87),(r*.87,r),(0,r)],pos,axis,6,
         rot=(pi,0,0) if axis=='Y' else (0,0,0))


def detail(p,xyz,width,az=20,el=9):
    p.detail = (metres(*xyz),width*STUD,az,el)
    return p


def stencil(nb,im):
    col,rr,met,h = paint(nb,(.83,.555,.087),chips=.62,rust=.66,streak=.5,dirt_z=.07)
    x,y,z = nb.xyz()
    fade = nb.smooth(nb.noise(45,6,.7),.29,.54,.12,1)
    mark = nb.mul(nb.img(im),fade)
    ring = nb.smooth(nb.math('ABSOLUTE',nb.sub(nb.math('ABSOLUTE',y),.685)),.038,.035)
    dark = nb.add(mark,nb.mul(ring,fade))
    return nb.mixc(dark,col,(.021,.027,.023)),nb.mixf(dark,rr,.69),met,nb.add(h,nb.mul(mark,.05))


def finishes(props):
    names = {k for p in props for group in p.slots.values() for k in group}
    if '--shape' in ARGS:
        return {k:(flat,dict(c=(.4,.4,.4))) for k in names}
    specs = dict(
        Iron=surface(metal,base=(.221,.205,.175),rust=.62,pit=.68,rough=.44),
        Steel=surface(metal,base=(.522,.498,.447),brushed=1,pit=.27,rough=.29),
        Zinc=surface(metal,base=(.44,.473,.455),rough=.44,tarnish=.8,pit=.47,rust=.25),
        Brass=surface(metal,base=(.649,.387,.107),rough=.32,tarnish=.77,pit=.39),
        Copper=surface(metal,base=(.58,.241,.104),rough=.37,tarnish=.74,pit=.47),
        Cast=surface(paint,base=(.098,.171,.152),chips=.61,hammer=.76,streak=.41,rust=.67),
        Saffron=surface(paint,base=(.798,.492,.063),chips=.66,rust=.69,streak=.44),
        Cream=surface(paint,base=(.776,.693,.483),chips=.53,rust=.43,streak=.3,rough=.39),
        Red=surface(paint,base=(.61,.038,.016),chips=.62,rust=.34,gloss_wear=.86,rough=.34),
        Black=surface(paint,base=(.023,.028,.029),chips=.48,rust=.35,rough=.37),
        Rubber=surface(rubber,base=(.019,.022,.021)),
        Dark=surface(flat,c=(.006,.008,.007)),
        Ivory=surface(enamel,base=(.872,.828,.697),chips=.14),
        Glass=surface(flat,c=(.648,.82,.754),rough=.128,clear=.88))
    if 'Stencil' in names:
        mask = sans_mask(1536,384,[('CHLORINE',768,137,149),('1 TON    62 - 04',768,294,58)])
        # Unpainted bridges in the stencil stock.
        mask[:,np.arange(60,1536,86)] = 0
        mask[:,61::86] = 0
        mask[:,62::86] = 0
        specs['Stencil'] = surface(stencil,im=to_bpy('Stencil',mask,'Non-Color'))
    add_finishes(specs,names)
    return specs


def add_finishes(specs,names):
    specs.update(Sage=surface(paint,base=(.29,.385,.331),rough=.396,chips=.68,rust=.65,
                              dirt_z=.04,streak=.33,hand=(.83,.97,.58)),
                 Sign=surface(enamel,base=(.023,.284,.123),chips=.22),
                 GreenLens=surface(lens,base=(.049,.628,.154),emissive=1.6),
                 RedLens=surface(lens,base=(.306,.012,.006),emissive=.001),
                 Rust=surface(metal,base=(.329,.098,.023),rough=.71,rust=.88,pit=.9))
    specs['Well'] = surface(flat,c=(.991,.814,.529),rough=.196,clear=.21,
                            emissive=1.15,tint=(1,.864,.69))
    specs.update(MaskRubber=surface(rubber,base=(.067,.077,.062)),
                 Web=surface(canvas,base=(.237,.206,.135)),
                 Smoked=surface(flat,c=(.028,.065,.067),metal_=.48,rough=.102))
    if 'Stock' in names:
        stock = paper(1024,728,1962,tone=(.949,.881,.712),yellow=.86)
        specs['Stock'] = surface(imagesurf,im=to_bpy('NoticeStock',stock),rough=.78)
    for key in ('Open','Shut'):
        if key in names:
            label = sans_mask(512,186,[(key.upper(),256,93,94)])
            stock = np.full((186,512,3),(.878,.793,.565))
            specs[key] = surface(imagesurf,im=to_bpy(key,ink(stock,label,(.062,.056,.041))),rough=.44)


def valve_body(p,z):
    turn(p,'Brass',[(0,-.136),(.061,-.136),(.078,-.125),(.078,-.092),(.067,-.08),
                    (.067,.027),(.087,.057),(.087,.171),(.103,.184),(.103,.226),(0,.226)],
         (0,0,z),'Y',24)
    pin(p,'Brass',.102,.055,(0,.118,z),'Y',6,.005)
    turn(p,'Brass',[(.053,0),(.061,.025),(.061,.09),(.048,.127),(.048,.141),(0,.141)],(0,0,z),n=20)
    pin(p,'Iron',.064,.041,(0,0,z+.108),'Z',6,.004)
    block(p,'Steel',(.055,.055,.076),(0,0,z+.171),.006)
    pin(p,'Brass',.055,.19,(.065,0,z),'X',20,.005)


def container():
    p = part('ChlorContainer','Bottom centre. Valve end faces forward. Fit CylinderValve at Roblox '
             '(0,1.58,-3.16). Lower valve is capped. Remove hood independently for access.')
    # Concave forged heads turn into the lips of the rolled steel chimes.
    end = [(0,-2.925),(.32,-2.946),(.62,-3.009),(.884,-3.104),(1.04,-3.184),
           (1.139,-3.257),(1.166,-3.319),(1.166,-3.375),(1.183,-3.4),
           (1.267,-3.4),(1.292,-3.383),(1.3,-3.35),(1.3,-3.205),(1.274,-3.144),(1.274,-3.092)]
    for side in (1,-1):
        prof = end if side==1 else [(r,-y) for r,y in reversed(end)]
        turn(p,'Saffron',prof,(0,0,1.3),'Y',64)
        turn(p,'Iron',[(1.278,-3.164),(1.29,-3.15),(1.29,-3.125),(1.275,-3.112)],
             (0,0,1.3),'Y',64,rot=(0,0,0) if side==1 else (pi,0,0))
    # Clear the scale rollers on the chimes. Keep the nominal shell OD between them.
    def label(q):
        return (.5+math.copysign(1,q.x)*q.y/(4.13*STUD), .5+(q.z/STUD-1.39)/1.0325)
    turn(p,'Stencil',[(1.274,-3.092),(1.3,-3.04),(1.3,3.04),(1.274,3.092)],
         (0,0,1.3),'Y',64,design=label)
    for z in (1.02,1.58):
        turn(p,'Iron',[(.096,-3.004),(.14,-3.004),(.159,-2.986),(.178,-2.923),(.178,-2.89)],
             (0,0,z),'Y',28)
    # Lower valve shares the forging but carries a blanking nut.
    p.part('_Lower','Fixed blanked lower service valve. Same datum as the drum.')
    valve_body(p,1.02)
    pin(p,'Iron',.079,.074,(.167,0,1.02),'X',6)
    bmesh.ops.translate(p.bm(),verts=p.bm().verts,vec=metres(0,-3.16,0))
    p.part('_Hood','Open-front removable steel hood. Lift off for service or pigtail installation.')
    turn(p,'Saffron',[(.566,-3.005),(.566,-3.33),(.558,-3.369),(.561,-3.389),
                       (.61,-3.389),(.622,-3.371),(.611,-3.327),(.611,-3.077),
                       (.664,-3.046),(.702,-3.046),(.702,-2.987)],(0,0,1.3),'Y',48)
    for i in range(6):
        a = TAU*i/6
        nut(p,(.663*cos(a),-3.046,1.3+.663*sin(a)),r=.032)
    p.views = [(0,5),(-62,16),(86,5)]
    return detail(p,(0,-3.16,1.3),2.12,-18,11)


def cylinder_valve():
    p = part('CylinderValve','Valve centre at Roblox (0,1.58,-3.16) from ChlorContainer. '
             'Remove the transport hood. Connect the copper tail union at (-1.07,.94,-.5) '
             'from this pivot to the supply line.', 'free',1024,'hand')
    valve_body(p,0)
    # Bowed yoke straddles the valve stem. Thrust screw on the blind side.
    bow = [(-.19,0,-.095),(-.19,0,.162)]
    bow += [(-.103-.087*cos(a),0,.162+.087*sin(a)) for a in np.linspace(.22,pi/2,7)]
    bow += [(.103+.087*sin(a),0,.162+.087*cos(a)) for a in np.linspace(0,pi/2,8)]
    bow += [(.19,0,-.095)]
    wire(p,'Cast',bow,prof=roundrect(.09*STUD,.058*STUD,.009*STUD,2),ref=(0,1,0))
    pin(p,'Iron',.038,.29,(-.187,0,0),'X',20)
    for x in (-.19,.19):
        pin(p,'Cast',.081,.088,(x,0,0),'X',24)
    pin(p,'Steel',.063,.047,(-.336,0,0),'X',20)
    pin(p,'Steel',.016,.301,(-.336,0,.023),'Z',16,.003)
    for z in (-.122,.168):
        pin(p,'Brass',.025,.032,(-.336,0,z),'Z',16)
    pin(p,'Brass',.075,.101,(.268,0,0),'X',6)
    # A continuous copper coil and two flared compression fittings.
    # Dogleg clears the forged end before the first turn of the helix.
    pts = [(.303,0,0),(.39,0,0)]
    for t in np.linspace(.1,.9,9):
        pts.append((.39+.20*t,-.22*t*t*(3-2*t),0))
    for i in range(65):
        a = i*TAU*2/64
        pts.append((.59+.274*sin(a),-.22-.14*i/32,.274-.274*cos(a)))
    pts += [(.81,-.5,0)]
    pts += [(.81+.26*sin(a),-.5,.26-.26*cos(a)) for a in np.linspace(.1,pi/2,12)]
    pts.append((1.07,-.5,.843))
    wire(p,'Copper',pts,.024,14)
    pin(p,'Brass',.044,.091,(.355,0,0),'X',20)
    turn(p,'Brass',[(.028,.754),(.045,.789),(.045,.901),(.05,.918),(.05,.94),(0,.94)],(1.07,-.5,0))
    pin(p,'Brass',.072,.09,(1.07,-.5,.853),'Z',6)
    return detail(p,(-.036,0,.041),.86,-22,16)


ROLLER_X = .77
SEAT = .435+math.sqrt((1.3+.165)**2-ROLLER_X**2)-1.3


def scale():
    p = part('ContainerScale','Floor centre. One per drum, duplicate the pair for the room. '
             'Seat ChlorContainer at Roblox (0,%.5f,0). Rollers at ±.77, axis along depth. '
             'Platform 3.6 × 8 × .6. Four-stud head at the rear.' % SEAT)
    for x in (-1.56,1.56):
        for y in (-3.68,3.68):
            turn(p,'Iron',[(0,0),(.176,0),(.185,.012),(.185,.049),(.104,.067),(.083,.126)],(x,y,0),n=24)
        # Rolled channels and separate bottom flanges.
        wire(p,'Cast',[(x,-3.96,.212),(x,3.96,.212)],
             prof=prof_xz_alongY([metres(a,b) for a,b in chamfer([
                 (-.226,-.112),(.226,-.112),(.226,-.079),(.049,-.067),(.049,.07),
                 (.226,.08),(.226,.112),(-.226,.112),(-.226,.08),(-.049,.07),
                 (-.049,-.067),(-.226,-.079)],.009)]))
    for y in (-3.82,-2.43,0,2.43,3.82):
        block(p,'Cast',(2.97,.245,.156),(0,y,.182))
    # Open slots let the trunnions rotate clear of the deck and crossmembers.
    for x,w in ((-1.375,.85),(0,1.18),(1.375,.85)):
        block(p,'Zinc',(w,5.644,.054),(x,0,.337),.009)
    for y in (-3.411,3.411):
        block(p,'Zinc',(3.6,1.178,.054),(0,y,.337),.009)
    for side in (-1,1):
        x = side*ROLLER_X
        pin(p,'Steel',.165,5.62,(x,0,.435),'Y',40,.012)
        for s in (-1,1):
            y = s*2.903
            pin(p,'Iron',.078,.254,(x,y,.435),'Y')
            # Keep the inboard fixing outside the lower envelope of the vessel.
            block(p,'Cast',(.39,.136,.14),(x,y,.433),.029,seg=4)
            for dx in (-.122,.122):
                nut(p,(x+dx,y,.502),'Z',.024)
            pin(p,'Brass',.052,.039,(x,s*3.035,.435),'Y',6)
        for y in (-3.56,-1.81,1.81,3.56):
            nut(p,(side*1.59,y,.364),'Z',.043)
    # Split support and knife-edge carriage of the mechanical scale.
    y = 3.718
    turn(p,'Cast',[(.245,.362),(.251,.427),(.238,.459),(.181,.49),(.151,.588),
                   (.151,.679),(.139,.726),(.105,3.631),(.125,3.693),(.168,3.75),
                   (.168,3.804),(.134,3.863),(.115,3.889)],(0,y,0),n=36)
    for z in (.678,3.7):
        pin(p,'Brass',.156,.042,(0,y,z))
    block(p,'Cast',(.364,.343,.58),(0,y,4.05),.059,seg=4)
    block(p,'Black',(2.78,.182,.258),(.105,y-.153,4.096),.038)
    block(p,'Brass',(2.51,.039,.145),(.094,y-.249,4.11))
    for i in range(51):
        h = .079 if i%5==0 else .037
        block(p,'Dark',(.009,.004,h),(-1.111+.048*i,y-.27,4.179-h/2),0)
    block(p,'Cast',(.375,.389,.411),(.668,y-.176,4.1),.034,seg=3)
    block(p,'Brass',(.051,.019,.193),(.668,y-.375,4.165))
    for x in (-1.211,1.436):
        block(p,'Cast',(.129,.284,.428),(x,y-.153,4.096),.032)
        nut(p,(x,y-.296,4.096),r=.044)
    pin(p,'Brass',.142,.097,(0,y-.286,4.098),'Y',28)
    nut(p,(0,y-.335,4.098),r=.067)
    p.views = [(12,21),(-48,19),(68,32)]
    return detail(p,(.23,y-.2,4.05),3.245,13,12)


PROPS.update(ChlorContainer=container,CylinderValve=cylinder_valve,ContainerScale=scale)


# Quarter-turn stopcock. Header and fittings use the same wall offset.
def ferrule(p,x,y=-.4,z=0,axis='X',key='Cast',size=1):
    turn(p,key,[(r*size,t*size) for r,t in [
        (.172,-.118),(.216,-.118),(.226,-.108),(.226,-.067),(.213,-.058),
        (.213,.058),(.226,.067),(.226,.108),(.216,.118),(.172,.118)]],(x,y,z),axis)


def isolator():
    p = part('IsolatorLever','Wall plane behind spindle, header ports at (±1.5,0,-.4). '
             'Place IsolatorHandle at Roblox (0,0,-.94). Positive 90° about local +Z shuts the valve.',
             'wall',2048,'hand')
    pin(p,'Cast',.175,3,(0,-.4,0),'X',36)
    for s in (-1,1):
        ferrule(p,1.35*s)
        pin(p,'Zinc',.275,.104,(s*.61,-.4,0),'X',32)
        pin(p,'Iron',.276,.031,(s*.544,-.4,0),'X',32)
        pin(p,'Cast',.294,.087,(s*.49,-.4,0),'X',32)
        # Rear stand-offs seat the body on the wall.
        pin(p,'Cast',.223,.058,(s*1.04,-.029,0),'Y',28)
        pin(p,'Iron',.087,.241,(s*1.04,-.16,0),'Y')
        for z in (-.16,.16):
            nut(p,(s*1.04,-.058,z),r=.036)
    turn(p,'Cast',[(.176,-.454),(.209,-.435),(.237,-.33),(.298,-.295),(.317,-.231),
                   (.354,-.151),(.375,-.065),(.375,.065),(.354,.151),(.317,.231),
                   (.298,.295),(.237,.33),(.209,.435),(.176,.454)],(0,-.4,0),'X',40)
    turn(p,'Brass',[(0,-.952),(.114,-.952),(.143,-.93),(.143,-.859),(.21,-.827),
                    (.229,-.814),(.229,-.77),(.257,-.74),(.257,-.601)],axis='Y')
    pin(p,'Black',.292,.071,(0,-.805,0),'Y',40)
    # Rounded sector outline, rolled bead, pointer track, cast stops and painted legends.
    def arc(r,y,a0=-.32,a1=pi/2+.32,n=38):
        return [(r*sin(a),y,r*cos(a)) for a in np.linspace(a0,a1,n)]
    edge = arc(1.173,0)+arc(.238,0)[::-1]
    plate_y(p,'Cast',[metres(x,z) for x,y,z in edge],-.808*STUD,-.723*STUD)
    wire(p,'Zinc',arc(1.138,-.807),.024)
    wire(p,'Brass',arc(.827,-.809,0,pi/2),.013)
    for i in range(13):
        a = pi*i/24
        block(p,'Ivory',(.016,.012,.098 if i%3==0 else .052),
              (.925*sin(a),-.814,.925*cos(a)),.003,(0,a,0))
    for a in (-.17,pi/2+.17):
        x,z = .65*sin(a),.65*cos(a)
        pin(p,'Iron',.055,.214,(x,-.904,z),'Y',20)
        nut(p,(x,-1.011,z),r=.041)
    for name,x,z in (('Open',-.29,.991),('Shut',.965,-.265)):
        block(p,'Brass',(.54,.042,.21),(x,-.827,z),.017,front_surf=name)
    return detail(p,(.285,-.811,.56),1.88,6,5)


def handle():
    p = part('IsolatorHandle','Origin on spindle. Mount at Roblox (0,0,-.94) from IsolatorLever. '
             'Open points up. Axis Blender +Y / Roblox +Z, rotate +90° to SHUT.','free',1024,'hand')
    # Forged taper widens into the handle socket, cranked forward to clear the plate.
    rings = []
    for z,y,w,t in [(.042,0,.218,.112),(.22,0,.129,.097),(.78,-.008,.097,.084),
                    (.98,-.08,.116,.086),(1.07,-.09,.142,.119),(1.23,-.09,.14,.122)]:
        rings.append([metres(x,y+b,z) for x,b in roundrect(w,t,.022,3)])
    loft(p,'Red',rings)
    turn(p,'Red',[(0,-.109),(.131,-.109),(.155,-.088),(.168,-.044),(.168,.063),
                  (.143,.082),(0,.082)],axis='Y')
    nut(p,(0,-.11,0),r=.084,key='Steel')
    turn(p,'Red',[(.055,1.102),(.106,1.102),(.129,1.131),(.129,1.168),(.105,1.201),
                  (.099,1.319),(.105,1.701),(.119,1.799),(.117,1.853),(.099,1.888),
                  (.064,1.911),(0,1.925)],(0,-.09,0))
    for z in (1.194,1.79):
        pin(p,'Steel',.113,.029,(0,-.09,z))
    return detail(p,(0,-.067,1.431),1.08,26,19)


PROPS.update(IsolatorLever=isolator,IsolatorHandle=handle)


def bezel(p,x,y,z,r):
    turn(p,'Black',[(a*r,b*r) for a,b in [
        (.78,-.33),(.782,-.437),(.821,-.49),(.916,-.49),(.977,-.434),
        (1,-.29),(1,-.04),(.954,0)]],(x,y,z),'Y',40)
    turn(p,'Steel',[(a*r,b*r) for a,b in [
        (.78,-.367),(.774,-.452),(.814,-.497),(.849,-.497),(.856,-.483)]],(x,y,z),'Y',40)
    pin(p,'Ivory',r*.812,r*.084,(x,y-.325*r,z),'Y',40)


def feed_knob(p,x,y,z,r):
    pin(p,'Steel',r*1.26,.062,(x,y-.03,z),'Y',32)
    rings = []
    for depth,radius,notch in [(.038,.74,0),(.074,.98,.035),(.111,1,.072),
                               (.225,1,.072),(.26,.922,.035),(.278,.78,0),(.283,.03,0)]:
        ring = []
        for i in range(60):
            a = i*TAU/60
            rr = r*(radius+notch*cos(15*a))
            ring.append(metres(x+rr*cos(a),y-depth,z+rr*sin(a)))
        rings.append(ring)
    loft(p,'Black',rings)
    pin(p,'Brass',r*.4,.026,(x,y-.282,z),'Y',24)
    block(p,'Ivory',(.021,.009,r*.36),(x,y-.282,z+r*.593),.002)


def vent(p,x,y,z,w,h,key):
    # Open throat beneath the rolled steel eyebrow.
    block(p,'Dark',(w*.961,.019,h*.728),(x,y-.009,z),.008)
    section = [(0,.55),(-.15,.55),(-.48,.416),(-.693,.14),(-.739,-.31),
               (-.651,-.382),(-.523,-.32),(-.43,.083),(-.299,.186),(0,.229)]
    wire(p,key,[(x-w*.5,y,z),(x+w*.5,y,z)],prof=prof_yz_alongX([metres(a*h,b*h) for a,b in section]))


def chlorinator():
    p = part('Chlorinator','Floor at centre of back. Cabinet 3 wide × 6 tall × 1.5 deep including feet. '
             'Meter faces at Roblox (±.69,4.98,-1.675), leave blank for overlays. '
             'Capped feed tails above lid. Front controls project beyond casing.')
    for x in (-1.19,1.19):
        for y in (-1.225,-.244):
            turn(p,'Cast',[(0,0),(.166,0),(.17,.058),(.155,.082),(.096,.091),(.089,.217),
                           (.13,.711),(.182,.742),(.182,.848)],(x,y,0),n=24)
            pin(p,'Iron',.114,.065,(x,y,.173),'Z',6)
    # Enamelled shell with a rolled top, recessed reveals and a separate service door.
    block(p,'Cream',(2.948,1.415,5.122),(0,-.7075,3.339),.107,seg=5)
    block(p,'Cream',(3,1.5,.173),(0,-.75,5.9135),.054,seg=4)
    block(p,'Cast',(2.99,1.481,.186),(0,-.743,.829),.034,seg=3)
    block(p,'Rubber',(2.772,.088,4.791),(0,-1.433,3.373),.041)
    for z,h in ((1.626,1.25),(4.04,3.498)):
        block(p,'Cream',(2.741,.08,h),(0,-1.46,z),.034,seg=3)
        for x in (-1.24,1.24):
            for s in (-1,1):
                nut(p,(x,-1.499,z+s*(h/2-.133)),r=.037)
    for i in range(5):
        vent(p,0,-1.5,1.297+i*.159,1.887,.119,'Cream')
    # Gauges are blank for runtime overlays.
    for x in (-.69,.69):
        bezel(p,x,-1.5,4.98,.47)
        pin(p,'Brass',.086,.126,(x,-1.645,4.501))
        block(p,'Black',(.706,.04,.16),(x,-1.519,4.357))
        block(p,'Ivory',(.625,.014,.096),(x,-1.545,4.357))
    # Float reads against an ivory scale behind the borosilicate tube.
    block(p,'Cast',(.851,.137,1.741),(-.601,-1.553,3.371),.056,seg=4)
    block(p,'Ivory',(.692,.039,1.591),(-.601,-1.639,3.371))
    for i in range(21):
        w = .159 if i%5==0 else .089
        block(p,'Black',(w,.007,.012),(-.91+w/2,-1.66,2.792+i*.058),.002,seg=1)
    for x in (-.867,-.339):
        pin(p,'Steel',.022,1.531,(x,-1.774,3.371),'Z',16)
    for z in (2.638,4.104):
        block(p,'Black',(.681,.447,.169),(-.601,-1.746,z),.046,seg=3)
        pin(p,'Brass',.187,.129,(-.601,-1.827,z+(.108 if z<3 else -.108)))
        for x in (-.857,-.345):
            nut(p,(x,-1.965,z),r=.033,key='Steel')
    turn(p,'Steel',[(0,3.041),(.056,3.05),(.099,3.211),(.103,3.239),(.066,3.271),(0,3.279)],(-.601,-1.827,0))
    pin(p,'Red',.105,.022,(-.601,-1.827,3.227))
    p.part('_Tube','Clear tapered rotameter. Float and ticks are on the main mesh.')
    turn(p,'Glass',[(.111,2.747),(.126,2.809),(.145,3.929),(.142,4.032)],(-.601,-1.827,0),n=40)
    p.main()
    feed_knob(p,.658,-1.5,3.471,.327)
    for i in range(15):
        a = radians(-113+i*16)
        block(p,'Black',(.02,.012,.114 if i%7==0 else .072),
              (.658+.51*sin(a),-1.502,3.471+.51*cos(a)),.004,(0,a,0))
    block(p,'Brass',(.878,.043,.216),(.658,-1.52,2.792),.012)
    for x in (-.824,.824):
        for z,r,h,key in ((6.031,.209,.075,'Cast'),(6.128,.122,.154,'Brass'),(6.227,.151,.113,'Iron')):
            pin(p,key,r,h,(x,-.623,z),'Z',6 if key=='Iron' else 28)
        pts = [(x,-.623,6.251),(x,-.623,6.52)]
        pts += [(x,-.423-.2*cos(a),6.52+.2*sin(a)) for a in np.linspace(.17,pi/2,10)]
        pts += [(x,-.099,6.72)]
        wire(p,'Copper',pts,.073,20)
        pin(p,'Brass',.111,.141,(x,-.099,6.72),'Y',6)
        pin(p,'Iron',.087,.04,(x,-.02,6.72),'Y',24)
    return detail(p,(-.22,-1.619,3.922),3.25,-21,9)


def detector():
    p = part('GasDetector','Bottom centre of case on wall. Mount 4 above floor for a sample inlet 1 high. '
             'Blank analogue window centre (0,1.129,-.554), usable area .75 × .368 for 0.0 ppm. '
             'Set Red emission strength to zero on spawn.','wall',2048,'hand')
    block(p,'Cast',(1.2,.351,1.6),(0,-.1755,.8),.081,seg=5)
    block(p,'Rubber',(1.15,.05,1.545),(0,-.358,.8),.022)
    block(p,'Cream',(1.149,.082,1.529),(0,-.403,.8),.037,seg=3)
    for x in (-.486,.486):
        for z in (.142,1.461):
            nut(p,(x,-.443,z),r=.038,key='Steel')
    block(p,'Black',(.962,.091,.613),(0,-.48,1.112),.039,seg=4)
    block(p,'Ivory',(.807,.027,.405),(0,-.532,1.129),.011)
    # Bare moving-coil scale with tick arc and mechanical zero stop.
    for i in range(21):
        a = radians(-30+i*3)
        block(p,'Black',(.009,.006,.053 if i%5==0 else .028),
              (.634*sin(a),-.547,.657+.634*cos(a)),.001,(0,a,0))
    pin(p,'Steel',.049,.028,(0,-.533,.86),'Y',20)
    block(p,'Dark',(.049,.006,.009),(0,-.548,.86),.001,(0,.36,0))
    for x,k in ((-.244,'Green'),(.244,'Red')):
        turn(p,'Black',[(.108,-.583),(.137,-.582),(.161,-.55),(.165,-.478),(.15,-.439)],
             (x,0,.466),'Y')
        pin(p,'Steel',.162,.031,(x,-.549,.466),'Y',28)
        p.part('_'+k,'Same wall datum. '+('Normal state, illuminated.' if x<0 else
               'Standby ruby glass. Set EmissiveStrength to 0 until alarm.'))
        turn(p,k+'Lens',[(0,-.657),(.043,-.651),(.084,-.636),(.108,-.602),
                         (.114,-.57),(.114,-.55)],(x,0,.466),'Y')
        p.main()
    pin(p,'Brass',.115,.176,(0,-.164,-.067),'Z',6)
    pin(p,'Copper',.045,2.626,(0,-.164,-1.458),'Z')
    for z in (-.647,-2.451):
        block(p,'Zinc',(.331,.101,.088),(0,-.05,z))
        pin(p,'Zinc',.081,.084,(0,-.164,z))
        for x in (-.121,.121):
            nut(p,(x,-.1,z),r=.024)
    turn(p,'Iron',[(0,-3),(.106,-3),(.122,-2.976),(.122,-2.94),
                   (.092,-2.931),(.092,-2.764),(.121,-2.75),(.121,-2.689),(.045,-2.65)],(0,-.164,0))
    for i in range(5):
        pin(p,'Brass',.102,.012,(0,-.164,-2.911+i*.032),b=.003)
    return detail(p,(0,-.372,.854),1.714,8,4)


def notice():
    p = part('NoticeFrame','Bottom centre on wall. Blank aged stock for Paper P1 beside the isolator. '
             'Overlay within 1.34 × 1.94 at (0,1.10,-.073), behind glass.','wall',1024,'machine')
    block(p,'Iron',(1.548,.049,2.136),(0,-.0245,1.1))
    rect_frame(p,'Black',1.6*STUD,2.2*STUD,[metres(a,b) for a,b in [
        (0,-.027),(.014,-.015),(.093,-.015),(.101,-.119),(.092,-.139),
        (.073,-.143),(.063,-.126),(.026,-.137),(.006,-.127),(0,-.107)]],zc=1.1*STUD)
    block(p,'Ivory',(1.457,.016,2.05),(0,-.055,1.1),.004,front_surf='Stock')
    for x in (-.748,.748):
        for z in (.061,2.139):
            pin(p,'Rust',.046,.019,(x,-.137,z),'Y',24,.004)
            pin(p,'Iron',.031,.018,(x,-.152,z),'Y',24,.006)
            block(p,'Dark',(.045,.004,.008),(x,-.161,z),.001,(0,11*x+z,0))
    p.part('_Glass','Clear cover in black rebate. Same origin as paper.')
    block(p,'Glass',(1.424,.012,2.024),(0,-.101,1.1),.004)
    return detail(p,(-.548,-.103,1.917),.765,-15,11)


PROPS.update(Chlorinator=chlorinator,GasDetector=detector,NoticeFrame=notice)


# ---------------------------------------------------------------- Dressing
HINGE = (1.153,-1.503,.334)


def locker_leaf(p):
    # Pressed sheet with a shallow dent below the latch.
    block(p,'Sage',(1.077,.054,5.504),(-.572,.049,2.752),.018,seg=3)
    bm = p.bm()
    bm.normal_update()
    face = max((f for f in bm.faces if f.normal.y<-.99),key=lambda f:f.calc_area())
    # Rings around the impact keep collinear extra vertices out of the rolled hem.
    corners = boundary = list(face.verts)
    bmesh.ops.delete(bm,geom=[face],context='FACES_ONLY')
    new = []
    for r,depth in ((1.32,0),(1,.001),(.77,.012),(.51,.028),(.25,.036)):
        ring = []
        for vert in corners:
            x,_,z = vert.co/STUD
            dx = math.copysign(.174*r,x+.572)
            dz = math.copysign(.276*r,z-2.752)
            ring.append(bm.verts.new(metres(-.714+dx,.022+depth,1.624+dz-.51*dx)))
        for i in range(4):
            new.append(bm.faces.new((boundary[i-1],boundary[i],ring[i],ring[i-1])))
        boundary = ring
    new.append(bm.faces.new(ring))
    p._finish_faces(new,'Sage',smooth=True)
    for bottom in (.237,4.563):
        for i in range(6):
            vent(p,-.572,.022,bottom+i*.137,.752,.106,'Sage')
    # Card retainer with a rolled upper opening and a hasp on the sliding catch.
    block(p,'Zinc',(.685,.037,.304),(-.572,.005,4.153),.017)
    block(p,'Ivory',(.585,.012,.195),(-.572,-.019,4.153),.003)
    for x in (-.884,-.26):
        nut(p,(x,-.014,4.153),r=.018)
    block(p,'Iron',(.235,.047,.571),(-.921,.002,2.808),.022,seg=3)
    block(p,'Black',(.174,.031,.428),(-.921,-.024,2.807),.015)
    wire(p,'Steel',[(-.921,-.037,2.644),(-.921,-.121,2.682),(-.921,-.137,2.72),
                    (-.921,-.137,2.908),(-.921,-.119,2.951),(-.921,-.024,2.989)],.031,16)
    p.torus('Brass',.044*STUD,.013*STUD,metres(-.921,-.043,2.581),axis='X',seg=20,side=8)
    for z in (.326,2.742,5.169):
        block(p,'Sage',(.101,.024,.192),(-.048,.012,z))
        pin(p,'Steel',.035,.196,(0,0,z),'Z',18,.004)


def locker():
    p = part('PPELocker','Floor centre. Apply PPELockerDoor at Roblox (-1.153,.334,-.753). '
             'Leave the right cubby available for Paper P4.',density='furniture')
    locker_leaf(p)
    # Mirror by reconstructing the left leaf at its opposite hinge, including face winding.
    bm = p.bm()
    for vert in bm.verts:
        vert.co.x *= -1
    bmesh.ops.reverse_faces(bm,faces=list(bm.faces))
    bmesh.ops.translate(bm,verts=bm.verts,vec=metres(-HINGE[0],*HINGE[1:]))
    block(p,'Cast',(2.257,1.356,.268),(0,-.75,.134),.037)
    block(p,'Sage',(2.4,1.498,.108),(0,-.749,.275),.031)
    block(p,'Sage',(2.4,1.498,.131),(0,-.749,5.9345),.039,seg=3)
    block(p,'Sage',(2.339,.042,5.574),(0,-.021,3.092))
    for x in (-1.163,0,1.163):
        block(p,'Sage',(.067,1.39,5.563),(x,-.726,3.096),.02)
        block(p,'Sage',(.077,.087,5.563),(x,-1.441,3.096))
    for x in (-1.153,1.153):
        for z in (.326,2.742,5.169):
            for offset in (-.147,.147):
                pin(p,'Sage',.039,.1,(x,-1.503,z+.334+offset),'Z',16,.005)
                block(p,'Sage',(.062,.102,.098),(x,-1.468,z+.334+offset))
    block(p,'Sage',(1.105,1.282,.063),(.58,-.687,4.533))
    block(p,'Sage',(1.105,.051,.107),(.58,-1.321,4.498))
    pin(p,'Steel',.041,1.136,(.581,-.756,4.176),'X')
    for x in (.066,1.088):
        pin(p,'Zinc',.085,.081,(x,-.756,4.176),'X')
    # Floor centroid uses the case depth, excluding handle projection.
    bmesh.ops.translate(bm,verts=bm.verts,vec=metres(0,.75,0))
    return detail(p,(-.69,-.751,4.902),1.741,-31,12)


def door():
    p = part('PPELockerDoor','Bottom hinge axis at Roblox (-1.153,.334,-.753) from PPELocker. '
             'Baked open 35°. Close with -35° about Roblox local Y.','free',1024,'furniture')
    locker_leaf(p)
    bm = p.bm()
    bmesh.ops.rotate(bm,verts=bm.verts,cent=(0,0,0),matrix=Matrix.Rotation(radians(35),3,'Z'))
    return detail(p,(-.803,-.55,2.822),1.174,35,6)


def shower():
    p = part('EmergencyShower','Floor at riser centre. Drain at (0,0,-1.75), grate crown .032. '
             'Blank green sign faces forward at (0,5.36,-.201). Connect supply behind riser at 1.1.')
    turn(p,'Zinc',[(0,0),(.347,0),(.366,.019),(.366,.072),(.345,.087),(.176,.087),
                   (.143,.103),(.113,.174),(.113,.238),(.081,.256)],n=40)
    for i in range(6):
        a = TAU*i/6
        nut(p,(.273*cos(a),.273*sin(a),.086),'Z',.042)
    # Continuous bent riser and gooseneck with a capped feed tee.
    pts = [(0,0,.151),(0,0,7.13)]
    pts += [(0,-.286+.286*cos(a),7.13+.286*sin(a)) for a in np.linspace(.13,pi/2,12)]
    pts += [(0,-1.468,7.416)]
    pts += [(0,-1.468-.282*sin(a),7.134+.282*cos(a)) for a in np.linspace(.13,pi/2,12)]
    pts += [(0,-1.75,6.96)]
    wire(p,'Zinc',pts,.084,24)
    for z in (1.1,3.82,6.918):
        ferrule(p,0,0,z,'Z','Iron',.61)
    pin(p,'Zinc',.091,.348,(0,.171,1.1),'Y')
    pin(p,'Iron',.131,.137,(0,.302,1.1),'Y',8)
    turn(p,'Sage',[(0,6.603),(.463,6.603),(.493,6.62),(.506,6.66),(.49,6.688),
                   (.421,6.71),(.317,6.793),(.245,6.873),(.122,6.942),(.107,7.039),(.081,7.057)],
         (0,-1.75,0),n=48)
    pin(p,'Steel',.454,.031,(0,-1.75,6.598),'Z',48)
    for j,n in ((.112,8),(.232,14),(.367,22)):
        for i in range(n):
            a = TAU*i/n
            pin(p,'Dark',.019,.011,(j*cos(a),-1.75+j*sin(a),6.58),'Z',8,0)
    # Pull linkage on a quarter-turn stop in the overhead branch.
    ferrule(p,0,-.726,7.393,'Y','Brass',.47)
    pin(p,'Brass',.076,.39,(.175,-.726,7.408),'X')
    block(p,'Red',(.611,.099,.081),(.585,-.726,7.412),.026)
    pin(p,'Steel',.022,3.436,(.833,-.726,5.703),'Z',16)
    p.torus('Steel',.083*STUD,.019*STUD,metres(.833,-.726,3.941),axis='Y',seg=28,side=10)
    wire(p,'Red',[(.833+x,-.726,z) for x,z in [
        (-.044,3.885),(-.419,3.339),(-.426,3.279),(-.389,3.237),(-.336,3.221),
        (.336,3.221),(.389,3.237),(.426,3.279),(.419,3.339),(.044,3.885),(0,3.903)]],.039,16,closed=True)
    pin(p,'Rubber',.055,.539,(.833,-.726,3.221),'X',24)
    for z in (5.08,5.64):
        pin(p,'Iron',.134,.107,(0,0,z))
    block(p,'Ivory',(1.204,.062,.861),(0,-.163,5.36),.027)
    block(p,'Sign',(1.114,.015,.769),(0,-.199,5.36),.006)
    for x in (-.519,.519):
        nut(p,(x,-.207,5.36),r=.022)
    pin(p,'Dark',.594,.008,(0,-1.75,.004),'Z',48,.002)
    turn(p,'Iron',[(.548,.003),(.636,.003),(.636,.018),(.621,.032),(.559,.032),(.548,.019),(.548,.003)],
         (0,-1.75,0),n=48)
    for j in range(-6,7):
        x = .084*j
        block(p,'Zinc',(.047,2*math.sqrt(.559**2-x*x),.021),(x,-1.75,.02),.006)
    p.views = [(12,6),(-54,18),(45,-17)]
    return detail(p,(0,-1.38,6.977),2.141,-25,-39)


PROPS.update(PPELocker=locker,PPELockerDoor=door,EmergencyShower=shower)


def well_lamp():
    p = part('WellGlassLamp','Ceiling mount centre, hangs down. Conduit along local X. '
             'Place the practical just below the wire guard at Roblox (0,-1.78,0).','ceiling',2048,'hand')
    turn(p,'Zinc',[(.284,-.556),(.38,-.556),(.412,-.535),(.412,-.471),(.399,-.447),
                   (.367,-.421),(.333,-.217),(.269,-.181),(.232,-.141),(.221,-.091),
                   (.379,-.074),(.396,-.057),(.396,-.018),(.376,0),(0,0)],n=48)
    for i in range(4):
        a = pi/4+i*pi/2
        x,y = cos(a),sin(a)
        block(p,'Zinc',(.333,.183,.072),(.383*x,.383*y,-.036),.027,(0,0,a))
        turn(p,'Iron',[(0,-.137),(.044,-.137),(.052,-.125),(.052,-.07)],(.476*x,.476*y,0),n=6)
        block(p,'Zinc',(.105,.065,.227),(.336*x,.336*y,-.337),.024,(0,.18,a))
    for side in (-1,1):
        pin(p,'Zinc',.126,.191,(side*.392,0,-.319),'X',28)
        pin(p,'Iron',.124,.087,(side*.514,0,-.319),'X',8)
        pin(p,'Steel',.081,.045,(side*.568,0,-.319),'X',24)
    pin(p,'Black',.347,.059,(0,0,-.561),'Z',40)
    # Sixteen prismatic rings in the actual well. Keep both cap and guard out of the mask.
    p.part('_Well','Warm ribbed glass. Same ceiling origin. Switch emission off with ChlorLamp1/2.')
    profile = [(0,-1.512),(.087,-1.506),(.148,-1.486),(.213,-1.443),(.262,-1.376),(.282,-1.311)]
    for i in range(16):
        z = -1.296+i*.042
        r = .284+.0016*i
        profile.extend([(r,z),(r+.009,z+.012),(r+.009,z+.026),(r+.002,z+.034)])
    profile.extend([(.308,-.587),(.303,-.546)])
    turn(p,'Well',profile,n=40)
    p.main()
    for i in range(8):
        a = TAU*i/8
        wire(p,'Iron',[(r*cos(a),r*sin(a),z) for r,z in [
            (.37,-.528),(.383,-.581),(.377,-.807),(.359,-1.317),(.349,-1.386),
            (.316,-1.47),(.252,-1.542),(.177,-1.585),(.065,-1.604)]],.015,10)
    for r,z in ((.39,-.648),(.375,-1.024),(.361,-1.356),(.213,-1.582)):
        p.torus('Zinc',r*STUD,.019*STUD,metres(0,0,z),seg=40,side=8)
    pin(p,'Iron',.098,.051,(0,0,-1.607))
    p.views = [(0,-8),(-45,-27),(51,16)]
    return detail(p,(0,0,-1.121),1.154,33,-29)


def header():
    p = part('ChlorHeader','Wall plane at centre. Pipes butt at (±5,0,-.4). Brackets at ±4 and 0. '
             'Insert IsolatorLever in a 3-stud break.','wall',2048)
    pin(p,'Cast',.175,10,(0,-.4,0),'X',36,.005)
    for x in (-4,0,4):
        block(p,'Zinc',(.291,.057,.784),(x,-.0285,-.064),.025,seg=3)
        for z in (-.371,.246):
            nut(p,(x,-.057,z),r=.043)
        block(p,'Zinc',(.184,.425,.081),(x,-.251,-.243))
        wire(p,'Zinc',[(x,-.074,-.321),(x,-.346,-.249)],.033)
        turn(p,'Iron',[(.17,-.083),(.201,-.083),(.215,-.067),(.215,.067),(.201,.083),(.17,.083)],
             (x,-.4,0),'X')
        block(p,'Iron',(.167,.113,.093),(x,-.625,0))
        nut(p,(x,-.677,0),r=.044,key='Brass')
    for x in (-4.857,4.857):
        ferrule(p,x,key='Zinc')
    for x in (-2.787,-2.617):
        pin(p,'Saffron',.179,.086,(x,-.4,0),'X',32,.003)
    p.views = [(0,6),(-56,19),(64,-12)]
    return detail(p,(3.993,-.319,-.086),1.586,36,-17)


def elbow():
    p = part('ChlorHeaderElbow','Wall plane at virtual corner. Connect Roblox (+1,0,-.4) '
             'to (0,+1,-.4). Rotate around wall normal for other corners.','wall',1024,'hand')
    pts = [(-1,-.4,0),(-.618,-.4,0)]
    pts += [(-.618+.618*sin(a),-.4,.618-.618*cos(a)) for a in np.linspace(.064,pi/2,22)]
    pts += [(0,-.4,1)]
    wire(p,'Cast',pts,.175,32)
    ferrule(p,-.861,key='Zinc')
    ferrule(p,0,-.4,.861,'Z','Zinc')
    return detail(p,(-.33,-.40,.276),1.18,-34,23)


def extract():
    p = part('ExtractGrille','Bottom centre on wall. Flush dark throat behind the diamond screen. '
             'Hinged weather flap is cracked open toward the room.','wall',2048)
    block(p,'Dark',(2.266,.039,1.076),(0,-.0195,.6))
    rect_frame(p,'Cast',2.4*STUD,1.2*STUD,[metres(a,b) for a,b in [
        (0,-.017),(.021,0),(.095,0),(.126,-.029),(.126,-.167),(.107,-.209),
        (.072,-.217),(.051,-.184),(.038,-.086),(.011,-.073),(0,-.054)]],zc=.6*STUD)
    for x in (-1.12,0,1.12):
        for z in (.071,1.129):
            nut(p,(x,-.203,z),r=.032)
    # Diagonal expanded metal clipped to the inside rebate.
    for s in (-1,1):
        for i in range(-15,16):
            offset = i*.093
            lo,hi = max(-1.093,offset-.5),min(1.093,offset+.5)
            wire(p,'Zinc',[(x,-.068+s*.007,.6+s*(x-offset)) for x in (lo,hi)],.008,6,caps=False)
    for z in (.242,.43,.618,.806):
        wire(p,'Zinc',[(-1.102,-.093,z),(1.102,-.093,z)],prof=prof_yz_alongX(
            [metres(a,b) for a,b in chamfer([(0,.077),(-.194,-.068),(-.217,-.069),
                                             (-.217,-.089),(-.187,-.089),(.006,.059)],.005)]))
    pin(p,'Iron',.041,2.124,(0,-.237,1.033),'X',18)
    for x in (-.867,.867):
        pin(p,'Brass',.067,.203,(x,-.237,1.033),'X',20)
        block(p,'Iron',(.206,.119,.121),(x,-.191,1.068))
    block(p,'Cast',(2.103,.039,.361),(0,-.391,.956),.017,(-1.103,0,0))
    pin(p,'Zinc',.022,2.105,(0,-.553,.876),'X',16)
    return detail(p,(-.672,-.14,.645),1.252,-27,-21)


PROPS.update(WellGlassLamp=well_lamp,ChlorHeader=header,ChlorHeaderElbow=elbow,ExtractGrille=extract)


def gas_mask():
    p = part('GasMask','Wall plane behind the coat hook. Crown webbing hangs in the return of the hook. '
             'Keep the rubber skirt and filter clear of the floor.','wall',1024,'hand')
    pin(p,'Iron',.125,.041,(0,-.0205,0),'Y')
    for x in (-.081,.081):
        nut(p,(x,-.041,0),r=.021,key='Brass')
    wire(p,'Steel',[(0,-.031,0),(0,-.16,-.057),(0,-.214,-.058),
                    (0,-.25,-.037),(0,-.273,.014),(0,-.27,.054)],.022,16)
    pin(p,'Brass',.034,.05,(0,-.27,.054))
    # Compound rubber skirt. A folded bead runs around the temples and under the chin.
    rows = [(-1.222,.043,-.395,.044),(-1.213,.104,-.397,.111),(-1.184,.153,-.388,.157),
            (-1.124,.193,-.375,.195),(-1.03,.244,-.363,.228),(-.961,.292,-.356,.244),
            (-.884,.331,-.349,.249),(-.817,.348,-.34,.233),(-.722,.355,-.336,.232),
            (-.618,.337,-.337,.227),(-.538,.302,-.329,.208),(-.473,.249,-.323,.184),
            (-.414,.168,-.31,.139),(-.394,.084,-.3,.092),(-.39,.031,-.296,.039)]
    rings = []
    for z,w,cy,d in rows:
        ring = []
        for i in range(48):
            a = TAU*i/48
            # Pronounced nose bridge, hollow under the lenses and multiple rolled folds.
            ridge = max(0,-sin(a))**17*math.exp(-((z+.868)/.171)**2)
            groove = max(0,-sin(a))**2*math.exp(-((z+.729)/.124)**2)
            ring.append(metres(w*cos(a),cy+d*sin(a)-.11*ridge+.027*groove,z))
        rings.append(ring)
    loft(p,'MaskRubber',rings)
    for ring,reverse in ((rings[0],True),(rings[-1],False)):
        bm = p.bm()
        vs = [bm.verts.new(q) for q in ring]
        p._finish_faces([bm.faces.new(vs[::-1] if reverse else vs)],'MaskRubber',smooth=True)
    for s in (-1,1):
        wire(p,'Rubber',[(s*x,-.285,z) for x,z in [
            (.095,-1.171),(.197,-1.093),(.262,-.982),(.33,-.873),(.347,-.766),
            (.332,-.639),(.286,-.536),(.186,-.443),(.038,-.397)]],.019)
        # Two riveted strap anchors and a slack return under each buckle.
        for z,x in ((-.684,.341),(-.931,.295)):
            block(p,'Rubber',(.098,.17,.104),(s*x,-.292,z),.024,seg=3)
            block(p,'Brass',(.029,.138,.096),(s*(x+.048),-.281,z),.012)
            pin(p,'Iron',.025,.036,(s*(x+.064),-.297,z),'X',16)
        wire(p,'Web',[(s*.297,-.257,-.922),(s*.354,-.155,-.891),(s*.358,-.123,-.816),
                      (s*.344,-.18,-.716),(s*.339,-.265,-.678)],
             prof=roundrect(.058*STUD,.014*STUD,.004*STUD,2))
        # Canted eyecups with a plated retaining lip, inset optical glass and ferrule.
        at = (s*.164,-.499,-.709)
        rot = (.058,0,s*.396)
        turn(p,'Rubber',[(.11,-.116),(.139,-.122),(.154,-.101),(.162,-.072),
                         (.168,-.028),(.159,.042),(.136,.104),(.063,.143)],at,'Y',40,rot=rot)
        turn(p,'Iron',[(.114,-.112),(.12,-.144),(.128,-.15),(.139,-.148),(.15,-.133),
                       (.15,-.092),(.144,-.083)],at,'Y',40,rot=rot)
        turn(p,'Steel',[(.118,-.132),(.124,-.147),(.129,-.153),(.135,-.149)],at,'Y',40,rot=rot)
        turn(p,'Smoked',[(0,-.153),(.049,-.15),(.092,-.145),(.123,-.134)],at,'Y',40,rot=rot)
    strap = [(x,-.188-.077*abs(x),z) for x,z in [
        (-.332,-.658),(-.295,-.462),(-.209,-.294),(-.087,-.084),(-.037,-.035),
        (0,-.026),(.041,-.033),(.086,-.078),(.219,-.293),(.291,-.463),(.336,-.661)]]
    wire(p,'Web',strap,prof=roundrect(.019*STUD,.079*STUD,.005*STUD,2),ref=(0,1,0))
    # Rolled steel can, angled down from the rubber snout.
    at = (0,-.564,-1.023)
    rot = (.668,0,0)
    turn(p,'Rubber',[(.104,-.154),(.133,-.144),(.133,-.119),(.109,-.105),(.127,-.092),
                     (.127,-.064),(.102,-.057),(.156,-.026),(.166,.071)],at,'Y',36,rot=rot)
    turn(p,'Sage',[(0,-.484),(.183,-.484),(.196,-.474),(.201,-.451),(.194,-.438),
                   (.194,-.198),(.2,-.185),(.2,-.161),(.181,-.143),(.118,-.128)],at,'Y',40,rot=rot)
    for z in (-.458,-.331,-.296,-.173):
        turn(p,'Iron' if z!=-.331 else 'Saffron',[(.193,z-.013),(.203,z-.007),
             (.203,z+.007),(.193,z+.012)],at,'Y',40,rot=rot)
    turn(p,'Black',[(0,-.498),(.142,-.498),(.157,-.489),(.159,-.471)],at,'Y',40,rot=rot)
    for j in range(-5,6):
        dz = j*.024
        length = 2*math.sqrt(.139**2-dz**2)
        pos = Vector(at)+rotm(rot).to_3x3()@Vector((0,-.504,dz))
        block(p,'Zinc',(length,.012,.009),pos,.003,rot,seg=1)
    return detail(p,(0,-.49,-.809),1.037,28,-8)


PROPS.update(GasMask=gas_mask)


def main():
    if '--sheet' in ARGS:
        return full_sheet()
    if '--review-mounts' in ARGS:
        ARGS.append('--review-only')
        keys = ('ContainerScale','ChlorContainer','CylinderValve','IsolatorLever','IsolatorHandle',
                'PPELocker','PPELockerDoor')
        return review_export(KIT,[Prop(k) for k in keys])
    selection = ARGS[ARGS.index('--only')+1].split(',') if '--only' in ARGS else list(PROPS)+list(TILES)
    if '--tiling-only' in ARGS:
        selection = list(TILES)
    props = [PROPS[k]() for k in selection if k not in TILES]
    if '--review-only' in ARGS:
        return review_export(KIT,props)
    tiles = [k for k in selection if k in TILES]
    if props:
        sizes = {p.name:(p.px,p.px) for p in props}
        run_kit(KIT,props,finishes(props),resolutions=sizes)
    if '--shape' in ARGS:
        return
    doc = read_manifest()
    if tiles:
        os.makedirs(os.path.join(OUT,'tiling'),exist_ok=True)
        for k in tiles:
            doc.setdefault('tiling',{})[k] = finish_maps(k)
        with open(MAN+'.tmp','w',encoding='utf-8') as f:
            json.dump(doc,f,indent=2)
        os.replace(MAN+'.tmp',MAN)
    write_report(doc)


if not os.environ.get('BW_NOMAIN'):
    main()
