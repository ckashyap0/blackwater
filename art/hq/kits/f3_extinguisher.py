# kit-requires: f2_room1_hq_c.py
# kit-requires: works_finish.py
"""F3 Chemical Plant. Keep the seven Ext2 tank meshes. Replace ONLY its bracket.
Shared wall origin in metres, -Y out. Scale both meshes and their origin
offsets together. Use --review-only to inspect the mount before installation.
"""
def station_plate():
    w, h = 920, 184
    c = paper(h, w, 73, tone=(.83, .78, .65), yellow=.24)
    bars = np.zeros((h, w))
    bars[8:16, 12:-12] = bars[-16:-8, 12:-12] = 1
    bars[16:-16, 12:20] = bars[16:-16, -20:-12] = 1
    c = ink(c, bars, (.48, .052, .027))
    lettering = raster(w, h, [('CHEMICAL PLANT', 460, 94, 83, FONTB, 0, 'CENTER')])
    c = ink(c, lettering, (.074, .062, .048))
    return to_bpy('F3PlantPlate', c, 'sRGB')


def station_mount():
    # Ext2 from vault Assets/Blender/kit_r5.py. Its steel hook and upper
    # ring are integral. This lower shoe terminates below that backplate.
    p = Prop('F3ExtCradle','wall',texture_set='F3ExtCradle',density_class='hand')
    p.tri_limit = 3300
    shoe = 'F3Oxide'
    p.box(shoe, (.166,.005,.237), (0,-.0025,.1135), bevel=.0018, seg=2)
    p.box(shoe, (.172,.183,.005), (0,-.0965,-.0025), bevel=.0016, seg=2)
    p.box(shoe, (.172,.005,.04), (0,-.1905,.015), bevel=.0018, seg=2)
    p.box('BrkBlack', (.138,.002,.030), (0,-.194,.015), bevel=.0008, seg=1)
    p.quad('F3Station',.134,.0268,(0,-.1952,.015))
    for s in (-1,1):
        p.screw('ExtBrass',(.060*s,-.19525,.015),(0,-1,0),r=.0025)
        for z in (.025,.214):
            p.bolt('ExtSteel',(.064*s,-.005,z),(0,-1,0),r=.006,h=.004)
        p.box(shoe,(.003,.155,.022),(.0845*s,-.088,.011),bevel=.001,seg=1)
        p.sweep(shoe,[(.062*s,-.005,.055),(.062*s,-.041,.034),
                     (.062*s,-.112,.003),(.062*s,-.141,0)],
                prof=[(-.003,-.001),(.003,-.001),(.003,.001),(-.003,.001)],
                ref=(1,0,0),caps=True)
    # Band at 0.28 studs, between the rubber foot and the 0.42 label.
    # R=0.26 studs plus a 2 mm liner and 1 mm half band thickness.
    arc = [(.081*math.cos(a),-.099+.081*math.sin(a),.084)
           for a in np.linspace(math.radians(108),math.radians(432),36)]
    p.sweep('BrkBlack',[(-.025,-.005,.084)]+arc+[(.025,-.005,.084)],
            prof=[(-.001,-.009),(.001,-.009),(.001,.009),(-.001,.009)],
            caps=True,ref=(0,0,1))
    for s in (-1,1):
        p.cyl('ExtSteel',.003,.022,(s*.025,-.006,.084),seg=10,bevel=.0006)
    p.box('ExtSteel',(.026,.006,.021),(0,-.184,.084),bevel=.0015,seg=1)
    p.box('ExtBrass',(.012,.004,.028),(.003,-.189,.088),rot=(0,.14,0),bevel=.001,seg=1)
    p.cyl('ExtSteel',.002,.030,(0,-.187,.077),axis='X',seg=10,bevel=0)
    p.notes[''] = ('Keep all seven Ext2 meshes. Replaces auxiliary block mount only. '
                   'Origin on wall at bottom of rubber foot. Axis 0.33 studs out. '
                   'Orient Blender -Y along wall normal. Preserve gameplay collision.')
    p.detail = ((0,-.174,.050),.225,-21,22)
    p.views = [(-20,14),(-57,20),(38,15)]
    return p

def main():
    p = station_mount()
    kit = 'F3_Extinguisher'
    if '--review-only' in ARGS:
        return review_export(kit, [p])
    specs = {k:v for k,v in ext_surfaces().items() if k in p.slots['']}
    specs['F3Oxide'] = (paint, dict(base=(.25,.033,.019), under=(.21,.11,.049),
                                    bare=(.29,.27,.24), rough=.46, chips=.52,
                                    rust=.43, grime=.82, chip_scale=8))
    specs['F3Station'] = (ext_label, dict(im=station_plate(), edge=False))
    works_kit(kit, [p], specs)


if not os.environ.get('BW_NOMAIN'):
    main()

