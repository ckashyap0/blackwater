# kit-requires: yard_car.py
# kit-requires: yard_truck.py
"""R55 street lamp, twin floodlight column and checkpoint barrier. Car-kit axes, in studs: X right, Y up, -Z front.

Street lamp: origin on the ground under the column, lantern toward -X (the old StreetLamp_R12 model frame).
Floodlight: column origin on the ground, crossarm along Z, light toward +X. FloodHead and FloodLens use the old Housing
part's own frame: the light leaves through -Y.
Barrier: origin on the ground under the arm's hinge, arm toward -X. ArrivalDrive turns every part called BarrierArm
about the hinge, so the whole boom is one mesh.
"""
HINGE = 2.3


def flat(faces):
    for f in faces: f.smooth = False
    return faces


def up(p, surf, prof, at=(0, 0, 0), seg=16, facet=False):
    """Lathe about the vertical. prof is (radius, height)."""
    fs = p.lathe(surf, [(r*STUD, h*STUD) for r, h in prof], V(*at), seg=seg)
    return flat(fs) if facet else fs


def foot(p, surf, half, y, bolt, gus=None):
    """Base plate, four holding-down bolts and gussets."""
    p.bx(surf, (-half, y, -half), (half, y+.09, half), .02, 1)
    for a in (-1, 1):
        for b in (-1, 1): p.bolt('LampBolt', V(a*bolt, y+.09, b*bolt), (0, 0, 1), r=.022, h=.03)
    if gus:
        r0, h = gus
        for a in (-1, 1):
            p.bx(surf, (a*r0, y+.08, -.03), (a*(half-.06), y+.08+h, .03), .01, 1); p.bx(surf, (-.03, y+.08, a*r0), (.03, y+.08+h, a*(half-.06)), .01, 1)


def lamp_pole():
    p = Car('Lamp_Pole', 'floor', texture_set='YardLamps', density_class='machine'); g = 'LampGalv'
    p.bx('LampConcrete', (-.62, -.12, -.62), (.62, .07, .62), .05, 1); foot(p, g, .5, .06, .37, (.24, .32))
    up(p, g, [(.29, .12), (.29, 3.55), (.27, 3.7), (.215, 3.95), (.205, 4.1), (.14, 16.3)], seg=8, facet=True)
    up(p, g, [(.16, 16.2), (.185, 16.22), (.185, 16.62), (.16, 16.66), (.1, 16.7)], seg=12)
    p.bx(g, (-.15, .95, -.315), (.15, 2.35, -.25), .025, 2); p.bx('LampBlack', (-.165, .93, -.285), (.165, 2.37, -.262), .008, 1)   # access door and its shadow gap
    for y in (1.15, 2.15): p.disc_z('LampBolt', (0, y, -.31), [(.035, 0), (.035, .02), (0, .025)], -1, 8)
    p.rod(g, [(0, 16.5, 0), (0, 16.95, 0), (-.03, 17.14, 0), (-.11, 17.32, 0), (-.24, 17.47, 0), (-.41, 17.59, 0), (-.62, 17.66, 0), (-.9, 17.7, 0), (-2.05, 17.71, 0)], .085, 10)
    up(p, g, [(.3, 5.2), (.235, 5.2), (.235, 5.34), (.2, 5.34)][1:], seg=12)                                                  # sign band
    p.views = [(-38, 5), (90, 4), (142, 5)]; p.detail = (V(0, 1.6, 0), 1.6, 20, 8); return p


def lamp_head():
    p = Car('Lamp_Head', 'floor', texture_set='YardLamps', density_class='machine'); g = 'LampCase'; rings = []
    for x, w, h in ((-1.86, .1, .1), (-1.93, .15, .15), (-2.15, .27, .22), (-2.45, .45, .29), (-2.85, .54, .32), (-3.25, .52, .3), (-3.52, .38, .22), (-3.66, .2, .12)):
        arc = [(w*math.cos(t), h*max(math.sin(t), 0)**.8) for t in np.linspace(0, math.pi, 11)]
        rings.append([V(x, 17.44+y, z) for z, y in arc] + [V(x, 17.4, -w*.9), V(x, 17.4, w*.9)])
    b = p.bm(); R = [[b.verts.new(q) for q in r] for r in rings]; n = len(R[0]); fs = []
    for A, B in zip(R, R[1:]): fs += [b.faces.new((A[i], A[(i+1) % n], B[(i+1) % n], B[i])) for i in range(n)]
    fs += [b.faces.new(R[0]), b.faces.new(list(reversed(R[-1])))]; bmesh.ops.recalc_face_normals(b, faces=fs); b.normal_update(); p._finish_faces(fs, g, smooth=True)
    rim = [(-2.9+.74*math.cos(t), 17.4, .5*math.sin(t)) for t in np.linspace(0, TAU, 28, endpoint=False)]
    p.strip('LampBlack', rim, [(-.05, -.04), (.03, -.04), (.03, .04), (-.05, .04)], (0, 1, 0), closed=True)
    for k in range(5): p.bx(g, (-2.62-.13*k-.02, 17.68, -.3), (-2.62-.13*k+.02, 17.82, .3), .012, 1)                           # cooling ribs
    p.lathe('LampCell', [(.085*STUD, 0), (.085*STUD, .12*STUD), (.06*STUD, .17*STUD), (0, .18*STUD)], V(-2.32, 17.68, 0), seg=12)                # photocell
    for z in (-.12, .12): p.bolt('LampBolt', V(-2.02, 17.5, z*1.3), (0, 0, -1), r=.012, h=.02)
    p.views = [(-38, 14), (90, -12), (142, 16)]; p.detail = (V(-2.8, 17.5, 0), 1.2, 30, -10); return p


def lamp_lens():
    p = Car('Lamp_Lens', 'floor', texture_set='YardLamps', density_class='machine'); b = p.bm(); R = []
    for k, y in ((1, 17.41), (.985, 17.33), (.9, 17.25), (.72, 17.19), (.42, 17.155)): R.append([b.verts.new(V(-2.9+.69*k*math.cos(t), y, .45*k*math.sin(t))) for t in np.linspace(0, TAU, 26, endpoint=False)])
    c = b.verts.new(V(-2.9, 17.145, 0)); n = 26; fs = []
    for A, B in zip(R, R[1:]): fs += [b.faces.new((A[i], A[(i+1) % n], B[(i+1) % n], B[i])) for i in range(n)]
    fs += [b.faces.new((R[-1][i], R[-1][(i+1) % n], c)) for i in range(n)]; b.normal_update(); ctr = V(-2.9, 17.5, 0)
    for f in fs:
        if f.normal.dot(f.calc_center_median()-ctr) < 0: f.normal_flip()
    p._finish_faces(fs, 'LampBowl', smooth=True); p.views = [(-38, -20), (90, -30)]; p.detail = (V(-2.9, 17.2, 0), .8, 20, -40); return p


def flood_pole():
    p = Car('Flood_Pole', 'floor', texture_set='YardLamps', density_class='machine'); g = 'FloodSteel'
    b = p.bm(); half = [(.8, -.1), (.8, .42), (.7, .52)]; rings = [[b.verts.new(V(a*w, y, c*w)) for a, c in ((-1, -1), (1, -1), (1, 1), (-1, 1))] for w, y in half]; fs = []
    for A, B in zip(rings, rings[1:]): fs += [b.faces.new((A[i], A[(i+1) % 4], B[(i+1) % 4], B[i])) for i in range(4)]
    fs.append(b.faces.new(rings[-1])); bmesh.ops.recalc_face_normals(b, faces=fs); b.normal_update()
    if fs[-1].normal.z < 0:
        for f in fs: f.normal_flip()
    p._finish_faces(fs, 'LampConcrete', smooth=False)
    foot(p, g, .56, .54, .42, (.27, .5))
    up(p, g, [(.31, .6), (.3, 7.0), (.27, 7.06), (.265, 13.4), (.235, 13.46), (.23, 19.98), (.18, 20.06), (0, 20.09)], seg=12)       # three telescoped tubes
    for y in (7.03, 13.43): up(p, g, [(.3, y-.1), (.325, y-.06), (.325, y+.02), (.27, y+.05)], seg=12)
    p.bx('LampBlack', (-.29, 1.55, -.18), (-.262, 2.95, .18), .006, 1); p.bx(g, (-.33, 1.58, -.155), (-.26, 2.92, .155), .02, 2)
    p.disc_x('LampBolt', (-.32, 2.25, .1), [(.04, 0), (.04, .025), (0, .03)], -1, 8)
    p.bx('FloodBox', (-.2, 4.6, -.6), (.14, 5.45, -.27), .035, 2); p.bx('FloodBox', (-.23, 5.4, -.63), (.17, 5.48, -.25), .02, 1)          # isolator box
    p.rod('LampBlack', [(-.03, 5.4, -.44), (-.03, 5.9, -.42), (-.03, 6.2, -.35), (-.03, 13.3, -.335), (-.03, 19.5, -.29)], .035, 5)
    p.rod('LampBlack', [(-.03, 4.62, -.44), (-.03, 3.5, -.38), (-.03, .62, -.36)], .045, 5)
    for y in (3.0, 9.8, 16.9, 18.8): up(p, 'LampBlack', [(.335, y-.03), (.335, y+.03)], seg=10); up(p, 'LampBlack', [(.335, y+.03), (.25, y+.03)], seg=10)
    for i in range(9): z = .27 if i % 2 else -.27; y = 7.9+1.25*i; p.rod(g, [(.05, y, z*.7), (.05, y, z*2.1)], .035, 5)            # climbing irons
    p.bx(g, (-.13, 19.56, -2.12), (.13, 19.82, 2.12), .025, 2); p.bx(g, (-.3, 19.5, -.33), (-.12, 19.88, .33), .02, 1); p.bx(g, (.12, 19.5, -.33), (.3, 19.88, .33), .02, 1)
    for s in (-1, 1):
        p.bx('LampBlack', (-.115, 19.575, s*2.11), (.115, 19.805, s*2.15), .01, 1)
        for y in (19.58, 19.8): p.bolt('LampBolt', V(.3, y, s*.26), tuple(V(1, 0, 0)), r=.014, h=.018, washer=False)
        p.strip(g, [(.02, 18.7, s*.24), (.02, 19.6, s*1.1)], [(-.03, -.05), (.03, -.05), (.03, .05), (-.03, .05)], (1, 0, 0), caps=True)          # arm braces
    p.views = [(-38, 5), (90, 4), (142, 5)]; p.detail = (V(0, 1.8, 0), 1.8, 60, 10); return p


ARM = (.10, .58)               # the crossarm centre (y, z) in a lamp head frame: arm at y 19.69, head at y 20.0, .5 ahead of it


def flood_head():
    p = Car('Flood_Head', 'floor', texture_set='YardLamps', density_class='machine'); g = 'FloodCase'; rings = []
    for y, w, d in ((-.3, .8, .6), (-.17, .8, .6), (-.14, .76, .56), (.02, .66, .46), (.14, .46, .29), (.17, .4, .24)):
        rings.append([V(x, y, z) for x, z in roundrect(2*w, 2*d, .07, 3)])
    b = p.bm(); R = [[b.verts.new(q) for q in r] for r in rings]; n = len(R[0]); fs = []
    for A, B in zip(R, R[1:]): fs += [b.faces.new((A[i], A[(i+1) % n], B[(i+1) % n], B[i])) for i in range(n)]
    fs += [b.faces.new(R[-1])]
    for w, d, y in ((.7, .5, -.3), (.68, .48, -.2)):                                                                              # turn in behind the glass
        N = [b.verts.new(V(x, y, z)) for x, z in roundrect(2*w, 2*d, .06, 3)]; A = R[0] if y == -.3 else last
        fs += [b.faces.new((A[(i+1) % n], A[i], N[i], N[(i+1) % n])) for i in range(n)]; last = N
    fs.append(b.faces.new(last)); bmesh.ops.recalc_face_normals(b, faces=fs); b.normal_update(); p._finish_faces(fs, g, smooth=True)
    for k in range(9): x = -.56+.14*k; e = .3+.14*(1-abs(k-4)/4); p.bx(g, (x-.018, -.1, -e), (x+.018, .3-.05*abs(k-4)/4, min(e, .2)), .008, 1)     # cooling fins
    for s in (-1, 1):
        p.disc_x('LampBolt', (s*.78, -.08, 0), [(.09, 0), (.09, .08), (.05, .1), (0, .1)], s, 12)
        p.strip(g, [(s*.87, -.1, -.03), (s*.87, .0, .1), (s*.87, ARM[0], ARM[1]+.17), (s*.8, ARM[0], ARM[1]+.17), (s*.3, ARM[0], ARM[1]+.17)], [(-.02, -.07), (.02, -.07), (.02, .07), (-.02, .07)], (0, 1, -.3), caps=True)   # stirrup
        p.bx('LampBolt', (s*.4-.06, -.35, -.64), (s*.4+.06, -.2, -.58), .012, 1)                                                      # glass clips
    p.views = [(-38, 20), (90, -30), (142, 16)]; p.detail = (V(0, 0, 0), 1.3, 30, 30); return p


def flood_lens():
    p = Car('Flood_Lens', 'floor', texture_set='YardLamps', density_class='machine'); p.bx('FloodGlass', (-.69, -.285, -.49), (.69, -.25, .49), .01, 1)
    p.views = [(-38, -40), (90, -40)]; p.detail = (V(0, -.28, 0), .8, 20, -50); return p


def barrier_box():
    p = Car('Barrier_Housing', 'floor', texture_set='YardLamps', density_class='machine'); y_, k = 'BarrierYellow', 'LampBlack'
    p.bx('LampConcrete', (-.86, -.1, -.04), (.86, .13, 1.56), .04, 1); p.bx(k, (-.66, .12, .07), (.66, .3, 1.43), .015, 1)
    p.bx(y_, (-.63, .28, .1), (.63, 2.86, 1.4), .05, 3)
    p.extrude_x(y_, [(-.0, 2.84), (-.0, 2.94), (.72, 3.06), (.78, 3.06), (1.5, 2.94), (1.5, 2.84)], -.72, .72)
    p.bx(k, (-.555, .4, 1.385), (.555, 2.72, 1.405), .006, 1); p.bx(y_, (-.535, .42, 1.39), (.535, 2.7, 1.45), .025, 2)                        # door
    for y in (.75, 2.35): p.rod(k, [(-.57, y-.12, 1.44), (-.57, y+.12, 1.44)], .035, 8)
    p.disc_z('LampBolt', (.4, 1.62, 1.44), [(.07, 0), (.07, .03), (.03, .06), (0, .06)], 1, 12)
    for s in (-1, 1):
        for i in range(6): p.bx(k, (s*.615, 1.78+.12*i, .42), (s*.636, 1.82+.12*i, 1.08), .004, 1); p.bx(y_, (s*.62, 1.82+.12*i, .4), (s*.67, 1.86+.12*i, 1.1), .012, 1)
    p.disc_z(k, (0, HINGE, .11), [(.36, 0), (.36, .03), (.27, .05), (.2, .05), (.2, .0)][:4]+[(0, .05)], -1, 20)                                    # bearing plate
    for a in range(6): t = TAU*a/6; p.disc_z('LampBolt', (.31*math.cos(t), HINGE+.31*math.sin(t), .08), [(.03, 0), (.03, .03), (0, .035)], -1, 6)
    p.rod(k, [(.5, .14, 1.2), (.78, .1, 1.2)], .05, 8)
    p.views = [(-38, 14), (90, 8), (142, 16)]; p.detail = (V(0, 1.6, .8), 1.6, 150, 14); return p


def barrier_arm():
    p = Car('BarrierArm', 'floor', texture_set='YardLamps', density_class='machine'); xs = list(np.linspace(-.7, -17.6, 14)); R = []; b = p.bm()
    size = lambda x: (.21-.07*(-x-.7)/16.9, .105-.035*(-x-.7)/16.9)
    for x in xs:
        h, w = size(x); R.append([b.verts.new(V(x, HINGE+a, -.01+c)) for c, a in roundrect(2*w, 2*h, .05, 2)])
    n = len(R[0]); fs = []
    for A, B in zip(R, R[1:]): fs += [b.faces.new((A[i], A[(i+1) % n], B[(i+1) % n], B[i])) for i in range(n)]
    fs += [b.faces.new(R[0]), b.faces.new(list(reversed(R[-1])))]; bmesh.ops.recalc_face_normals(b, faces=fs); b.normal_update(); p._finish_faces(fs, 'BarrierBoom', smooth=True)
    for s in (-1, 1): p.strip('LampBolt', [(x, HINGE+s*(size(x)[0]+.005), -.01) for x in (-.75, -9, -17.55)], [(-.018, -.055), (.018, -.055), (.018, .055), (-.018, .055)], (0, 1, 0), caps=True)
    for i in range(5):
        x = -2.3-3.6*i
        for s in (-1, 1): p.disc_z('BarrierReflector', (x, HINGE, -.01+s*size(x)[1]), [(.085, -.01), (.085, .025), (.07, .035), (0, .035)], s, 14)
    p.bx('LampBlack', (-17.86, HINGE-.16, -.1), (-17.56, HINGE+.16, .08), .04, 2)
    p.bx('LampBlack', (-1.35, HINGE-.25, -.17), (.62, HINGE+.25, -.115), .02, 1); p.bx('LampBlack', (-1.35, HINGE-.25, .055), (.62, HINGE+.25, .09), .012, 1)            # clamp plates
    p.bx('LampBlack', (-.72, HINGE-.2, -.12), (.6, HINGE+.2, .06), .01, 1)
    for x in (-1.15, -.8): 
        for y in (-.14, .14): p.bolt('LampBolt', V(x, HINGE+y, -.17), tuple(V(0, 0, -1)), r=.014, h=.02)
    p.bx('LampBlack', (.5, HINGE-.36, -.24), (1.2, HINGE+.36, .07), .05, 2); p.disc_z('LampBolt', (0, HINGE, -.17), [(.13, 0), (.13, .06), (.06, .09), (0, .09)], -1, 14)
    p.views = [(-20, 14), (20, 8)]; p.detail = (V(-1.5, HINGE, 0), 1.8, 15, 10); return p


def barrier_rest():
    p = Car('Barrier_Rest', 'floor', texture_set='YardLamps', density_class='machine'); y_ = 'BarrierYellow'
    foot(p, y_, .38, .0, .28, (.14, .22)); up(p, y_, [(.15, .08), (.15, 1.86)], seg=14)
    p.bx(y_, (-.17, 1.84, -.27), (.17, 1.94, .27), .015, 1)
    for s in (-1, 1): p.bx(y_, (-.15, 1.88, s*.2-.03), (.15, 2.56, s*.2+.03), .02, 1)
    p.bx('LampRubber', (-.16, 1.93, -.17), (.16, 2.12, .17), .03, 2); up(p, 'LampBlack', [(.155, .9), (.16, .9), (.16, 1.3), (.155, 1.3)], seg=14)
    p.views = [(-38, 14), (90, 8), (142, 16)]; p.detail = (V(0, 1.4, 0), 1.3, 30, 14); return p


# ------------------------------------------------------------------ surfaces
def outdoor(nb, base, rough=.5, rust=.5, foot_y=.2, foot_h=2.0, zinc=False, streaks=.35):
    """Outdoor steel: faded paint or zinc bloom, rust climbing from the foot, rain streaks, grime in corners."""
    Y = nb.math('DIVIDE', nb.xyz()[2], STUD); n, m, f = nb.noise(5, 7, .66, seed=1.2), nb.noise(28, 7, .7, seed=4.4), nb.noise(150, 4, .6, seed=8)
    col = nb.mixc(n, [c*.74 for c in base], [min(1, c*1.16) for c in base])
    if zinc: sp = nb.vor(55, 'F1', 'Color'); col = nb.mixc(.16, col, nb.n('ShaderNodeHueSaturation', 'Color', Saturation=0.0, Color=sp))
    e = nb.edge(.006, .02, .2); low = nb.smooth(nb.add(Y, nb.mul(nb.sub(m, .5), 1.6)), foot_y+foot_h, foot_y)
    chip = nb.smooth(nb.add(nb.mul(nb.math('MAXIMUM', e, nb.mul(low, .8)), .42), nb.mul(m, .7)), .69, .75)
    ru = nb.math('MAXIMUM', nb.mul(chip, nb.smooth(n, .38, .6)), nb.mul(nb.smooth(nb.add(nb.mul(low, .34), nb.mul(nb.noise(12, 8, .72, seed=14), .8)), .66, .78), rust))
    st = nb.smooth(nb.noise(22, 6, .66, stretch=(1, 1, .05), seed=3.7), .54, .76, 0, streaks); g = nb.math('MAXIMUM', nb.smooth(nb.ao(.05), .84, .35, 0, .85), nb.math('MAXIMUM', st, nb.mul(low, .35)))
    col = nb.mixc(chip, col, (.20, .185, .17)); col = nb.mixc(ru, col, nb.mixc(f, (.15, .055, .022), (.33, .145, .055))); col = nb.mixc(g, col, (.075, .066, .052))
    r = nb.mixf(chip, nb.add(rough, nb.mul(nb.sub(m, .5), .2)), .6); r = nb.mixf(ru, r, .92); r = nb.mixf(g, r, .86)
    return col, r, nb.mul(nb.sub(1, nb.math('MAXIMUM', ru, g)), .35) if zinc else 0.0, nb.add(nb.mul(chip, -.1), nb.add(nb.mul(ru, nb.mul(f, .25)), nb.mul(m, .04)))


def concrete(nb):
    n, m, f = nb.noise(6, 7, .7), nb.noise(40, 7, .7, seed=3), nb.noise(190, 3, .6, seed=6); pit = nb.smooth(nb.vor(60, 'F1', 'Distance'), .16, .08)
    col = nb.mixc(n, (.17, .165, .15), (.30, .29, .265)); col = nb.mixc(nb.mul(pit, .5), col, (.07, .065, .058)); st = nb.smooth(nb.noise(9, 7, .7, seed=9), .55, .75, 0, .7)
    col = nb.mixc(st, col, (.16, .085, .045)); col = nb.mixc(nb.smooth(nb.ao(.08), .85, .4, 0, .75), col, (.06, .06, .045)); return col, .92, 0.0, nb.add(nb.mul(m, .12), nb.add(nb.mul(f, .05), nb.mul(pit, -.3)))


def boom(nb):
    """Red and white bands, sun-faded, scraped along the lower edge where it drops into the post."""
    X = nb.math('DIVIDE', nb.xyz()[0], -STUD); band = nb.smooth(nb.math('PINGPONG', nb.add(X, 40.0), 1.44), .715, .725)
    col, r, m, h = outdoor(nb, (.5, .5, .5), .4, .35, 1.0, .3); base = nb.mixc(band, (.31, .028, .02), (.60, .585, .52))
    n = nb.noise(7, 7, .66, seed=2); base = nb.mixc(nb.smooth(n, .35, .75, 0, .35), base, nb.mixc(band, (.36, .10, .075), (.44, .42, .36)))
    e = nb.edge(.006, .02, .2); mm = nb.noise(30, 7, .72, seed=5); chip = nb.smooth(nb.add(nb.mul(e, .4), nb.mul(mm, .72)), .70, .75); film = nb.smooth(nb.noise(16, 6, .7, stretch=(.3, 1, 1), seed=8), .5, .78, 0, .5)
    base = nb.mixc(film, base, (.12, .10, .078)); base = nb.mixc(chip, base, (.25, .24, .23)); return base, nb.mixf(film, .38, .85), 0.0, nb.mul(chip, -.12)


def bowl(nb, base, glow, ribs, cx, cz, spread):
    """Prismatic glass with the lamp behind it: brightest at the middle, dirty at the edge."""
    x, y, z = nb.xyz(); X, Z = nb.sub(nb.math('DIVIDE', x, -STUD), cx), nb.sub(nb.math('DIVIDE', y, STUD), cz)
    d = nb.math('SQRT', nb.add(nb.mul(nb.mul(X, X), 1/spread[0]**2), nb.mul(nb.mul(Z, Z), 1/spread[1]**2)))
    p = nb.math('DIVIDE', nb.math('PINGPONG', X, ribs), ribs); hot = nb.smooth(d, 1.0, .1); n = nb.noise(24, 6, .66)
    col = nb.mixc(hot, base, glow); col = nb.mixc(nb.mul(p, .3), col, [c*.5 for c in base]); col = nb.mixc(nb.math('MAXIMUM', nb.smooth(nb.ao(.03), .85, .4, 0, .85), nb.mul(nb.smooth(n, .52, .8, 0, .55), nb.sub(1, nb.mul(hot, .6)))), col, (.10, .075, .045))
    return col, .22, 0.0, nb.mul(p, .3)


SURF_W.update({'LampBlack': .7, 'LampConcrete': .7})


def lamp_specs():
    return {'LampGalv': (outdoor, dict(base=(.22, .235, .235), rough=.5, zinc=True)), 'LampCase': (outdoor, dict(base=(.255, .265, .26), rough=.48, rust=.25, foot_y=0, zinc=True)),
            'LampConcrete': (concrete, {}), 'LampBolt': (metal, dict(base=(.30, .29, .27), rough=.45, tarnish=.7, rust=.45, grime=.8)), 'LampBlack': (black_steel, {}), 'LampRubber': (rubber, dict(base=(.022, .022, .022))),
            'LampCell': (fluted, dict(base=(.12, .13, .14), ribs=.004)), 'LampBowl': surface(bowl, base=(.60, .36, .15), glow=(1, .80, .48), ribs=.05, cx=-2.9, cz=0, spread=(.72, .46), emissive=3.0, tint=(1, .70, .38)),
            'FloodSteel': (outdoor, dict(base=(.055, .065, .066), rough=.5, rust=.6, foot_y=.6, foot_h=2.6)), 'FloodCase': (outdoor, dict(base=(.10, .11, .11), rough=.5, rust=.3, foot_y=-5)), 'FloodBox': (outdoor, dict(base=(.18, .205, .19), rough=.45, rust=.5, foot_y=3.6)),
            'FloodGlass': surface(bowl, base=(.46, .27, .12), glow=(1, .80, .50), ribs=.045, cx=0, cz=0, spread=(.66, .34), emissive=3.0, tint=(1, .70, .38)),
            'BarrierYellow': (outdoor, dict(base=(.42, .275, .035), rough=.42, rust=.55, foot_y=.25, foot_h=1.1)), 'BarrierBoom': (boom, {}), 'BarrierReflector': (fluted, dict(base=(.44, .02, .012), ribs=.003))}


L_SHOTS = [('street', (-9, 6, -20), (-1, 9, 0), 40), ('lantern', (-6.8, 15.2, -4.2), (-2.6, 17.4, 0), 50), ('streetfoot', (-2.6, 2.6, -5.2), (0, 1.5, 0), 45), ('flood', (28, 6, -16), (12, 10, 0), 36),
           ('floodhead', (17.5, 17.4, -4.5), (12.2, 19.6, 0), 45), ('floodback', (7.6, 21.6, 4.6), (12.0, 19.6, 0), 45), ('barrier', (14, 5, -14), (18, 1.6, 9), 34), ('box', (31, 3.6, 4), (27.5, 1.6, 10.6), 50)]


def lamps_main():
    props = [lamp_pole(), lamp_head(), lamp_lens(), flood_pole(), flood_head(), flood_lens(), barrier_box(), barrier_arm(), barrier_rest()]
    if '--clay' in ARGS or '--assembled' in ARGS:
        T = lambda x, y, z: Matrix.Translation(V(x, y, z)); basis = lambda a, b, c: Matrix((V(*a)/STUD, V(*b)/STUD, V(*c)/STUD)).transposed()
        # old Housing frame: columns of Ry(-90) Rx(42) in car axes, moved into Blender axes
        c, s = math.cos(math.radians(42)), math.sin(math.radians(42)); ex, ey, ez = (0, 0, 1), (s*-1, c, 0), (-c, -s, 0)
        R = (basis(ex, ey, ez) @ basis((1, 0, 0), (0, 1, 0), (0, 0, 1)).inverted()).to_4x4(); fl = [T(12.5, 20.0, z) @ R for z in (-1.6, 1.6)]
        want = {'Flood_Pole': [T(12, 0, 0)], 'Flood_Head': fl, 'Flood_Lens': fl, 'Barrier_Housing': [T(27, 0, 10)], 'BarrierArm': [T(27, 0, 10)], 'Barrier_Rest': [T(9.4, 0, 10)]}
        return stage(props, want, L_SHOTS, '--clay' in ARGS)
    return run_kit('YardLamps', props, lamp_specs(), resolutions={'YardLamps': (2048, 512) if '--draft' in ARGS else (4096, 2048)})


if not os.environ.get('BW_NOMAIN'):
    lamps_main()
