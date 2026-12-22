# kit-requires: works_finish.py
"""Floor 3 overhead hardware for the .90 stud pipe family.

Datums stay on each original cylinder centre. The long axis of every
cylinder is X like a Roblox cylinder Part. Keep the existing rod. Orient
the clamp so local +Y in Studio points at the suspension rod.
"""
SURF_W = {}

def pipe_part(name, budget):
    p = Prop(name, 'wall', texture_set='F3PipeHardware', density_class='machine')
    p.tri_limit = budget
    p.views = [(-38, 25), (-78, 7), (35, -26)]
    return p


def flat_faces(faces):
    # Separate machined flats from radial smoothing on the rolled lips.
    for f in faces:
        if abs(f.normal.x) > .999:
            f.smooth = False


def flange():
    p = pipe_part('F3PipeFlange', 1200)
    # Pale worn cast shoulders frame a recessed dark compressed gasket.
    # Bore is buried 1 mm in the pipe. Do not install on an open end.
    for sign in (-1, 1):
        section = [(.134,.002), (.195,.002), (.198,.005),
                   (.198,.014), (.195,.017), (.134,.017)]
        if sign < 0:
            section = [(r,-x) for r,x in reversed(section)]
        flat_faces(p.lathe('Cast',section,axis='X',seg=24))
    p.lathe('Packing',[(.192,-.002),(.192,.002)],axis='X',seg=24)
    # Eight through-bolts. Omit the concealed shaft and underside caps.
    for i in range(8):
        a = TAU*(i+.5)/8
        for s in (-1,1):
            end = [( .014,.017),(.014,.025),(.012,.027),(0,.027)]
            if s < 0:
                end = [(r,-x) for r,x in reversed(end)]
            for face in p.lathe('Zinc',end,(0,.166*math.cos(a),.166*math.sin(a)),
                                axis='X',seg=6):
                face.smooth = False
    p.notes[''] = 'Joint only. Axis X, OD 1.32, ID .893, bolt-to-bolt .18. Uniform radial scale.'
    return p


def clamp():
    p = pipe_part('F3PipeHanger', 940)
    # Rolled steel halves with a gap at each lug. The rounded section sweeps
    # through the arch and down onto short folded tabs at the split line.
    for sign in (-1,1):
        angles = np.linspace(.047,math.pi-.047,15)
        path = [(0,.1435*math.cos(a),sign*.1435*math.sin(a)) for a in angles]
        profile = [(-.0095,-.036),(.0065,-.036),(.0095,-.033),
                   (.0095,.033),(.0065,.036),(-.0095,.036)]
        p.sweep('Cast',path,prof=[(sign*r,x) for r,x in profile],caps=True,ref=(1,0,0))
        for side in (-1,1):
            p.box('Cast',(.064,.039,.009),(0,side*.169,sign*.0115),
                  bevel=.0016,seg=1)
            p.cyl('Zinc',.011,.009,(0,side*.172,sign*.0205),seg=6,bevel=0)
    for side in (-1,1):
        p.cyl('Zinc',.005,.014,(0,side*.172,0),seg=6,caps=False,bevel=0)
    # Rounded weld boss at crown; the actual threaded drop is a separate rod.
    p.lathe('Zinc',[(.032,.149),(.032,.158),(.025,.165),(.021,.165)],seg=10)
    p.notes[''] = ('Axis X. Strap .24 wide on .90 pipe, 1.02 band OD, '
                   '1.257 including tabs. +Y crown boss toward existing .14 rod. '
                   'Use manifest pivot, not bounding-box centre.')
    return p


def plate():
    p = pipe_part('F3PipePlate', 500)
    # Symmetrical through-plate. Inset land around the .14 stud drop rod.
    section = [(.0208,-.018),(.032,-.018),(.039,-.011),(.072,-.011),
               (.075,-.008),(.075,.008),(.072,.011),(.039,.011),
               (.032,.018),(.0208,.018)]
    flat_faces(p.lathe('Cast',section,axis='X',seg=16))
    for i in range(4):
        a = TAU*(i+.5)/4
        for s in (-1,1):
            p.cyl('Zinc',.008,.007,(s*.0145,.055*math.cos(a),.055*math.sin(a)),
                  axis='X',seg=6,bevel=0)
    p.notes[''] = 'Axis X. .50 diameter and .12 thick. Keep original .14 rod.'
    return p


def main():
    props = [flange(), clamp(), plate()]
    kit = 'F3_PipeHardware'
    if '--review-only' in ARGS:
        return review_export(kit, props)
    specs = {
        'Cast': (paint,dict(base=(.135,.163,.155),under=(.21,.095,.046),
                            rough=.56,chips=.48,grime=.78,rust=.38,chip_scale=8)),
        'Packing': (rubber,dict(base=(.022,.019,.017))),
        'Zinc': (metal,dict(base=(.38,.36,.31),rough=.45,tarnish=.72,
                            rust=.24,grime=.64,pit=.25)),
    }
    works_kit(kit,props,specs)


if not os.environ.get('BW_NOMAIN'):
    main()

