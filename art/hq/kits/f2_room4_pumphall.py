# --!strict
"""Floor 2 high-lift hall. Assemble with art/hq/assemble.py. Use --cycles-review
for the stock rig, or --inspect for a fast CPU review of the baked PBR maps.
--review-mounts checks the six assembled pump components in an existing FBX.
Setting-out in studs. Room 3's primitives convert to metres before making vertices.
"""
# kit-requires: f2_room2_clearwell_a.py
# kit-requires: f2_room3_chlorine.py

KIT = 'F2_Room4_PumpHall'
PROPS = {}
TILES = dict(RedDeck=(16,1962), HallBrick=(12,1974), HallDado=(1,1996))
room_main, room_finishes, room_report = main, finishes, write_report
# The pipe lining is inaccessible when the flanges are coupled. Keep the lip full size.
SURF_W['Lining'] = .36


def finish_maps(name):
    pitch, seed = TILES[name]
    dado = name == 'HallDado'
    n = 1024
    rnd = np.random.default_rng(seed)
    axis = (np.arange(n,dtype=np.float32)+.5)/n
    u,v = axis[None,:],axis[:,None]

    def field(w,h=None):
        def knots(count):
            a = axis*count
            i = a.astype(int)
            return i,(i+1)%count,sm(a-i.astype(np.float32),0,1)
        h = h or w
        a = rnd.random((h,w),dtype=np.float32)
        x,x1,s = knots(w)
        y,y1,t = knots(h)
        row = a[:,x]*(1-s)+a[:,x1]*s
        return row[y]*(1-t[:,None])+row[y1]*t[:,None]

    def dist(a,b):
        return (a-b+.5)%1-.5

    def tint(c,rgb,m):
        return c+(np.asarray(rgb,np.float32)-c)*np.clip(m,0,1)[...,None]

    grit = .46*field(308)+.54*rnd.random((n,n),dtype=np.float32)-.5
    age = .33*field(5)+.25*field(11)+.18*field(25)+.14*field(56)+.1*field(139)-.5
    streak = .44*field(55,4)+.34*field(129,11)+.22*field(334,22)-.5
    if name == 'RedDeck':
        walk = sm(abs(dist(u,.466+.029*np.sin(v*TAU)))+.34*age,.205,.02)
        score = .071*field(220,14)+.06*grit
        wear = age+.12*walk+score
        bare = sm(wear,.216,.255)
        lip = sm(abs(wear-.21),.035,.002)
        c = np.array([.372,.178,.138],np.float32)+(.19*age+.1*grit+.04*walk)[...,None]
        c = tint(c,(.235,.152,.112),.62*lip)
        concrete_rgb = np.array([.405,.388,.36],np.float32)+(.24*grit+.16*age+.067*field(91))[...,None]
        c = tint(c,concrete_rgb,bare)
        oil = np.zeros_like(age)
        rust = oil.copy()
        for x,y,r,mask in [(.174,.26,.123,oil),(.286,.32,.047,oil),(.608,.793,.034,oil),
                           (.889,.625,.081,rust),(.862,.56,.033,rust),(.125,.854,.045,rust)]:
            d = np.hypot(dist(u,x),dist(v,y)) / r + 4.1*age+.22*grit
            mask[:] = np.maximum(mask,.46*sm(d,1.5,.2)+.1*sm(abs(d-.98),.11,.01))
        c = tint(c,(.39,.226,.128),rust)
        c = tint(c,(.071,.064,.05),oil)
        h = .38*age+(.29+.54*bare)*grit-.68*bare+.22*lip
        rough = .535+.16*grit+.22*bare-.115*walk-.37*oil+.16*rust
    else:
        # 225 x 75 mm courses. Alternate full stretches and half-width headers,
        # with perpendicular joints a quarter length apart.
        count,rows = (1,4) if dado else (16,48)
        y = rows*v+(.0 if dado else .36)+(.006 if dado else .084)*age
        row = np.floor(y).astype(int)%rows
        width = count*(1 if dado else 1+row%2)
        x = u*width+(.32+.5*(row%2) if dado else .23+.48*(row%2))+.022*age
        tone = rnd.random((rows,count*2),dtype=np.float32)[row,np.floor(x).astype(int)%(width)]-.5
        edge = np.minimum((.5-abs(x%1-.5))*rows/width,.5-abs(y%1-.5)) + grit*(.012 if dado else .065)
        grout = sm(edge,.068,.031)
        roll = sm(edge,.125,.032)
        flake = sm(.84*age+.23*grit+.25*field(97)+.085*roll,.357,.406)
        if dado:
            cap = (row==0)*sm(y%1,.01,.32)*sm(y%1,.96,.75)
            scratch = sm(abs(.43+age*.33+.02*grit-v),.0025,.0003)*sm(field(12),.45,.62)
            c = np.array([.376,.207,.124],np.float32)+(.11*tone+.15*age+.055*grit-.052*roll+.04*cap)[...,None]
            c = tint(c,(.64,.436,.218),flake*roll+.37*scratch)
            c = tint(c,(.448,.372,.281),grout)
            h = 4.4*cap-1.75*roll-1.1*grout+.06*grit+.22*age-.67*flake*roll-.23*scratch
            rough = .207+.085*grit+.16*streak+.43*grout+.25*flake*roll
        else:
            # No height bands: a 42 stud wall repeats this three and a half times.
            blotch = .36*field(5)+.36*field(9)+.28*field(21)-.5
            soot = sm(blotch+.1*streak,.02,.23)
            damp = sm(-blotch+.12*streak,.05,.26)
            peel = sm(age+.24*streak+.145*grit+.053*roll,.158,.222)
            raw = np.array([.452,.238,.163],np.float32)+(.185*tone+.23*grit+.11*age)[...,None]
            c = np.array([.715,.672,.571],np.float32)+(.064*tone+.17*age+.083*grit-.047*roll)[...,None]
            c = tint(c,raw,np.maximum(peel,flake))
            c = tint(c,(.515,.45,.367),grout*(.42+.54*peel))
            c = tint(c,(.2,.182,.152),soot*(.2+.36*streak))
            c = tint(c,(.43,.388,.29),damp*(.25+.45*streak))
            h = .69*tone+.86*age+(.54+.55*peel)*grit-1.7*roll-1.75*grout-.63*peel-.55*flake
            rough = .603+.142*grit+.152*peel+.113*grout-.1*damp
    scale = n/(2000*STUD*pitch)
    du = (np.roll(h,1,1)-np.roll(h,-1,1))*scale
    dv = (np.roll(h,-1,0)-np.roll(h,1,0))*scale if not dado else np.gradient(h,axis=0)*2*scale
    inv = 1/np.sqrt(1+du*du+dv*dv)
    normal = .5+.5*np.stack((du*inv,dv*inv,inv),-1)
    item = dict(studs_per_tile=pitch,output_px=n,maps={},wrap_delta={},
                mounting='Repeat in U and V on a %d by %d stud square.' % (pitch,pitch))
    if dado:
        item.update(mounting='StudsPerTile 1. U = X, V = height from bottom (0..1), in studs. '
                             'Repeat X only. Bullnose at top. Stack four one-stud bands.',
                    uv=dict(u='X',v='height',wrap='U',height_studs=1))
    prefix = 'tiling/'+name+'_'
    for key,pixels in dict(Color=c,Normal=normal,Roughness=rough,Metalness=np.zeros_like(h)).items():
        assert np.isfinite(pixels).all()
        item['maps'][key] = prefix+key+'.png'
        path = os.path.join(OUT,item['maps'][key])
        to_bpy(name+key,pixels,'sRGB' if key=='Color' else 'Non-Color',save=path)
        saved = from_file(path)[:,:,:3]
        assert saved.shape==(n,n,3) and np.isfinite(saved).all()
        if key=='Normal':
            assert np.max(abs(np.linalg.norm(2*saved-1,axis=2)-1)) < .012
        ratios = []
        for ax in ((1,) if dado else (1,0)):
            steps = abs(saved-np.roll(saved,1,axis=ax))
            ratios.append(round(float(steps.take(0,axis=ax).mean()/max(1e-8,steps.mean())),3))
        item['wrap_delta'][key] = ratios
    lit = np.clip(.62+.47*inv+(-.61*du+.44*dv)*inv,.1,1.62)
    item['preview'] = prefix+('2x1' if dado else '2x2')+'.png'
    to_bpy(name+'Proof',np.tile(c*np.sqrt(lit[...,None]),(1 if dado else 2,2,1)),
           save=os.path.join(OUT,item['preview']))
    log(name,'verified maps and wrap steps',item['wrap_delta'])
    return item


def write_report(doc):
    room_report(doc)
    path = os.path.join(OUT,'REPORT.md')
    with open(path,encoding='utf-8') as f:
        report = f.read().replace('Chlorine room','High-lift pump hall')
    report = report.replace('All submeshes share the named prop origin.',
                            'Fixed submeshes use the prop datum. Place each moving mesh separately at '
                            'its listed pivot before rotation. All positions below use Blender axes '
                            'unless marked Roblox. Emission 0.001 marks an off lens. Set to zero on spawn.')
    with open(path,'w',encoding='utf-8') as f:
        f.write(report)



def tread_finish(nb):
    c,r,m,h = paint(nb,(.135,.156,.149),rough=.51,chips=.88,rust=.73)
    x,y,_ = nb.xyz()
    # The ridges alternate on successive half pitches. Physical pitch 60 mm.
    def diamond(a,b):
        def frac(t):
            return nb.math('ABSOLUTE',nb.sub(nb.math('FRACT',nb.mul(t,1/.06)),.5))
        return nb.smooth(nb.add(nb.mul(frac(a),.42),frac(b)),.189,.082)
    a,b = nb.add(x,y),nb.sub(x,y)
    lug = nb.math('MAXIMUM',diamond(a,b),diamond(nb.add(b,.03),nb.add(a,.03)))
    exposed = nb.mul(lug,nb.smooth(nb.noise(3,6),.29,.64,.14,.92))
    return (nb.mixc(exposed,c,(.365,.328,.266)), nb.mixf(exposed,r,.28),
            nb.mixf(exposed,m,.83),nb.add(h,nb.mul(lug,1.46)))


def rail_paint(nb):
    # Tube has no edges for paint() to chip. Flake it in patches, with grime in the lows.
    c,r,m,h = paint(nb,(.62,.345,.05),rough=.46,chips=.85,rust=.9,gloss_wear=.6)
    flakes = nb.add(nb.noise(17,8,.74,seed=11.3),nb.mul(.2,nb.sub(nb.noise(95,4,.6,seed=4.8),.5)))
    chip = nb.smooth(flakes,.568,.592)
    core = nb.smooth(flakes,.622,.652)
    soil = nb.smooth(nb.noise(7,6,.66,seed=8.1),.44,.72)
    c = nb.mixc(nb.mul(soil,.62),c,(.115,.082,.043))
    c = nb.mixc(chip,c,(.118,.108,.09))
    c = nb.mixc(core,c,nb.mixc(nb.noise(60,4,.7),(.132,.05,.018),(.25,.112,.042)))
    r = nb.mixf(core,nb.mixf(chip,nb.mixf(soil,r,.68),.55),.83)
    return c,r,nb.mixf(chip,m,.12),nb.sub(h,nb.mul(chip,.21))


def finishes(props):
    specs = room_finishes(props)
    specs.update(Tread=surface(tread_finish),
                 Rail=surface(rail_paint),Saffron=surface(rail_paint),
                 Frame=surface(paint,base=(.09,.13,.126),chips=.82,hammer=.62,rust=.81,streak=.76),
                 Coal=surface(paint,base=(.049,.062,.06),chips=.73,rust=.72,hammer=.95))
    hall_specs(specs,{k for p in props for group in p.slots.values() for k in group})
    return specs


def hall_specs(specs,names):
    specs.update(Ochre=surface(paint,base=(.62,.324,.05),chips=.83,rough=.57,streak=.78,rust=.83),
                 Orange=surface(paint,base=(.795,.177,.026),chips=.94,rust=.89,gloss_wear=.58),
                 Porcelain=surface(enamel,base=(.862,.864,.797),chips=.49),
                 RimChip=surface(paint,base=(.037,.037,.033),under=(.89,.86,.751),chips=.68,rust=.44),
                 Mercury=surface(flat,c=(.723,.941,.878),rough=.22,emissive=1.14,tint=(.81,1,.938)),
                 Lead=surface(metal,base=(.27,.269,.246),rough=.533,tarnish=.8,pit=.54))
    if 'Load' in names:
        m = lettering(1536,306,[('SWL 10 TON',768,153,172)])
        for i in range(116,1536,82):
            m[:,i:i+4] = 0
        specs['Load'] = surface(crane_paint,im=to_bpy('SafeLoad',m,'Non-Color'))
    machine_specs(specs,names)


def machine_specs(specs,names):
    specs.update(Navy=surface(paint,base=(.053,.102,.168),hammer=.95,chips=.93,streak=.75,
                              rust=.87,dirt_z=.24,rough=.44,under=(.25,.259,.229)),
                 Sludge=surface(sludge),Stone=surface(concrete_base),Guard=surface(guard_finish),
                 Lining=surface(metal,base=(.065,.059,.051),rough=.61,pit=.84,rust=.49),
                 Dial=surface(enamel,base=(.778,.737,.597),chips=.11),
                 Crystal=surface(flat,c=(.571,.713,.638),rough=.26,clear=.83),
                 Suction=surface(paint,base=(.147,.217,.178),chips=.84,streak=.49,rust=.76),
                 Pressure=surface(paint,base=(.026,.072,.162),chips=.84,streak=.49,rust=.76))
    panel_specs(specs,names)


def panel_specs(specs,names):
    specs.update(Panel=surface(paint,base=(.278,.31,.306),rough=.428,chips=.77,streak=.55,
                               hand=(.931,1.062,.36),rust=.65),
                 StopLens=surface(lens,base=(.324,.016,.007),emissive=.001,tint=(1,.37,.29)),
                 RunLens=surface(lens,base=(.014,.213,.066),emissive=.001,tint=(.51,1,.63)),
                 AmberOff=surface(lens,base=(.37,.137,.019),emissive=.001,tint=(1,.667,.244)),
                 Card=surface(enamel,base=(.813,.743,.541),chips=.08))
    if 'Legend' in names:
        a = print_stock(768,160,(.143,.143,.126),[('START / STOP',384,80,69)],(.91,.84,.671),1965)
        specs['Legend'] = surface(imagesurf,im=to_bpy('Legend',a),rough=.39)
    if 'Diagram' in names:
        specs['Diagram'] = surface(imagesurf,im=to_bpy('Diagram',mimic_paint()),rough=.45)
    if 'Chart' in names:
        a = paper(768,768,1974,tone=(.94,.879,.711),yellow=.97)
        y,x = np.mgrid[-384:384,-384:384]
        spot = sm(fnoise(768,768,1.44,1962)+.55*np.hypot(x,y)/384,1.12,1.23)
        specs['Chart'] = surface(imagesurf,im=to_bpy('Chart',ink(a,spot,(.322,.28,.133),.74)))
    dressing_specs(specs,names)


def drum_finish(nb):
    c,r,m,h = paint(nb,(.087,.178,.272),rough=.61,chips=.96,hammer=.34,
                    rust=.97,streak=.73,dirt_z=.15,under=(.484,.268,.125))
    z = nb.xyz()[2]
    oxidised = nb.noise(19,6,.71,stretch=(1,1,.22))
    speckle = nb.noise(123,4,.72)
    creep = nb.add(nb.smooth(z,.218,.012),nb.smooth(z,.738,.859))
    pitted = nb.add(nb.add(oxidised,nb.mul(.41,speckle)),nb.mul(.13,creep))
    patch = nb.smooth(pitted,.875,.984)
    return (nb.mixc(patch,c,nb.mixc(speckle,(.122,.036,.009),(.417,.154,.053))),
            nb.mixf(patch,r,.81),nb.mixf(patch,m,.05),nb.sub(h,nb.mul(patch,.29)))


def dressing_specs(specs,names):
    specs['Drum'] = surface(drum_finish)
    for key,base,colour,labels in [
        ('Ears',(.056,.254,.522),(.978,.942,.816),
         [('EAR',500,143,113),('PROTECTION',500,300,95),('MUST BE WORN',500,523,82)]),
        ('Volt',(.97,.755,.14),(.036,.032,.024),
         [('DANGER',500,137,109),('HIGH',500,371,133),('VOLTAGE',500,552,133)]),
        ('Warning',(.803,.051,.029),(.977,.923,.777),
         [('DANGER',320,153,79),('DO NOT',320,467,78),('OPERATE',320,658,71)])]:
        if key not in names:
            continue
        w,h = (640,992) if key=='Warning' else (1000,700)
        a = print_stock(w,h,base,labels,colour,1982)
        y,x = np.mgrid[0:h,0:w]
        edge = np.minimum(np.minimum(x,w-x),np.minimum(y,h-y))
        inset = sm(abs(edge-27),6,4)
        divider = {'Ears':402,'Volt':234,'Warning':282}[key]
        a = ink(a,np.maximum(inset,(abs(y-divider)<6)*(edge>24)),colour)
        rust = sm(fnoise(h,w,1.17,1962)+.4*fnoise(h,w,.5,1974),.824,1.015)*sm(edge,65,0)
        a = ink(a,rust,(.318,.139,.057))
        specs[key] = surface(imagesurf,im=to_bpy(key,a),rough=.339,grime=.36)


def guard_finish(nb):
    c,r,m,h = paint(nb,(.67,.365,.061),rust=.88,chips=.84)
    x,y,z = nb.xyz()
    def hole(a):
        return nb.sub(nb.math('FRACT',nb.mul(a,34)),.5)
    a,b = hole(x),hole(nb.add(y,z))
    mask = nb.smooth(nb.add(nb.mul(a,a),nb.mul(b,b)),.084,.043)
    return nb.mixc(mask,c,(.021,.013,.008)),nb.mixf(mask,r,.86),m,nb.sub(h,nb.mul(mask,1.1))


room_review = review_kit


def moving(p,suffix,at,axis):
    """Model the moving mesh about zero. Reassemble at its bearing for review only."""
    if not hasattr(p,'pivots'):
        p.pivots = {}
    p.pivots[p.name+suffix] = metres(*at)
    p.part(suffix,'Independent origin at pivot %s, axis %s. Roblox position %s, axis %s.' % (
        at,axis,roblox_studs(metres(*at)),roblox_studs(metres(*axis))))


def review_kit(kit,props,groups):
    if NORENDER:
        return
    for p in props:
        pivots = getattr(p,'pivots',{})
        for o in groups[p.name]:
            if o.name in pivots:
                o.data.transform(Matrix.Translation(pivots[o.name]))
                o.data.update()
    if '--inspect' in ARGS or '--review-mounts' in ARGS:
        inspection(props,groups)
    else:
        room_review(kit,props,groups)


def inspect_view(buffers,az,el,detail=None):
    """Orthographic, backface-culled CPU inspection of the actual Atlas UVs.
    One z buffer per opaque/clear pass. Interpolate the exported loop normals,
    tangents and all four maps at pixel centres. No dependency on a display GPU.
    """
    n = 1024
    az,el = radians(az),radians(el)
    front = np.array((sin(az)*cos(el),-cos(az)*cos(el),sin(el)),np.float32)
    right = np.array((cos(az),sin(az),0),np.float32)
    camera = np.array([right,np.cross(right,front),front]).T
    bounds = np.concatenate([b[0].reshape(-1,3) for b in buffers])@camera
    centre = (bounds.min(0)+bounds.max(0))*.5
    width = np.ptp(bounds[:,:2],axis=0).max()*1.16
    if detail:
        centre = np.array(detail[0])@camera
        width = detail[1]
    image = np.full((n*n,3),(.139,.156,.17),np.float32)
    depth = np.full(n*n,-np.inf,np.float32)

    def unit(v):
        return v/np.sqrt(np.sum(v*v,axis=-1,keepdims=True)+1e-12)

    for coords,frame,tex,opacity in buffers:
        pos = ((coords@camera-centre)*n/width+(n/2,n/2,0)).astype(np.float32)
        face = np.full(n*n,-1,np.int32)
        weights = np.empty((n*n,3),np.float32)
        lo = np.maximum(np.floor(pos.min(1)[:,:2]).astype(int),0)
        hi = np.minimum(np.ceil(pos.max(1)[:,:2]).astype(int),n)
        a,b,c = pos[:,0],pos[:,1]-pos[:,0],pos[:,2]-pos[:,0]
        det = b[:,0]*c[:,1]-c[:,0]*b[:,1]
        for i in np.flatnonzero((det < -1e-6)&(hi>lo).all(1)):
            x0,y0 = lo[i]
            x1,y1 = hi[i]
            xx = (np.arange(x0,x1,dtype=np.float32)+.5-a[i,0])[None,:]
            # Bound transient memory for macro shots with large off-camera faces.
            for top in range(y0,y1,192):
                yy = (np.arange(top,min(top+192,y1),dtype=np.float32)+.5-a[i,1])[:,None]
                u = (xx*c[i,1]-yy*c[i,0])/det[i]
                v = (yy*b[i,0]-xx*b[i,1])/det[i]
                j,k = np.nonzero((u>=-1e-6)&(v>=-1e-6)&(u+v<=1.000001))
                if not j.size:
                    continue
                pix = (j+top)*n+k+x0
                u,v = u[j,k],v[j,k]
                z = a[i,2]+b[i,2]*u+c[i,2]*v
                good = z>depth[pix]
                ix = pix[good]
                face[ix] = i
                depth[ix] = z[good]
                weights[ix] = np.stack((1-u-v,u,v),1)[good]
        lit = np.flatnonzero(face>=0)
        for start in range(0,len(lit),65536):
            pix = lit[start:start+65536]
            q = np.einsum('ij,ijk->ik',weights[pix],frame[face[pix]])
            xy = np.clip(q[:,:2]*tex.shape[0]-.5,0,tex.shape[0]-1.001)
            ij = xy.astype(np.int32)
            u,v = (xy-ij).astype(np.float32).T[:,:,None]
            i,j = ij.T
            samples = ((tex[j,i]*(1-u)+tex[j,i+1]*u)*(1-v)+
                       (tex[j+1,i]*(1-u)+tex[j+1,i+1]*u)*v)/255
            tangent = samples[:,3:6]*2-1
            normal = unit(q[:,2:5]*tangent[:,2:3]+q[:,5:8]*tangent[:,:1]+q[:,8:11]*tangent[:,1:2])
            rough,metal = samples[:,6:7],samples[:,7:8]
            base = samples[:,:3]**2.2
            lighting = base*np.array([.174,.191,.219],np.float32)
            for vec,rgb in [((-.78,-.92,1.17),(1.46,1.088,.766)),((1.12,-.55,.42),(.344,.468,.65))]:
                light = unit(np.array(vec,np.float32))
                if el < -1:
                    light[2] *= -1
                if front[1]>0:
                    light[1] *= -1
                diffuse = np.maximum((normal*light).sum(1,keepdims=True),0)
                gloss = np.maximum((normal*unit(light+front)).sum(1,keepdims=True),0)**(5+78*(1-rough)**2)
                spec = (.037+base*metal)*gloss*(1.3-rough)
                lighting += (base*(1-.44*metal)+spec)*diffuse*np.array(rgb,np.float32)
            colour = np.clip(lighting/(.89+.32*lighting),0,1)**(1/2.2)
            image[pix] = image[pix]*(1-opacity)+colour*opacity
    return image.reshape((n,n,3))


def inspection(props,groups):
    doc = read_manifest()
    mounted = []
    pump_seats = {'PumpPlinth':(0,0,0),'SplitCasePump':(0,0,1.5),
                  'PumpBase':(0,0,1.5),'PumpMotor':(0,0,1.5),
                  'PumpVentCock':(-4.52,-.96,5.94),'PumpGauge':(-3.03,-1.41,5.63)}
    entries = {m['name']:m for m in doc['meshes']}
    for p in props:
        maps = doc['texture_sets'][p.name]['maps']
        signals = []
        for channel,count in [('Color',3),('Normal',3),('Rough',1),('Metal',1)]:
            data = from_file(os.path.join(OUT,maps[channel]))
            signals.append(np.rint(np.flipud(data[:,:,:count])*255).astype(np.uint8))
        tex = np.concatenate(signals,2)
        buffers = []
        for o in groups[p.name]:
            me = o.data
            me.calc_tangents(uvmap='Atlas')
            uv = me.uv_layers['Atlas'].data
            frame = np.array([(*uv[l.index].uv,*l.normal,*l.tangent,*l.bitangent) for l in me.loops],np.float32)
            xyz = np.array([v.co[:] for v in me.vertices],np.float32)
            coords = xyz[[tuple(t.vertices) for t in me.loop_triangles]]
            frame = frame[[tuple(t.loops) for t in me.loop_triangles]]
            alpha = 1-entries[o.name].get('roblox',{}).get('Transparency',0)
            buffers.append((coords,frame,tex,alpha))
        if '--review-mounts' in ARGS:
            for coords,frame,tex,opacity in buffers:
                mounted.append((coords+np.array(metres(*pump_seats[p.name]),np.float32),frame,tex,opacity))
            continue
        buffers.sort(key=lambda row:-row[3])
        views = list(zip(('front','left','right'),getattr(p,'views',[(0,5),(-44,17),(55,-8)])))
        views.append(('detail',p.detail[2:]))
        if p.kind=='ceiling':
            views.append(('below',(0,-76)))
        for label,(az,el) in views:
            path = os.path.join(PREV,p.name+'_'+label+'.png')
            rgb = inspect_view(buffers,az,el,p.detail if label=='detail' else None)
            assert np.isfinite(rgb).all() and np.ptp(rgb)>.05,(p.name,label)
            to_bpy('Inspect',rgb,save=path)
            log('review',p.name,label)
    if mounted:
        mounted.sort(key=lambda row:-row[3])
        for label,az,el,close in [('front',0,4,None),('left',-32,21,None),('right',127,14,None),
                                  ('detail',-29,21,(metres(-3.75,-.673,6.065),1.783))]:
            rgb = inspect_view(mounted,az,el,close)
            to_bpy('Assembly',rgb,save=os.path.join(PREV,'MountedPump_'+label+'.png'))
    else:
        contact_sheet(doc)


def contact_sheet(doc):
    names = list(doc['density'])
    below = list(dict.fromkeys(m['prop'] for m in doc['meshes'] if m.get('below_view')))
    side = 256
    cell = side+6
    sheet = np.full(((len(names)+(len(below)+3)//4)*cell+6,4*cell+6,3),.074,np.float32)
    for i,key in enumerate(names):
        for j,view in enumerate(('front','left','right','detail','below')):
            if j==4 and key not in below:
                continue
            row,col = (i,j) if j<4 else (len(names)+below.index(key)//4,below.index(key)%4)
            y,x = row*cell+6,col*cell+6
            data = from_file(os.path.join(PREV,key+'_'+view+'.png'))[:,:,:3]
            sheet[y:y+side,x:x+side] = data.reshape(side,4,side,4,3).mean((1,3))
    to_bpy('HallContact',sheet,save=os.path.join(OUT,KIT+'_previews.png'))


def rivet(p,at,r=.055,axis='Y',key='Iron',sign=-1,n=8):
    turn(p,key,[(r,-.06*r),(r,.32*r),(.69*r,.65*r),(0,.74*r)],at,axis,n,
         rot=(0,0,0) if sign>0 else ((0,pi,0) if axis=='X' else (pi,0,0)))


def rolled_x(p,key,profile,x0,x1,y=0,z=0,bev=.008):
    points = chamfer(profile,bev) if bev else profile
    return p.sweep(key,[metres(x,y,z) for x in (x0,x1)],
                   prof=prof_yz_alongX([metres(*q) for q in points]))


def pan(p,w,d,y,z):
    faces = block(p,'Frame',(w,d,.084),(0,y,z-.042),.016,seg=1)
    p._finish_faces([f for f in faces if f.normal.z>.999],'Tread')


def stanchion(p,x,y,z,mid,top,n=10):
    turn(p,'Frame',[(.147,0),(.147,.056),(.121,.073),(.105,.117),(.102,.3),
                    (.116,.32),(.116,.354),(.077,.393)],(x,y,z),n=n)
    turn(p,'Rail',[(.078,z+.36),(.062,z+.48),(.054,mid-.12),(.091,mid-.073),
                   (.092,mid+.07),(.058,mid+.115),(.053,top-.131),(.094,top-.071),
                   (.094,top+.061),(.07,top+.093),(0,top+.102)],(x,y,0),n=n)


def deck(name):
    corner = name=='GalleryCorner'
    half = 2 if corner else 4
    p = part(name,'Back edge centre at walking level. Deck extends to Y=-4. '
             'Stringer bearing planes at Z=-0.48, Y=-3.78 and -0.22. '
             'Roblox floor at local Y=0. Match rails at 3.25 above deck.',
             'free',2048,'large')
    # Separate folded plates, with a hairline seam at the cross bearer.
    pan(p,2*half,4,-2,0)
    channel = [(-.17,0),(.17,0),(.17,-.045),(-.093,-.058),(-.11,-.08),
               (-.11,-.316),(-.093,-.338),(.17,-.351),(.17,-.396),(-.17,-.396)]
    for side in (-1,1):
        rolled_x(p,'Frame',[(-side*y,z) for y,z in channel],-half,half,-2+side*1.78,-.084)
    for x in range(-half,half,2):
        block(p,'Coal',(.14,3.24,.308),(x+.09,-2,-.238),.015,seg=1)
        for y in (-3.76,-.24):
            rivet(p,(x+.24,y,0),.049,'Z','Iron',1)
        for z in (-.19,-.36):
            rivet(p,(x+.09,-3.95,z))
    block(p,'Frame',(.14,3.24,.308),(half-.09,-2,-.238),.015,seg=1)
    if name!='GalleryDeckBare':
        block(p,'Saffron',(2*half,.065,.35),(0,-3.96,.175),.012,seg=1)
        for x in range(-half+1,half,2):
            stanchion(p,x,-3.79,0,1.68,3.25)
        if corner:
            block(p,'Saffron',(.065,3.928,.35),(1.96,-1.964,.175),.012,seg=1)
            for y in (-3,-1):
                stanchion(p,1.79,y,0,1.68,3.25)
        for z,r in [(1.68,.053),(3.25,.069)]:
            pts = [(-half,-3.79,z)]
            if corner:
                pts += [(1.51+.28*sin(i*pi/10),-3.51-.28*cos(i*pi/10),z) for i in range(6)]
                pts += [(1.79,0,z)]
            else:
                pts.append((half,-3.79,z))
            wire(p,'Rail',pts,r,12)
    p.views = [(0,21),(-37,38),(57,-22)]
    return detail(p,(-half+1,-3.34,.18),2.02,38,34)


def hall_column():
    p = part('GalleryColumn','Floor centre. Capital top Z=12. Centre beneath the outer stringer. '
             'For a deck top at 12, shorten the shaft by 0.48 or scale height to 0.96.',
             'floor',2048,'large')
    block(p,'Frame',(1.47,.99,.148),(0,0,.074),.04)
    for x in (-.59,.59):
        for y in (-.354,.354):
            pin(p,'Iron',.095,.112,(x,y,.204),n=6,b=0)
    turn(p,'Cast',[(.476,.147),(.474,.244),(.438,.302),(.398,.331),(.376,.415),
                   (.362,1.144),(.391,1.185),(.396,1.245),(.324,1.321),(.29,1.377)],n=32)
    rings = []
    for z,r,cut in [(1.32,.294,0),(1.49,.306,.033),(10.29,.266,.031),(10.47,.266,0)]:
        rings.append([metres((r-cut*(1-cos(12*a))*.5)*cos(a),
                             (r-cut*(1-cos(12*a))*.5)*sin(a),z) for a in (TAU*i/72 for i in range(72))])
    loft(p,'Cast',rings)
    turn(p,'Frame',[(.262,10.39),(.307,10.44),(.308,10.53),(.277,10.57),(.281,11.43),
                    (.37,11.612),(.442,11.67),(.442,11.81),(.387,11.86)],n=32)
    for s in (-1,1):
        arc = [(.245,10.534),(.354,10.611),(.414,10.91),(.525,11.145),(.747,11.372),
               (1.03,11.524),(1.37,11.625),(1.449,11.825),(.24,11.825)]
        plate_y(p,'Cast',[metres(s*x,z) for x,z in chamfer(arc,.024)],-.042,.042)
        wire(p,'Frame',[(s*x,0,z) for x,z in arc[:-1]],.073,10)
        rivet(p,(s*.63,-.042,11.565),.093)
    block(p,'Frame',(3.11,1,.18),(0,0,11.91),.044)
    return detail(p,(0,0,11.073),3.61,-32,-13)


def flight():
    p = part('StairFlight','Bottom front edge centre, climbing +Y. Last tread ends at (0,9,6), '
             'Roblox (0,6,9). Twelve rises of 0.5, going 0.75. Top flush to landing.',
             'free',2048,'large')
    for i in range(12):
        y,z = i*.75,(i+1)*.5
        pan(p,2.716,.711,y+.3945,z)
        rolled_x(p,'Saffron',[(0,-.116),(.035,-.116),(.039,-.041),(.039,0),(.01,0),(0,-.012)],
                 -1.346,1.346,y,z,0)
    for s in (-1,1):
        # Plumb-cut channel web with independent upper and lower flanges.
        for a,b,h in [(1.446,1.493,.484),(1.345,1.5,.056)]:
            shape = [(0,.49-h),(9,6.49-h),(9,6.49),(0,.49)]
            rolled_x(p,'Frame',shape,*sorted((s*a,s*b)))
        rolled_x(p,'Frame',[(0,.006),(9,6.006),(9,6.062),(0,.062)],*sorted((s*1.345,s*1.5)))
        for i in range(12):
            pin(p,'Zinc',.052,.032,(s*1.484,i*.75+.194,.5*i+.366),'X',6,0)
        x = 1.302*s
        for i in (0,5,11):
            z,y = .5+i*.5,.27+i*.75
            stanchion(p,x,y,z,1.83+y*2/3,3.35+y*2/3,9)
        for h,r in [(1.83,.051),(3.35,.074)]:
            wire(p,'Rail',[(x,y,h+2*y/3) for y in (.091,8.91)],r,12)
    p.views = [(0,12),(-63,19),(72,-15)]
    return detail(p,(0,.86,.63),4.07,-39,24)


PROPS.update(GalleryDeck=lambda:deck('GalleryDeck'),GalleryDeckBare=lambda:deck('GalleryDeckBare'),
             GalleryCorner=lambda:deck('GalleryCorner'),GalleryColumn=hall_column,StairFlight=flight)




def lettering(w,h,items):
    """Rasterise evaluated Arial outlines directly, including counters and stencil gaps.
    Avoid starting an additional Workbench renderer during CPU bakes.
    """
    font = bpy.data.fonts.load(FONTB,check_existing=True)
    a = np.zeros((h,w),np.float32)
    for words,x,y,cap in items:
        cu = bpy.data.curves.new('Print','FONT')
        cu.body,cu.font,cu.resolution_u = words,font,8
        ob = bpy.data.objects.new('Print',cu)
        SCN.collection.objects.link(ob)
        obj = ob.evaluated_get(bpy.context.evaluated_depsgraph_get())
        me = obj.to_mesh()
        xy = np.array([(v.co.x,-v.co.y) for v in me.vertices])
        size = np.ptp(xy,axis=0)
        xy -= (xy.min(0)+xy.max(0))*.5
        xy *= min(cap/size[1],(min(x,w-x)*1.92)/size[0])
        xy += (x,y)
        for t in me.loop_triangles:
            tri = xy[list(t.vertices)]
            l,b = np.maximum(np.floor(tri.min(0)).astype(int),0)
            r,e = np.minimum(np.ceil(tri.max(0)).astype(int),(w,h))
            if l>=r or b>=e:
                continue
            yy,xx = np.ogrid[b:e,l:r]
            mask = np.ones((e-b,r-l),bool)
            for (x0,y0),(x1,y1) in zip(tri,np.roll(tri,-1,axis=0)):
                mask &= (xx+.5-x0)*(y1-y0)-(yy+.5-y0)*(x1-x0)>=-1e-6
            a[b:e,l:r][mask] = 1
        obj.to_mesh_clear()
        bpy.data.objects.remove(ob,do_unlink=True)
        bpy.data.curves.remove(cu)
    assert a.max()>0,items
    return a

def crane_paint(nb,im):
    c,r,m,h = paint(nb,(.62,.324,.05),chips=.83,rough=.57,streak=.78,rust=.83)
    faded = nb.smooth(nb.noise(23,6,.74),.285,.478,.03,1)
    mask = nb.mul(nb.img(im),faded)
    return nb.mixc(mask,c,(.024,.019,.012)),nb.mixf(mask,r,.62),m,nb.add(h,nb.mul(.16,mask))


def reflector():
    p = part('RLMDome','Ceiling centre. Six studs of conduit below the box. '
             'Mercury bulb centre (0,0,-7.61), Roblox (0,-7.61,0).','ceiling',1024)
    turn(p,'Coal',[(0,-.32),(.275,-.32),(.33,-.277),(.33,-.09),
                   (.384,-.077),(.384,0),(0,0)],n=24)
    pin(p,'Zinc',.065,6,(0,0,-3.32),n=16,b=0)
    for z in (-.32,-6.255):
        pin(p,'Iron',.12,.165,(0,0,z),n=8,b=.012)
    turn(p,'Frame',[(.182,-6.98),(.303,-6.89),(.311,-6.821),(.265,-6.791),
                    (.254,-6.438),(.228,-6.376),(.103,-6.307)],n=24)
    for z in (-6.48,-6.63):
        turn(p,'Coal',[(.254,z-.035),(.297,z-.021),(.297,z+.016),(.254,z+.037)],n=24)
    # Continuous inner enamel, rolled black steel lip and convex outer shell.
    prof = [(.19,-7.004),(.339,-7.024),(.594,-7.14),(.784,-7.328),(.965,-7.58),
            (1.132,-7.756),(1.176,-7.765),(1.2,-7.744),(1.196,-7.708),(1.15,-7.699),
            (.995,-7.551),(.818,-7.294),(.633,-7.096),(.428,-6.998),(.243,-6.943)]
    fs = turn(p,'Porcelain',prof,n=40)
    p._finish_faces(fs[5*40:9*40],'RimChip')
    turn(p,'Iron',[(.119,-7.289),(.204,-7.25),(.228,-7.146),(.218,-6.939)],n=24)
    p.part('_Lamp','Ceiling datum. Lamp centre 7.61 below the ceiling. Pale mercury white.')
    turn(p,'Mercury',[(0,-7.97),(.12,-7.947),(.222,-7.881),(.287,-7.759),(.294,-7.63),
                      (.246,-7.495),(.169,-7.364),(.142,-7.24),(0,-7.24)],n=32)
    return detail(p.main(),(0,0,-7.462),2.876,17,-32)


def runway():
    p = part('CraneRunway','Wall plane at mid-length and beam top. Travel along X, bearing line '
             'Y=-1.0. Corbels project 1.2. Wheel tread at Z=0.','wall',2048,'large')
    section = [(-.19,0),(.19,0),(.19,-.076),(.043,-.103),(.043,-.882),(.19,-.902),
               (.19,-.998),(-.19,-.998),(-.19,-.902),(-.043,-.882),(-.043,-.103),(-.19,-.076)]
    rolled_x(p,'Frame',section,-10,10,-1,-.024)
    block(p,'Steel',(20,.153,.035),(0,-1,-.0175),.008,seg=1)
    for x in (-5,5):
        block(p,'Cast',(.939,.124,2.312),(x,-.062,-1.913),.044)
        block(p,'Cast',(.984,1.132,.142),(x,-.634,-1.069),.034)
        for s in (-1,1):
            rolled_x(p,'Frame',[(-1.124,-1.14),(-.122,-1.14),(-.122,-2.845),(-.229,-2.74),
                     (-.327,-2.282),(-.514,-1.899),(-.997,-1.385)],x+s*.221-.055,x+s*.221+.055)
            for z in (-.872,-2.848):
                rivet(p,(x+s*.34,-.124,z),.077)
        block(p,'Cast',(.532,.063,.768),(x,-1.0745,-.495),.015,seg=1)
        for dx in (-.135,.135):
            for z in (-.266,-.72):
                rivet(p,(x+dx,-1.106,z),.062)
    for x in range(-10,10):
        for z in (-.182,-.801):
            rivet(p,(x+.5,-1.043,z),.045,n=6)
    return detail(p,(5,-.79,-1.37),3.821,-43,-16)


def girder():
    p = part('CraneGirder','Centre of bridge underside, long axis X. Runways parallel to Y at X=+/-20, '
             'wheel contact Z=0. Set hook datum at underside.','free',2048,'large')
    # Splices under the web stiffeners let the side and flange UV strips pack at full scale.
    for a,b in [(-19.62,-4.96),(-4.96,4.96),(4.96,19.62)]:
        x = (a+b)/2
        fs = block(p,'Ochre',(b-a,1.34,1.973),(x,0,1.1115),.038,seg=1)
        block(p,'Coal',(b-a,1.578,.125),(x,0,.0625),.021,seg=1)
        block(p,'Ochre',(b-a,1.56,.126),(x,0,2.161),.021,seg=1)
        if not x:
            for side in (-1,1):
                p._finish_faces([f for f in fs if f.normal.y*side>.999],'Load',
                                lambda q:(.5-side*q.x/(9.2*STUD),.5+(q.z/STUD-1.11)/1.83))
    for s in (-1,1):
        # Box end truck. Flanged iron tyres straddle a 0.38 wide runway.
        for dx in (-.376,.376):
            plate_y0 = [(-1.988,.19),(-2.071,.43),(-2.014,.865),(-.75,1.32),
                        (.75,1.32),(2.014,.865),(2.071,.43),(1.988,.19)]
            rolled_x(p,'Frame',plate_y0,s*20+dx-.101,s*20+dx+.101,bev=.048)
        for y in (-1.34,1.34):
            at = (20*s,y,.441)
            turn(p,'Iron',[(0,-.25),(.494,-.25),(.494,-.205),(.441,-.199),(.441,.199),
                           (.494,.205),(.494,.25),(0,.25)],at,'X',20)
            turn(p,'Steel',[(0,-.545),(.158,-.545),(.175,-.51),(.175,.51),(.158,.545),(0,.545)],at,'X',12)
        for x in (4.96,9.82,14.68,19.05):
            for y in (-.698,.698):
                block(p,'Ochre',(.129,.152,2),(s*x,y,1.117),.023,seg=1)
                for z in (.327,1.875):
                    rivet(p,(s*x,math.copysign(.774,y),z),.056,sign=1 if y>0 else -1,n=6)
    p.views = [(0,8),(-37,-14),(163,14)]
    return detail(p,(0,-.669,1.112),10.47,8,-9)


def hook():
    p = part('CraneHook','At girder underside. Orange chain falls ten studs to the upper eye of the block.',
             'ceiling',1024,'large')
    # Interlocking oval links. Adjacent crowns have two wire diameters of return.
    step = 9.59/22
    for i in range(23):
        ring = []
        for s in (1,-1):
            for j in range(5):
                a = j*pi/4
                d = s*.128*cos(a)
                ring.append((d if i%2 else 0,0 if i%2 else d,-.3-i*step+s*(.129+.128*sin(a))))
        wire(p,'Orange',ring,.043,6,closed=True)
    block(p,'Iron',(.514,.528,.142),(0,0,-.071),.033,seg=1)
    for y in (-.335,.335):
        profile = [(-.24,-9.978),(.24,-9.978),(.568,-10.422),(.573,-10.977),
                   (.242,-11.38),(-.242,-11.38),(-.573,-10.977),(-.568,-10.422)]
        plate_y(p,'Orange',[metres(*v) for v in chamfer(profile,.06)],(y-.061)*STUD,(y+.061)*STUD)
        for z in (-10.184,-10.705,-11.176):
            rivet(p,(0,math.copysign(.396,y),z),.123,sign=1 if y>0 else -1,n=6)
    for z in (-10.174,-11.21):
        pin(p,'Iron',.126,.572,(0,0,z),'Y',12,0)
    for y in (-.121,.121):
        turn(p,'Iron',[(0,-.118),(.475,-.118),(.475,-.071),(.383,0),(.475,.071),(.475,.118),(0,.118)],
             (0,y,-10.705),'Y',14)
    turn(p,'Steel',[(.137,-11.634),(.247,-11.551),(.247,-11.394),(.162,-11.298)],n=14)
    # Forged hook narrows toward the return tip.
    path = [(0,-11.45,.14),(0,-11.68,.142),(-.139,-11.813,.171),(-.297,-11.99,.183),
            (-.329,-12.173,.19),(-.264,-12.347,.18),(-.089,-12.441,.159),
            (.106,-12.442,.137),(.273,-12.366,.108),(.399,-12.193,.075),(.447,-11.963,.026)]
    # Round the forged throat and close the tip without increasing the link budget.
    smooth = []
    for i,(a,b) in enumerate(zip(path,path[1:])):
        start,end = path[max(0,i-1)],path[min(i+2,len(path)-1)]
        smooth.extend([a,tuple((9*(v+w)-u-t)/16 for u,v,w,t in zip(start,a,b,end))])
    path = smooth+[path[-1]]
    rings = []
    for i,(x,z,r) in enumerate(path):
        a,b = path[max(0,i-1)],path[min(i+1,len(path)-1)]
        t = math.atan2(b[1]-a[1],b[0]-a[0])
        rings.append([metres(x+r*sin(t)*cos(u),.76*r*sin(u),z-r*cos(t)*cos(u))
                      for u in [TAU*j/10 for j in range(10)]])
    faces = loft(p,'Iron',rings)
    p._finish_faces([p.bm().faces.new([f.verts[3] for f in faces[-10:]])],'Iron')
    wire(p,'Zinc',[(.073,0,-11.682),(.422,0,-12.074)],.034,8)
    p.views = [(0,6),(-42,16),(61,-8)]
    return detail(p,(0,0,-11.246),3.302,32,7)


def tray():
    p = part('CableTray','Ceiling centre. Run along X. Rung tops at Z=-3. '
             'Repeat every 10. Overall tray width 1.5.','ceiling',1024,'large')
    for s in (-1,1):
        section = [(s*y,z) for y,z in [(.633,-2.681),(.75,-2.681),(.75,-3.121),
                  (.622,-3.121),(.622,-3.064),(.706,-3.064),(.706,-2.731),(.633,-2.731)]]
        rolled_x(p,'Zinc',section,-5,5)
    for i in range(10):
        block(p,'Zinc',(.107,1.417,.068),(i-4.5,0,-3.034),.014,seg=1)
    for i in range(6):
        y = (i-2.5)*.208
        r = (.087,.099,.079,.092,.095,.074)[i]
        wire(p,'Lead' if i%3 else 'Coal',[(x,y,-3+r-(.009*(1-cos(TAU*(x-.5))) if abs(x)<4.5 else 0))
             for x in [j*.5 for j in range(-10,11)]],r,8)
    for x in (-3.5,3.5):
        block(p,'Zinc',(.171,1.724,.093),(x,0,-3.1675),.019,seg=1)
        for s in (-1,1):
            pin(p,'Steel',.029,3.241,(x,s*.795,-1.6205),n=10,b=0)
            pin(p,'Iron',.076,.073,(x,s*.795,-3.25),n=6,b=0)
            pin(p,'Zinc',.128,.077,(x,s*.795,-.0385),n=12,b=.009)
    return detail(p,(-3.5,0,-2.701),2.71,32,34)


PROPS.update(RLMDome=reflector,CraneRunway=runway,CraneGirder=girder,CraneHook=hook,CableTray=tray)



# ----------------------------------------------------------- Pump train
def front_turn(p,key,profile,at,n=32):
    return turn(p,key,profile,at,'Z',n,rot=(pi/2,0,0))


def faceplate(p,key,w,h,x,y,z,depth=.037):
    block(p,key,(w,depth,h),(x,y,z),.012)
    for s in (-1,1):
        for v in (-1,1):
            rivet(p,(x+s*(w/2-.053),y-depth/2,z+v*(h/2-.051)),.022,key='Steel')


def sludge(nb):
    pool = nb.noise(5,7,.69,stretch=(1,1.8,1))
    skin = nb.noise(66,5,.71)
    scum = nb.smooth(nb.add(pool,nb.mul(skin,.21)),.551,.713)
    c = nb.mixc(scum,(.041,.017,.006),(.294,.087,.018))
    return nb.scalec(c,nb.add(.26,skin)),nb.mixf(scum,.154,.724),.014,nb.mul(skin,scum)


def concrete_base(nb):
    x,y,z = nb.xyz()
    grain = nb.noise(110,5,.65)
    field = nb.noise(4,7,.7)
    grit = nb.smooth(grain,.63,.77)
    c = nb.mixc(field,(.129,.111,.083),(.416,.399,.334))
    c = nb.mixc(grit,c,(.109,.093,.066))
    line = nb.smooth(nb.math('ABSOLUTE',nb.sub(z,.359)),.023,.019)
    line = nb.mul(line,nb.smooth(nb.add(field,nb.mul(grain,.41)),.535,.716))
    c = nb.mixc(line,c,(.412,.046,.019))
    leak = nb.noise(6,6,.67,stretch=(1,.42,.16))
    stain = nb.smooth(nb.add(nb.mul(leak,.74),nb.mul(field,.26)),.521,.645)
    c = nb.mixc(stain,c,(.042,.025,.013))
    return c,nb.mixf(stain,.74,.283),0,nb.sub(nb.mul(grain,1.21),nb.mul(grit,1.46))


def rimmed_base(p,w,d,top,wall,frame=False):
    bev = min(.083,top*.27)
    if frame:
        # Four beams. A solid plate spends a quarter of the atlas on the part under the sludge.
        for s in (-1,1):
            block(p,'Coal',(w,.5,top),(0,s*(d-.5)*.5,top*.5),bev)
            block(p,'Coal',(.5,d-1,top),(s*(w-.5)*.5,0,top*.5),bev)
    else:
        block(p,'Coal',(w,d,top),(0,0,top*.5),bev)
    block(p,'Sludge',(w-.196,d-.196,.021),(0,0,top+.01),.009,seg=1)
    for s in (-1,1):
        block(p,'Rust',(w,.11,wall),(0,s*(d-.11)*.5,top+wall/2),.029)
        block(p,'Rust',(.11,d-.22,wall),(s*(w-.11)*.5,0,top+wall/2),.022)


def flange(p,at,axis,key,sign=1,n=32,bolts=8):
    """Finished end plane at at. Keep bolt heads inboard of the mating face."""
    direction = Vector({'X':(1,0,0),'Y':(0,1,0),'Z':(0,0,1)}[axis])*sign
    rot = (0,0,0) if sign==1 else ((0,pi,0) if axis=='X' else (pi,0,0))
    turn(p,key,[(1.089,-.39),(1.174,-.273),(1.407,-.252),(1.452,-.209),(1.452,-.059),
                (1.413,-.025),(1.188,-.025),(1.155,0),(1,0),(1,-.39)],at,axis,n,rot=rot)
    for i in range(bolts):
        a = TAU*(i+.5)/bolts
        u,v = 1.294*cos(a),1.294*sin(a)
        offset = dict(X=(0,u,v),Y=(u,0,v),Z=(u,v,0))[axis]
        center = Vector(at)+Vector(offset)-.25*direction
        turn(p,'Iron',[(.092,-.106),(.107,-.087),(.107,.002)],center,axis,6,rot=rot)
        pin(p,'Steel',.091,.014,center-.105*direction,axis,6,0)


def bearing(p,x):
    block(p,'Navy', (1.258,1.706,.237),(x,0,.493),.054)
    # Cast pedestal flares into the hold-down pads.
    outline = [(-.692,.585),(.692,.585),(.44,1.355),(.398,2.461),(-.398,2.461),(-.44,1.355)]
    rolled_x(p,'Navy',outline,x-.378,x+.378,bev=.052)
    for side in (-1,1):
        rolled_x(p,'Navy',[(side*.637,.603),(side*.39,2.263),(side*.368,.603)],x-.067,x+.067)
        for dx in (-.458,.458):
            pin(p,'Iron',.083,.109,(x+dx,side*.688,.661),n=6,b=.009)
    turn(p,'Navy',[(.307,-.57),(.466,-.57),(.511,-.521),(.511,-.396),(.58,-.332),
                   (.58,.332),(.511,.396),(.511,.521),(.466,.57),(.307,.57)],(x,0,2.7),'X')
    block(p,'Navy',(.758,1.384,.143),(x,0,2.7),.043)
    for s in (-1,1):
        for dx in (-.241,.241):
            pin(p,'Iron',.074,.098,(x+dx,s*.609,2.821),n=6,b=.009)
        turn(p,'Brass',[(.199,-.093),(.339,-.093),(.36,-.057),(.36,.057),(.339,.093),(.199,.093)],
             (x+s*.586,0,2.7),'X',20)
    # Screw-feed grease cup with thumb cap.
    turn(p,'Brass',[(.071,3.246),(.074,3.448),(.145,3.525),(.158,3.713),(.139,3.777),(0,3.777)],
         (x,0,0),n=18)
    pin(p,'Iron',.177,.067,(x,0,3.745),n=16,b=.011)
    pin(p,'Brass',.043,.104,(x,0,3.791),n=12,b=0)


def pump_set():
    p = part('SplitCasePump','Casing on the bedplate floor centre. Seat at Z=1.5 on PumpPlinth with '
             'PumpBase and PumpMotor at the same datum. '
             'Suction (-3.75,2.5,2.7) +Y, discharge (-3.75,0.6,5.68) +Z. '
             'Roblox (3.75,2.7,2.5) +Z and (3.75,5.68,0.6) +Y. '
             'Vent seat (-4.52,-0.96,4.44), gauge seat (-3.03,-1.41,4.13). '
             'Blank 1.55 by 0.5 front plate at (-3.75,-1.942,3.244), normal -Y.',
             'free',2048,'machine')
    pin(p,'Steel',.216,9.051,(-2.697,0,2.7),'X',28,.019)
    core = (-3.75,0,2.7)
    # Barrel halves swell into the spiral collector, with a narrower waterway at the glands.
    prof = [(.253,-1.692),(.638,-1.692),(.73,-1.645),(.739,-1.488),(.876,-1.361),
            (1.193,-1.228),(1.452,-1.079),(1.73,-.842),(1.901,-.519),(1.96,-.232)]
    turn(p,'Navy',prof+[(r,-x) for r,x in reversed(prof)],core,'X',48)
    for s in (-1,1):
        # Packing gland and four exposed tie bolts.
        turn(p,'Iron',[(.229,-.237),(.451,-.237),(.527,-.176),(.527,.176),(.451,.237),(.229,.237)],
             (-3.75+s*1.816,0,2.7),'X',24)
        for j in range(4):
            a = (j+.5)*pi/2
            pos = (-3.75+s*1.877,.415*cos(a),2.7+.415*sin(a))
            pin(p,'Steel',.071,.498,pos,'X',10,0)
            pin(p,'Iron',.111,.091,(pos[0]+.205*s,pos[1],pos[2]),'X',6,.01)
        # Profiled sole shoes.
        block(p,'Navy',(.41,2.228,.18),(-3.75+s*.674,0,.467),.038)
        rolled_x(p,'Navy',[(-1.038,.551),(1.038,.551),(.686,1.411),(-.686,1.411)],
                 -3.75+s*.674-.15,-3.75+s*.674+.15,bev=.071)
    for z in (2.605,2.795):
        block(p,'Navy',(3.124,4.232,.19),(-3.75,-.12,z),.079,seg=3)
    block(p,'Rubber',(3.122,4.232,.026),(-3.75,-.12,2.7),.009,seg=1)
    for x,y in [(s*1.369,y) for s in (-1,1) for y in (-1.944,-1.297,-.65,0,.65,1.28,1.816)]+[
            (x,-2.074) for x in (-.847,-.282,.282,.847)]:
        at = (x-3.75,y,2.7)
        pin(p,'Iron',.109,.632,at,n=6,b=.013)
        pin(p,'Steel',.066,.712,at,n=10,b=0)
        turn(p,'Rust',[(.146,.183),(.146,.212),(.127,.226),(.094,.226)],at,n=12)
    pin(p,'Navy',1.1,1.172,(-3.75,1.875,2.7),'Y',36,0,caps=False)
    flange(p,(-3.75,2.5,2.7),'Y','Navy')
    # Return the bore into the casting, leaving a dark throat behind each stub.
    turn(p,'Dark',[(1,2.11),(.973,2.074),(.931,2.032),(0,2.032)],(-3.75,0,2.7),'Y')
    turn(p,'Navy',[(1.348,3.445),(1.331,4.089),(1.193,4.457),(1.10,4.657),(1.10,5.505)],
         (-3.75,.6,0),n=40)
    flange(p,(-3.75,.6,5.68),'Z','Navy')
    turn(p,'Dark',[(1,5.29),(.977,5.14),(.861,4.81),(0,4.81)],(-3.75,.6,0))
    for x,y,z in [(-4.52,-.96,4.44),(-3.03,-1.41,4.13)]:
        turn(p,'Navy',[(.304,z-.652),(.194,z-.088),(.163,z),(0,z)],(x,y,0),n=20)
    block(p,'Navy',(1.72,.418,.643),(-3.75,-1.694,3.244),.066)
    faceplate(p,'Cream',1.55,.50,-3.75,-1.922,3.244,.04)
    p.views = [(0,9),(-38,28),(124,12)]
    return detail(p,(-4.361,-1.278,2.677),6.42,-35,24)


def pump_base():
    p = part('PumpBase','Bedplate floor centre, shared datum with SplitCasePump and PumpMotor. '
             'Drip rim, bearing pedestals and coupling guard.','floor',2048,'machine')
    rimmed_base(p,16,5,.36,.137,frame=True)
    for x in (-7.49,-3.75,.52,4.862,7.49):
        for y in (-2.172,2.172):
            pin(p,'Iron',.131,.176,(x,y,.452),n=6,b=.021)
    for x in (-6.641,-.859):
        bearing(p,x)
    # Folded, arched perforated coupling shroud, mounted on its own legs.
    shape = [(-.708,2.021),(.708,2.021)]+[(.708*cos(i*pi/16),2.71+.708*sin(i*pi/16)) for i in range(17)]
    rolled_x(p,'Guard',shape,-.124,1.28,bev=.026)
    for x in (.083,1.06):
        block(p,'Iron',(.126,1.213,1.702),(x,0,1.21),.023)
        for y in (-.711,.711):
            rivet(p,(x,y,2.187),.068,sign=1 if y>0 else -1)
    p.views = [(0,9),(-38,28),(124,12)]
    return detail(p,(-5.9,-.7,1.6),6.2,-35,24)


def pump_motor():
    p = part('PumpMotor','Bedplate floor centre, shared datum with SplitCasePump and PumpBase. '
             'Blank 1.684 by 0.638 brass plate at (4.11,-1.656,2.7), normal -Y.','free',2048,'machine')
    # Drip-proof motor, cast saddles, cooling ribs and flared bearing end bells.
    for x in (2.264,5.862):
        block(p,'Navy',(.603,3.392,.216),(x,0,.49),.052)
        for s in (-1,1):
            rolled_x(p,'Navy',[(s*.372,.58),(s*1.544,.58),(s*1.239,1.953),(s*.372,1.919)],
                     x-.23,x+.23,bev=.074)
            pin(p,'Iron',.123,.145,(x,s*1.557,.659),n=6,b=.015)
    at = (4.174,0,2.7)
    turn(p,'Navy',[(.184,-2.91),(.571,-2.91),(.619,-2.818),(.629,-2.626),(1.176,-2.51),
                   (1.385,-2.345),(1.432,-2.186),(1.565,-2.126),(1.589,-2.017),(1.496,-1.957),
                   (1.496,1.949),(1.597,2.018),(1.596,2.155),(1.412,2.239),(1.346,2.432),
                   (.612,2.671),(.387,2.813)],at,'X',40)
    for i in range(30):
        a = TAU*i/30
        if abs(a-pi)<.33:
            continue
        block(p,'Navy',(3.735,.177,.079),(4.18,1.571*cos(a),2.7+1.571*sin(a)),.024,(a,0,0),seg=1)
    block(p,'Navy',(1.918,.221,.853),(4.11,-1.502,2.7),.049)
    faceplate(p,'Brass',1.684,.638,4.11,-1.633,2.7,.046)
    block(p,'Coal',(1.295,.879,.933),(4.45,1.536,2.97),.101)
    block(p,'Navy',(1.351,.111,.979),(4.45,2.011,2.97),.044)
    for x in (4.18,4.73):
        pin(p,'Brass',.13,.377,(x,1.791,2.389),n=8,b=.021)
    turn(p,'Navy',[(1.426,2.157),(1.557,2.178),(1.562,2.303),(1.521,2.374),
                   (1.507,3.221),(1.46,3.434),(1.319,3.547),(1.193,3.577),(1.181,3.538)],at,'X',40)
    pin(p,'Dark',1.223,.071,(7.675,0,2.7),'X',40,0)
    for i in range(-8,9):
        z = i*.139
        span = 2*math.sqrt(1.206**2-z*z)
        block(p,'Frame',(.087,span,.067),(7.754,0,2.7+z),.016,seg=1)
    pin(p,'Navy',.327,.121,(7.824,0,2.7),'X',24,.021)
    p.views = [(0,9),(-38,28),(124,12)]
    return detail(p,(4.3,-1.2,2.6),5.4,-30,18)


def primer():
    p = part('PumpVentCock','Seat on casing at (-4.52,-0.96,4.44), Roblox (4.52,4.44,-0.96).',
             'free',1024,'hand')
    turn(p,'Brass',[(0,0),(.157,0),(.159,.073),(.119,.105),(.114,.243),
                    (.155,.285),(.155,.453),(.103,.511),(.098,.687),(.132,.72),(.13,.794),(.06,.828)],n=24)
    for z in (.123,.553):
        pin(p,'Iron',.157,.096,(0,0,z),n=6,b=.01)
    wire(p,'Copper',[(0,0,.364),(-.221,0,.364),(-.274,-.022,.364),(-.301,-.062,.364),
                     (-.307,-.222,.364),(-.307,-.273,.34),(-.307,-.302,.275),(-.307,-.302,.172)],
         .045,14,caps=False,lips=(.032*STUD,.052*STUD))
    pin(p,'Brass',.101,.152,(-.161,0,.366),'X',6,.01)
    pin(p,'Brass',.102,.491,(.32,0,.371),'X',16,.01)
    turn(p,'Brass',[(0,.168),(.122,.17),(.139,.206),(.135,.921),(.157,.939),
                    (.157,1.018),(.047,1.045)],(.521,0,0),n=24)
    pin(p,'Steel',.053,.317,(.521,0,1.182),n=16,b=.006)
    turn(p,'Black',[(.068,1.286),(.18,1.333),(.187,1.401),(.162,1.445),(0,1.454)],(.521,0,0),n=24)
    moving(p,'_Handle',(0,0,.887),(0,0,1))
    pin(p,'Steel',.056,.235,(0,0,-.038),n=16,b=.005)
    turn(p,'Red',[(0,-.343),(.054,-.34),(.074,-.314),(.075,-.251),(.055,-.194),
                  (.054,-.104),(.089,-.068),(.089,.068),(.054,.104),(.055,.194),
                  (.075,.251),(.074,.314),(.054,.34),(0,.343)],axis='X',n=16)
    pin(p,'Brass',.059,.059,(0,0,.092),n=6,b=.007)
    return detail(p.main(),(.09,0,.642),1.249,-31,26)


def meter(p,x,y,z,r):
    pt = (x,y,z)
    front_turn(p,'Coal',[(a*r,b*r) for a,b in [(0,0),(.825,0),(.889,.052),(.91,.44),
               (.987,.519),(1,.618),(.957,.689),(.853,.695),(.816,.662),(.816,.573)]],pt,40)
    front_turn(p,'Brass',[(.945*r,.683*r),(.932*r,.705*r),(.871*r,.705*r),(.85*r,.682*r)],pt,40)
    front_turn(p,'Dial',[(.828*r,.587*r),(0,.587*r)],pt,40)
    p.part('_Glass','Fixed to instrument datum. Convex cover. Put the overlay on the blank face.')
    front_turn(p,'Crystal',[(.829*r,.65*r),(.576*r,.672*r),(.329*r,.685*r),(0,.69*r)],pt,40)
    p.main()


def gauge():
    p = part('PumpGauge','Base of siphon on pump at (-3.03,-1.41,4.13), Roblox (3.03,4.13,-1.41). '
             'Face (0,-0.498,1.64), normal -Y. Roblox (0,1.64,-0.498), normal -Z. Radius 0.448.',
             'free',1024,'hand')
    path = [(0,0,0),(0,0,.284)]
    for i in range(29):
        a = i*TAU/28
        path.append((.244-.244*cos(a),-.175*i/28,.638+.244*sin(a)))
    wire(p,'Copper',path+[(0,-.175,1.258)],.048,16)
    for y,z in ((0,.073),(0,.235),(-.175,1.024),(-.175,1.146)):
        pin(p,'Brass',.108,.108,(0,y,z),n=6,b=.014)
    meter(p,0,-.175,1.64,.55)
    return detail(p,(0,-.21,1.396),1.517,-23,14)


def plinth():
    p = part('PumpPlinth','Floor centre. Bedplate seats on Z=1.5, Roblox Y=1.5.',
             'floor',2048,'large')
    block(p,'Stone',(18,7,1.5),(0,0,.75),.117,seg=2)
    return detail(p,(-7.81,-3.215,1.116),4.443,-41,36)


PROPS.update(SplitCasePump=pump_set,PumpBase=pump_base,PumpMotor=pump_motor,PumpVentCock=primer,PumpGauge=gauge,PumpPlinth=plinth)



# ------------------------------------------------------ Headers and valves
def header(name):
    key = 'Pressure' if name.endswith('Blue') else 'Suction'
    tee = 'Tee' in name
    elbow90 = 'Elbow' in name
    note = ('Corner of tangents. Ports (-3,0,0) and (0,0,3).' if elbow90 else
            'Branch centre. Ports (+/-3,0,0) and (0,0,3).' if tee else
            'Bore centre. Mating faces X=+/-5.')
    p = part(name,note+' Bore 2, outer diameter 2.2.','free',2048 if tee else 1024,'large')
    d = 3 if tee or elbow90 else 5
    if elbow90:
        # Parallel outer and inner walls, swept in opposite directions.
        path = [(-2.75,0,0)]+[(-2+2*sin(a),0,2-2*cos(a)) for a in
                              (i*pi/24 for i in range(13))]+[(0,0,2.75)]
        wire(p,key,path,1.1,32,caps=False)
        path[0],path[-1] = (-2.61,0,0),(0,0,2.61)
        wire(p,'Lining',path,1,32,caps=False)
        # Inward normals in the bore.
        for f in p.bm().faces:
            if p.slots[''][f.material_index]=='Lining':
                f.normal_flip()
    elif tee:
        # Terminate both halves of the run and the branch at the saddle.
        for r,material in ((1.1,key),(1.,'Lining')):
            length = 2.75 if r>1 else 2.61
            circle = [(r*cos(i*TAU/32),r*sin(i*TAU/32)) for i in range(32)]
            for s in (-1,1):
                rings = [[metres(s*length,y,z) for y,z in circle],
                         [metres(s*max(0,z),y,z) for y,z in circle]]
                loft(p,material,rings[::-1] if (s>0)==(r>1) else rings)
            branch = [[metres(x,y,abs(x)) for x,y in circle],[metres(x,y,length) for x,y in circle]]
            loft(p,material,branch if r>1 else branch[::-1])
    else:
        turn(p,key,[(1.1,-4.75),(1.1,4.75)],axis='X',n=36)
        turn(p,'Lining',[(1,4.61),(1,-4.61)],axis='X',n=32)
    flange(p,(-d,0,0),'X',key,-1,32)
    if not elbow90:
        flange(p,(d,0,0),'X',key,1,32)
    if tee or elbow90:
        flange(p,(0,0,3),'Z',key,1,32)
    p.views = [(0,8),(-38,28),(59,-14)]
    return detail(p,(-d+.31,-.798,.3),2.706,-33,19)


def line_valve(gate):
    name = 'GateValve' if gate else 'CheckValve'
    p = part(name,'Bore centre. Flow +X, Roblox -X. End faces X=+/-2.1. '
             'Clear overhead for rising stem.' if gate else
             'Bore centre. Flow +X, Roblox -X. End faces X=+/-2.1. Lever faces -Y.',
             'free',2048,'machine')
    for s in (-1,1):
        flange(p,(s*2.1,0,0),'X','Suction',s,28)
    turn(p,'Suction',[(1.1,-1.879),(1.1,-1.282),(1.17,-1.093),(1.308,-.766),
                       (1.334,.61),(1.196,1.052),(1.101,1.222),(1.101,1.869)],axis='X',n=28)
    turn(p,'Lining',[(1,1.71),(1,-1.71)],axis='X',n=28)
    # Bonnet joint and retaining studs.
    bonnet = turn(p,'Suction',[(1.177,.193),(1.146,1.022),(1.262,1.084),(1.278,1.211),
                             (1.235,1.243),(1.248,1.288),(1.238,1.371),(.982,1.473),
                             (.515,1.681),(0,1.681)],n=28)
    for v in {v for face in bonnet[:28] for v in face.verts}:
        # Clear the inside diameter of the run under the bonnet saddle.
        v.co.z = max(v.co.z,math.sqrt(max(0,(1.056*STUD)**2-v.co.y**2)))
    for i in range(8):
        a = TAU*(i+.5)/8
        pin(p,'Iron',.089,.158,(1.142*cos(a),1.142*sin(a),1.424),n=6,b=0)
    if gate:
        turn(p,'Brass',[(.24,1.616),(.268,1.729),(.184,1.751),(.179,2.013),(.122,2.038)],n=20)
        wire(p,'Suction',[(-.751,0,1.51),(-.729,0,2.643),(-.67,0,2.849),(-.571,0,2.984),
                          (-.308,0,3.119),(0,0,3.14),(.308,0,3.119),(.571,0,2.984),
                          (.67,0,2.849),(.729,0,2.643),(.751,0,1.51)],.123,10)
        pin(p,'Steel',.102,2.369,(0,0,2.905),n=16,b=.014)
        for i in range(9):
            turn(p,'Iron',[(.1,0),(.122,.029),(.099,.063)],(0,0,3.515+.064*i),n=12)
        turn(p,'Brass',[(.228,2.989),(.247,3.067),(.247,3.22),(.19,3.239),(.19,3.494),(.104,3.519)],n=18)
        p.torus('Red',1.106*STUD,.094*STUD,metres(0,0,3.39),seg=40,side=8)
        for i in range(5):
            a = TAU*i/5
            rings = []
            for r,w in [(.135,.119),(.319,.071),(.936,.058),(1.077,.102)]:
                rings.append([metres(r*cos(a)-w*sin(a)*cos(b),r*sin(a)+w*cos(a)*cos(b),
                                     3.39+.059*sin(b)) for b in (j*TAU/8 for j in range(8))])
            loft(p,'Red',rings)
        return detail(p,(0,0,3.12),3.232,36,26)
    pin(p,'Iron',.26,.941,(-.421,-1.072,.62),'Y',20,.037)
    pin(p,'Brass',.186,.36,(-.421,-1.591,.62),'Y',20,.017)
    moving(p,'_Lever',(-.421,-1.68,.62),(0,-1,0))
    front_turn(p,'Frame',[(0,-.132),(.22,-.132),(.276,-.102),(.276,.101),(.201,.149),(0,.149)],(0,0,0),24)
    plate_y(p,'Rail',[metres(*u) for u in chamfer([(.076,-.161),(1.749,-1.034),
            (1.854,-.837),(.13,.11)],.04)],-.071*STUD,.071*STUD)
    pin(p,'Iron',.408,.417,(1.691,0,-.88),'Y',28,.052)
    front_turn(p,'Saffron',[(0,.204),(.294,.204),(.296,.225),(.21,.244),(0,.244)],(1.691,0,-.88),20)
    pin(p,'Steel',.117,.126,(0,-.168,0),'Y',6,.011)
    return detail(p.main(),(.412,-1.68,.146),3.363,27,16)


PROPS.update(CheckValve=lambda:line_valve(False),GateValve=lambda:line_valve(True))
for _colour in ('','Blue'):
    for _piece in ('Pipe','Elbow','Tee'):
        _name = 'Header'+_piece+_colour
        PROPS[_name] = lambda name=_name:header(name)



# ------------------------------------------------------- Controls and paper
def print_stock(w,h,base,words,colour,seed):
    a = paper(h,w,seed,tone=base,yellow=.26)
    mask = lettering(w,h,words)
    distress = sm(fnoise(h,w,.68,seed+5),.737,.909)
    return ink(a,mask*(1-.69*distress),colour)


def mimic_paint():
    w,h = 1600,800
    c = paper(h,w,1962,tone=(.676,.692,.65),yellow=.29)
    dark = (.068,.079,.068)
    # Pixel positions share the same setting-out grid as the lamp sockets.
    lines = np.zeros((h,w),np.float32)
    def route(*pts):
        for a,b in zip(pts,pts[1:]):
            draw_line(lines,a,b,16)
    route((83,285),(83,494),(318,494),(318,285))
    for y in (354,394,434):
        route((107,y),(296,y))
    route((318,394),(446,394))
    route((446,183),(446,605))
    words = [('CLEARWELL',202,564,36),('TRUNK MAIN',1365,306,41)]
    for i,y in enumerate((183,394,605)):
        route((446,y),(665,y))
        words.append(('HLP '+str(i+1),684,y-97,41))
    c = ink(c,lines,(.061,.296,.211))
    lines.fill(0)
    route((1154,183),(1154,605))
    route((1154,394),(1508,394),(1473,359))
    route((1508,394),(1473,429))
    for y in (183,394,605):
        route((711,y),(1154,y))
        for s in (-1,1):
            route((936,y),(936+s*41,y-29),(936+s*41,y+29),(936,y))
    c = ink(c,lines,(.064,.161,.304))
    return ink(c,lettering(w,h,words),dark)


def signal(p,x,y,z,sub,key,r=.125):
    front_turn(p,'Coal',[(1.31*r,0),(1.32*r,.31*r),(1.167*r,.56*r),
                         (.942*r,.63*r)],(x,y,z),20)
    front_turn(p,'Steel',[(1.18*r,.483*r),(1.18*r,.56*r),(.98*r,.685*r)],(x,y,z),20)
    p.part(sub,'Fixed relative to panel. Unlit lens. Enable emission separately when running.')
    front_turn(p,key,[(r,.47*r),(.99*r,.743*r),(.91*r,.926*r),(.657*r,1.093*r),(0,1.137*r)],
               (x,y,z),24)
    p.main()


def rotary(p,x,y,z,r):
    front_turn(p,'Black',[(r,0),(r,.16*r),(.94*r,.223*r),(.64*r,.241*r)],(x,y,z),28)
    front_turn(p,'Brass',[(.741*r,.224*r),(.688*r,.321*r),(.47*r,.324*r)],(x,y,z),24)
    moving(p,'_Handle',(x,round(y-.36*r,5),z),(0,-1,0))
    front_turn(p,'Coal',[(0,-.18*r),(.531*r,-.18*r),(.563*r,.189*r),
                         (.484*r,.343*r),(0,.343*r)],(0,0,0),24)
    block(p,'Black',(.442*r,.484*r,1.8*r),(0,-.418*r,0),.108*r,seg=3)
    block(p,'Cream',(.092*r,.018*r,.514*r),(0,-.666*r,.517*r),.008*r,seg=1)
    p.main()


def starter():
    p = part('StarterPanel','Floor centre against back. Ammeter face (0,-1.824,5.65), normal -Y.',
             'wall',2048,'machine')
    block(p,'Coal',(2.86,1.437,.268),(0,-.7185,.134),.038)
    block(p,'Panel',(3,1.418,6.732),(0,-.709,3.634),.068,seg=3)
    block(p,'Rubber',(2.882,.056,6.474),(0,-1.438,3.623),.019)
    block(p,'Panel',(2.837,.114,6.431),(0,-1.523,3.621),.036)
    for z in (1.076,3.427,6.151):
        pin(p,'Iron',.071,.341,(-1.424,-1.478,z),n=12,b=.018)
    for z in (.72,.855,.99,1.125,1.26):
        block(p,'Coal',(1.83,.022,.071),(0,-1.583,z),.009,seg=1)
        block(p,'Panel',(1.951,.094,.078),(0,-1.621,z+.048),.026,(-.21,0,0),seg=1)
    meter(p,0,-1.578,5.65,.419)
    faceplate(p,'Brass',1.077,.302,0,-1.602,6.379,.045)
    signal(p,-.368,-1.58,4.781,'_Red','StopLens')
    signal(p,.368,-1.58,4.781,'_Green','RunLens')
    block(p,'Black',(1.496,.052,.304),(0,-1.605,4.101),.023,front_surf='Legend')
    rotary(p,0,-1.579,3.375,.405)
    wire(p,'Steel',[(1.115,-1.56,z) for z in (2.604,)]+[(1.115,y,z) for y,z in
         [(-1.778,2.606),(-1.84,2.637),(-1.882,2.74),(-1.882,3.495),(-1.839,3.592),
          (-1.745,3.617),(-1.551,3.617)]],.057,12)
    for z in (2.604,3.617):
        pin(p,'Iron',.108,.079,(1.115,-1.617,z),'Y',12,.009)
    p.views = [(0,0),(-37,15),(52,-12)]
    return detail(p,(0,-1.686,4.296),2.933,14,7)


def mimic():
    p = part('MimicPanel','Wall datum at bottom centre. Three lenses on one mesh. '
             'Top to bottom HLP 1, 2 and 3.','wall',2048,'machine')
    block(p,'Frame',(8,.217,4),(0,-.1085,2),.066)
    block(p,'Panel',(7.774,.08,3.897),(0,-.245,2),.031,front_surf='Diagram')
    for x in (-3.756,3.756):
        for z in (.237,2,3.763):
            rivet(p,(x,-.285,z),.056,key='Steel')
    for y in (183,394,605):
        signal(p,-.559,-.285,2+(400-y)*.00479,'_Lamps','AmberOff',.21)
    p.views = [(0,0),(-44,18),(57,1)]
    return detail(p,(-.068,-.28,2),4.36,10,2)


def recorder():
    p = part('ChartRecorder','Bottom centre on wall. Glass hinged at left, door shut. '
             'Blank paper centre (0,-0.421,0.9).','wall',2048,'hand')
    block(p,'Coal',(1.8,.321,1.8),(0,-.1605,.9),.107,seg=4)
    front_turn(p,'Black',[(.879,.31),(.899,.334),(.899,.381),(.859,.427),(.785,.432),(.746,.394)],
               (0,0,.9),48)
    front_turn(p,'Frame',[(.837,.397),(.858,.441),(.858,.526),(.837,.562),(.746,.562),(.727,.535),
                          (.727,.422)],(0,0,.9),48)
    front_turn(p,'Steel',[(.846,.54),(.836,.575),(.82,.577),(.799,.559)],(0,0,.9),48)
    for z in (.671,1.129):
        pin(p,'Iron',.064,.262,(-.82,-.421,z),n=16,b=.013)
    block(p,'Brass',(.152,.204,.212),(.818,-.476,.9),.035)
    pin(p,'Iron',.046,.047,(.818,-.576,.9),'Y',12,0)
    # A puckered outer edge casts shadows across the paper at the retaining lip.
    pts = [(0,.421),(.421,.421),(.607,.422),(.692,.426),(.742,.432)]
    fs = front_turn(p,'Chart',pts[::-1],(0,0,.9),56)
    for v in {v for f in fs for v in f.verts}:
        x,y,z = v.co/STUD
        a = math.atan2(z-.9,x)
        v.co.y -= STUD*.048*max(0,cos(3*a+.21))**6*max(0,(math.hypot(x,z-.9)-.59)/.155)
    p._finish_faces(fs,'Chart',lambda q:(.5+q.x/(1.49*STUD),.5+(q.z/STUD-.9)/1.49))
    pin(p,'Brass',.073,.064,(0,-.447,.9),'Y',24,.012)
    pin(p,'Iron',.086,.069,(.438,-.444,.542),'Y',20,.014)
    p.part('_Glass','Same wall datum. Closed door crystal. Hinge through (-0.82,-0.421,0.9) along Z.')
    front_turn(p,'Crystal',[(.745,.518),(.558,.535),(0,.544)],(0,0,.9),48)
    moving(p,'_Pen',(.438,-.485,.542),(0,-1,0))
    plate_y(p,'Brass',[metres(*q) for q in [(.034,.035),(-.528,.626),(-.647,.676),(-.599,.591),
                                          (-.032,-.027)]],-.009*STUD,.009*STUD)
    pin(p,'Steel',.054,.056,(0,-.009,0),'Y',18,.007)
    block(p,'Red',(.051,.057,.104),(-.608,.017,.637),.013,(0,-.81,0))
    return detail(p.main(),(.077,-.46,.845),1.772,13,8)


def card_stand():
    p = part('PumpCardPost','Floor centre. Writable area 1.3 by 0.83. Card centre (0,-0.222,4.41031), '
             'normal (0,-0.93969,0.34202). Roblox (0,4.41031,-0.222), normal (0,0.34202,-0.93969).',
             'floor',2048,'hand')
    turn(p,'Frame',[(0,0),(.496,0),(.501,.071),(.473,.109),(.269,.136),(.187,.219),
                    (.149,.392),(.153,.434),(.105,.468),(.104,4.347)],n=28)
    for i in range(4):
        a = TAU*(i+.5)/4
        pin(p,'Iron',.061,.083,(.386*cos(a),.386*sin(a),.159),n=6,b=.01)
    pin(p,'Iron',.144,.488,(0,0,4.34831),'X',20,.019)
    rot = (-radians(20),0,0)
    def slab(key,x,y,z,w,t,h):
        pos = Vector((0,-.222,4.41031))+rotm(rot).to_3x3()@Vector((x,y,z))
        block(p,key,(w,t,h),pos,.015,rot,seg=2)
    slab('Frame',0,.062,0,1.654,.102,1.274)
    slab('Card',0,.007,0,1.438,.014,1.014)
    for s in (-1,1):
        slab('Brass',s*.742,-.018,0,.118,.071,1.173)
        slab('Brass',0,-.018,s*.525,1.37,.071,.115)
    slab('Zinc',0,-.064,.505,.401,.067,.178)
    return detail(p,(0,-.222,4.329),2.14,20,27)


def junction():
    p = part('JunctionSwitch','Bottom centre of rear mounting face. Seat flat against column strap.',
             'wall',2048,'hand')
    block(p,'Frame',(1.067,.42,1.614),(0,-.21,.807),.111,seg=4)
    block(p,'Rubber',(1.003,.078,1.548),(0,-.425,.807),.033)
    block(p,'Cast',(1.082,.116,1.608),(0,-.517,.807),.051,seg=3)
    for s in (-1,1):
        for z in (.147,1.467):
            rivet(p,(s*.408,-.575,z),.057,key='Brass',n=12)
        pin(p,'Iron',.119,.161,(s*.547,-.234,.812),'X',8,.016)
    pin(p,'Iron',.154,.144,(0,-.237,1.668),n=8,b=.013)
    pin(p,'Zinc',.109,.093,(0,-.237,1.77),n=16,b=.01)
    signal(p,0,-.575,1.229,'_Lamp','AmberOff',.118)
    rotary(p,0,-.575,.562,.346)
    return detail(p,(0,-.603,.641),1.327,28,14)


PROPS.update(StarterPanel=starter,MimicPanel=mimic,ChartRecorder=recorder,
             PumpCardPost=card_stand,JunctionSwitch=junction)



# -------------------------------------------------------- Small dressing
def small_tray():
    p = part('DripTray','Floor centre. Long axis X. Rolled drip rim 0.223 above floor.',
             'floor',1024,'machine')
    rimmed_base(p,3,2,.046,.177)
    for x in (-1.23,1.23):
        for y in (-.73,.73):
            turn(p,'Rust',[(.082,.063),(.084,.093),(.061,.104),(.029,.104),(.029,.069)],
                 (x,y,0),n=16)
    p.views = [(0,32),(-39,27),(71,49)]
    return detail(p,(-.961,-.556,.079),1.126,29,42)


def sign(ear):
    name = 'SignEarProtection' if ear else 'SignHighVoltage'
    p = part(name,'Wall plane at bottom centre. Two studs wide, 1.4 high.','wall',1024,'hand')
    block(p,'Iron',(2,.052,1.4),(0,-.026,.7),.02,seg=3,front_surf='Ears' if ear else 'Volt')
    for s in (-1,1):
        for t in (-1,1):
            x,z = s*.91,.7+t*.611
            front_turn(p,'Rust',[(.047,.052),(.045,.064),(.03,.068)],(x,0,z),16)
            rivet(p,(x,-.063,z),.031,key='Zinc',n=12)
    p.views = [(0,0),(-38,17),(59,-11)]
    return detail(p,(0,-.055,.673),1.921,9,4)


def hasp():
    p = part('LockoutTag','Hasp eye at origin. Hang from the starter grip. Printed side faces -Y.',
             'free',1024,'hand')
    p.torus('Iron',.162*STUD,.033*STUD,(0,0,0),axis='Y',seg=28,side=8)
    # Folded steel hasp, padlock bow and brass lock cylinder.
    for y in (-.024,.024):
        block(p,'Zinc',(.126,.037,.276),(0,y,-.238),.014)
    bow = [(-.114,0,-.578)]+[(.114*cos(t),0,-.401+.127*sin(t)) for t in
                              [pi-i*pi/16 for i in range(17)]]+[(.114,0,-.578)]
    wire(p,'Steel',bow,.034,12)
    block(p,'Brass',(.388,.213,.347),(0,0,-.657),.042,seg=3)
    for x in (-.122,.122):
        rivet(p,(x,-.106,-.708),.024)
    pin(p,'Iron',.069,.053,(0,0,-.833),n=18,b=.008)
    block(p,'Black',(.074,.012,.009),(0,0,-.861),.003,seg=1)
    # A wire tie through a rolled eyelet, with the tag kicked out from the lock.
    p.torus('Copper',.143*STUD,.015*STUD,metres(.041,-.127,-.429),axis='X',seg=20,side=6)
    outline = [(-.306,-1.604),(.306,-1.604),(.306,-.658),(.149,-.503),
               (-.149,-.503),(-.306,-.658)]
    plate_y(p,'Red',[metres(*q) for q in chamfer(outline,.012)],-.201*STUD,-.184*STUD)
    p.quad('Warning',.561*STUD,.869*STUD,metres(0,-.202,-1.144))
    front_turn(p,'Brass',[(.067,.198),(.064,.217),(.043,.222),(.035,.21)],(0,0,-.591),20)
    return detail(p,(0,-.183,-.984),1.38,-19,7)


def drum():
    p = part('OilDrum','Floor centre. Two rolled hoops, offset bung and hand pump. '
             'Keep spout clear on the left (-X).','floor',1024,'machine')
    shell = [(0,0),(.928,0),(.982,.012),(.998,.034),(.998,.079),(.964,.107),(.951,.184)]
    for z in (.944,1.947):
        if z>1:
            shell.extend([(.951,1.221),(.951,1.399),(.951,1.477),(.951,1.615),(.951,1.762)])
        shell.extend([(.951,z-.109),(.976,z-.059),(1.004,z-.03),(1.004,z+.024),
                      (.988,z+.053),(.951,z+.104)])
    shell.extend([(.951,2.49),(.951,2.713),(.96,2.805),(.993,2.838),(.993,2.891),
                  (.976,2.913),(.928,2.913),(.918,2.877),(.918,2.838),(0,2.838)])
    faces = turn(p,'Drum',shell,n=40)
    p._finish_faces(faces[40:5*40]+faces[-6*40:-3*40],'Rust')
    for v in p.bm().verts:
        x,y,z = v.co/STUD
        if .16<z<2.8:
            a = math.atan2(y,x)
            press = .182*math.exp(-((a+1.16+.159*z)/.364)**2-((z-1.484)/.231)**2)
            press += .081*math.exp(-((a+2.54)/.221)**2-((z-2.39)/.36)**2)
            v.co.x *= 1-press
            v.co.y *= 1-press
    for x in (-.602,.602):
        turn(p,'Iron',[(.1,2.829),(.151,2.844),(.149,2.899),(.081,2.904)],(x,0,0),n=18)
    pin(p,'Zinc',.096,.091,(.602,0,2.914),n=8,b=.012)
    turn(p,'Red',[(.087,2.867),(.088,3.199),(.177,3.28),(.177,3.361),(.141,3.389),
                  (.141,3.977),(.188,4.01),(.188,4.091),(.091,4.122)],(-.602,0,0),n=20)
    pin(p,'Steel',.056,.348,(-.602,0,4.269),n=16,b=.008)
    wire(p,'Iron',[(-.565,0,3.747),(-.931,0,3.747),(-1.074,0,3.719),(-1.173,0,3.635),
                   (-1.214,0,3.517),(-1.214,0,3.337)],.075,16,caps=False,lips=(.058*STUD,.062*STUD))
    pin(p,'Brass',.106,.162,(-.767,0,3.747),'X',8,.009)
    for y in (-.108,.108):
        wire(p,'Steel',[(-.666,y,4.074),(-.913,y,4.392)],.032,8)
    pin(p,'Brass',.063,.317,(-.913,0,4.392),'Y',12,.006)
    wire(p,'Red',[(-.96,0,4.384),(-.61,0,4.402),(.196,0,4.294),(.743,0,4.139)],.061,12)
    wire(p,'Rubber',[(.256,0,4.278),(.744,0,4.14)],.094,16)
    pin(p,'Iron',.069,.208,(-.602,0,4.398),'Y',12,.006)
    p.views = [(0,13),(-46,21),(124,12)]
    return detail(p,(-.498,0,3.656),2.341,-23,19)


PROPS.update(DripTray=small_tray,SignEarProtection=lambda:sign(True),
             SignHighVoltage=lambda:sign(False),LockoutTag=hasp,OilDrum=drum)

# End of builders
def main():
    if '--sheet' in ARGS:
        return contact_sheet(read_manifest())
    if '--review-mounts' in ARGS:
        keys = ('PumpPlinth','PumpBase','SplitCasePump','PumpMotor','PumpVentCock','PumpGauge')
        return review_export(KIT,[PROPS[k]() for k in keys])
    room_main()


if not os.environ.get('BW_NOMAIN'):
    main()

