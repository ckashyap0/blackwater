"""Floor 3 dosing pump. Assemble with art/hq/assemble.py."""
SURF_W = {'Note': 2.5, 'Stock': .23, 'Rim': 1., 'Cap': 1.}
KIT = 'F3PumpTag'


def note_design():
    w, h = 1024, 960
    card = paper(h,w,1954,(.98,.908,.706),.45)
    yy,xx = np.mgrid[:h,:w]
    tooth = fnoise(h,w,2.7,141)
    # Grime concentrated at the held corner, two ring edges from a wet thumb.
    for x,y,r in [(36,924,119),(992,54,60),(74,956,91)]:
        d = np.hypot(xx-x,(yy-y)*1.21) + 9*tooth
        tide = np.clip((r-d)/9,0,1)*.2 + np.exp(-((d-r)/3)**2)*.22
        card = ink(card,tide*tooth,(.44,.25,.09))
    mask = np.zeros((h,w))
    for y in (301,451,601,751,901):
        draw_line(mask,(25,y),(w-22,y),2)
    card = ink(card,mask,(.22,.43,.51),.29)
    text = [('Torch off',468,220,573,1.5),('near the drains.',512,371,948,-.6),
            ('It goes for',486,526,732,1.1),('the light.',492,676,655,1.7),('Marty',729,817,365,6)]
    assert ' '.join(row[0] for row in text)=='Torch off near the drains. It goes for the light. Marty'
    # Fit pen strokes by actual glyph bounds. Keep round letters round.
    for i,(s,x,y,width,tilt) in enumerate(text):
        font = r'C:\Windows\Fonts\segoeprb.ttf' if i<4 else r'C:\Windows\Fonts\segoescb.ttf'
        line = text_raster(1536,320,[(s,768,160,160,font,tilt,0,'CENTER')])
        a,b = np.where(line>.38)
        line = line[a.min():a.max()+1,b.min():b.max()+1]
        height = min(142,round(width*line.shape[0]/line.shape[1]))
        y0,x0 = y-height//2,x-width//2
        glyph = line[np.linspace(0,len(line)-1,height).astype(int)[:,None],
                     np.linspace(0,line.shape[1]-1,width).astype(int)]
        section = card[y0:y0+height,x0:x0+width]
        if i<4:
            # Spread the pen by one pixel on the source card.
            padded=np.pad(glyph,1)
            glyph=np.maximum.reduce([padded[j:j+height,k:k+width] for j,k in [(0,1),(1,0),(1,1),(2,1),(1,2)]])
        section[:] = ink(section,np.clip(glyph*1.35,0,1),(.024,.079,.155))
    mark = np.zeros((h,w))
    for x,y,end,dy in [(590,290,750,-5),(605,298,732,-3),(561,893,901,-29)]:
        pts = [(x+(end-x)*t,y+dy*t-4*math.sin(t*math.pi)) for t in np.linspace(0,1,17)]
        for j in range(16):
            draw_line(mark,pts[j],pts[j+1],6-j*.24)
    return to_bpy('Marty pen',ink(card,mark,(.042,.1,.19),.94))


def tag():
    p=Prop(KIT,'wall',texture_set=KIT)
    p.tri_limit=1300
    p.notes['']='Back plane origin at centre of card. Front faces -Y. Keep flat on magnetic panel.'
    paper_sheet(p,'Stock','Note',.384,.36,(0,-.00125,0),curl=.006,corner=.008,
                thickness=.0012,grid=(12,14))
    # Single enamel pot magnet. The rolled steel rim touches the clamped top edge.
    p.cyl('Rim',.021,.005,(0,-.00374,.151),axis='Y',seg=20,bevel=.001)
    p.cyl('Cap',.018,.006,(0,-.008,.151),axis='Y',seg=20,bevel=.002)
    p.views=[(0,0),(47,12),(-33,-16)]
    p.detail=((0,-.006,.094),.197,-14,12)
    return p


def panel_views():
    sc=SCN
    def place(data):
        obj=bpy.data.objects.new(data.name,data)
        sc.collection.objects.link(obj)
        return obj
    wall=place(bpy.data.meshes.new('Grey control panel'))
    wall.data.from_pydata([(-4,0,-4),(4,0,-4),(4,0,4),(-4,0,4)],[],[(0,1,2,3)])
    mat=bpy.data.materials.new('Grey enamel')
    mat.use_nodes=True
    bs=mat.node_tree.nodes['Principled BSDF']
    bs.inputs['Base Color'].default_value=(.146,.157,.163,1)
    bs.inputs['Roughness'].default_value=.55
    wall.data.materials.append(mat)
    camera=place(bpy.data.cameras.new('Reader'))
    sc.camera=camera
    camera.data.clip_start=.01
    lamp=place(bpy.data.lights.new('Task light','AREA'))
    lamp.location=(-.34,-.48,.42)
    lamp.rotation_euler=(-lamp.location).to_track_quat('-Z','Y').to_euler()
    lamp.data.size=.38
    lamp.data.energy=11
    torch=place(bpy.data.lights.new('Torch','SPOT'))
    torch.location=(.14,-.79,-.1)
    torch.rotation_euler=(Vector((-.04,0,.04))-torch.location).to_track_quat('-Z','Y').to_euler()
    torch.data.spot_size=math.radians(54)
    torch.data.spot_blend=.86
    torch.data.color=(.81,.9,1.)
    sc.cycles.samples=5
    sc.render.engine='CYCLES'
    for name,loc in [('straight',(0,-.85,0)),('angle',(.54,-.58,.185)),
                     ('dim',(0,-.85,0)),('phone',(0,-.75,0)),('phone4',(0,-1.2,0)),('phone6',(0,-1.8,0))]:
        phone=name.startswith('phone')
        camera.location=loc
        camera.rotation_euler=(-camera.location).to_track_quat('-Z','Y').to_euler()
        camera.data.sensor_fit='VERTICAL'
        camera.data.angle_y=math.radians(70 if phone else 34)
        sc.render.resolution_x,sc.render.resolution_y=(844,390) if phone else (960,880)
        torch.data.energy=3 if name=='dim' else 0
        lamp.data.energy=.19 if name=='dim' else 11
        sc.render.filepath=os.path.join(PREV,'panel_'+name+'.png')
        bpy.ops.render.render(write_still=True)


def main():
    specs={'Note':(imagesurf,dict(im=note_design(),grime=.09,rough=.85)),
           'Stock':(flat,dict(c=(.55,.42,.224))),
           'Rim':(metal,dict(base=(.39,.36,.28),rough=.39,rust=.23,pit=.4)),
           'Cap':(metal,dict(base=(.025,.175,.158),rough=.38,tarnish=.32))}
    run_kit(KIT,[tag()],specs,resolutions={KIT:(2048,1024)})
    if not NORENDER:
        panel_views()


if not os.environ.get('BW_NOMAIN'):
    main()

