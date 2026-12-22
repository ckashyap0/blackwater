# kit-requires: works_finish.py
"""Floor 3 ventilation. Rigid cosmetic leaves follow the original cover
pivot and state. Keep original prompt, blockers, route and hinge parts.
Both origins at centre of backing, local -Z out in Roblox. Rotate the
ceiling insert to face down. Units in helpers are studs.
"""
SURF_W = {'VentScreen': 1.5, 'VentLatch': 1.2}


def fly_screen(nb):
    # Flattened, soot-darkened expanded steel. Bake the fine diagonal lattice
    # into colour and normal instead of cutting thousands of subpixel holes.
    x, _, z = nb.xyz()
    a = nb.mul(nb.add(x, nb.mul(z,1.65)), TAU/.033)
    b = nb.mul(nb.sub(x, nb.mul(z,1.65)), TAU/.033)
    wire = nb.smooth(nb.math('MAXIMUM', nb.math('COSINE',a), nb.math('COSINE',b)),
                     .59,.95)
    dust = nb.noise(15,4,.61,seed=1.9)
    oxide = nb.mixc(dust,(.056,.062,.061),(.124,.091,.062))
    return (nb.mixc(wire,(.009,.012,.012),oxide), nb.mixf(wire,.92,.59),
            nb.mul(wire,.56),nb.mul(wire,.24))


def metres(v):
    return tuple(a*STUD for a in v)


def folded(p, surf, size, pos, angle=0, radius=.009, front=None):
    p.box(surf, metres(size), metres(pos), rot=(math.radians(angle),0,0),
          bevel=STUD*radius,seg=1,front_surf=front)


def frame(p,w,h,rail):
    folded(p,'VentFrame',(w,.06,h),(0,0,0),radius=.014,front='VentScreen')
    for s in (-1,1):
        folded(p,'VentFrame',(rail,.10,h),(s*(w-rail)/2,-.08,0),radius=.014)
        folded(p,'VentFrame',(w-2*rail,.10,rail),(0,-.08,s*(h-rail)/2),radius=.014)
        for z in (-1,1):
            p.screw('VentLatch', metres((s*(w-rail)/2,-.13,z*(h-rail)/2)),
                    (0,-1,0),r=.008)


def access_cover():
    p = Prop('F3VentCover','wall',texture_set='F3VentCover',density_class='machine')
    p.tri_limit = 3200
    frame(p,3.80,3.60,.14)
    for side in (-1,1):
        # Inner stile channels carry the ends of all seven angled blades.
        folded(p,'VentChannel',(.06,.145,3.32),(side*1.73,-.1025,0))
    for i in range(-3,4):
        folded(p,'VentBlade',(3.40,.07,.18),(0,-.112,.435*i),-27,radius=.012)
    # Two fixed hinge barrels on left, with zinc pins.
    for z in (-1.05,1.05):
        for offset in (-.09,0,.09):
            p.cyl('VentFrame',.012,.026,metres((-1.83,-.16,z+offset)),
                  seg=12,bevel=.001)
        p.cyl('VentLatch',.006,.088,metres((-1.83,-.16,z)),seg=10,bevel=.0008)
    # Recessed keeper and captive quarter-turn tab on the opposite stile.
    folded(p,'VentChannel',(.122,.024,.32),(1.83,-.142,0))
    for z in (-.114,.114):
        p.screw('VentLatch',metres((1.83,-.154,z)),(0,-1,0),r=.005)
    p.cyl('VentLatch',.016,.010,metres((1.83,-.170,0)),axis='Y',seg=16,bevel=.001)
    folded(p,'VentLatch',(.025,.022,.126),(1.83,-.197,0),radius=.008)
    p.notes[''] = ('Pivot at backing centre. Fit the whole leaf to existing opening. '
                   'Local -Z outward. Preserve existing controls and hinge transform.')
    p.views = [(-12,7),(39,21),(-44,-13)]
    p.detail = ((.531,-.049,0),.26,22,13)
    return p


def ceiling_grille():
    p = Prop('F3CeilingGrille','wall',texture_set='F3CeilingGrille',density_class='machine')
    p.tri_limit = 1550
    frame(p,3,2,.12)
    # Shallow cross-blade register with a pressed centre anti-rattle stiffener.
    for i in range(-5,6):
        folded(p,'VentBlade',(2.76,.092,.037),(0,-.076,i*.15),radius=.006)
    folded(p,'VentChannel',(.075,.031,1.76),(0,-.1375,0))
    for z in (-.75,.75):
        p.screw('VentLatch',metres((0,-.153,z)),(0,-1,0),r=.005)
    p.notes[''] = 'Backing centre datum. Local -Z points down when installed.'
    p.views = [(-13,6),(32,-29),(-35,17)]
    p.detail = ((0,-.042,.21),.296,-18,12)
    return p


def main():
    kit = 'F3_Vents'
    props = [access_cover(),ceiling_grille()]
    if '--review-only' in ARGS:
        return review_export(kit,props)
    specs = {
        'VentFrame': (paint,dict(base=(.215,.246,.214),rough=.51,under=(.21,.085,.047),
                                 chips=.53,grime=.81,rust=.33,streak=.31,chip_scale=12)),
        'VentBlade': (paint,dict(base=(.16,.188,.166),rough=.59,grime=.88,
                                 chips=.45,rust=.29,chip_scale=15)),
        'VentChannel': (metal,dict(base=(.114,.126,.121),rough=.51,tarnish=.9,rust=.37)),
        'VentLatch': (metal,dict(base=(.48,.45,.39),rough=.36,tarnish=.60,rust=.21,pit=.28)),
        'VentScreen': (fly_screen,{}),
    }
    works_kit(kit,props,specs,resolutions={'F3VentCover':(2048,2048),'F3CeilingGrille':(2048,2048)})


if not os.environ.get('BW_NOMAIN'):
    main()
