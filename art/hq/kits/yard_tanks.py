# kit-requires: yard_car.py
# kit-requires: yard_truck.py
# kit-requires: yard_lamps.py
# kit-requires: yard_walls.py
"""R55 yard tanks, basins and perimeter wall. Studs, car axes. Shared pieces the Studio swap repeats.

Pod_Plate: a quarter of one 10 tall ring of a treatment pod, radius 6.5, axis Y, centred on -Z, weld on one edge. Pod_Foot: base flange, anchor chairs, manway and nozzles, goes over the lowest ring.
Pod_Petal: a quarter of the dished top, y 0 where it meets the shell. Pod_Top: its fittings.
Pod_Deck / Pod_Hatch: a quarter of the walkway round a pod, centred on -Z, y 0 is the grating centre. Pod_Hatch has the ladder opening (for Ladder_Cage).
Tank_Gauge: 10 tall, back on z 0, faces -Z. A lit strip up to .42 wide sits between the channels.
Silo_Plate: a quarter of an 8.5 tall ring, radius 4.2. Silo_Foot goes over the lowest ring. Silo_Head sits on top. Tank_Horiz: axis X, centre at the origin, radius 4.25, 20.2 long, feet at y -6.6.
Dig_Wall: 1/16 of a digester wall, radius 16, 15 tall, centred on -Z, footing to radius 17. Dig_Roof: the matching slice of the cone, 5.5 high. Dig_Dome: the gas dome, y 0 at its foot.
Clar_Wall / Clar_Weir: 1/20 of a clarifier wall (inner radius 32, 4.6 tall) and of the launder (radius 29.6, top at 4.1), centred on -Z. Clar_Bridge: 32.9 long from x 0 out to +X, deck top at y 0.
Basin_Wall 8 x 4.6 x 1.4 and Bund_Wall 8 x 2 x .7, centred, y 0 at the bottom, faces both ways.
Fence_A / Fence_B 12.1 x 16.5 x 1 (both faces finished), Fence_Post 16.5 tall, Fence_Cap 24.2 long.
"""
SETS = {'Pod_P': 'YardPod', 'Pod_F': 'YardPod', 'Pod_T': 'YardPod', 'Silo_': 'YardSilo', 'Tank_H': 'YardTankH', 'Fence_B': 'YardFenceB', 'Dig_R': 'YardTankTop', 'Dig_D': 'YardTankTop', 'Clar_B': 'YardTankTop', 'Dig_W': 'YardConcrete', 'Clar_Wa': 'YardConcrete', 'Basin': 'YardConcrete', 'Bund': 'YardConcrete', 'Fence': 'YardFence'}


def tnew(name): return Car(name, 'floor', texture_set=next((v for k, v in SETS.items() if name.startswith(k)), 'YardTankSteel'), density_class='machine')


def pol(r, y, deg):
    """Point at an angle from -Z, turning toward +X."""
    a = math.radians(deg); return (r*math.sin(a), y, -r*math.cos(a))


def ring_part(p, s, prof, half, n=6, mid=0.0):
    """Sweep a (radius, y) outline round part of a circle."""
    r0 = prof[0][0]; ds = sorted({half, -half, half-.25, .25-half} | {half-2*half*i/n for i in range(1, n)}, reverse=True); path = [pol(r0, 0, mid+d) for d in ds]      # a short first and last step keeps the cut ends square
    p.strip(s, path, [(r-r0, -y) for r, y in prof], (0, 1, 0), caps=True)


def radial(p, s, r, y, deg, prof, length):
    """A bar pointing outward. prof is (sideways, up)."""
    a, b = pol(r, y, deg), pol(r+length, y, deg); p.strip(s, [a, b], [(u, -v) for u, v in prof], (0, 1, 0), caps=True)


def boxprof(w, h): return [(-w/2, -h/2), (w/2, -h/2), (w/2, h/2), (-w/2, h/2)]


def bolts_round(p, r, y, n, size=.09, h=.14, surf='TankBolt'):
    for i in range(n): x, _, z = pol(r, 0, 360*(i+.5)/n); up(p, surf, [(size, y), (size, y+h), (0, y+h)], at=(x, 0, z), seg=6, facet=True)


def manway(p, s, r, y, deg, size=1.25):
    """Round door on a short neck, bolted, on its davit arm."""
    for a, w in ((0, size), (.75, size+.3), (.95, size+.3)):
        c0, c1 = pol(r-.3 if a == 0 else r+a, y, deg), pol(r+.8 if a == 0 else r+a+.17, y, deg); disc_between(p, s, c0, c1, w, 24)
    for i in range(16):
        t = TAU*i/16; q = lambda d: tuple(np.array(pol(r+d, y, deg))+np.array((math.cos(math.radians(deg))*math.cos(t)*(size+.15), math.sin(t)*(size+.15), math.sin(math.radians(deg))*math.cos(t)*(size+.15))))
        disc_between(p, 'TankBolt', q(1.1), q(1.24), .075, 6)
    e = np.array((math.cos(math.radians(deg)), 0, math.sin(math.radians(deg)))); o = np.array(pol(1, 0, deg)); c = np.array(pol(r, y, deg))
    p.rod(s, [tuple(c+e*(size+.55)+o*.0+np.array((0, .2, 0))), tuple(c+e*(size+.55)+o*1.0+np.array((0, .2, 0))), tuple(c+e*(size+.5)+o*1.25+np.array((0, size+.5, 0))), tuple(c+e*.0+o*1.3+np.array((0, size+.62, 0))), tuple(c+o*1.2+np.array((0, size+.2, 0)))], .085, 8)
    p.rod('TankBolt', [tuple(c+o*1.12-e*.45), tuple(c+o*1.42-e*.45), tuple(c+o*1.42+e*.45), tuple(c+o*1.12+e*.45)], .05, 6)


def disc_between(p, s, a, b, r, seg=16):
    """Solid drum between two points, edges eased."""
    a, b = np.array(a, float), np.array(b, float); d = b-a; L = np.linalg.norm(d); d /= L; e = min(.02, r*.15, L*.3)
    p.lathe_dir(s, a, d, [(0, 0), (r-e, 0), (r, e), (r, L-e), (r-e, L), (0, L)], seg)


def lathe_dir(self, s, a, d, prof, seg):
    ref = np.array((0, 1, 0)) if abs(d[1]) < .9 else np.array((1, 0, 0)); u = np.cross(d, ref); u /= np.linalg.norm(u); w = np.cross(d, u)
    bm = bmesh.new(); rows = []
    for r, x in prof:
        if r < 1e-6: rows.append([bm.verts.new(V(*(a+d*x)))]); continue
        rows.append([bm.verts.new(V(*(a+d*x+r*(math.cos(TAU*i/seg)*u+math.sin(TAU*i/seg)*w)))) for i in range(seg)])
    for A, B in zip(rows, rows[1:]):
        for i in range(seg):
            j = (i+1) % seg; f = [A[0], B[j], B[i]] if len(A) == 1 else [A[i], A[j], B[0]] if len(B) == 1 else [A[i], A[j], B[j], B[i]]; bm.faces.new(f)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces); me = bpy.data.meshes.new('ld'); bm.to_mesh(me); bm.free()
    o = bpy.data.objects.new('ld', me); bpy.context.scene.collection.objects.link(o); self.take(o, s)


Car.lathe_dir = lathe_dir


def seam(p, s, r, y0, y1, deg, w=.07):
    """Vertical weld bead."""
    a, b = pol(r, y0, deg), pol(r, y1, deg); t = math.radians(deg); p.strip(s, [a, b], [(-w, -.02), (w, -.02), (w*.5, .035), (-w*.5, .035)], (math.sin(t), 0, -math.cos(t)), caps=True)


# ------------------------------------------------------------------ pods
def course_prof(r, h, ring=True, k=1.0):
    a = [(r, 0), (r, .05), (r+.05, .08), (r+.05, .14), (r, .17)]
    if ring: a += [(r, h/2-.12), (r+.3*k, h/2-.12), (r+.3*k, h/2-.3), (r+.36*k, h/2-.3), (r+.36*k, h/2+.0), (r, h/2+.0)]
    return a+[(r, h*.75), (r, h)]


def plate(name, s, r, h, w, k=1.0):
    p = tnew(name); prof = course_prof(r, h, True, k); ring_part(p, s, prof+[(r-.12, h), (r-.12, 0)], 45, 10); seam(p, s, r, .1, h/2-.32, 45, w); seam(p, s, r, h/2, h, 45, w)
    p.views = [(-30, 8)]; p.detail = (V(0, 1, -r), 2.5, -20, 10); return p


def pod_foot():
    p = tnew('Pod_Foot'); s = 'PodShell'; up(p, s, [(6.51, 0), (7.05, 0), (7.05, .14), (6.51, .14)], seg=40)
    for i in range(12):                                                                     # anchor chairs
        d = 15+30*i; radial(p, s, 6.45, 1.25, d, boxprof(.8, .12), .6)
        for e in (-3, 3): radial(p, s, 6.45, .68, d+e, boxprof(.07, 1.08), .52)
        x, _, z = pol(6.82, 0, d); up(p, 'TankBolt', [(.09, .14), (.09, 1.7), (0, 1.72)], at=(x, 0, z), seg=8); up(p, 'TankBolt', [(.17, 1.31), (.17, 1.48), (0, 1.48)], at=(x, 0, z), seg=6, facet=True)
    manway(p, s, 6.5, 3.2, 0)
    for d, y, r in ((52, 2.4, .45), (-40, 7.6, .35)):
        disc_between(p, s, pol(6.2, y, d), pol(7.5, y, d), r, 16)
        for a in (7.35, 7.55): disc_between(p, s, pol(a, y, d), pol(a+.17, y, d), r+.28, 20)
        for i in range(8):
            t = TAU*(i+.5)/8; c = np.array(pol(7.3, y, d)); o = np.array(pol(1, 0, d)); e = np.array((math.cos(math.radians(d)), 0, math.sin(math.radians(d)))); q = c+(r+.16)*(math.cos(t)*e+math.sin(t)*np.array((0, 1, 0))); disc_between(p, 'TankBolt', q, q+o*.5, .055, 6)
    ring_part(p, 'TankPlate', [(6.5, 5.9), (6.54, 5.9), (6.54, 6.4), (6.5, 6.4)], 3.2, 3, -22)     # maker's plate
    p.views = [(-20, 8), (30, 8)]; p.detail = (V(0, 3, -7), 2.4, -30, 12); return p


def pod_petal():
    p = tnew('Pod_Petal'); s = 'PodShell'; R = 6.5; ring_part(p, s, [(R, 0), (R, .04), (R+.06, .08), (R+.06, .16), (R, .2), (R-.12, .2), (R-.12, 0)], 45, 10)
    p.quadgrid(s, [[(R*math.cos(t)*math.sin(math.radians(d)), R*math.sin(t), -R*math.cos(t)*math.cos(math.radians(d))) for d in np.linspace(-45, 45, 11)] for t in np.linspace(.02, math.radians(77), 12)])
    for d in (0, 45):                                                                       # petal welds
        a = math.radians(d); pts = [(R*math.cos(t)*math.sin(a), R*math.sin(t), -R*math.cos(t)*math.cos(a)) for t in np.linspace(.05, 1.32, 9)]
        p.strip(s, pts, [(-.06, -.03), (.06, -.03), (.03, .04), (-.03, .04)], (math.sin(a)*.01+1e-4, 1, -math.cos(a)*.01), caps=True)
    x, _, z = pol(4.4, 0, 22); p.bx(s, (x-.07, 4.6, z-.4), (x+.07, 5.6, z+.4), .02, 1); p.views = [(-30, 20)]; p.detail = (V(0, 4, -5), 4, -30, 25); return p


def pod_top():
    p = tnew('Pod_Top'); s = 'PodShell'
    up(p, s, [(1.7, 6.1), (1.6, 6.32), (1.6, 6.62), (1.95, 6.62), (1.95, 6.78), (1.95, 6.82), (1.95, 6.98), (0, 6.98)], seg=24); bolts_round(p, 1.78, 6.98, 14, .07, .1)
    p.rod(s, [(2.7, 5.6, 0), (2.7, 7.3, 0)]+[(3.3-.6*math.cos(t), 7.3+.6*math.sin(t), 0) for t in np.linspace(.3, math.pi, 7)]+[(3.9, 6.9, 0)], .3, 12); up(p, s, [(.55, 5.75), (.55, 5.95), (.3, 5.95)], at=(2.7, 0, 0), seg=14)
    up(p, s, [(.5, 5.4), (.5, 6.6), (.72, 6.6), (.72, 6.9), (0, 6.9)], at=(-2.6, 0, 1.2), seg=14); p.views = [(-30, 20)]; p.detail = (V(0, 6.6, 0), 3, -30, 25); return p


def pod_deck(hatch=False):
    p = tnew('Pod_Hatch' if hatch else 'Pod_Deck'); s = 'TankFrame'; g = 'TankGrate'; R0, R1 = 6.56, 9.5
    if hatch:
        for sgn in (-1, 1): ring_part(p, g, [(R0, -.06), (R1, -.06), (R1, .1), (R0, .1)], 17.0, 4, sgn*27.8)
        ring_part(p, g, [(9.1, -.06), (R1, -.06), (R1, .1), (9.1, .1)], 10.8, 3)
        for sgn in (-1, 1): radial(p, s, R0, -.18, sgn*10.6, boxprof(.1, .5), 2.6)
        ring_part(p, s, [(9.02, -.42), (9.1, -.42), (9.1, .12), (9.02, .12)], 10.8, 3)
    else: ring_part(p, g, [(R0, -.06), (R1, -.06), (R1, .1), (R0, .1)], 44.8, 10)
    ring_part(p, s, [(R1, -.5), (R1+.24, -.5), (R1+.24, -.44), (R1+.06, -.44), (R1+.06, .08), (R1+.24, .08), (R1+.24, .14), (R1, .14)], 45, 10)          # rim channel, open outward
    ring_part(p, s, [(R0-.06, -.46), (R0+.2, -.46), (R0+.2, -.4), (R0+.02, -.4), (R0+.02, -.07), (R0-.06, -.07)], 45, 10)
    for d in (-33.75, -11.25, 11.25, 33.75):
        radial(p, s, R0, -.26, d, [(-.13, -.17), (.13, -.17), (.13, -.12), (.03, -.12), (.03, .12), (.13, .12), (.13, .17), (-.13, .17), (-.13, .12), (-.03, .12), (-.03, -.12), (-.13, -.12)], 2.95)
    for d in (-33.75, 11.25+22.5):                                                          # knee braces on a wall plate
        p.rod(s, [pol(6.62, -3.1, d), pol(9.2, -.45, d)], .11, 8); radial(p, s, 6.48, -3.0, d, boxprof(.5, 1.0), .1); radial(p, s, 6.5, -3.05, d, boxprof(.06, .6), .5)
    p.views = [(-30, 25), (-30, -20)]; p.detail = (V(0, 0, -8), 3, -30, 25); return p


def gauge():
    p = tnew('Tank_Gauge'); s = 'TankFrame'
    for x in (-1, 1): p.strip(s, [(x*.42, 0, 0), (x*.42, 10, 0)], [(a, -b) for a, b in ((-.12*x, 0), (-.12*x, -.62), (.12*x, -.62), (.12*x, -.55), (-.05*x, -.55), (-.05*x, 0))][::x], (0, 0, 1), caps=True)
    for y in np.arange(.5, 10, 1.0): p.rod('TankBolt', [(-.5, y, -.6), (.5, y, -.6)], .035, 6)
    for y in (.12, 5.0, 9.88): p.bx(s, (-.62, y-.1, -.68), (.62, y+.1, -.0), .015, 1)
    p.bx('TankScale', (.56, .3, -.5), (1.25, 9.7, -.44), .006, 1)
    for y in (1.5, 8.5): p.bx(s, (.5, y-.08, -.44), (1.2, y+.08, -.36), .008, 1)
    p.views = [(-30, 8)]; p.detail = (V(.4, 5, -.5), 1.6, -30, 8); return p


# ------------------------------------------------------------------ silos and horizontal tanks
def silo_foot():
    p = tnew('Silo_Foot'); s = 'SiloShell'; up(p, s, [(4.21, 0), (4.72, 0), (4.72, .12), (4.21, .12)], seg=32)
    for i in range(10):
        d = 18+36*i; radial(p, s, 4.16, .95, d, boxprof(.6, .1), .5)
        for e in (-3.6, 3.6): radial(p, s, 4.16, .52, d+e, boxprof(.06, .8), .44)
        x, _, z = pol(4.47, 0, d); up(p, 'TankBolt', [(.075, .12), (.075, 1.3), (0, 1.32)], at=(x, 0, z), seg=8); up(p, 'TankBolt', [(.14, 1.0), (.14, 1.14), (0, 1.14)], at=(x, 0, z), seg=6, facet=True)
    manway(p, s, 4.2, 2.9, 0, .95)
    disc_between(p, s, pol(3.9, 1.2, 90), pol(5.0, 1.2, 90), .3, 14); disc_between(p, s, pol(4.9, 1.2, 90), pol(5.08, 1.2, 90), .52, 18)
    p.views = [(-20, 8)]; p.detail = (V(0, 2.6, -4.6), 2, -30, 12); return p


def silo_head():
    p = tnew('Silo_Head'); s = 'SiloShell'
    up(p, s, [(4.2, 0), (4.42, .0), (4.42, .18), (4.2, .18), (4.14, .36), (3.6, .72), (2.6, 1.05), (1.4, 1.25), (0, 1.32)], seg=32)
    up(p, s, [(1.0, 1.1), (1.0, 1.55), (1.25, 1.55), (1.25, 1.68), (1.25, 1.72), (1.2, 1.9), (0, 2.0)], at=(0, 0, 0), seg=20); bolts_round(p, 1.12, 1.68, 10, .05, .1)
    up(p, s, [(.55, .6), (.55, 1.5), (.7, 1.5), (.7, 2.9), (.6, 3.05), (0, 3.1)], at=(2.4, 0, 1.4), seg=16)                                          # dust filter
    p.rod(s, [(-2.4, .6, 1.0), (-2.4, 1.7, 1.0), (-2.6, 2.0, 1.0), (-3.0, 2.05, 1.0), (-3.3, 1.75, 1.0)], .2, 10)
    p.views = [(-30, 20)]; p.detail = (V(0, 1.4, 0), 2.6, -30, 25); return p


def tank_horiz():
    p = tnew('Tank_Horiz'); s = 'HorizShell'; R = 4.25; L = 9.4
    end = [(R*math.sin(t), .72*math.cos(t)) for t in np.linspace(0, math.pi/2, 8)]           # dished end
    prof = [(r, -L-d) for r, d in end]; mid = []
    for x in (-L+.05, -3.2, 3.0): mid += [(R, x-.09), (R+.045, x-.05), (R+.045, x+.05), (R, x+.09)]
    p.disc_x(s, (0, 0, 0), prof+mid+[(R, L)]+[(r, L+d) for r, d in reversed(end)], 1, 36)
    for x in (-6, 6):                                                                       # saddles: web, wear plate, foot, strap
        arc = [(R*math.sin(t), -R*math.cos(t)) for t in np.linspace(math.radians(62), math.radians(-62), 13)]; pts = [(-3.2, -6.45), (3.2, -6.45)]+arc
        for d in (-.42, .42): prism_x(p, 'TankFrame', pts, x+d-.06, x+d+.06)
        for z in (-2.9, -1, 1, 2.9): p.bx('TankFrame', (x-.42, -6.45, z-.05), (x+.42, -math.sqrt(R*R-z*z)+.02, z+.05), .008, 1)
        p.strip('TankFrame', [(x, R*1.012*math.sin(t)*1.0, -R*1.012*math.cos(t)) for t in np.linspace(math.radians(-28), math.radians(-152), 13)], [(-.6, -.04), (.6, -.04), (.6, .04), (-.6, .04)], (1, 0, 0), caps=True)
        p.bx('TankFrame', (x-.65, -6.6, -3.45), (x+.65, -6.45, 3.45), .015, 1)
        for z in (-3.2, 3.2): up(p, 'TankBolt', [(.12, -6.45), (.12, -6.28), (0, -6.28)], at=(x+.0, 0, z), seg=6, facet=True)
    up(p, s, [(1.0, 3.9), (1.0, 4.75), (1.32, 4.75), (1.32, 4.9), (1.32, 4.94), (1.32, 5.08), (0, 5.08)], at=(3, 0, 0), seg=24)
    for i in range(12): t = TAU*i/12; up(p, 'TankBolt', [(.07, 5.08), (.07, 5.2), (0, 5.2)], at=(3+1.16*math.cos(t), 0, 1.16*math.sin(t)), seg=6, facet=True)
    p.rod(s, [(-3, 4, 0), (-3, 5.6, 0), (-2.8, 6.0, 0), (-2.35, 6.1, 0), (-2.0, 5.75, 0)], .22, 10); up(p, s, [(.5, 4.1), (.5, 4.32), (.2, 4.32)], at=(-3, 0, 0), seg=14)
    disc_between(p, s, (9.6, -2.9, 0), (10.6, -2.9, 0), .3, 14); disc_between(p, s, (10.45, -2.9, 0), (10.65, -2.9, 0), .55, 18)
    p.views = [(-35, 10), (60, 10)]; p.detail = (V(6, -5, -3), 3, -30, 8); return p


def prism_x(p, s, zy, x0, x1):
    """Flat plate from an outline, z then y."""
    p.extrude_x(s, zy, min(x0, x1), max(x0, x1))


# ------------------------------------------------------------------ digester
def dig_wall():
    p = tnew('Dig_Wall'); s = 'ConcDig'; h = 11.25
    ring_part(p, s, [(15.2, 0), (17, 0), (17, .95), (16.85, 1.1), (16, 1.1), (16, 13.9), (16.28, 14.05), (16.28, 14.85), (16.2, 15), (15.2, 15)], h, 6)
    a = pol(16.0, 1.1, h); t = math.radians(h)                                              # buttress on one side, covers the joint
    p.strip(s, [pol(16.0, 1.0, h), pol(16.0, 13.95, h)], [(-.75, -.2), (.75, -.2), (.6, .5), (-.6, .5)], (math.sin(t), 0, -math.cos(t)), caps=True)
    for y in np.arange(2.2, 13.6, 1.62):                                                    # tension hoops and their anchor blocks
        ring_part(p, 'TankFrame', [(16.0, y-.07), (16.11, y-.07), (16.11, y+.07), (16.0, y+.07)], h, 6)
        q = pol(16.5, y, h); radial(p, 'TankFrame', 16.46, y, h, boxprof(.62, .3), .16)
        for sgn in (-1, 1): r = pol(16.58, y, h+sgn*.62); disc_between(p, 'TankBolt', pol(16.6, y, h+sgn*.62), pol(16.74, y, h+sgn*.62), .08, 6)
    p.views = [(-30, 8)]; p.detail = (V(2.5, 3, -16), 3, -30, 8); return p


def dig_roof():
    p = tnew('Dig_Roof'); s = 'TankRoof'; r0, r1, H = 16.45, 3.2, 4.45; h = 11.25; up3 = lambda r, d, e=0: (r*math.sin(math.radians(d)), (r0-r)/(r0-r1)*H+e, -r*math.cos(math.radians(d)))
    p.quadgrid(s, [[up3(r, d) for d in np.linspace(-h, h, 4)] for r in np.linspace(r0, r1, 6)])
    for d in (-h, -h/3, h/3):                                                               # standing seams
        if d != -h: a, b = up3(r0, d), up3(6.5, d)
        else: a, b = up3(r0, d), up3(r1, d)
        p.strip(s, [a, b], [(-.05, -.02), (.05, -.02), (.05, .2), (-.05, .2)], (0, 1, 0), caps=True)
    ring_part(p, s, [(r0-.05, -.5), (r0+.03, -.5), (r0+.08, .03), (r0-.3, .12)], h, 4); p.views = [(-30, 25)]; p.detail = (V(0, 1, -14), 3, -30, 25); return p


def quadgrid(self, s, rows, down=False):
    bm = bmesh.new(); v = [[bm.verts.new(V(*q)) for q in r] for r in rows]
    for A, B in zip(v, v[1:]):
        for i in range(len(A)-1): bm.faces.new((A[i], A[i+1], B[i+1], B[i]))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    if (sum(f.normal.z for f in bm.faces) < 0) != down: bmesh.ops.reverse_faces(bm, faces=bm.faces)
    me = bpy.data.meshes.new('qg'); bm.to_mesh(me); bm.free(); o = bpy.data.objects.new('qg', me); bpy.context.scene.collection.objects.link(o); self.take(o, s)


Car.quadgrid = quadgrid


def dig_dome():
    p = tnew('Dig_Dome'); s = 'TankRoof'
    up(p, s, [(3.9, -.1), (3.9, .12), (3.5, .12), (3.5, 1.0), (3.75, 1.0), (3.75, 1.14), (3.75, 1.2), (3.6, 1.34), (2.6, 1.75), (1.2, 2.0), (0, 2.05)], seg=32); bolts_round(p, 3.62, 1.14, 24, .06, .12)
    up(p, s, [(.42, 1.8), (.42, 3.2), (.62, 3.2), (.62, 3.36), (.4, 3.36), (.4, 3.9), (.75, 4.0), (.75, 4.15), (0, 4.4)], at=(1.9, 0, 0), seg=16)
    up(p, s, [(.6, 1.7), (.6, 2.4), (.85, 2.4), (.85, 2.7), (0, 2.75)], at=(-1.6, 0, .9), seg=16); p.views = [(-30, 20)]; p.detail = (V(0, 1.6, 0), 4, -30, 25); return p


# ------------------------------------------------------------------ clarifier
def clar_wall():
    p = tnew('Clar_Wall'); s = 'ConcBasin'
    ring_part(p, s, [(32, 0), (33.4, 0), (33.4, 4.0), (33.5, 4.12), (33.5, 4.5), (33.4, 4.6), (32, 4.6)], 9, 5)
    p.views = [(-20, 14), (160, 20)]; p.detail = (V(0, 3.6, -33), 3, -20, 14); return p


def clar_weir():
    p = tnew('Clar_Weir'); s = 'TankWeir'; ring_part(p, 'TankWet', [(29.35, 2.9), (29.85, 2.9), (29.85, 3.6), (29.35, 3.6)], 9, 5); ring_part(p, s, [(29.85, 3.1), (29.9, 3.1), (29.9, 3.85), (29.85, 3.85)], 9, 5)
    n = 16
    for i in range(n): radial(p, s, 29.85, 3.84, -9+18*(i+.5)/n, [(-.28, 0), (.28, 0), (.1, .26), (-.1, .26)], .05)      # V-notches between the teeth
    for d in (-6, 0, 6): radial(p, 'TankBolt', 29.88, 3.4, d, boxprof(.14, .14), .09)
    p.views = [(-20, 20)]; p.detail = (V(0, 3.7, -29.6), 1.6, -20, 20); return p


def clar_bridge():
    p = tnew('Clar_Bridge'); s = 'TankFrame'; L = 32.9
    p.bx('TankGrate', (.1, -.12, -1.4), (L-.1, 0, 1.4), .004, 1)
    for z in (-1.45, 1.45):
        for y in (-.12, -1.5): p.strip(s, [(0, y, z), (L, y, z)], [(a*np.sign(z), -b) for a, b in ((-.12, -.12), (.03, -.12), (.03, .12), (-.02, .12), (-.02, -.07), (-.12, -.07))], (0, 1, 0), caps=True)
        n = 12
        for i in range(n):
            x0, x1 = L*i/n, L*(i+1)/n; p.bx(s, (x0+.02, -1.45, z-.05), (x0+.12, -.15, z+.05), .006, 1); q = ((x0+.07, -1.45, z), (x1+.02, -.2, z)) if i % 2 == 0 else ((x0+.07, -.2, z), (x1+.02, -1.45, z)); p.rod(s, q, .055, 6)
            p.bx(s, (x0-.1, -1.62, z-.03), (x0+.35, -1.25, z+.03), .006, 1)
    for x in np.linspace(.3, L-.3, 12): p.bx(s, (x-.05, -.3, -1.42), (x+.05, -.12, 1.42), .006, 1)
    for i, x in enumerate(np.arange(4, 30, 4.2)):                                           # scraper legs down into the water
        p.rod(s, [(x, -1.4, -.9), (x, -4.6, 0)], .09, 8); p.rod(s, [(x, -1.4, .9), (x, -4.6, 0)], .09, 8)
    p.strip('TankWeir', [(3, -3.25, -2.6), (29, -3.25, -2.6)], [(-.03, -.3), (.03, -.3), (.03, .3), (-.03, .3)], (0, 1, 0), caps=True)
    for x in (4, 12, 20, 28): p.rod(s, [(x, -1.4, -1.45), (x, -3.1, -2.6)], .06, 6)
    p.bx(s, (L-1.5, -1.5, -1.7), (L+.4, -.13, 1.7), .04, 2)                                 # end carriage
    for z in (-1.15, 1.15): p.disc_x('TankDark', (L-.45, -2.0, z), [(.35, 0), (.76, 0), (.8, .05), (.8, .45), (.76, .5), (.35, .5)], 1, 24); p.disc_x('TankBolt', (L-.5, -2.0, z), [(.34, 0), (.34, .62), (.12, .7), (0, .7)], 1, 14)
    p.bx(s, (L-1.6, 0, -.55), (L-.3, .9, .55), .06, 2); p.disc_x(s, (L-3.0, .5, 0), [(0, 0), (.36, .04), (.42, .12), (.42, 1.3), (.46, 1.32), (.46, 1.42), (0, 1.42)], 1, 18)      # gearbox and motor
    up(p, s, [(1.7, -.1), (1.7, .06), (.9, .06), (.9, .5), (.7, .7), (0, .75)], seg=24); bolts_round(p, 1.45, .06, 12, .07, .1)
    p.views = [(-20, 12)]; p.detail = (V(L-2, -.6, -1.4), 3, -30, 14); return p


# ------------------------------------------------------------------ straight walls
def basin_wall():
    p = tnew('Basin_Wall'); s = 'ConcBasin'; p.extrude_x(s, [(-.7, 0), (-.7, 4.0), (-.78, 4.1), (-.78, 4.5), (-.7, 4.6), (.7, 4.6), (.78, 4.5), (.78, 4.1), (.7, 4.0), (.7, 0)], -3.985, 3.985)
    for sgn in (-1, 1):
        for x in (-2.7, 0, 2.7):
            for y in (1.1, 2.9): p.disc_z('ConcHole', (x, y, sgn*.7), [(.075, -.004), (.075, .004), (.055, .004), (.035, .001), (0, .001)], sgn, 10)
    p.views = [(-30, 10)]; p.detail = (V(0, 3.4, -.7), 2.4, -30, 12); return p


def bund_wall():
    p = tnew('Bund_Wall'); s = 'ConcBund'; p.extrude_x(s, [(-.35, 0), (-.35, 1.86), (-.27, 2), (.27, 2), (.35, 1.86), (.35, 0)], -3.99, 3.99); p.views = [(-30, 12)]; p.detail = (V(0, 1.4, -.35), 1.6, -30, 12); return p


def fence(tag, planks):
    p = tnew('Fence_'+tag); s = 'Conc'+tag; W, T = 6.05, .5; y = 0
    for i, h in enumerate(planks):
        e = .035; p.extrude_x(s, [(-T+.07, y), (-T, y+.07), (-T, y+h-.07), (-T+.07, y+h), (T-.07, y+h), (T, y+h-.07), (T, y+.07), (T-.07, y)], -W, W)
        y += h
    for sgn in (-1, 1):
        for x in (-3.6, 3.6):
            for yy in np.cumsum(planks)[:-1:2]: p.disc_z('ConcHole', (x, yy-.6, sgn*T), [(.13, -.004), (.13, .004), (.1, .004), (.06, .001), (0, .001)], sgn, 12)      # filled lifting sockets
    p.views = [(-25, 8)]; p.detail = (V(-2, 4, -.5), 4, -25, 8); return p


def fence_post():
    p = tnew('Fence_Post'); s = 'ConcPost'; p.bx(s, (-.6, 0, -1.2), (.6, 16.2, 1.2), .06, 2); p.bx(s, (-.8, -.02, -1.4), (.8, .7, 1.4), .06, 2)
    p.extrude_x(s, [(-1.32, 16.15), (-1.32, 16.45), (0, 16.8), (1.32, 16.45), (1.32, 16.15)], -.72, .72); p.views = [(-35, 8)]; p.detail = (V(0, 2, -1.2), 2.4, -35, 10); return p


def fence_cap():
    p = tnew('Fence_Cap'); s = 'ConcCap'; prof = [(-.8, 0), (-.8, .28), (0, .52), (.8, .28), (.8, 0), (.68, 0), (.68, .05), (.6, .05), (.6, 0), (-.6, 0), (-.6, .05), (-.68, .05), (-.68, 0)]
    for a, b in ((-12.1, -4.05), (-4.02, 4.02), (4.05, 12.1)): p.extrude_x(s, prof, a, b)
    p.views = [(-30, 16)]; p.detail = (V(4, .3, -.6), 2, -30, 16); return p


# ------------------------------------------------------------------ surfaces
def shellpaint(nb, base, h, rust=.6, chalk=.4, joints=True):
    """Tank paint after thirty wet winters: chalky, washed in long streaks under each ring and joint, rust bleeding out of the welds."""
    col, r, m, b = outdoor(nb, base, .55, rust*.6, -9.0, .5, streaks=.2); Y = nb.math('DIVIDE', nb.xyz()[2], STUD)
    n, k, f = nb.noise(1.5, 7, .68, seed=81), nb.noise(16, 7, .7, seed=82), nb.noise(120, 4, .6, seed=83)
    col = nb.mixc(nb.smooth(n, .42, .72, 0, chalk), col, [min(1, c*1.45+.03) for c in base])
    s = nb.noise(9, 7, .7, stretch=(1, 1, .035), seed=84); fall = nb.math('PINGPONG', nb.add(Y, .0), h/2)                                    # 0 at a joint, highest halfway
    wash = nb.mul(nb.smooth(s, .47, .70), .62); col = nb.mixc(wash, col, [c*.36 for c in base]); run = nb.mul(nb.smooth(nb.noise(13, 6, .7, stretch=(1, 1, .04), seed=85), .57, .72), nb.smooth(nb.math('MODULO', nb.add(Y, h*8), h/2), h*.12, h*.48))
    col = nb.mixc(nb.mul(run, .75), col, (.150, .068, .030)); near = nb.smooth(fall, .55, .06) if joints else 0.0; run = run if joints else nb.mul(run, .5)
    ru = nb.smooth(nb.add(nb.add(nb.mul(n, .45), nb.mul(k, .5)), nb.mul(near, .14)), .66-.06*rust, .72-.06*rust); col = nb.mixc(ru, col, nb.mixc(f, (.095, .036, .016), (.235, .100, .038)))
    col = nb.mixc(nb.smooth(nb.ao(.12), .85, .4, 0, .75), col, (.045, .036, .026)); return col, nb.mixf(ru, r, .93), 0.0, nb.add(b, nb.add(nb.mul(ru, nb.add(.1, nb.mul(f, .22))), nb.mul(n, .12)))


def basinwall(nb, lo=(.105, .103, .092), hi=(.205, .200, .180), water=3.7, algae=.8, lift=2.3):
    """Board-marked concrete: lift line, rust weeping, a green and black band at the water line, white salts under cracks."""
    col, r, m, h = cement(nb, lo, hi, 0.0, .75); x, y, z = nb.xyz(); X, Y = nb.math('DIVIDE', x, -STUD), nb.math('DIVIDE', z, STUD); n, k = nb.noise(2.2, 7, .7, seed=91), nb.noise(18, 7, .7, seed=92)
    bd = nb.smooth(nb.mul(nb.math('PINGPONG', nb.math('DIVIDE', nb.add(Y, 20.0), .46), .5), .46), .02, .006); col = nb.mixc(nb.mul(bd, .35), col, (.05, .048, .04)); h = nb.add(h, nb.mul(bd, -.22))
    lf = nb.smooth(nb.math('ABSOLUTE', nb.sub(nb.math('MODULO', nb.add(Y, lift*8+.02), lift), .02)), .05, .015); col = nb.mixc(nb.mul(lf, .7), col, (.05, .046, .038)); h = nb.add(h, nb.mul(lf, -.5))
    if algae:
        e = nb.add(Y, nb.mul(nb.sub(k, .5), 1.1)); band = nb.mul(nb.smooth(e, water-.9, water-.1), nb.smooth(e, water+.75, water+.2)); col = nb.mixc(nb.mul(band, algae), col, nb.mixc(k, (.018, .024, .012), (.060, .072, .028)))
        foot = nb.smooth(e, 1.0, .0); col = nb.mixc(nb.mul(foot, .75), col, nb.mixc(n, (.030, .034, .020), (.055, .050, .034)))
    salt = nb.mul(nb.smooth(nb.noise(8, 7, .72, stretch=(1, 1, .09), seed=93), .62, .74), nb.smooth(n, .4, .6)); col = nb.mixc(nb.mul(salt, .5), col, (.36, .35, .31))
    weep = nb.smooth(nb.noise(5, 6, .7, stretch=(1, 1, .05), seed=94), .63, .72); return nb.mixc(nb.mul(weep, .55), col, (.135, .065, .030)), r, m, h


def fencewall(nb, lo=(.110, .108, .096), hi=(.215, .210, .190), seed=0):
    """Precast planks: every plank its own shade, black wash from the coping, moss at the foot, hairline cracks."""
    col, r, m, h = cement(nb, lo, hi, 0.0, .5); x, y, z = nb.xyz(); X, Y = nb.math('DIVIDE', x, -STUD), nb.math('DIVIDE', z, STUD); n, k, f = nb.noise(1.1, 7, .7, seed=101+seed), nb.noise(11, 7, .72, seed=102+seed), nb.noise(60, 5, .65, seed=103)
    row = nb.math('FLOOR', nb.math('DIVIDE', Y, 3.3)); tone = nb.n('ShaderNodeTexWhiteNoise', 'Value', Vector=nb.n('ShaderNodeCombineXYZ', X=row, Y=float(seed), Z=2.0)); col = nb.mixc(nb.mul(tone, .3), col, (.10, .096, .082))
    st = nb.mul(nb.smooth(nb.noise(6, 7, .72, stretch=(1, 1, .03), seed=104+seed), .44, .68), nb.smooth(nb.add(Y, nb.mul(n, 7)), 7.0, 19.0)); col = nb.mixc(nb.mul(st, .85), col, (.034, .034, .028))
    e = nb.add(Y, nb.mul(nb.sub(k, .5), 3.4)); col = nb.mixc(nb.mul(nb.smooth(e, 3.0, .6), .8), col, nb.mixc(f, (.024, .030, .014), (.075, .082, .034)))
    ck = nb.mul(nb.smooth(nb.vor(1.4, 'DISTANCE_TO_EDGE', 'Distance'), .010, .003), nb.smooth(n, .60, .70)); col = nb.mixc(nb.mul(ck, .45), col, (.03, .028, .024)); h = nb.add(h, nb.mul(ck, -.25))
    salt = nb.smooth(nb.noise(7, 7, .72, stretch=(1, 1, .12), seed=105+seed), .64, .75); return nb.mixc(nb.mul(salt, .4), col, (.35, .34, .30)), r, m, h


def grating(nb):
    """Open steel floor: bearing bars and cross rods with dark gaps. Read from the top and from below."""
    col, r, m, h = outdoor(nb, (.066, .070, .070), .55, .55, -9.0, .5, zinc=True); x, y, _ = nb.xyz(); X, Y = nb.math('DIVIDE', x, -STUD), nb.math('DIVIDE', y, STUD)
    bar = nb.smooth(nb.mul(nb.math('PINGPONG', nb.math('DIVIDE', X, .2), .5), .2), .030, .042); rod = nb.smooth(nb.mul(nb.math('PINGPONG', nb.math('DIVIDE', Y, .62), .5), .62), .030, .045)
    gap = nb.mul(bar, rod); return nb.mixc(gap, col, (.006, .006, .006)), nb.mixf(gap, r, .95), nb.mul(m, nb.sub(1.0, gap)), nb.add(h, nb.mul(gap, -1.2))


def scaleboard(nb):
    """Cream board with a black tick every half stud, longer on the stud."""
    col, r, m, h = outdoor(nb, (.42, .40, .33), .5, .5, -9.0, .5, streaks=.5); x, _, z = nb.xyz(); X, Y = nb.math('DIVIDE', x, -STUD), nb.math('DIVIDE', z, STUD); t = lambda s, w: nb.smooth(nb.mul(nb.math('PINGPONG', nb.math('DIVIDE', Y, s), .5), s), w, w*.6)
    ink = nb.math('MAXIMUM', nb.mul(t(1.0, .035), nb.math('LESS_THAN', X, 1.08)), nb.mul(t(.25, .02), nb.math('LESS_THAN', X, .78))); return nb.mixc(nb.mul(ink, .92), col, (.02, .02, .018)), r, m, h


SURF_W.update({'TankFrame': .8, 'TankBolt': .7, 'TankDark': .5, 'ConcHole': .5, 'TankWet': .5, 'TankRoof': .7})


def tank_specs():
    return {'PodShell': (shellpaint, dict(base=(.150, .162, .158), h=10.0, rust=.6)), 'SiloShell': (shellpaint, dict(base=(.330, .318, .270), h=8.5, rust=.55, chalk=.3)),
            'HorizShell': (shellpaint, dict(base=(.330, .318, .270), h=60.0, rust=.75, chalk=.3, joints=False)), 'TankFrame': (pipelike, dict(base=(.036, .042, .045), rust=.6)), 'TankRoof': (pipelike, dict(base=(.085, .098, .092), rust=.45)), 'TankWeir': (outdoor, dict(base=(.12, .125, .12), rough=.5, rust=.7, foot_y=-9.0, foot_h=.5, zinc=True)),
            'TankWet': (basinwall, dict(lo=(.05, .052, .04), hi=(.10, .10, .078), water=3.4)), 'TankGrate': (grating, {}), 'TankScale': (scaleboard, {}), 'TankPlate': (metal, dict(base=(.16, .13, .075), rough=.45, tarnish=.6, rust=.3, grime=.7)), 'TankDark': (black_steel, {}),
            'TankBolt': (metal, dict(base=(.16, .15, .135), rough=.55, tarnish=.8, rust=.8, grime=.8)), 'ConcHole': (cement, dict(lo=(.06, .058, .05), hi=(.12, .115, .10))),
            'ConcDig': (basinwall, dict(lo=(.115, .112, .098), hi=(.215, .208, .185), algae=0, lift=3.24)), 'ConcBasin': (basinwall, {}), 'ConcBund': (basinwall, dict(water=-3.0, algae=.6, lift=9.0)),
            'ConcA': (fencewall, {}), 'ConcB': (fencewall, dict(seed=7)), 'ConcPost': (fencewall, dict(lo=(.095, .093, .082), hi=(.19, .185, .165), seed=3)), 'ConcCap': (cement, dict(lo=(.085, .084, .072), hi=(.19, .185, .16), stain=.8))}


def pipelike(nb, base, rust=.5):
    """Dark structural paint with patches of rust. Same recipe as the pipe racks."""
    col, r, m, h = outdoor(nb, base, .5, rust, -9.0, .5, streaks=.15); n, k, f = nb.noise(3.2, 7, .68, seed=21), nb.noise(26, 7, .7, seed=23), nb.noise(140, 4, .6, seed=8)
    ru = nb.smooth(nb.add(nb.mul(n, .62), nb.mul(k, .4)), .66-.08*rust, .74-.08*rust); return nb.mixc(ru, col, nb.mixc(f, (.12, .043, .018), (.27, .115, .042))), nb.mixf(ru, r, .93), 0.0, nb.add(h, nb.mul(ru, nb.add(.12, nb.mul(f, .25))))


K_SHOTS = [('pods', (-26, 14, -44), (0, 22, 0), 34), ('podfoot', (-9, 5, -17), (0, 4, -4), 42), ('deck', (-11, 27, -20), (0, 24, -5), 44), ('silo', (28, 7, -22), (36, 9, 0), 40), ('horiz', (44, 8, -20), (58, 5, 0), 40), ('dig', (74, 9, -40), (92, 10, -10), 38), ('clar', (-60, 14, -52), (-44, 1, -28), 40), ('basin', (4, 6, -44), (12, 2.4, -36), 42), ('fence', (30, 7, -66), (48, 8, -44), 36)]


def tanks_main():
    props = [plate('Pod_Plate', 'PodShell', 6.5, 10, .07), pod_foot(), pod_petal(), pod_top(), pod_deck(), pod_deck(True), gauge(), plate('Silo_Plate', 'SiloShell', 4.2, 8.5, .05, .5), silo_foot(), silo_head(), tank_horiz(), dig_wall(), dig_roof(), dig_dome(), clar_wall(), clar_weir(), clar_bridge(), basin_wall(), bund_wall(),
             fence('A', (3.3,)*5), fence('B', (3.3, 1.65, 3.3, 3.3, 1.65, 3.3)), fence_post(), fence_cap()]
    if '--only' in ARGS: props = [p for p in props if p.texture_set in ARGS[ARGS.index('--only')+1].split(',')]
    if '--shape' in ARGS: return run_kit('YardTanks', props, tank_specs())
    if '--clay' in ARGS or '--assembled' in ARGS:
        T = lambda x, y, z=0: Matrix.Translation(V(x, y, z)); R = lambda d: Matrix.Rotation(math.radians(d), 4, 'Z'); want = {}
        add = lambda n, *m: want.setdefault(n, []).extend(m)
        add('Pod_Foot', T(0, 0)); add('Pod_Plate', *[T(0, 10*i) @ R(35*i+90*q) for i in range(4) for q in range(4)]); add('Pod_Petal', *[T(0, 40) @ R(90*q) for q in range(4)]); add('Pod_Top', T(0, 40)); add('Pod_Deck', *[T(0, 24) @ R(a) for a in (90, 180, 270)]); add('Pod_Hatch', T(0, 24)); add('Tank_Gauge', *[T(0, 10*i) @ R(-40) @ T(0, 0, -6.5) for i in (1, 2, 3)])
        add('Silo_Foot', T(36, 0)); add('Silo_Plate', *[T(36, 8.5*i) @ R(40*i+90*q) for i in range(2) for q in range(4)]); add('Silo_Head', T(36, 17)); add('Tank_Horiz', T(58, 6.6))
        for i in range(16): add('Dig_Wall', T(92, 0) @ R(22.5*i)); add('Dig_Roof', T(92, 15.1) @ R(22.5*i))
        add('Dig_Dome', T(92, 19.5))
        for i in range(-4, 5): add('Clar_Wall', T(-44, 0) @ R(18*i)); add('Clar_Weir', T(-44, 0) @ R(18*i))
        add('Clar_Bridge', T(-44, 7.4) @ R(75)); add('Basin_Wall', T(8, 0, -36), T(16, 0, -36)); add('Bund_Wall', T(8, 0, -40), T(16, 0, -40))
        add('Fence_A', T(29.95, 0, -44), T(66.25, 0, -44) @ R(180)); add('Fence_B', T(42.05, 0, -44), T(54.15, 0, -44) @ R(180)); add('Fence_Post', T(48.1, 0, -44), T(23.9, 0, -44)); add('Fence_Cap', T(36, 16.45, -44), T(60.2, 16.45, -44))
        return stage(props, want, K_SHOTS, '--clay' in ARGS)
    sets = sorted({p.texture_set for p in props}); big = {k: (4096, 2048) for k in sets}      # baked at 4096, saved at 2048
    return run_kit('YardTanks', props, tank_specs(), resolutions={k: (1024, 512) for k in sets} if '--draft' in ARGS else big)


if not os.environ.get('BW_NOMAIN'):
    tanks_main()
