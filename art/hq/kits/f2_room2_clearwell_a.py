"""BlackWater, Floor 2, Clearwell A. Assemble with art/hq/assemble.py.

Metres in Blender, Z up, front -Y. Fitting schedules and mounting notes use studs.
Use --cycles-review for the inspection rig. The three Handrail props share an
atlas. Rebuild them together with --only. A full build also makes MaterialVariant
maps and proofs. --tiling-only refreshes them on an existing delivery.
"""
from math import pi, sin, cos, radians

KIT = 'F2_Room2_Clearwell_A'


def metres(*coords):
    return tuple(v * STUD for v in coords)


# Column and tank walls

def column():
    p = Prop('Column', 'free', texture_set='Column', density_class='large')
    p.tri_limit = 2501
    # Continuous shell, including the underside reveal. Arrises are 20 mm shutter fillets.
    profile = [(0, 1.25), (15, 1.25), (30.655, 1.25), (30.70, 1.254),
               (30.745, 1.2725), (33.16, 2.48), (33.19, 2.503), (33.2, 2.54),
               (33.2, 3.19), (33.26, 3.25), (34, 3.25)]
    rings = []
    for z, d in profile:
        outline = chamfer([(-d,-d), (d,-d), (d,d), (-d,d)], .02*S)
        rings.append([metres(x, y, z) for x, y in outline])
    faces = loft(p, 'Cast', rings)
    # Leave floor and soffit contacts closed, with a separate low-density cap island.
    bm = p.bm()
    for row, top in ((faces[:8], False), (faces[-8:], True)):
        ring = [f.verts[3 if top else 0] for f in row]
        p._finish_faces([bm.faces.new(ring if top else ring[::-1])], 'Buried')
    p.notes[''] = ('Floor centre. Shaft to 30.7, flare to 33.2, top under slab at 34. '
                   'Stencil on Blender -Y at (0,-1.25,25.75), 1.5 square. Full water at 20.')
    p.views = [(0, 0), (-38, -12), (128, -18)]
    p.detail = (metres(0, -.8, 30.6), 2.44, 31, -29)
    return p


def crosscut(p, heights):
    # Real UV seams without a geometric break in the board / staff.
    b = p.bm()
    for z in heights:
        bmesh.ops.bisect_plane(b, geom=list(b.verts)+list(b.edges)+list(b.faces),
                               plane_co=(0, 0, z*STUD), plane_no=(0, 0, 1), dist=1e-6)
    b.normal_update()


def wall_panel(second=False):
    name = 'WallPanelB' if second else 'WallPanel'
    p = Prop(name, 'free', texture_set=name, density_class='large')
    p.box('WallB' if second else 'WallA', metres(24,.5,34), metres(0,.25,17),
          bevel=.009, seg=2, cull=[(0,1,0)])
    crosscut(p, (31.5,))
    p.notes[''] = ('Floor centre of visible face, Blender -Y into tank. Pitch 24 on X. '
                   'Open back, returns to +Y 0.5. Recess wall Part behind face, water 20, roof 34.')
    p.views = [(0, 0), (-45, 6), (65, -14)]
    p.detail = (metres(4 if second else -4, 0, 20), 2.28, -12, 2)
    return p


def depth_gauge():
    p = Prop('DepthGauge', 'wall', texture_set='DepthGauge')
    p.box('Staff', metres(.6, .04, 21), metres(0, -.02, 10.5), bevel=.0025, seg=2,
          cull=[(0,1,0)])
    crosscut(p, (5.25, 10.5, 15.75))
    for z in (.197, 20.82):
        for x in (-.234, .234):
            pt = metres(x, -.04, z)
            p.lathe('Stud', [(.012,0), (.012,.0017), (.011,.0026), (.008,.0026),
                             (.0078,.004), (.006,.0056), (0,.006)], pt,
                    rot=(pi/2,0,0), seg=20)
            p.box('Slot', (.010, .0006, .0017), (pt[0], pt[1]-.0059, pt[2]),
                  rot=(0, x*z, 0), bevel=.00019, seg=1)
    p.notes[''] = ('Bottom centre of back. Mount at Blender (0,-1.25,0) on a column, '
                   'or flush to wall. 0.1 m divisions, 6.0 m line at 20 studs.')
    p.views = [(0,0), (-28,12), (46,-10)]
    p.detail = (metres(0, -.04, 19.60), .90, 5, 0)
    return p


def staff_ink():
    # Top-down print in staff coordinates. Each alternating bank of bars spans 5 decimetres.
    w, h = 288, 10080
    jobs = [('%.1f' % (i/2), 190, h-i*800, 84, FONTB, 0, 0, 'CENTER')
            for i in range(1, 13)]
    jobs.append(('m', 144, 201, 96, FONTB, 0, 0, 'CENTER'))
    mask = text_raster(w, h, jobs)
    for i in range(63):
        y = h-160*i
        major = i%5 == 0
        length = 103 if major else (92 if i%2 else 68)
        draw_line(mask, (14,y), (length,y), 19 if major else 10)
        if i < 60 and i%5 < 4:
            draw_line(mask, (22,y), (22,y-160), 15)
        if not major:
            draw_line(mask, (251,y), (270,y), 8)
    return to_bpy('SixMetres', mask, 'Non-Color')


# Gallery fittings

def gallery_nut(p, x, y, z, scale=1):
    """Hot-dip washer, chamfered hex and the end of the stud. Seat on a -Y face."""
    def turn(profile, sides):
        p.lathe('Bolt', [(r * STUD * scale, d * STUD * scale) for r, d in profile],
                metres(x, y, z), rot=(pi/2, 0, 0), seg=sides)
    turn([(.063, 0), (.063, .012), (.059, .016), (.034, .016)], 14)
    faces = p.lathe('Bolt', [(r * STUD * scale, d * STUD * scale) for r, d in
                            [(.046, .016), (.046, .052), (.038, .059), (.023, .059)]],
                    metres(x, y, z), rot=(pi/2, 0, 0), seg=6)
    for f in faces:
        f.smooth = False
    turn([(.024, .058), (.024, .076), (.019, .081), (0, .081)], 10)


def gallery_channel(p, a, b, side, inward, along_x=True):
    """Rolled channel. Side is its outer web plane, inward is the sign of the toes."""
    section = [(0, -.02), (.26, -.02), (.26, -.058), (.062, -.067),
               (.031, -.099), (.031, -.741), (.062, -.773), (.26, -.782),
               (.26, -.82), (0, -.82)]
    prof = chamfer([metres(side + inward*d, z) for d, z in section], .002)
    if along_x:
        p.sweep('Zinc', [metres(a, 0, 0), metres(b, 0, 0)], prof=prof_yz_alongX(prof))
    else:
        p.sweep('Zinc', [metres(0, a, 0), metres(0, b, 0)], prof=prof_xz_alongY(prof))


def gallery_knee(p, x):
    # The top plate anchors pass through the ledger web. The lower shoe is
    # independent. Cut the strut vertically at the shoe, horizontally at the I.
    for z, front in ((-.42, -.081), (-4, -.05)):
        p.box('Foot', metres(.92, .05, .80), metres(x, -.025, z), bevel=.0025, seg=2,
              cull=[(0, 1, 0)])
        for dx in (-.32, .32):
            for dz in (-.23, .23):
                gallery_nut(p, x+dx, front, z+dz)
    slope = (4-.82)/(7.32-.05)
    section = roundrect(.26, .30 * math.hypot(1, slope), .024, 2)
    shoe = [metres(x+dx, -.05, -4+dz) for dx, dz in section]
    head = [metres(x+dx, -7.32+dz/slope, -.82) for dx, dz in section]
    loft(p, 'Zinc', [shoe, head])
    # Paired web stiffeners above the strut bearing.
    for sign in (-1, 1):
        p.box('Zinc', metres(.122, .028, .71), metres(x+sign*.076, -7.32, -.42),
              bevel=.001, seg=1)


def gallery_platform(corner):
    name = 'GalleryDeckCorner' if corner else 'GalleryDeck'
    p = Prop(name, 'wall', texture_set=name, density_class='large')
    a, b = (-8, 0) if corner else (-6, 6)
    mid = (a+b)/2
    feet = (mid-2, mid+2) if corner else (-3, 3)
    # One flush 6 mm sheet. Only the walking face gets the positive lozenges.
    plate = p.box('Zinc', metres(b-a, 8, .02), metres(mid, -4, -.01), bevel=.0016)
    p._finish_faces([f for f in plate if f.normal.z > .999], 'CornerPlate' if corner else 'DeckPlate')
    gallery_channel(p, a, b, -8, 1)
    gallery_channel(p, a, b, -.05, -1)
    if corner:
        gallery_channel(p, -7.74, -.31, -8, 1, along_x=False)
        gallery_channel(p, -7.74, -.31, 0, -1, along_x=False)
    for x in feet:
        gallery_knee(p, x)
    # Deep beams over the two knee braces. Shallow joists stop the deck
    # oil-canning between them. The ends butt the channel flange tips.
    joists = [-4] if corner else [-5.86, -4.5, -1.5, 0, 1.5, 4.5, 5.86]
    for x in [*feet, *joists]:
        w, depth = (.155, .80) if x in feet else (.10, .39)
        half = [(w, -.02), (w, -.065), (.039, -.065), (.015, -.089),
                (.015, .049-depth), (.039, .025-depth), (w, .025-depth), (w, -.02-depth)]
        prof = chamfer([metres(xx, zz) for xx, zz in half + [(-u, v) for u, v in reversed(half)]], .0019)
        p.sweep('Zinc', [metres(x, -7.74, 0), metres(x, -.31, 0)], prof=prof_xz_alongY(prof))
        # Welded cleats transfer shear from the joist web to both channel webs.
        # Along Z a sweep's two section coordinates point along +Y and -X.
        sign = 1 if x < mid else -1
        for y, side in ((-7.969, 1), (-.081, -1)):
            cleat = [(.015, 0), (.17, 0), (.17, .025), (.057, .025),
                     (.04, .042), (.04, .44), (.015, .44)]
            section = chamfer([metres(side*dy, -sign*dx) for dx, dy in cleat], .0015)
            p.sweep('Zinc', [metres(x, y, -.317), metres(x, y, -.106)], prof=section)
    # Riveted checker sheet. Heads just proud of the lozenge troughs.
    for x in [*feet, *joists]:
        for y in ((-.16, -2, -4, -6, -7.84) if x in feet else (-.16, -7.84)):
            p.lathe('Bolt', [(r*STUD, z*STUD) for r, z in
                            ((.042, 0), (.040, .004), (.027, .008), (0, .009))],
                    metres(x, y, 0), seg=12)
    # On the elbow the -X and -Y boundaries adjoin walkable decks. Wrap the
    # toe only around the re-entrant corner, leaving both approaches open.
    toe_end = -7.62 if corner else b
    p.box('Yellow', metres(toe_end-a, .035, .5), metres((a+toe_end)/2, -7.6375, .25),
          bevel=.0025)
    if corner:
        p.box('Yellow', metres(.035, .345, .5), metres(-7.6375, -7.8275, .25), bevel=.0025)
        p.notes[''] = ('Deck-top origin at wall intersection X=Y=0, slab [-8,0] on both axes. '
                       'Blender studs: butt GalleryDeck at (-14,0,0) unrotated and (0,-14,0) '
                       'rotated -90 degrees around Z. HandrailCorner centre (-7.9,-7.9,0).')
    else:
        p.notes[''] = ('Blender studs: top centre on wall Y=0, span X +/-6, open web Y=-8, '
                       'Z=-.02 to -.82. Repeat at pitch 12. Place Handrail at (0,-7.9,0).')
    p.views = [(0, 28), (-43, 36), (35, -23)]
    p.detail = (metres(feet[0], -7.16, .04), .75, 35, 51)
    return p


def gallery_deck():
    return gallery_platform(False)


def gallery_deck_corner():
    return gallery_platform(True)


def rail_socket(p, centre, axis, ends, mat='Yellow'):
    """Clamping sleeve with flared lips. Omit the lip inside a branched casting."""
    a, b = ends
    profile = ([(.081, a), (.102, a+.009), (.103, a+.035), (.096, a+.046)]
               if a < -.1 else [(.096, a)])
    if b > .1:
        profile += [(.096, b-.046), (.103, b-.035), (.102, b-.009), (.081, b)]
    elif a < -.2:
        # Tuck the open end of a branch entirely inside the meeting sleeve.
        profile += [(.096, -.057), (.087, 0)]
    else:
        profile.append((.096, b))  # flush half coupling at module boundary
    p.lathe(mat, [metres(r, z) for r, z in profile], metres(*centre), axis=axis, seg=20)


def rail_post(p, x, corner=False):
    # A cast side shoe wraps over the deck edge. Its inner plate plane is
    # precisely Y=-.1. At the corner use the web on the adjacent -X run.
    cx = x-.47 if corner else x
    p.box('Foot', metres(.62, .052, .82), metres(cx, -.126, -.31), bevel=.004)
    for dx in (-.204, .204):
        for z in (-.60, -.20):
            gallery_nut(p, cx+dx, -.152, z, .89)
    length = .86 if corner else .42
    p.box('Foot', metres(length, .265, .10), metres(x+.21-length/2, .0325, .05),
          bevel=.0028)
    p.lathe('Foot', [metres(r, z) for r, z in
                     ((.155, .10), (.152, .122), (.113, .158), (.11, .29), (.118, .303),
                      (.118, .33), (.106, .343), (.08, .343))], metres(x, 0, 0), seg=24)
    gallery_nut(p, x, -.108, .221, .62)
    p.cyl('Yellow', .024, .3*(3.67-.33), metres(x, 0, 2), caps=False, bevel=0, seg=24)
    for z in (1.83, 3.67):
        rail_socket(p, (x, 0, z), 'Z', (-.218, 0 if z > 2 else .218))
        if corner:
            for axis in ('X', 'Y'):
                rail_socket(p, (x, 0, z), axis, (-.247, 0))
            # Rounded outside of the cast elbow. The two sleeves and upright
            # meet inside this socket.
            p.lathe('Yellow', [metres(.104*cos(i*pi/12), .104*sin(i*pi/12))
                               for i in range(-6, 7)], metres(x, 0, z), seg=20)
        else:
            rail_socket(p, (x, 0, z), 'X', (-.227, .227))
        gallery_nut(p, x-.137, -.095, z, .55)
        gallery_nut(p, x, -.095, z-.136, .55)


def gallery_rail(name):
    p = Prop(name, 'free', texture_set='Handrails', density_class='machine')
    corner, end = name == 'HandrailCorner', name == 'HandrailEnd'
    for x in ((0,) if corner or end else (-3, 3)):
        rail_post(p, x, corner)
    for z, mat in ((1.83, 'Yellow'), (3.67, 'Grip')):
        # Butt cuts at module boundaries. Each section carries one half of
        # the split collar so two adjacent modules cannot double up.
        for axis in (('X', 'Y') if corner else ('X',)):
            def at(u):
                return (u, 0, z) if axis == 'X' else (0, u, z)
            cuts = (-1, 0) if end or corner else (-6, -3, 3, 6)
            for start, finish in zip(cuts, cuts[1:]):
                p.sweep(mat, [metres(*at(start)), metres(*at(finish))], .024, seg=24, caps=False)
            rail_socket(p, at(cuts[0]), axis, (0, .145))
            if not (corner or end):
                rail_socket(p, at(6), axis, (-.145, 0))
    if end:
        # Continuously bent tube into the lower rail. Short tangent leads
        # keep the sweep frame normal to the joint on both ends.
        path = [(0, 0, 3.67), (.23, 0, 3.67)]
        for upper in (True, False):
            for i in range(11):
                t = i*pi/20 if upper else pi/2+i*pi/20
                path.append((.28+.28*sin(t), 0, (3.39 if upper else 2.11)+.28*cos(t)))
        path += [(.23, 0, 1.83), (0, 0, 1.83)]
        p.sweep('Grip', [metres(*v) for v in path], .024, seg=20, caps=False)
        p.notes[''] = ('At deck level under end post. Mate at X=-1. Closed return reaches '
                       'X=+.64. Mount against edge channel Y=-.1. Blender studs.')
    elif corner:
        p.notes[''] = ('At deck level under corner post, (-7.9,-7.9,0) on GalleryDeckCorner. '
                       'Legs along -X and -Y. First straight rails centred at (-14.9,-7.9,0) '
                       'and (-7.9,-14.9,0), second rotated -90 degrees about Z. Blender studs.')
    else:
        p.notes[''] = ('Origin on deck level at centre of rail. Blender studs: ends X=+/-6, '
                       'posts X=+/-3, shoe inner face Y=-.1. Repeat every 12 along X.')
    p.views = [(0, 4), (-36, 17), (49, -11)]
    p.detail = (metres(0 if end or corner else -3, 0, 3.67), .39, 42, 24)
    # Distinct chip maps for the two terminations even though both stanchions
    # sit on the local origin and share one paint specification.
    if end:
        p.slots[''] = [('End'+s if s in ('Yellow','Grip') else s) for s in p.slots['']]
    return p


def handrail():
    return gallery_rail('Handrail')


def handrail_corner():
    return gallery_rail('HandrailCorner')


def handrail_end():
    return gallery_rail('HandrailEnd')


# Stairs and ladder


def access_anchor(p, mat, point, normal, scale=1):
    """M16 expansion stud, washer and chamfered hex. Point is the contact plane in studs."""
    q = Vector((0, 0, 1)).rotation_difference(Vector(normal)).to_matrix()
    pos = Vector(metres(*point))
    for n, profile in [(12, [(.061, 0), (.061, .009), (.057, .013), (.043, .013)]),
                       (6, [(.047, .013), (.047, .053), (.040, .060), (0, .060)])]:
        p.lathe(mat, [metres(r * scale, z * scale) for r, z in profile], pos, rot=q, seg=n)


def fixed_ladder():
    p = Prop('FixedLadder', 'wall', texture_set='FixedLadder', density_class='machine')
    p.notes[''] = ('Blender studs. Origin at floor on mounting face Y=0. Stile centres X=+/-0.77, '
                   'Y=-0.6, clear span 1.5 studs (450 mm). Rungs Z=1..24. Deck lip at Z=24, '
                   'grab loops to Z=27.6. Leave a clear exit between the handles.')
    p.views = [(0, 0), (-52, 6), (71, -9)]
    p.detail = (metres(.12, -.4, 23.85), 1.03, 34, 18)
    # Full-width welded bars, with the open ends seated against the inside flats.
    for i in range(1, 25):
        p.cyl('Rung', .0125, .45, metres(0, -.6, i), axis='X', seg=24, caps=False, bevel=0)
    for sign in (-1, 1):
        x = sign * .77
        p.box('LadderFoot', metres(.49, .58, .044), metres(x, -.6, .022), bevel=.002, seg=1)
        for dx in (-.153, .153):
            access_anchor(p, 'LadderBolt', (x + dx, -.6, .044), (0, 0, 1))
        for z in (0, 6, 12, 18):
            low = z or .044
            p.box('Ladder', (.012, .065, (z + 6 - low) * STUD), metres(x, -.6, (z + 6 + low) / 2),
                  bevel=.0016, seg=1)
            # Outboard angle cleats leave the climbing width free.
            yoke = sign * .818
            p.box('LadderFoot', metres(.4, .036, .48), metres(yoke, -.018, z + 5.75),
                  bevel=.002, seg=1, cull=((0, 1, 0),))
            for dx in (-.125, .125):
                access_anchor(p, 'LadderBolt', (yoke + dx, -.036, z + 5.75), (0, -1, 0), .84)
            p.box('Ladder', metres(.056, .66, .195), metres(yoke, -.366, z + 5.75),
                  bevel=.0026, seg=1)
            access_anchor(p, 'LadderBolt', (sign * .846, -.6, z + 5.75), (sign, 0, 0), .9)
        # Swaged sockets carry a return-bent handhold bolted back to its own stem.
        p.lathe('LadderFoot', [metres(r, z) for r, z in
                              [(.116, 23.91), (.116, 24.06), (.088, 24.13), (.064, 24.14)]],
                metres(x, -.6, 0), seg=20)
        radius = .238
        top = 27.6 - .065 - radius
        arc = [metres(x, -.6 + radius * (1 - cos(i*pi/16)), top + radius * sin(i*pi/16))
               for i in range(17)]
        # Extra tangent stations keep the sweep perpendicular through the bends.
        bottom = [metres(x, -.6 + radius * (1 + cos(i*pi/16)), 24.64 - radius * sin(i*pi/16))
                  for i in range(9)]
        loop = [metres(x, -.6, 24.12), metres(x, -.6, top - .05), *arc,
                metres(x, -.124, top - .05), metres(x, -.124, 24.69), *bottom,
                metres(x, -.412, 24.402), metres(x, -.6, 24.402)]
        p.sweep('Rung', loop, .0195, seg=20, caps=False)
    return p


def stair_pans(p):
    """Open transverse bearing flats, narrow underside ties and a folded chequer toe."""
    def strip(surf, profile, d, z):
        section = prof_yz_alongX(chamfer([metres(-y, h) for y, h in profile], .0017))
        p.sweep(surf, [metres(a, -d, z) for a in (-1.75, 1.75)], prof=section, caps=False)

    nose = [(0, 0), (.17, 0), (.17, -.138), (.147, -.138), (.147, -.025), (0, -.025)]
    bar = [(0, 0), (.041, 0), (.041, -.104), (0, -.104)]
    strip('Nosing', nose, -.17, 0)
    # The last rise of the lower flight steps onto concrete, never buried metal.
    for start, level, count in [(0, 0, 20), (16, -12, 5), (20, -12, 19)]:
        for i in range(count):
            d = start + i * .8
            z = level if start == 16 else level - (i + 1) * .6
            for j in range(5):
                strip('Tread', bar, d + .041 + j * .126, z)
            strip('Nosing', nose, d + .63, z)
            for x in (-1.23, -.41, .41, 1.23):
                p.sweep('StairZinc', [metres(x, -d - s, z - .125) for s in (.041, .777)],
                        prof=chamfer(roundrect(.012, .0126, .0015, 1)[::2], .0015))


def stair():
    p = Prop('Stair', 'free', texture_set='Stair', density_class='large')
    note = ('Blender studs relative to top nosing centre, +Z up, down toward -Y. '
            'Set origin at gallery level, 24 above floor. Disable mesh collisions. '
            'Ramp TOP planes between X=-1.75 and +1.75. Flight 1 (Y,Z)=(0,0) to (-16,-12), '
            'landing (-16,-12) to (-20,-12), flight 2 (-20,-12) to (-36,-24). '
            'Both flights have 20 rises of 0.6, pitch 0.8. Landing posts X=+/-1.865, Y=-18. '
            'Allow 0.17 at the gallery cutout for the top angle.')
    p.notes[''] = note
    p.views = [(27, -8), (-69, -7), (110, -15)]
    p.detail = (metres(.22, -17.5, -11.88), 1.82, -20, -10)
    # Outward-facing channels, webs flush against the ends of the pans. Lofting
    # through the pitch changes also mitres both flanges. The toe is cut level.
    profile = chamfer([(0, -1), (.23, -1), (.23, -.955), (.043, -.955),
                       (.043, -.005), (.23, -.005), (.23, .04), (0, .04)], .009)
    for sign in (-1, 1):
        edge = profile if sign > 0 else list(reversed(profile))
        rings = [[metres(sign * (1.75 + x), -d, z + h) for x, h in edge]
                 for d, z in [(0, 0), (16, -12), (20, -12)]]
        rings.append([metres(sign * (1.75 + x), -36 - (h - .06)/.75, -23.94) for x, h in edge])
        loft(p, 'StairZinc', rings)
        x = sign * 1.865
        p.box('StairFoot', metres(.23, .055, 1.04), metres(x, .0275, -.48), bevel=.003, seg=1)
        for z in (-.19, -.76):
            access_anchor(p, 'StairBolt', (x + sign * .018, 0, z), (0, -1, 0))
        for d, length in [(18, .81), (35.22, 1.79)]:
            p.box('StairFoot', metres(.78, length, .06), metres(x, -d, -23.97), bevel=.003, seg=1)
            for dy in (-1, 1):
                for dx in (-.273, .273):
                    access_anchor(p, 'StairBolt', (x + dx, -d + dy*(length/2 - .14), -23.94), (0, 0, 1))
        p.box('StairZinc', metres(.34, .34, 10.6), metres(x, -18, -18.64), bevel=.006)
        p.box('StairFoot', metres(.44, .49, .09), metres(x, -18, -13.385), bevel=.003, seg=1)
        p.sweep('StairZinc', [metres(sign * .58, -18, -13.32), metres(x, -18, -14.85)],
                prof=chamfer([(-.022, -.022), (.022, -.022), (.022, .022), (-.022, .022)], .003),
                caps=False)
    p.box('StairZinc', metres(4.18, .38, .34), metres(0, -18, -13.17), bevel=.005)
    p.part('_Grating', note)
    stair_pans(p)
    p.part('_Guard', note)
    for sign in (-1, 1):
        x = sign * 1.865

        def rail_point(d, h):
            return metres(x, -d, h - .75 * (min(d, 16) + max(d - 20, 0)))

        for h, mat in [(3.67, 'StairGrip'), (1.83, 'StairYellow')]:
            path = [rail_point(d, h) for d in (.1, 15.84, 16, 16.2, 19.8, 20, 20.16, 35.8)]
            p.sweep(mat, path, .024, seg=20, miter=True, caps=False)
            for d, s in [(.1, -1), (35.8, 1)]:
                q = Vector((0, 0, 1)).rotation_difference(Vector((0, -.8*s, -.6*s))).to_matrix()
                p.lathe('StairYellow', [metres(r, z) for r, z in
                                      [(.086, -.028), (.086, .002), (.074, .022), (0, .025)]],
                        rail_point(d, h), rot=q, seg=16)
        for d in (.39, 5.5, 10.6, 15.6, 20.4, 25.5, 30.6, 35.51):
            p.sweep('StairYellow', [rail_point(d, .08), rail_point(d, 3.67)], .024, seg=16, caps=False)
            # Cast-in saddle bottoms follow the slope of the stringer exactly.
            rings = []
            for r, height in [(.11, .04), (.11, .174), (.09, .227), (.079, .236)]:
                ring = []
                for j in range(16):
                    a = j * TAU/16
                    y = r * sin(a)
                    ring.append(Vector(rail_point(d, height)) +
                                Vector(metres(r * cos(a), y, .75*y if height == .04 else 0)))
                rings.append(ring)
            loft(p, 'StairFoot', rings)
            for h in (1.83, 3.67):
                q = Vector((0, 0, 1)).rotation_difference(Vector((0, -.8, -.6))).to_matrix()
                p.lathe('StairYellow', [metres(r, z) for r, z in
                                       [(.079, -.157), (.105, -.135), (.105, .135), (.079, .157)]],
                        rail_point(d, h), rot=q, seg=14)
    return p.main()


# Lighting


def festoon_cable():
    p = Prop('FestoonCable', 'ceiling', texture_set='FestoonCable', density_class='large')
    p.notes[''] = ('Left suspension point at origin. Right point Blender +18 X (Roblox -18 X). '
                   'Clamp the lamp at (9,0,-1.1) in Blender studs, Roblox (-9,-1.1,0). '
                   'For other lamp positions z = -1.1*x*(18-x)/81. Leave clearance for the tied eyes.')

    def strand(x):
        return Vector(metres(x, 0, -1.1*x*(18-x)/81))

    def eye(s):
        # Fold the same rubber flex over a hook. Bring the tail down beside
        # the live strand and take a black nylon strap round the pair.
        base = strand(0 if s == 1 else 18)
        t = Vector((s, 0, -4.4/18)).normalized()
        up = Vector((-s*t.z, 0, abs(t.x)))
        lateral = Vector((0, 1, 0))
        def at(x, h, y=0):
            return base + x*t + h*up + y*lateral
        r = .027
        pts = [at(-r*sin(a), r*(1-cos(a))) for a in (pi*k/16 for k in range(1, 17))]
        pts.extend(at(x, h) for x, h in ((.017,.053),(.038,.047),(.066,.034),(.09,.022),
                                          (.108,.0188),(.131,.019),(.148,.022)))
        hoop = []
        for top in (True, False):
            for k in range(11):
                a = pi*(k/10 + (0 if top else 1))
                hoop.append(at(.119, (.019 if top else .0006) + .00965*sin(a), .00965*cos(a)))
        p.sweep('LtNylon', hoop, closed=True, ref=t, prof=chamfer(
            [(-.00075,-.003),(.00075,-.003),(.00075,.003),(-.00075,.003)], .0003))
        q = Matrix((t, lateral*s, up)).transposed()
        p.box('LtNylon', (.009,.005,.008), at(.119,.016,-.0115), rot=q, bevel=.001)
        p.box('LtNylon', (.006,.0015,.016), at(.119,.027,-.0125), rot=q, bevel=.0004, seg=1)
        return pts

    pts = eye(1)[::-1] + [strand(18*i/48) for i in range(49)] + eye(-1)
    faces = p.sweep('LtJacket', pts, .009, seg=16, ref=(0,1,0))
    for i in range(1, 6):
        for face in faces:
            for e in face.edges:
                if all(abs(v.co.x - .9*i) < .003 for v in e.verts):
                    e.seam = True
    p.views = [(0,-4), (-35,-14), (57,-22)]
    p.detail = ((.062,0,.002), .245, -12, -12)
    return p


def festoon_lamp():
    p = Prop('FestoonLamp', 'ceiling', texture_set='FestoonLamp')
    p.notes[''] = ('Clamp centre on 18 mm festoon cable along X. B22 60 W pear in drop guard. '
                   'Bulb centre at Roblox Y -0.4733 studs. Mask only the glass.')
    # Split saddle, compressed seal, two screw bosses and a ribbed rubber skirt.
    for z in (-.0115, .0115):
        p.box('LtRubber', (.047,.059,.021), (0,0,z), bevel=.005, seg=3)
    p.box('LtJacket', (.042,.054,.002), (0,0,0), bevel=.0006)
    for y in (-.023, .023):
        p.cyl('LtIron', .0032,.0024,(0,y,0), seg=16, bevel=.00045)
        p.screw('LtIron', (0,y,.022), (0,0,1), .0043)
    p.lathe('LtRubber', [(.015,-.089),(.024,-.089),(.026,-.087),(.026,-.079),
                         (.023,-.076),(.020,-.050),(.021,-.045),(.021,-.033),
                         (.019,-.030),(.017,-.028),(.017,-.021)], seg=32)
    for i in range(4):
        p.torus('LtRubber', .0206+.00067*i, .00165, (0,0,-.051-.006*i), seg=28, side=8)
    p.cyl('LtBrass', .0157, .006, (0,0,-.091), seg=28, bevel=.0007)
    bulb = [(0,-.172)] + [(.030*sin(a), -.142-.030*cos(a)) for a in
                          (radians(10*i) for i in range(1,14))]
    bulb.extend([(.0178,-.117),(.0161,-.1144),(.0149,-.112),(.0137,-.109),(.013,-.106),(.0125,-.100),(.0125,-.094)])
    p.lathe('LtPear', bulb, seg=32)
    p.cyl('LtIron', .0275,.009,(0,0,-.083),seg=32,bevel=.0008)
    # Meridians finish in a small open drain ring, never through the bulb.
    for i in range(8):
        a = TAU*i/8 + pi/8
        cage = [(.0265,-.083),(.030,-.084),(.032,-.088),(.039,-.109),(.042,-.132),
                (.042,-.150),(.041,-.160),(.0394,-.1654),(.037,-.170),(.0343,-.1739),
                (.031,-.177),(.0268,-.1798),(.022,-.182),(.0156,-.1843),(.009,-.186)]
        p.sweep('LtWire', [(r*cos(a),r*sin(a),z) for r,z in cage], .00155, seg=10, caps=False)
    for r,z in [(.0408,-.109),(.044,-.149),(.009,-.186)]:
        p.torus('LtWire',r,.00185,(0,0,z),seg=32,side=10)
    p.views = [(0,-6),(-47,-27),(76,-12)]
    p.detail = ((0,0,-.072),.112,18,-17)
    return p


def bulkhead_lamp():
    p = Prop('BulkheadLamp', 'wall', texture_set='BulkheadLamp')
    p.notes[''] = ('Wall at Y=0. Cast oval 0.90 wide x 0.55 high, front -Y. '
                   'Conduit centre at Blender Y -0.09, stub ends Z +0.42 studs. '
                   'Mount light just outside cage, Roblox Z -0.46. Mask only the prismatic lens.')

    def oval(mat, profile, cap=False):
        # Radii and depth from back plate, coaxial flanges facing -Y.
        rings = [[(a*cos(TAU*i/48),-d,b*sin(TAU*i/48)) for i in range(48)]
                 for a,b,d in profile]
        faces = loft(p, mat, rings)
        if cap:
            rim = [f.verts[3] for f in faces[-48:]]
            p._finish_faces([p.bm().faces.new(rim)], mat, smooth=False)

    oval('LtCast', [(.118,.069,0),(.122,.073,.003),(.123,.074,.008),(.119,.070,.011),
                    (.127,.077,.037),(.133,.081,.039),(.135,.0825,.041),
                    (.135,.0825,.045),(.133,.081,.047)])
    oval('LtJacket',[(.131,.080,.047),(.131,.080,.050)])
    oval('LtCast', [(.133,.081,.050),(.135,.0825,.052),(.135,.0825,.058),
                    (.132,.080,.062),(.115,.065,.062),(.112,.063,.059),(.112,.063,.054)])
    oval('LtRubber',[(.113,.064,.057),(.112,.063,.061),(.109,.060,.063)])
    oval('LtPrism',[(.110,.061,.061),(.109,.060,.077),(.106,.057,.090),(.100,.051,.099),
                    (.092,.043,.106),(.081,.033,.109),(.068,.021,.110)], cap=True)
    # Liquid-tight connector with wrench flats, shoulder and conduit stub.
    p.lathe('LtCast',[(.017,.069),(.017,.081),(.016,.084),(.011,.084),(.011,.093)],
            (0,-.027,0),seg=24)
    p.cyl('LtIron',.014,.010,(0,-.027,.089),seg=6,bevel=.001)
    p.cyl('LtWire',.010,.032,(0,-.027,.110),seg=24,bevel=.00065)
    for s in (-1,1):
        for x in (-.053,.053):
            p.bolt('LtIron',(x,-.062,s*.065), (0,-1,0), r=.0046,h=.004)

    # Bowed guard drops into the bezel at both ends of every bar.
    for x in (-.098,-.068,-.034,0,.034,.068,.098):
        z = .072*math.sqrt(1-(x/.123)**2)
        side = [(x,-.060,z),(x,-.097,z)]
        for k in range(1,7):
            a = pi*k/12
            side.append((x,-.097-.027*sin(a),z-.027*(1-cos(a))))
        p.sweep('LtGuard',side + [(x,y,-h) for x,y,h in reversed(side)],.0034,seg=12,caps=False)
    half = [(.125,-.060,0),(.125,-.104,0)]
    half.extend((.099+.026*cos(pi*i/16),-.104-.026*sin(pi*i/16),0) for i in range(1,9))
    p.sweep('LtGuard',half+[(-x,y,z) for x,y,z in reversed(half)],.0042,seg=14,caps=False)
    p.views = [(0,2),(-38,19),(60,-14)]
    p.detail = ((.045,-.098,.019),.153,25,18)
    return p


def lt_glass(nb, fluted=False):
    x, y, z = nb.xyz()
    dust = nb.noise(48, 5, .67)
    if fluted:
        ribs = nb.math('PINGPONG', nb.mul(x, 270), 1)
        bars = nb.math('PINGPONG', nb.mul(z, 175), 1)
        ridge = nb.add(nb.mul(ribs,.74),nb.mul(bars,.26))
        col = nb.mixc(ridge,(.38,.345,.248),(.96,.92,.76))
        h = nb.mul(ridge,.85)
    else:
        heat = nb.smooth(z,-.119,-.094)
        col = nb.mixc(heat,(.98,.861,.638),(.44,.285,.14))
        h = nb.mul(dust,.012)
    col = nb.mixc(nb.smooth(dust,.57,.80,0,.24),col,(.23,.16,.088))
    return nb.scalec(col, nb.smooth(nb.ao(.016),.35,1,.56,1)), nb.mixf(dust,.16,.31),0,h


def lighting_specs():
    return {
        'LtJacket': (rubber,dict(base=(.010,.012,.013))),
        'LtNylon': (rubber,dict(base=(.027,.028,.024))),
        'LtRubber': (rubber,dict(base=(.018,.018,.016))),
        'LtWire': (metal,dict(base=(.40,.39,.345),rough=.43,tarnish=.69,rust=.53,pit=.33)),
        'LtBrass': (metal,dict(base=(.59,.38,.16),tarnish=.63,pit=.28)),
        'LtIron': (metal,dict(base=(.32,.304,.265),rough=.40,tarnish=.56,rust=.63,pit=.37)),
        'LtCast': (paint,dict(base=(.222,.248,.227),under=(.086,.094,.091),bare=(.46,.46,.43),
                              chips=.83,hammer=.68,rust=.06,grime=.84,streak=.58)),
        'LtGuard': (paint,dict(base=(.134,.154,.14),chips=.82,rust=.44,grime=.76)),
        'LtPrism': surface(lt_glass, fluted=True, emissive=1.0, tint=(1,.945,.84)),
        'LtPear': surface(lt_glass, emissive=1.0, tint=(1,.806,.564)),
    }


# Baked surfaces

# All water-exposed finishes use the same head, measured from the tank bottom.
def wet(nb, level, base, scale=1, pour=0):
    col, rough, metalness, relief = base
    n = nb.noise(12, 4, .62, stretch=(.65,.65,2), seed=3.6 + 9.1*pour)
    s = nb.noise(2.8, 6, .64, stretch=(.65,.65,1.9), seed=1.4 + 13.2*pour)
    z = nb.add(level, nb.mul(nb.sub(n,.5), .063))
    sub = nb.smooth(z, 20.04, 19.96)
    film = nb.mul(sub, nb.smooth(s, .25,.78, .27,.86))
    col = nb.mixc(nb.mul(scale,film), col, (.045,.079,.057))
    rough = nb.mixf(sub,rough,nb.mixf(n,.31,.56))
    metalness = nb.mixf(film,metalness,0)
    crust = 0
    for height, width, strength in ((18.16,.09,.39), (19.24,.115,.42),
                                     (19.79,.05,.48), (20,.052,1), (20.54,.087,.35)):
        dz = nb.math('ABSOLUTE', nb.sub(z, height))
        crust = nb.add(crust, nb.smooth(dz,width,.009,0,strength))
    col = nb.mixc(nb.mul(nb.smooth(z,20.02,19.97),nb.smooth(z,19.30,20,.0,.77)),
                  col, (.022,.034,.024))
    col = nb.mixc(nb.mul(crust, nb.smooth(n,.12,.76,.48,1)), col, (.55,.519,.38))
    rough = nb.mixf(crust,rough,.85)
    foot = nb.smooth(nb.add(z, nb.mul(nb.sub(s,.5),1.5)),1.18,.18)
    col = nb.mixc(foot,col,nb.mixc(n,(.013,.024,.019),(.066,.083,.041)))
    silt = nb.smooth(nb.add(z,nb.mul(nb.sub(s,.5),.45)),.26,.035)
    col = nb.mixc(silt,col,nb.mixc(n,(.086,.061,.032),(.21,.165,.084)))
    rough = nb.mixf(silt,rough,.83)
    return col, rough, nb.mixf(nb.add(crust,foot),metalness,0), nb.add(relief,nb.mul(crust,.33))


def concrete(nb, variant=0):
    column_face = variant == 0
    x,y,z = [nb.mul(t,S) for t in nb.xyz()]
    plus = nb.add
    mul = nb.mul
    sub = nb.sub
    def absn(t):
        return nb.math('ABSOLUTE',t)
    def rep(t, pitch):
        return nb.math('PINGPONG', t, pitch*.5)
    # Keep shutter coordinates straight even on the four different column elevations.
    nx,ny,nz = nb.nrm()
    u = nb.mixf(nb.smooth(absn(nx),.45,.7),x,y) if column_face else x
    seed = 3.2 + variant*8.4
    lime = nb.noise(1.45, 7,.66,seed=seed)
    grit = nb.noise(88,3,.64,seed=seed+.1)
    sand = nb.noise(14,5,.64,seed=seed+.2)
    streak = nb.noise(11,5,.61,stretch=(1,1,.043),seed=seed+.7)
    fibre = nb.noise(55,4,.54,stretch=(1,1,.065),dist=.38,seed=seed+1)
    field = nb.smooth(lime,.26,.73)
    col = nb.mixc(field,(.158,.159,.142),(.363,.347,.302))
    col = nb.scalec(col,plus(.425,plus(mul(.57,grit),plus(mul(.37,sand),mul(.22,fibre)))))
    h = plus(mul(.61,grit),plus(mul(sand,.64),mul(fibre,.33)))
    # The stencil gets bare, unpatched concrete. Keep its grain and aggregate.
    if column_face:
        patch = mul(nb.smooth(ny,-.9,-.99),mul(nb.smooth(absn(u),.84,.76),
                                              nb.smooth(absn(sub(z,25.75)),.86,.76)))
        dx = absn(sub(absn(u),.81))
        dz = rep(sub(z,1.5),3)
        joint = nb.math('MINIMUM',rep(u,1.25),absn(sub(z,15)))
        joint = nb.math('MINIMUM', joint, rep(sub(z,15),7.5))
        seams = mul(nb.smooth(z,30.77,30.68),sub(1,patch))
        tie = mul(nb.smooth(z,30.5,30.4),sub(1,patch))
    else:
        dx = rep(sub(u,2),4)
        dz = rep(sub(z,1),2)
        joint = nb.math('MINIMUM',rep(plus(u,4),8),rep(z,4))
        joint = nb.math('MINIMUM',joint,absn(sub(z,.5)))
        seams = tie = nb.smooth(ny,-.45,-.96)
    jag = mul(sub(sand,.5),.023)
    line = mul(seams,nb.smooth(plus(joint,jag),.042,.006))
    ridge = mul(seams,nb.smooth(absn(sub(plus(joint,jag),.045)),.022,.001))
    col = nb.mixc(mul(line,.59),col,(.047,.041,.031))
    col = nb.scalec(col,plus(1,mul(.19,ridge)))
    h = plus(sub(h,mul(1.36,line)),mul(.49,ridge))
    r = plus(nb.math('SQRT',plus(mul(dx,dx),mul(dz,dz))),jag)
    plug = mul(tie,nb.smooth(r,.092,.077))
    lip = mul(tie,nb.smooth(absn(sub(r,.086)),.023,.003))
    col = nb.mixc(plug,col,nb.mixc(sand,(.087,.084,.069),(.26,.255,.234)))
    col = nb.mixc(mul(.76,lip),col,(.035,.037,.028))
    h = sub(sub(h,mul(plug,.98)),mul(lip,.93))
    # Variable entrapped-air voids, coarser porous nests at poorly vibrated lift feet.
    pores = nb.smooth(nb.vor(53),.187,.062)
    if not column_face:
        nest = mul(nb.smooth(lime,.57,.72),nb.smooth(z,6,.68))
        pores = plus(pores,mul(nest,nb.smooth(sand,.37,.57)))
    col = nb.mixc(mul(pores,.88),col,(.032,.03,.022))
    h = sub(h,mul(pores,1.36))
    # Chalk leaches from the wet soffit. Different flow paths on each pour.
    chalk = mul(nb.smooth(streak,.51,.75),nb.smooth(plus(z,mul(sub(lime,.5),8)),23,33))
    if column_face:
        chalk = mul(chalk,sub(1,patch))
    col = nb.mixc(mul(chalk,.83),col,(.66,.643,.545))
    h = plus(h,mul(chalk,.58))
    runs = [(.81,28.5,3.7)] if column_face else (
        [(-10,29,3.8),(-6,23,2), (2,31,6), (10,27,4.7)] if variant == 1 else
        [(-6,31,6.8),(-2,27,2.3),(6,29,5.3),(10,23,1.7)])
    bleed = 0
    wash = nb.noise(26,4,.62,stretch=(1,1,.14),seed=seed+5)
    for a,b,length in runs:
        down = sub(b,z)
        drift = mul(nb.smooth(down,0,1.2),mul(sub(lime,.5),.58))
        deviation = plus(sub(u,a),plus(drift,mul(sub(sand,.5),.062)))
        feather = mul(nb.smooth(down,-.12,.02),nb.smooth(down,length,.16))
        width = nb.smooth(down,0,length,.14+.023*length,.031)
        width = mul(width,nb.smooth(wash,.22,.68,.51,1.26))
        tear = nb.smooth(absn(deviation),width,.009)
        bleed = plus(bleed,mul(feather,tear))
    bleed = mul(bleed,nb.smooth(nx,.94,.99) if column_face else seams)
    stain = nb.mixc(nb.smooth(wash,.31,.65),(.075,.019,.008),(.37,.105,.02))
    col = nb.mixc(mul(bleed,nb.smooth(grit,.23,.63,.47,1)),col,stain)
    col = nb.scalec(col,nb.smooth(nb.ao(.13),.1,1,.49,1))
    return wet(nb,z,(col,nb.mixf(sand,.64,.94),0,h),1.12,pour=variant)


def vitreous(nb, im):
    x,_,z = [nb.mul(t,S) for t in nb.xyz()]
    uv = nb.n('ShaderNodeCombineXYZ',X=nb.add(.5,nb.mul(x,1/.6)),Y=nb.mul(z,1/21))
    black = nb.n('ShaderNodeTexImage','Color',_image=im,_extension='EXTEND',Vector=uv)
    col = nb.mixc(black,(.805,.787,.711),(.006,.007,.006))
    edge = nb.smooth(nb.math('ABSOLUTE',x),.237,.30)
    noise = nb.noise(23,6,.67,dist=.32)
    chips = nb.add(noise,nb.mul(.29,edge))
    ring = nb.smooth(chips,.747,.79)
    bloom = nb.smooth(chips,.794,.829)
    col = nb.mixc(ring,col,(.014,.01,.008))
    col = nb.mixc(bloom,col,nb.mixc(noise,(.12,.032,.008),(.52,.157,.033)))
    col,rr,met,h = wet(nb,z,(col,nb.mixf(ring,.24,.79),0,nb.mul(ring,-.48)),.76)
    # Keep the reference line readable under the calcium deposit at exactly 6 m.
    ink = nb.mul(nb.mul(black,nb.sub(1,ring)),nb.smooth(z,19.73,19.95,0,.93))
    return nb.mixc(ink,col,(.018,.019,.016)),rr,met,h


def steel(nb, finish):
    """Zinc spangle, traffic-polished flats, rolled diamonds and failed paint."""
    x,y,z = [nb.mul(t,S) for t in nb.xyz()]
    stair = finish.startswith('Stair') or finish in ('Tread','Nosing')
    hand = finish.endswith('Grip')
    yellow = hand or finish.endswith('Yellow')
    rusted = finish.endswith(('Foot','Bolt'))
    n = nb.noise(9,5,.64,seed=3.77)
    grain = nb.noise(100,4,.63,seed=8.4)
    bloom = nb.vor(120,'F1','Color')
    variation = nb.add(nb.mul(n,.72),nb.mul(nb.n('ShaderNodeSeparateColor',0,Color=bloom),.28))
    zinc = nb.mixc(variation,(.171,.173,.161),(.55,.584,.589))
    rough = nb.mixf(grain,.37,.61)
    metallic = nb.mixf(n,.64,.91)
    h = nb.add(nb.mul(variation,.13),nb.mul(grain,.11))
    col = zinc
    shadow = nb.sub(1,nb.ao(.035))
    oxide = nb.smooth(n,.584,.717,0,.84 if rusted else .26)
    if rusted:
        oxide = nb.add(oxide,nb.mul(shadow,.89))
    if yellow:
        crown = nb.smooth(nb.nrm()[2],-.16,.74)
        flake = nb.noise(18,7,.67,dist=.39,seed=7.19 if finish.startswith('End') else 2.84)
        wear = nb.add(flake, nb.mul(.193,nb.edge(.003)))
        if hand:
            wear = nb.add(wear,nb.mul(crown,nb.smooth(n,.21,.69,.04,.247)))
        chip = nb.smooth(wear,.671,.70)
        base = nb.mixc(n,(.51,.256,.011),(.95,.622,.054))
        under = nb.mixc(nb.smooth(wear,.615,.653),base,(.155,.122,.06))
        col = nb.mixc(chip,under,zinc)
        metallic = nb.mul(metallic,chip)
        rough = nb.mixf(chip,nb.mixf(grain,.38,.57),.338)
        h = nb.sub(h,nb.mul(chip,.29))
        oxide = nb.mul(chip,nb.smooth(n,.49,.72,0,.78))
    if finish in ('DeckPlate','CornerPlate','Nosing'):
        # Elliptical raised lozenges. Adjacent squares alternate the rolling direction.
        def phase(t):
            return nb.sub(nb.math('FRACT',nb.mul(t,6)),.5)
        u,v = phase(x),phase(y)
        flip = nb.math('FLOORED_MODULO', nb.add(nb.math('FLOOR',nb.mul(x,6)),
                                                nb.math('FLOOR',nb.mul(y,6))),2)
        v = nb.mixf(flip,v,nb.mul(-1,v))
        long = nb.mul(nb.add(u,v),1.16)
        short = nb.mul(nb.sub(u,v),4.35)
        radius = nb.add(nb.mul(long,long),nb.mul(short,short))
        raised = nb.smooth(radius,1.17,.03)
        if finish == 'Nosing':
            # Stop the rolled pattern at the fold. The vertical lip is plain.
            raised = nb.mul(raised,nb.smooth(nb.nrm()[2],.45,.90))
        line = nb.math('ABSOLUTE',x if finish == 'Nosing' else nb.add(y,4))
        if finish == 'CornerPlate':
            # Quarter circle of radius 4 from one straight run into the next.
            radius = nb.math('SQRT',nb.add(nb.math('POWER',nb.add(x,8),2),
                                           nb.math('POWER',nb.add(y,8),2)))
            line = nb.math('ABSOLUTE',nb.sub(radius,4))
        traffic = nb.smooth(line,2.64,.33)
        traffic = nb.mul(traffic,nb.smooth(n,.17,.58,.15,1))
        dirt = nb.mul(nb.sub(1,raised),nb.smooth(n,.21,.79,.12,.62))
        col = nb.mixc(dirt,col,(.036,.03,.018))
        col = nb.mixc(nb.mul(raised,traffic),col,(.58,.59,.54))
        rough = nb.mixf(nb.add(nb.mul(.52,traffic),raised),nb.mixf(n,.5,.81),.26)
        h = nb.add(h,nb.mul(raised,1.58))
        if finish in ('DeckPlate','CornerPlate'):
            runoff = nb.add(y,nb.mul(nb.sub(n,.5),.18))
            drip = nb.smooth(nb.math('ABSOLUTE',nb.add(runoff,7.34)),.15,.014)
            # Runs from ponding against the toe. Under each fixing the zinc
            # disappears first at the edge of the countersink.
            if finish == 'DeckPlate':
                oxide = nb.add(oxide,nb.mul(drip,nb.smooth(grain,.14,.82,.35,1)))
            edge = nb.math('ABSOLUTE',nb.sub(nb.math('ABSOLUTE',nb.add(y,4)),3.84))
            def bolt_row(centres):
                distances = [nb.math('ABSOLUTE',nb.sub(x,k)) for k in centres]
                a = distances[0]
                for b in distances[1:]:
                    a = nb.math('MINIMUM',a,b)
                return a
            corner = finish == 'CornerPlate'
            dx = bolt_row((-6,-4,-2) if corner else (-5.86,-4.5,-3,-1.5,0,1.5,3,4.5,5.86))
            frame = bolt_row((-6,-2) if corner else (-3,3))
            dy = nb.math('PINGPONG',y,1)
            d2 = nb.math('MINIMUM',nb.add(nb.mul(dx,dx),nb.mul(edge,edge)),
                         nb.add(nb.mul(frame,frame),nb.mul(dy,dy)))
            ring = nb.smooth(d2,nb.smooth(grain,.17,.71,.007,.027),.001)
            ring = nb.mul(ring,nb.smooth(n,.34,.62,.18,.92))
            oxide = nb.add(oxide,nb.mul(ring,nb.smooth(n,.25,.66,.34,1)))
            col = nb.scalec(col,nb.mixf(traffic,.78,1.07))
            col = nb.mixc(nb.mul(ring,.84),col,(.065,.039,.019))
    if finish == 'Rung':
        polish = nb.smooth(nb.nrm()[2],-.12,.69)
        col = nb.mixc(polish,col,(.54,.56,.53))
        rough = nb.mixf(polish,rough,.23)
    rust = nb.mixc(nb.smooth(grain,.23,.73),(.082,.021,.007),(.412,.131,.033))
    col = nb.mixc(oxide,col,rust)
    col = nb.mixc(nb.mul(shadow,.78),col,(.034,.025,.016))
    base = (col,nb.mixf(oxide,rough,.87),nb.mixf(oxide,metallic,.035),nb.sub(h,nb.mul(oxide,.21)))
    if stair or finish.startswith('Ladder') or finish == 'Rung':
        return wet(nb,nb.add(z,24) if stair else z,base)
    return base


# -------------------------------------------- Infinite periodic tank finishes
def tile_maps(name, pitch, seed):
    """Bake the height field directly in Blender in top-down MaterialVariant space.
    The lattice wraps at every octave, including elongated shutter grain. Coordinates
    on the circle are also used for the cracks, rings, joints and height derivatives.
    """
    N = 1024
    rng = np.random.default_rng(seed)
    axis = (np.arange(N,dtype=np.float32)+.5)/N
    x, y = axis[None,:], axis[:,None]

    def lattice(nx,ny=None):
        ny = ny or nx
        a = rng.random((ny,nx),dtype=np.float32)
        def indices(scale):
            t = axis*scale
            i = t.astype(int)
            f = t-i.astype(np.float32)
            return i,(i+1)%scale,f*f*(3-2*f)
        u,v,s = indices(nx)
        i,j,t = indices(ny)
        row = a[:,u]*(1-s) + a[:,v]*s
        return row[i]*(1-t[:,None]) + row[j]*t[:,None]

    def delta(a, centre, period=1):
        return (a-centre+.5*period)%period-.5*period

    clouds = .37*lattice(4)+.26*lattice(9)+.19*lattice(23)+.10*lattice(47)+.08*lattice(103)
    grit = rng.random((N,N),dtype=np.float32)
    grit2 = .51*lattice(173)+.29*lattice(318)+.20*grit
    pits = sm(.47*lattice(270)+.53*grit,.846,.932)*sm(grit2,.13,.55)
    value = .50+.36*(clouds-.5)+.22*(grit2-.5)+.125*(grit-.5)-.235*pits
    height = .27*(grit-.5)+.46*(grit2-.5)+.58*(clouds-.5)-.91*pits
    rough = .72+.20*(grit2-.5)+.23*(clouds-.5)+.19*pits
    if name == 'TankFloor':
        # Arcs left by a steel float, patches of silt, evaporation fronts and
        # hairline shrinkage fractures that die out instead of a uniform crazing.
        flow = .65*lattice(26,4)+.35*lattice(119,7)
        film = sm(.52*clouds+.28*flow+.20*grit2,.43,.73)
        value = value*.82+.034*(flow-.5)+.038*film
        height = height*.47+.08*flow
        rough = rough-.244+.32*film
        for u,v,r in ((.039,.38,.145),(.62,.91,.207),(.48,.288,.080),(.22,.75,.108)):
            d = np.hypot(delta(x,u),1.2*delta(y,v)) + .104*(clouds-.5)+.009*(grit2-.5)
            ring = sm(abs(d-r),.007,.0004)*sm(flow,.18,.63)
            water = sm(d,r+.006,r-.025)
            value += .050*ring-.047*water
            height += .12*ring
            rough += .13*ring-.17*water
        # Two nearest periodic nuclei, distorted by multiple scales of aggregate.
        near = np.full_like(value,4)
        second = near.copy()
        px = x+.117*(clouds-.5)+.008*(grit2-.5)
        py = y+.04*(lattice(19)-.5)+.019*(lattice(52)-.5)+.002*grit
        for u,v in rng.random((7,2),dtype=np.float32):
            d = delta(px,u)**2 + delta(py,v)**2
            second = np.minimum(second,np.maximum(near,d))
            near = np.minimum(near,d)
        split = sm(np.sqrt(second)-np.sqrt(near),.0035,.00005)*sm(lattice(6),.37,.62)
        value -= .21*split
        height -= .75*split
        rough += .16*split
        colour = np.stack([value*1.016, value, value*(.963-.095*film)],-1)
    else:
        wall = name == 'TankWall'
        fibre = .29*lattice(410,27)+.37*lattice(96,8)+.34*lattice(212,13)
        # Quarter-tile offset keeps a complete board across the UV seam.
        w,h = (1,.5) if wall else (.25,.5)
        seam = np.minimum(abs(delta(x,w*.21,w)),abs(delta(y,h*.47,h))) * pitch
        joint = sm(seam+.023*(grit2-.5),.039,.006)
        fin = sm(abs(seam-.045),.02,.003)
        if wall:
            radius = np.hypot(delta(x,.46,.5),delta(y,.36,.25))*pitch+.024*(grit2-.5)
            plugs = sm(radius,.094,.071)
            lip = sm(abs(radius-.086),.018,.002)
            value -= .086*plugs+.137*lip
            height -= 1.02*plugs+.85*lip
        value += .103*(fibre-.5)+.033*fin-.123*joint
        height += .29*fibre+.37*fin-1.25*joint
        damp = sm(.55*clouds+.31*lattice(5,3)+.14*grit2,.47,.68)
        if not wall:
            value *= .84-.249*damp
            rough -= .41*damp
        else:
            value += .12*sm(fibre,.62,.77)*damp+.031
        colour = np.stack([value*1.019,value,value*.951],-1)

    # +Y tangent goes toward the *previous* row. Central differences across
    # the wrap use real opposite-edge samples, including the first and last texel.
    scale = 2.1*N/(2000*STUD*pitch)
    du = (np.roll(height,1,1)-np.roll(height,-1,1))*scale
    dv = (np.roll(height,-1,0)-np.roll(height,1,0))*scale
    inv = 1/np.sqrt(du**2+dv**2+1)
    normal = np.stack([du*inv,dv*inv,inv],-1)
    channels = dict(Color=colour,Normal=.5+.5*normal,Roughness=rough,Metalness=np.zeros_like(rough))
    item = dict(studs_per_tile=pitch, output_px=N, maps={}, wrap_delta={})
    for channel, pixels in channels.items():
        if not np.isfinite(pixels).all():
            raise ValueError(name+' '+channel)
        file = 'tiling/'+name+'_'+channel+'.png'
        item['maps'][channel] = file
        to_bpy(name+channel,pixels,'sRGB' if channel == 'Color' else 'Non-Color',
               save=os.path.join(OUT,file))
        # Measure the mean absolute step at each wrap vs ordinary neighbours.
        steps = []
        for ax in (1,0):
            diff = abs(pixels-np.roll(pixels,1,axis=ax))
            steps.append(round(float(diff.take(0,axis=ax).mean()/max(1e-8,diff.mean())),3))
        item['wrap_delta'][channel] = steps
    item['preview'] = 'tiling/'+name+'_2x2.png'
    lit = np.clip((.62+.53*inv+(-.61*du+.44*dv)*inv),.1,1.65)
    proof = np.tile(colour*np.sqrt(lit[...,None]),(2,2,1))
    to_bpy(name+'_2x2',proof,save=os.path.join(OUT,item['preview']))
    log(name,'wrap/mean first differences (U,V)',item['wrap_delta'])
    return item


def tiling():
    os.makedirs(os.path.join(OUT,'tiling'),exist_ok=True)
    return {k:tile_maps(k,size,seed) for k,size,seed in (
        ('TankWall',8,1962), ('TankFloor',12,1974), ('TankSoffit',12,1996))}


def add_tiles():
    path = os.path.join(OUT,'manifest.json')
    with open(path,encoding='utf-8') as f:
        doc = json.load(f)
    assert doc['kit'] == KIT
    doc['tiling'] = tiling()
    with open(path+'.tmp','w',encoding='utf-8') as f:
        json.dump(doc,f,indent=2)
    os.replace(path+'.tmp',path)


# Delivery

SURF_W = {'Buried': .09}
DENSITY_TARGET['rail'] = 200
standard_unwrap = unwrap_and_pack

standard_skyline = skyline


def skyline(rects, W, m):
    """Best-fit decreasing-height shelves for the many equal-width rolled sections.
    Reuse the HQ packer's scale search, rotations and mip gutters. Avoid its quadratic
    search over thousands of steps in the skyline for the grating, bolts and clamps.
    """
    if len(rects) < 500:
        return standard_skyline(rects,W,m)
    import bisect
    places = [None]*len(rects)
    # Maintain remaining shelf widths in order. Keep long narrow strips horizontal.
    rows = []
    top = 0
    side = []   # available shelves beside a particularly broad walking surface
    edge = 0
    side_h = 0
    broad = 0   # height of that surface. The side shelves end here, not at the growing top
    for i in sorted(range(len(rects)),key=lambda i:(min(rects[i]),max(rects[i])), reverse=True):
        a,b = rects[i]
        w,h = max(a,b)+m, min(a,b)+m
        if w > W:
            return None,1e18
        if top == 0 and w*h > .2 and w < W:
            places[i] = (0,0,a<b)
            top,edge,broad = h,w,h
            continue
        if edge and w <= W-edge:
            k = bisect.bisect_left(side,(w,))
            if k < len(side) or side_h+h <= broad:
                if k == len(side):
                    free,y = W-edge,side_h
                    side_h += h
                else:
                    free,y = side.pop(k)
                places[i] = (W-free,y,a<b)
                if free-w > m:
                    bisect.insort(side,(free-w,y))
                continue
        k = bisect.bisect_left(rows,(w,))
        if k == len(rows):
            free, y = W, top
            top += h
            if top > W:
                return None,1e18
        else:
            free, y = rows.pop(k)
        places[i] = (W-free, y, a<b)
        if free-w > m:
            bisect.insort(rows,(free-w,y))
    return places,top


def develop_sections(o, panels):
    """Unroll adjacent long quads of an extrusion across the bevels. Store only
    one UV seam per run and separate changes in scale, such as the tops of treads.
    Every step along U is a true perpendicular distance from one edge to the next.
    """
    me = o.data
    uv = me.uv_layers['Atlas'].data
    groups, strips, joins = [], {}, {}
    for face, weight in panels:
        loops = list(face.loop_indices)
        if len(loops) == 4:
            pts = [me.vertices[i].co for i in face.vertices]
            axes = [pts[(i+1)%4]-pts[i] for i in range(4)]
            i = max(range(4), key=lambda j: axes[j].length)
            if axes[i].length > .082 and (axes[i]+axes[(i+2)%4]).length < .00001:
                edges = tuple(me.loops[loops[j%4]].edge_index for j in (i,i+2))
                strips[face.index] = (loops,pts,i,edges,weight)
                for e in edges:
                    joins.setdefault((e,weight),[]).append(face.index)
                continue
        groups.append((o,loops,weight))
    def next_face(edge,weight):
        return next((f for f in joins[edge,weight] if f in strips),None)
    starts = []
    for face, (_,_,_,edges,w) in strips.items():
        starts += [(face,e) for e in edges if len(joins[e,w]) == 1]
    for face,edge in starts + [(k,s[3][0]) for k,s in strips.items()]:
        col, ids = 0., []
        while face in strips:
            loops,pts,i,edges,w = strips.pop(face)
            if edge == edges[1]:
                i = (i+2)%4
            a,b,c,d = pts[i:]+pts[:i]
            vec = (a-b).normalized()
            if not ids:
                origin = b.copy()
            end = col + (c-b).cross(vec).length
            order = loops[i:]+loops[:i]
            for j,t,s in zip(order,[a,b,c,d],[col,col,end,end]):
                uv[j].uv = (s,(t-origin).dot(vec))
            ids.extend(order)
            col = end
            edge = edges[0] if edge == edges[1] else edges[1]
            face = next_face(edge,w)
        if ids:
            groups.append((o,ids,w))
    return groups


def unwrap_and_pack(objects, output_size, bake_size):
    # Smart Project sews coplanar neighbours back together. Keep the seams at
    # the lift joint, crown and staff divisions to get more height on a square map.
    if objects[0]['prop'] not in ('WallPanel', 'WallPanelB', 'Column', 'DepthGauge', 'Stair',
                                  'Handrail','HandrailCorner','HandrailEnd','GalleryDeck','GalleryDeckCorner'):
        return standard_unwrap(objects, output_size, bake_size)
    units = []
    for o in objects:
        me = o.data
        uv = me.uv_layers['Atlas'].data
        buried, panels = [], []
        for f in me.polygons:
            key = me.materials[f.material_index].name[2:]
            if key == 'Buried':
                buried.append(f.index)
            u = f.normal.orthogonal().normalized()
            v = f.normal.cross(u)
            for i in f.loop_indices:
                pt = me.vertices[me.loops[i].vertex_index].co
                uv[i].uv = (pt.dot(u),pt.dot(v))
            weight = SURF_W.get(key,1)
            if key in ('Nosing','Tread'):
                weight = 1.98 if f.normal.z > .99 else 1
            elif key in ('DeckPlate','CornerPlate'):
                weight = 2.02
            if o.name.startswith(('Stair','GalleryDeck')):
                panels.append((f,weight))
            else:
                units.append((o,list(f.loop_indices),weight))
        if panels:
            units.extend(develop_sections(o,panels))
        o['hidden_faces'] = buried
    scale, places, units, rotated, _, margin = fit_islands(units,output_size)
    for (o,loops,_), coords, (x,y,turn) in zip(units,rotated,places):
        uv = o.data.uv_layers['Atlas'].data
        if turn:
            coords = np.stack([coords[:,1],coords[:,0].max()-coords[:,0]],1)
        for i, q in zip(loops,coords*scale + [x+margin,y+margin]):
            uv[i].uv = q
    return False


standard_bake = bake_set
extra_sets = {}
focus_density = {}


def bake_set(objects,name,bake_size,output_size):
    """A dedicated sheet for the 45 nosings and 220 bearing flats keeps the
    stair a single placeable prop without starving the frame and guard of texels."""
    paths, values = None, {}
    batches = {name:objects}
    if name == 'Stair':
        batches = {name:[o for o in objects if o.name != 'Stair_Grating'],
                   'StairPans':[o for o in objects if o.name == 'Stair_Grating']}
    for atlas, batch in batches.items():
        faces = {}
        for o in batch:
            me = o.data
            if name in ('Stair','GalleryDeck','GalleryDeckCorner'):
                faces[o] = [f.index for f in me.polygons if f.normal.z > .99 and
                            me.materials[f.material_index].name[2:] in ('Tread','Nosing','DeckPlate','CornerPlate')]
        files, density = standard_bake(batch,atlas,bake_size,output_size)
        for o, indices in faces.items():
            if indices:
                d = density[o.name][indices]
                focus_density[o['prop']] = dict(faces=len(d), minimum=round(float(d.min()),3),
                                                 median=round(float(np.median(d)),3))
                log(o.name,'walking faces',focus_density[o['prop']])
        if atlas != name:
            extra_sets[atlas] = dict(bake_px=bake_size,output_px=output_size,maps=files)
        else:
            paths = files
        values.update(density)
    return paths,values


def record_surfaces():
    path = os.path.join(OUT,'manifest.json')
    with open(path,encoding='utf-8') as f:
        doc = json.load(f)
    assert doc['kit'] == KIT
    if extra_sets:
        doc['texture_sets'].update(extra_sets)
        for m in doc['meshes']:
            if m['name'] == 'Stair_Grating':
                m['texture_set'] = 'StairPans'
    for key, d in focus_density.items():
        doc['density'][key]['walking_surface'] = d
    with open(path+'.tmp','w',encoding='utf-8') as f:
        json.dump(doc,f,indent=2)
    os.replace(path+'.tmp',path)


standard_review = review_kit


def review_kit(kit,props,groups):
    # The platform brackets, side shoes and lower flights are below their
    # mounting datum. Lift them clear of the review floor without moving FBX pivots.
    for p in props:
        if p.name == 'Stair' or p.name.startswith('Handrail'):
            up = Vector((0,0,STUD*(24 if p.name == 'Stair' else .72)))
            for o in groups[p.name]:
                o.data.transform(Matrix.Translation(up))
            if p.name == 'Stair':
                p.views = [(27,30),(-69,14),(110,-15)]
                p.detail = (p.detail[0],1.85,-27,39)
            p.detail = (Vector(p.detail[0])+up,*p.detail[1:])
        # The rig has a fixed ten-metre backing. Fit the full 36-stud stair and
        # top ladder brackets inside it in review space only. The orthographic rig
        # tracks the bounds, so projected size and light-to-subject ratios hold.
        if p.name in ('Stair', 'FixedLadder', 'DepthGauge'):
            scale = .21
            for o in groups[p.name]:
                o.data.transform(Matrix.Scale(scale,4))
                o.data.update()
            p.detail = (Vector(p.detail[0])*scale,p.detail[1]*scale,*p.detail[2:])
    SCN.render.use_persistent_data = True
    standard_review(kit,props,groups)


def main():
    if '--tiling-only' in ARGS:
        return add_tiles()
    builders = {'Column':column, 'DepthGauge':depth_gauge, 'WallPanel':wall_panel,
                'WallPanelB':lambda: wall_panel(True),
                'GalleryDeck':gallery_deck, 'GalleryDeckCorner':gallery_deck_corner,
                'Handrail':handrail, 'HandrailCorner':handrail_corner, 'HandrailEnd':handrail_end,
                'FixedLadder':fixed_ladder, 'Stair':stair,
                'FestoonCable':festoon_cable, 'FestoonLamp':festoon_lamp, 'BulkheadLamp':bulkhead_lamp}
    wanted = ARGS[ARGS.index('--only')+1].split(',') if '--only' in ARGS else list(builders)
    props = [builders[name]() for name in wanted]
    for p in props:
        if p.name.startswith('Handrail'):
            p.density_class = 'rail'
    if '--review-only' in ARGS:
        return review_export(KIT,props)
    names = {s for p in props for slots in p.slots.values() for s in slots}
    if '--shape' in ARGS:
        specs = {s:(flat,dict(c=(.45,.45,.45))) for s in names}
    else:
        specs = {'Cast': (concrete,{}), 'WallA':(concrete,dict(variant=1)),
                 'WallB':(concrete,dict(variant=2)), 'Buried':(flat,dict(c=(.18,.18,.17))),
                 'Stud':(metal,dict(base=(.32,.31,.286),rust=.74,pit=.7)),
                 'Slot':(flat,dict(c=(.012,.009,.007)))}
        if 'Staff' in names:
            specs['Staff'] = (vitreous,dict(im=staff_ink()))
        specs.update(lighting_specs())
        for k in names - specs.keys():
            specs[k] = (steel,dict(finish=k))
    sizes = {p.texture_set: (2048,1024) if p.name in ('FestoonLamp','BulkheadLamp')
             else (2048,2048) for p in props}
    run_kit(KIT,props,specs,resolutions=sizes)
    if '--shape' not in ARGS:
        record_surfaces()
    if '--only' not in ARGS and '--shape' not in ARGS:
        add_tiles()


if not os.environ.get('BW_NOMAIN'):
    main()
