# kit-requires: works_finish.py
"""R51 industrial clock. Front -Z Roblox. Shared datum is the existing Hub centre.
Use manifest pivot offsets on all parts. Both hands start upright like the originals.
The rotating blades are stepped apart along the shaft to avoid swept intersections.
"""
KIT = 'F3_ShiftClock'
SURF_W = {'Dial': 1.85, 'Case': .86, 'Rubber': .62}


def clock_print():
    n = 1024
    cov = np.zeros((n,n), np.float32)
    labels = [('WATER WORKS',512,346,26), ('SYNCHRONOUS',512,666,18),
              ('BW   /   TYPE  4',512,701,13)]
    red = np.zeros_like(cov)
    for i in range(60):
        a = TAU*i/60
        def at(r):
            return 512+r*math.sin(a), 512-r*math.cos(a)
        major = i % 5 == 0
        draw_line(cov, at(413 if major else 444), at(470), 15 if major else 5)
        if not major:
            draw_line(red,at(269),at(273),1.8)
        if major:
            labels.append((str(i//5 or 12), *at(346), 83))
    # A second, oxide-red register for the night shift, and a three-wave
    # works mark on the baked dial rather than another floating label.
    evening=[]
    for hr in range(12):
        a=hr*TAU/12
        evening.append((str(12+hr if hr else 24),512+238*math.sin(a),512-238*math.cos(a),21))
    red=np.maximum(red,sans_mask(n,n,evening))
    for y0 in (375,383,391):
        for j in range(72):
            draw_line(red,(476+j,y0+2*math.sin(j*.25)),(477+j,y0+2*math.sin((j+1)*.25)),3)
    mask = np.maximum(cov, sans_mask(n,n,labels))
    y,x = np.ogrid[:n,:n]
    radius = np.hypot(x-512,y-512)
    rng=np.random.default_rng(133)
    grain = fnoise(n,n,.96,73)
    salt = fnoise(n,n,.67,63)
    bloom = fnoise(n,n,1.58,375)
    tide = sm(radius+grain*48+bloom*53,431,565)
    enamel = np.array([.899,.867,.754]) + (.095*(grain-.5)+.052*(salt-.5))[...,None]
    enamel = ink(enamel, tide, (.36,.24,.116), .44)
    enamel = ink(enamel,sm(radius+grain*23+salt*9,497,517)*sm(salt,.41,.69),(.18,.084,.018),.72)
    # Localised humidity stains at the edge of the vitreous enamel.
    for ang in (1.12, 3.68, 4.72, 5.71):
        u,v=512+495*math.sin(ang),512-495*math.cos(ang)
        d=np.hypot(x-u,y-v)+(grain-.5)*43+(salt-.5)*16
        enamel=ink(enamel,sm(d,87,15),(.473,.254,.092),.40)
        enamel=ink(enamel,sm(np.abs(d-74),6,1),(.456,.19,.07),.17)
    enamel=ink(enamel,sm(grain+salt*.62,.97,1.11),(.215,.093,.04),.54)
    for _ in range(310):
        a=rng.random()*TAU
        r=485*(rng.random()**.34)
        i,j=int(512+r*math.sin(a)),int(512-r*math.cos(a))
        q=rng.choice([1,1,1,2,3])
        enamel[j:j+q,i:i+q]*=rng.uniform(.39,.88)
    red=np.maximum(red,sm(abs(radius-275),1.8,.2))
    red=np.maximum(red,sm(abs(radius-405),1.9,.5))
    enamel=ink(enamel,red,(.457,.129,.066),.94)
    enamel = ink(enamel, mask, (.067,.065,.051))
    enamel = ink(enamel, sm(abs(radius-483),3,1), (.49,.147,.071))
    enamel = ink(enamel, sm(abs(radius-491),2,.5), (.40,.253,.176))
    enamel = ink(enamel, sm(radius+grain*18,88,32), (.238,.144,.072),.66)
    return to_bpy('ShiftClockType', enamel)


def clock():
    p = Prop('ShiftClock', 'wall', texture_set='ShiftClock', density_class='furniture')
    p.tri_limit = 5000
    p.notes[''] = 'Body. Pivot on existing Hub. Wall at local Z +0.36 studs.'
    p.detail = ((0,-.004,.02), .52, -18, 10)
    frame = Matrix.Rotation(math.pi/2,3,'X')
    def turn(surface, profile, seg=64):
        p.lathe(surface, [(r*STUD,h*STUD) for r,h in profile],rot=frame,seg=seg)
    def block(surf,size,pos,b):
        p.box(surf,tuple(STUD*q for q in size),tuple(STUD*q for q in pos),bevel=b*STUD)
    # Cast cable head and wall plate above the spun bezel. Overall height 2.43.
    block('Case',(.56,.135,.325),(0,.2925,1.1675),.035)
    block('Rubber',(.435,.065,.19),(0,.194,1.20),.024)
    for sign in (-1,1):
        p.screw('Nickel',(sign*.158*STUD,.1615*STUD,1.205*STUD),(0,-1,0),.026*STUD)
    turn('Case',[(0,-.36),(.935,-.36),(.966,-.345),(.978,-.317),(.978,-.14),
                 (1.063,-.126),(1.091,-.103),(1.10,-.076),(1.10,-.018),
                 (1.085,.006),(1.059,.020),(.992,.020),(.968,.004),(.958,-.015)])
    turn('Rubber',[(.958,-.015),(.952,-.038),(.937,-.054),(.93,-.075)])
    turn('Nickel',[(.982,-.248),(.989,-.241),(.989,-.226),(.982,-.22),(.975,-.22)])
    for k in range(4):
        a = TAU*(k+.5)/4
        p.screw('Nickel',(1.028*STUD*math.cos(a),-.020*STUD,1.028*STUD*math.sin(a)),
                (0,-1,0),.021*STUD)
    bm = p.bm()
    r = .93*STUD
    face = bm.faces.new([bm.verts.new((r*math.cos(TAU*i/64),.075*STUD,r*math.sin(TAU*i/64)))
                         for i in range(64)])
    p._finish_faces([face],'Dial',lambda v:(.5+v.x/(2*r),.5+v.z/(2*r)),False)
    for name,width,length,centre,depth in [('HandHour',.16,.72,.20,.010),
                                            ('HandMinute',.13,1.04,.30,-.045)]:
        p.part('_'+name, name+' upright. Rotate about local Z at shared Hub.')
        block('Black',(width,.030,length),(0,depth,centre),.012)
        block('Lume',(.036,.005,length*.32),(0,depth-.016,centre+.225*length),.002)
    p.part('_Hub','Stationary shaft and brass knurled nut at shared datum.')
    turn('Brass',[(0,-.076),(.039,-.076),(.039,.062),(.050,.062),(.050,.074),
                  (.043,.080),(0,.080)],24)
    return p.main()


def main():
    props = [clock()]
    if '--review-only' in ARGS:
        return review_export(KIT,props)
    specs = {
        'Dial': (imagesurf,dict(im=clock_print(),rough=.41,grime=.24)),
        'Case': (paint,dict(base=(.132,.177,.164),rough=.36,chips=.35,hammer=.5)),
        'Nickel': (metal,dict(base=(.61,.59,.53),rough=.33,tarnish=.64)),
        'Brass': (metal,dict(base=(.70,.47,.23),rough=.33,tarnish=.4)),
        'Black': (paint,dict(base=(.039,.044,.04),rough=.39,chips=.06)),
        'Lume': (paint,dict(base=(.79,.66,.36),rough=.59,chips=.08)),
        'Rubber': (rubber,dict(base=(.074,.067,.056))),
    }
    works_kit(KIT,props,specs,resolutions={'ShiftClock':(2048,2048)})


if not os.environ.get('BW_NOMAIN'):
    main()
