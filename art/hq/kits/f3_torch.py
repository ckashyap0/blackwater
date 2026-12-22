# kit-requires: works_finish.py
"""Marty's floor 3 service torch, in studs. Keep the original animated Lens.
Use original overall bounding centre as datum. Roblox -Z = beam, +Y = switch.
"""
KIT = 'F3_MartysTorch'
SURF_W = {'Lever':1.36, 'Satin':1.1, 'Grip':.93, 'Recess':.62}


def torch_body():
    p = Prop('MartysTorch', 'floor', texture_set='MartysTorch', density_class='hand')
    p.tri_limit = 5000
    p.notes[''] = ('Pivot on original whole torch box centre, front -Z. Keep Lens, its children '
                   'and runtime bindings. Lens centre Z -0.617, diameter .480, depth .045.')
    p.detail = ((0,-.045,.041),.188,33,31)
    frame = Matrix.Rotation(math.pi/2,3,'X')

    def turn(surface, profile, seg=28):
        # Profile runs in decreasing Roblox Z from the battery plug towards the lamp.
        p.lathe(surface,[(r*STUD,-z*STUD) for r,z in profile],rot=frame,seg=seg)

    def pad(surface, size, at, bevel):
        p.box(surface,tuple(d*STUD for d in size),tuple(d*STUD for d in at),
              bevel=bevel*STUD,seg=1)

    # Screw cap, recessed contact plate and vulcanised impact bumper.
    turn('Satin',[(0,.626),(.123,.626),(.129,.623),(.132,.616)])
    turn('Boot',[(.132,.616),(.144,.636),(.155,.6425),(.185,.6425),
                 (.199,.630),(.200,.595),(.192,.582),(.192,.526),(.186,.516)])
    turn('Recess',[(.186,.516),(.185,.506)])
    turn('Brass',[(.185,.506),(.201,.505),(.201,.485),(.193,.479)])

    # Circumferential raised grip ribs with broad dirt-catching roots.
    grip = [(.193,.479),(.201,.465)]
    for i in range(6):
        z = .455-i*.067
        grip.extend([(.201,z),(.215,z-.008),(.215,z-.027),(.201,z-.035)])
    grip.extend([(.200,.052),(.198,.038)])
    turn('Grip',grip)
    turn('Barrel',[(.198,.038),(.20,.031),(.20,-.200),(.194,-.213)])
    turn('Recess',[(.194,-.213),(.194,-.222)])
    # Focusing head, amber identification band, and a rolled steel lens retaining ring.
    turn('Boot',[(.194,-.222),(.217,-.227),(.223,-.247),(.223,-.268),
                 (.273,-.351),(.284,-.376),(.286,-.401)])
    turn('Enamel',[(.286,-.401),(.29,-.405),(.29,-.450),(.286,-.454)])
    turn('Boot',[(.286,-.454),(.29,-.459),(.29,-.504),(.277,-.519),(.277,-.528)])
    turn('Satin',[(.277,-.528),(.296,-.532),(.300,-.539),(.300,-.585),
                  (.292,-.601),(.282,-.608),(.253,-.608),(.247,-.604)])
    turn('Recess',[(.247,-.604),(.241,-.602),(.241,-.594),(.231,-.594),(0,-.594)])

    # Thumb switch. The steel shoe follows the body crown and the slider sits inside the seal.
    pad('Satin',(.136,.240,.035),(0,-.077,.200),.012)
    pad('Recess',(.111,.207,.016),(0,-.077,.224),.007)
    pad('Lever',(.091,.106,.025),(0,-.097,.243),.008)
    for i in range(4):
        pad('Boot',(.076,.009,.011),(0,-.126+.020*i,.260),.003)
    for z in (.013,-.166):
        p.screw('Brass',(0,z*STUD,.232*STUD),(0,0,1),.010*STUD)

    # Folded battery catch with its wire bail and riveted hinge.
    pad('Satin',(.094,.099,.023),(0,.583,.202),.006)
    pad('Brass',(.046,.051,.011),(0,.586,.217),.004)
    p.cyl('Satin',.012*STUD,.119*STUD,(0,.548*STUD,.217*STUD),
          axis='X',seg=12,bevel=.002*STUD)
    bail = [(-.055,.548,.217),(-.064,.552,.228),(-.064,.610,.228),
            (-.056,.619,.228),(.056,.619,.228),(.064,.610,.228),
            (.064,.552,.228),(.055,.548,.217)]
    p.sweep('Brass',[tuple(STUD*q for q in xyz) for xyz in bail],.006*STUD,seg=8)
    return p


def main():
    props = [torch_body()]
    if '--review-only' in ARGS:
        return review_export(KIT,props)
    specs = {
        'Boot': (rubber,dict(base=(.079,.069,.054))),
        'Recess': (rubber,dict(base=(.028,.024,.019))),
        'Grip': (rubber,dict(base=(.102,.107,.082))),
        'Barrel': (paint,dict(base=(.175,.194,.148),rough=.49,chips=.47,grime=.69)),
        'Satin': (metal,dict(base=(.606,.585,.526),rough=.35,tarnish=.75,pit=.41)),
        'Brass': (metal,dict(base=(.619,.435,.218),rough=.33,tarnish=.76)),
        'Lever': (paint,dict(base=(.50,.168,.068),rough=.41,chips=.31)),
        'Enamel': (paint,dict(base=(.87,.537,.118),rough=.47,chips=.66)),
    }
    works_kit(KIT,props,specs,resolutions={'MartysTorch':(2048,2048)})


if not os.environ.get('BW_NOMAIN'):
    main()
