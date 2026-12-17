"""BlackWater, Floor 2, Clearwell B. Assemble with art/hq/assemble.py.

Geometry in metres. The setting-out coordinates passed to metres() are studs.
Front -Y, Z up. Use --cycles-review to inspect the exported materials.
"""
# kit-requires: f2_room2_clearwell_a.py

KIT = 'F2_Room2_Clearwell_B'


def turned(p, key, profile, at=(0,0,0), n=32, axis='Z', rot=(0,0,0)):
    return p.lathe(key, [metres(*q) for q in profile], metres(*at), axis=axis, seg=n, rot=rot)


def rod(p, key, pts, r, n=20, **kw):
    return p.sweep(key, [metres(*v) for v in pts], r*STUD, seg=n, **kw)


def pedestal():
    p = Prop('DrainValveStand', 'free', texture_set='DrainValveStand', density_class='machine')
    p.notes[''] = ('Deck top at base centre. Allow for a spindle through the deck down to -1.5. '
                   'Head top 3.3. Centre Handwheel at Roblox (0,3.52,0), vertical Y axle.')
    # Spindle and tapered gland below the deck. Sleeve lips capture the 6 mm sheet.
    turned(p,'Turned',[(0,-1.5),(.114,-1.5),(.126,-1.489),(.126,-1.29),
                       (.161,-1.28),(.169,-1.26),(.169,-.02)],n=36)
    turned(p,'Foot',[(.166,-.46),(.223,-.451),(.229,-.43),(.229,-.175),
                     (.268,-.119),(.41,-.101),(.422,-.089),(.422,-.02),(.165,-.02)])
    for i in range(6):
        a = i*pi/3
        access_anchor(p,'Bolt',(.34*cos(a),.34*sin(a),-.098),(0,0,-1),.86)
    p.box('PumpGreen',metres(1.47,1.27,.135),metres(0,0,.0675),bevel=.014,seg=4)
    for x in (-.571,.571):
        for y in (-.47,.47):
            access_anchor(p,'Bolt',(x,y,.135),(0,0,1),1.64)
            turned(p,'Turned',[(.04,.227),(.04,.276),(.034,.283),(0,.283)],(x,y,0),14)
    turned(p,'PumpGreen',[(.55,.131),(.55,.18),(.542,.207),(.495,.23),
                          (.478,.255),(.428,.39),(.391,.46),(.375,.47),
                          (.38,.515),(.367,.54),(.313,.552)],n=48)
    # Twelve longitudinal flutes run out into the cast beads at both ends.
    rings = []
    for z,r,cut in [(.536,.359,0),(.575,.352,.012),(.65,.347,.039),
                    (2.17,.286,.039),(2.25,.285,.013),(2.29,.29,0)]:
        ring = []
        for j in range(96):
            a = TAU*j/96
            rad = r-cut*max(0,cos(12*a)*.71+.29)
            ring.append(metres(rad*cos(a),rad*sin(a),z))
        rings.append(ring)
    loft(p,'PumpGreen',rings)
    turned(p,'PumpGreen',[(.254,2.275),(.319,2.275),(.334,2.29),(.334,2.34),(.316,2.354),
                          (.366,2.464),(.424,2.526),(.446,2.53),(.446,2.586),(.36,2.586)],n=44)
    # Split bevel box with inspection cover, side bearings and grease nipple.
    p.box('PumpGreen',metres(1.18,.955,.641),metres(0,0,2.89),bevel=.057,seg=5)
    p.box('Seal',metres(1.19,.957,.028),metres(0,0,3.174),bevel=.003)
    p.box('PumpGreen',metres(1.216,.987,.112),metres(0,0,3.244),bevel=.016,seg=4)
    for s in (-1,1):
        for y in (-.357,.357):
            access_anchor(p,'Bolt',(.461*s,y,3.30),(0,0,1),.85)
        turned(p,'PumpGreen',[(.243,.471),(.255,.575),(.244,.613),(.202,.624),
                              (.186,.663),(.149,.683),(0,.683)],(0,0,2.889),32,rot=(0,s*pi/2,0))
        for i in range(4):
            a = pi*i/2+pi/4
            access_anchor(p,'Bolt',(s*.619,.207*sin(a),2.889+.207*cos(a)),(s,0,0),.62)
    turned(p,'Brass',[(.063,.674),(.063,.697),(.041,.712),(.047,.737),(.032,.759),(0,.759)],
           (0,0,2.889),12,'X')
    turned(p,'PumpGreen',[(.26,3.295),(.251,3.332),(.232,3.348),(.151,3.356),(.146,3.364),(.09,3.364)])
    turned(p,'Turned',[(.091,3.35),(.091,3.53),(.084,3.546),(0,3.546)])
    p.box('PumpGreen',metres(.985,.11,.493),metres(0,-.464,2.894),bevel=.015,seg=3)
    p.box('Brass',metres(.913,.027,.403),metres(0,-.532,2.90),bevel=.003,
          front_surf='Travel')
    for x in (-.404,.404):
        for z in (2.76,3.04):
            p.screw('Turned',metres(x,-.5455,z),(0,-1,0),.007)
    p.box('Seal',metres(.687,.009,.052),metres(0,-.549,2.859),bevel=.0013)
    plate_y(p,'Vermilion',[metres(x,z) for x,z in
            [(-.237,2.839),(-.165,2.839),(-.201,2.937)]],-.568*STUD,-.551*STUD)
    p.views = [(0,4),(-44,20),(64,-16)]
    p.detail = (metres(0,-.35,2.902),.493,19,12)
    p.slots[''][p.slots[''].index('PumpGreen')] = 'Pedestal'
    return p


def wheel():
    p = Prop('Handwheel','free',texture_set='Handwheel')
    # Exact cardinal stations on the rim. The five scalloped arms do not
    # determine any of the six bounding planes, even with a raised key.
    p.torus('Rim',.92*STUD,.08*STUD,(0,0,0),seg=80,side=16)
    for i in range(5):
        rings = []
        for t in range(17):
            u = t/16
            r = .158+.762*u
            a = TAU*i/5+.37*sin(pi*u*.83)
            w = .058+.044*(2*u-1)**4
            z = -.031*sin(pi*u)
            rings.append([metres(r*cos(a)-w*sin(a)*cos(b), r*sin(a)+w*cos(a)*cos(b),
                                 z+(.036+.011*(2*u-1)**2)*sin(b))
                          for b in (TAU*j/12 for j in range(12))])
        faces = loft(p,'CastSpoke',rings)
        p._finish_faces(faces[:36]+faces[-24:], 'PumpGreen')
    turned(p,'CastSpoke',[(.096,-.15),(.154,-.15),(.171,-.14),(.173,-.094),
                          (.198,-.067),(.202,.044),(.193,.067),(.149,.075),(.097,.075),
                          (.096,-.15)],n=48)
    turned(p,'Turned',[(.133,.075),(.133,.086),(.124,.092),(.086,.092)],n=36)
    fs = turned(p,'Rim',[(.108,.092),(.111,.099),(.111,.137),(.095,.15),(0,.15)],n=6)
    for f in fs:
        f.smooth = False
    p.box('Brass',metres(.046,.058,.052),metres(.015,-.139,.086),bevel=.0018)
    b = p.bm()
    for i in range(3):
        assert abs(max(v.co[i] for v in b.verts)+min(v.co[i] for v in b.verts)) < 1e-6
    p.notes[''] = ('Hub centre = bounding-box centre. Spin about Roblox local +Y (Blender +Z). '
                   'Fit 3.52 above DrainValveStand deck origin.')
    p.views = [(4,67),(-46,22),(18,-38)]
    p.detail = (metres(0,0,.04),.244,26,52)
    return p


def stand_gauge():
    p = Prop('StandGauge','free',texture_set='StandGauge')
    turned(p,'Foot',[(0,0),(.205,0),(.211,.011),(.211,.048),(.20,.06),
                     (.105,.071),(.076,.117),(.075,.203),(.068,.213),(.037,.213)])
    for i in range(3):
        a = i*TAU/3
        access_anchor(p,'Bolt',(.148*cos(a),.148*sin(a),.064),(0,0,1),.59)
    turned(p,'Zinc',[(.039,.208),(.039,1.999)],n=24)
    for z in (1.361,1.582,1.989):
        turned(p,'Brass',[(.039,-.042),(.064,-.029),(.064,.028),(.048,.042),(.027,.042)],(0,0,z),6)
    turned(p,'Gunmetal',[(.052,1.389),(.053,1.412),(.091,1.435),(.091,1.508),
                         (.054,1.53),(.054,1.56)],n=28)
    front = (pi/2,0,0)
    turned(p,'Brass',[(.056,.053),(.068,.072),(.064,.113),(.034,.129),(.031,.181),(0,.181)],
           (0,0,1.47),20,rot=front)
    p.box('Vermilion',metres(.32,.041,.056),metres(.079,-.162,1.47),
          rot=(0,-.21,0),bevel=.005,seg=3)
    # Offset the two vertical leads through the coil in depth, avoiding a
    # self-intersection at the bottom tangent. The exit leads to the gauge.
    loop = [(0,0,1.997),(0,0,2.061)]
    loop += [(.20-.20*cos(t),.078*t/TAU,2.279+.20*sin(t)) for t in
             (j*TAU/40 for j in range(41))]
    loop += [(0,.078,2.531),(0,.078,2.61)]
    rod(p,'Copper',loop,.024,16,caps=False)
    turned(p,'Brass',[(.048,2.555),(.064,2.593),(.064,2.684),(.078,2.716),(0,2.716)],(0,.078,0),6)
    z = 2.972
    turned(p,'Bezel',[(0,-.179),(.233,-.179),(.269,-.164),(.28,-.138),(.28,.014),
                      (.295,.027),(.299,.059),(.291,.077),(.275,.082),(.254,.079),
                      (.25,.068),(.25,.038)],(0,0,z),64,rot=front)
    # Assign the physical disc a circular Cartesian print, without radial UV seams.
    fs = turned(p,'Dial',[(.251,.04),(0,.04)],(0,0,z),64,rot=front)
    p._finish_faces(fs,'Dial',lambda q:(.5+q.x/(.502*STUD),.5+(q.z-z*STUD)/(.502*STUD)),False)
    p.part('_Glass','Shared deck datum. Clear front at Roblox Z=-.072. Put overlay just in front.')
    turned(p,'Crystal',[(.252,.061),(.228,.065),(.17,.069),(.08,.071),(0,.072)],
           (0,0,z),56,rot=front)
    p.notes[''] = ('Deck top under riser. Roblox dial centre (0,2.972,-.04), radius .25, front -Z. '
                   'Draw numbers and needle separately. Overlay centre (0,2.972,-.074).')
    p.views = [(0,0),(-49,12),(69,-8)]
    p.detail = (metres(0,0,2.965),.236,0,0)
    return p.main()


def board():
    p = Prop('LevelBoard','wall',texture_set='LevelBoard',density_class='machine')
    # Folded weather lip, vitreous facing, spacers and a pair of crossheads.
    p.box('Zinc',metres(1.6,.068,8),metres(0,-.114,4),bevel=.007,seg=3)
    p.box('Ivory',metres(1.574,.018,7.97),metres(0,-.157,4),bevel=.002,
          front_surf='Scale')
    for z in (.19,7.81):
        p.box('Foot',metres(2.23,.08,.216),metres(.39,-.04,z),bevel=.004)
        for x in (-.645,.646):
            p.screw('Brass',metres(x,-.166,z),(0,-1,0),.013)
        p.box('PumpGreen',metres(.647,.29,.099),metres(1.16,-.212,z),bevel=.008)
        for x in (.948,1.372):
            turned(p,'Brass',[(.022,-.097),(.049,-.081),(.049,.087),(.025,.105),(0,.105)],
                   (x,-.25,z),6)
    for x in (.948,1.372):
        rod(p,'Turned',[(x,-.25,.28),(x,-.25,7.73)],.011,12,caps=False)
    # Cast sheave on a through pin. Rear fall slides through the counterweight,
    # front fall drops into a stilling well 0.8 out from the wall.
    for x in (1.031,1.289):
        plate_yz = [(-.068,7.755),(-.56,7.986),(-.645,8.092),(-.618,8.196),
                    (-.51,8.24),(-.068,8.083)]
        p.sweep('PumpGreen',[metres(u,0,0) for u in (x-.025,x+.025)],
                prof=prof_yz_alongX(chamfer([metres(*q) for q in plate_yz],.006)))
    p.box('Foot',metres(.586,.081,.53),metres(1.16,-.041,8.01),bevel=.007)
    for x in (.944,1.376):
        gallery_nut(p,x,-.081,8.162,.78)
    axle = (1.16,-.525,8.111)
    turned(p,'Gunmetal',[(0,-.106),(.112,-.106),(.128,-.045),(.238,-.041),(.258,-.074),
                          (.294,-.074),(.301,-.064),(.301,-.035),(.263,-.016),(.261,.016),
                          (.301,.035),(.301,.064),(.294,.074),(.258,.074),(.238,.041),
                          (.128,.045),(.112,.106),(0,.106)],axle,40,'X')
    turned(p,'Brass',[(0,-.188),(.071,-.188),(.065,.174),(.061,.185),(0,.185)],axle,20,'X')
    cable = [(1.16,-.25,.24),(1.16,-.25,8.06)]
    cable += [(1.16,-.525+.275*cos(t),8.111+.275*sin(t)) for t in (i*pi/24 for i in range(25))]
    rod(p,'Wire',cable+[(1.16,-.80,8.06),(1.16,-.80,0)],.014,12)
    p.views = [(0,0),(-39,11),(56,6)]
    p.detail = (metres(.49,-.19,7.39),.755,16,9)
    p.notes[''] = ('Wall plane under enamel centre at deck level. Roblox Y 7.30 = 0 m, '
                   '.70 = 6 m. Place LevelPointer tip at (-.59,7.30-1.10*metres,-.17). '
                   'StillingTube top at Roblox (-1.16,0,0), cable Z=-.8.')
    return p


def counterweight():
    p = Prop('LevelPointer','free',texture_set='LevelPointer')
    # Slipper bosses and the arrow are offset from the wire centreline, so
    # the point clears the enamel by .004. The origin is the actual tip.
    turned(p,'Gunmetal',[(0,-.33),(.096,-.33),(.121,-.312),(.131,-.28),
                          (.131,-.215),(.119,-.20),(.119,.20),(.131,.215),
                          (.131,.28),(.121,.312),(.096,.33),(0,.33)],(.57,-.08,0))
    for z in (-.198,.198):
        p.box('PumpGreen',metres(.495,.098,.072),metres(.57,-.08,z),bevel=.008)
        for x in (.358,.782):
            turned(p,'Brass',[(.013,-.071),(.046,-.071),(.052,-.059),(.052,.059),
                              (.046,.071),(.013,.071),(.013,-.071)],(x,-.08,z),18)
    # A folded offset tongue projects back from the face of the casting.
    plate_y(p,'Vermilion',[metres(x,z) for x,z in
            [(0,0),(.258,-.132),(.258,-.047),(.34,-.047),(.34,.047),(.258,.047),(.258,.132)]],
            -.022*STUD,0)
    rod(p,'Vermilion',[(.319,-.011,0),(.337,-.011,0),(.393,-.218,0),(.648,-.218,0)],
        .01,prof=roundrect(.0282,.0066,.0015,2),ref=(0,0,1),miter=True)
    gallery_nut(p,.57,-.229,0,.72)
    p.views = [(0,4),(-49,16),(122,-11)]
    p.detail = (metres(.464,-.08,0),.207,28,16)
    p.notes[''] = ('Pivot on red point. Roblox position relative to LevelBoard '
                   '(-.59,7.3-1.1*levelInMetres,-.17). Translate on Y only, .7 to 7.3.')
    return p


def green_cast(nb):
    base = paint(nb,(.079,.179,.133),under=(.118,.078,.053),bare=(.445,.434,.394),
                 rough=.482,chips=.93,rust=.32,hammer=.81,streak=.55,grime=.87)
    col, r, m, h = base
    z = nb.mul(nb.xyz()[2], S)
    run = nb.noise(27,6,.64,stretch=(1,1,.08),dist=.23)
    drip = nb.mul(nb.smooth(run,.558,.677),nb.smooth(z,1.3,2.76))
    drip = nb.mul(drip,nb.smooth(z,3.26,2.905))
    return nb.mixc(drip,col,(.017,.014,.008)),nb.mixf(drip,r,.207),m,nb.add(h,nb.mul(drip,.081))


def pedestal_finish(nb):
    col,r,m,h = green_cast(nb)
    x,y,z = [nb.mul(v,S) for v in nb.xyz()]
    # Broken edges on the casting reveal grey metal through red oxide primer.
    grain = nb.noise(82,5,.68,dist=.29)
    peel = nb.add(nb.mul(nb.edge(.009,.001,.052),.27),nb.noise(19,7,.71,dist=.31))
    peel = nb.add(peel,nb.mul(nb.sub(grain,.5),.26))
    loss = nb.smooth(peel,.635,.694)
    exposed = nb.smooth(peel,.694,.752)
    col = nb.mixc(loss,col,nb.mixc(grain,(.061,.026,.012),(.269,.103,.034)))
    col = nb.mixc(exposed,col,nb.mixc(grain,(.153,.135,.121),(.526,.501,.424)))
    m = nb.mixf(loss,m,nb.mul(exposed,.86))
    h = nb.sub(h,nb.mul(loss,.19))
    # Oil at the split line and three tapering runs below the bearing cap.
    streak = nb.noise(36,5,.61,stretch=(1,1,.065),seed=8)
    film = nb.mul(nb.smooth(z,3.22,3.159),nb.smooth(z,2.6,3.16))
    oil = nb.mul(film,nb.smooth(streak,.48,.622,0,.82))
    for centre,top,end,w in ((-.192,2.57,1.61,.045),(.024,2.48,1.96,.029),(.118,2.55,1.14,.036)):
        u = nb.add(nb.sub(x,centre),nb.mul(nb.sub(streak,.5),.098))
        width = nb.smooth(z,end,top,.006,w)
        run = nb.smooth(nb.math('ABSOLUTE',u),width,.001)
        fade = nb.mul(nb.smooth(z,end,top,.12,1),nb.smooth(z,top+.04,top))
        oil = nb.add(oil,nb.mul(run,nb.mul(fade,nb.smooth(z,end-.05,end+.04))))
    col = nb.mixc(oil,col,(.012,.009,.004))
    return col,nb.mixf(oil,r,.192),m,nb.add(h,nb.mul(oil,.122))


def marking(nb, im, plate=False):
    ink = nb.img(im)
    if plate:
        col,r,m,h = metal(nb,(.603,.371,.122),.34,.69,grime=.39,brushed=1)
    else:
        col,r,m,h = enamel(nb,(.811,.795,.731),chips=.71)
    return (nb.mixc(ink,col,(.005,.006,.005)),nb.mixf(ink,r,.58),nb.mixf(ink,m,.04),
            nb.add(h,nb.mul(ink,-.3 if plate else .017)))


def instrument_specs(keys):
    specs = {
        'PumpGreen':(green_cast,{}), 'Pedestal':(pedestal_finish,{}),
        'Turned':(metal,dict(base=(.464,.441,.385),tarnish=.68,rough=.306,pit=.31)),
        'Gunmetal':(metal,dict(base=(.157,.148,.122),rough=.48,tarnish=.78,rust=.62,pit=.56)),
        'CastSpoke':(metal,dict(base=(.275,.268,.241),rough=.477,tarnish=.89,pit=.77)),
        'Rim':(metal,dict(base=(.611,.61,.568),rough=.226,tarnish=.3,brushed=1,pit=.14)),
        'Wire':(metal,dict(base=(.19,.163,.123),rough=.47,tarnish=.62,brushed=1)),
        'Seal':(rubber,dict(base=(.004,.005,.005))),
        'Brass':(metal,dict(base=(.615,.377,.118),rough=.313,tarnish=.73,pit=.33)),
        'Copper':(metal,dict(base=(.502,.205,.082),rough=.37,tarnish=.86,pit=.43)),
        'Vermilion':(paint,dict(base=(.644,.038,.013),rough=.4,chips=.59,grime=.53)),
        'Bezel':(paint,dict(base=(.014,.016,.018),rough=.298,chips=.5,rust=.27)),
        'Crystal':surface(flat,c=(.664,.769,.746),rough=.112,clear=.91),
        'Ivory':(enamel,dict(base=(.819,.809,.752),chips=.78))}
    if 'Travel' in keys:
        mask = sans_mask(1080,460,[('OPEN',290,129,85),('SHUT',789,129,85)])
        for i in range(13):
            x = 175+i*61
            draw_line(mask,(x,334),(x,392 if i%3 == 0 else 364),7)
        specs['Travel'] = (marking,dict(im=to_bpy('Travel',mask,'Non-Color'),plate=True))
    if 'Dial' in keys:
        mask = np.zeros((1024,1024),np.float32)
        for i in range(61):
            a = radians(-135+i*4.5)
            def at(r):
                return 512+r*sin(a),512-r*cos(a)
            draw_line(mask,at(375 if i%5 == 0 else 423),at(471),11 if i%5 == 0 else 6)
        specs['Dial'] = (marking,dict(im=to_bpy('TickRing',mask,'Non-Color')))
    if 'Scale' in keys:
        # Exclude the rolled rim from the design chart.
        def row(i):
            return (7.97833333-7.30+.11*i)*600
        mask = sans_mask(936,4774,[(str(i),248,row(10*i),235) for i in range(7)])
        for i in range(61):
            x = 434 if i%10 == 0 else 537 if i%5 == 0 else 654
            draw_line(mask,(x,row(i)),(831,row(i)),24 if i%10 == 0 else 13)
        specs['Scale'] = (marking,dict(im=to_bpy('Inverse',mask,'Non-Color')))
    return specs


def tank_finish(nb, head, zinc=False):
    if zinc:
        base = steel(nb,'Zinc')
    else:
        base = paint(nb,(.087,.108,.097),under=(.174,.071,.029),chips=.93,
                     rough=.57,hammer=.91,rust=.64,streak=.69,grime=.9)
    return wet(nb,nb.add(head,nb.mul(nb.xyz()[2],S)),base)


def saddle(p,key,y,r,z,width):
    # Split collar and flanged gusset. Both ears lie in the bolt plane.
    turned(p,key,[(r,-width*.5),(r+.038,-width*.5),(r+.054,-width*.38),
                  (r+.054,width*.38),(r+.038,width*.5),(r,width*.5)],(0,y,z),32)
    for s in (-1,1):
        x = s*(r+.106)
        for d in (-.026,.026):
            p.box(key,metres(.205,.048,width),metres(x,y+d,z),bevel=.003,seg=1)
        access_anchor(p,key,(x,y-.05,z),(0,-1,0),min(.94,width*5))
    w = max(.42,1.06*r)
    p.box(key,metres(w,.068,width+.26),metres(0,-.034,z),bevel=.005,cull=[(0,1,0)])
    for s in (-1,1):
        access_anchor(p,key,(s*w*.325,-.068,z),(0,-1,0),.87)
    depth = -y-r-.033
    p.box(key,metres(.108,depth-.065,width),metres(0,-(depth+.065)/2,z),bevel=.004)
    contour = [(-.062,z-.5*width-.112),(-depth*.89,z-.5*width+.009),(-.062,z-.5*width+.009)]
    p.sweep(key,[metres(x,0,0) for x in (-.021,.021)],
            prof=prof_yz_alongX(chamfer([metres(*q) for q in contour],.002)))


def stilling_tube():
    p = Prop('StillingTube','wall',texture_set='StillingTube',density_class='large')
    # Cut eight through-slots in the foot, with real reveals and an inner
    # bore. The full-height outside is split only for the unwrap.
    key = 'WetTube'
    b = p.bm()
    levels = [-23,-22.85,-21.84,-21.68,-20.67,-17,-11,-5,0]
    rows = []
    for r in (.25,.222):
        rows.append([[b.verts.new(metres(r*cos(i*TAU/40),-.8+r*sin(i*TAU/40),z))
                      for i in range(40)] for z in levels])
    def hole(i,j):
        return i%10 in (6,7,8) and j in (1,3)
    for j in range(len(levels)-1):
        for i in range(40):
            if hole(i,j):
                continue
            k = (i+1)%40
            outer,inner = [[row[j][i],row[j][k],row[j+1][k],row[j+1][i]] for row in rows]
            for vs in (outer,inner[::-1]):
                b.faces.new(vs).smooth = True
            for e, (u,v) in enumerate(((i,j-1),(i+1,j),(i,j+1),(i-1,j))):
                if hole(u,v) or v < 0 or v == len(levels)-1:
                    a = (e+1)%4
                    b.faces.new((outer[a],outer[e],inner[e],inner[a]))
    b.normal_update()
    p._finish_faces(list(b.faces),key)
    for z in (-.64,-6.64,-12.64,-18.64):
        saddle(p,key,-.8,.25,z,.165)
    turned(p,key,[(.25,-.184),(.28,-.154),(.28,-.031),(.268,-.013),(.25,-.013)],(0,-.8,0))
    p.notes[''] = ('Deck level on wall, top at tank Y=24. Pipe axis Z=-.8 in Roblox. '
                   'Slotted foot at Y=1. Current tide 4 below top. Centre on LevelBoard float fall.')
    p.views = [(0,0),(-56,10),(63,-8)]
    p.detail = (metres(0,-.8,-21.79),.926,32,-11)
    return p


def overflow():
    p = Prop('OverflowBox','wall',texture_set='OverflowBox',density_class='large')
    key = 'WetIron'
    y = -1.59
    # Cast ogee, rolled bullnose and a deep continuous inner throat.
    turned(p,key,[(.6,19.21),(.607,19.58),(.653,19.83),(.712,20.04),
                  (.83,20.279),(1.011,20.527),(1.243,20.73),(1.414,20.81),
                  (1.47,20.826),(1.5,20.872),(1.5,20.941),(1.477,20.982),
                  (1.423,21),(1.376,20.994),(1.338,20.957),(1.303,20.913),
                  (1.176,20.834),(.933,20.615),(.742,20.34),(.621,20.09),
                  (.537,19.79),(.51,19.53),(.51,18.7),(.51,11),(.51,2.04)],(0,y,0),56)
    turned(p,key,[(.60,2.04),(.60,7.8),(.60,13.56),(.60,19.21)],(0,y,0),40)
    for z in (3.9,10.91,17.93):
        saddle(p,key,y,.6,z,.251)
    for z in (2.34,19.19):
        turned(p,key,[(.599,-.207),(.64,-.181),(.68,-.101),(.766,-.093),
                      (.785,-.075),(.785,-.011),(.763,0),(.785,.015),(.785,.078),
                      (.764,.099),(.677,.099),(.64,.171),(.599,.2)],(0,y,z),36)
        for i in range(10):
            a = TAU*i/10
            access_anchor(p,key,(.719*cos(a),y+.719*sin(a),z+.096),(0,0,1),.88)
    p.part('_Foot','Shared wall and floor datum. Socket centre Roblox (0,0,-3.521).')
    # Quarter bend into a short horizontal spigot. The return elbow turns
    # down through a broad bed flange rather than terminating in mid-air.
    bend = [(0,y,2.04)]
    bend.extend((0,y-.84*(1-cos(t)),1.92-.84*sin(t)) for t in (i*pi/24 for i in range(13)))
    bend.extend((0,y-1.091-.84*sin(t),.24+.84*cos(t)) for t in (i*pi/24 for i in range(13)))
    rod(p,key,bend+[(0,y-1.931,.126)],.6,32,caps=False,ref=(1,0,0))
    p.box(key,metres(1.31,1.082,.131),metres(0,y-.695,.0655),bevel=.013)
    p.box(key,metres(.32,.869,.605),metres(0,y-.695,.418),bevel=.021,seg=3)
    for s in (-1,1):
        for d in (.386,1.004):
            access_anchor(p,key,(s*.48,y-d,.131),(0,0,1),1.24)
    turned(p,key,[(.515,0),(.861,0),(.866,.097),(.844,.13),(.713,.137),
                  (.635,.202),(.59,.272),(.513,.258),(.515,0)],(0,y-1.931,0),40)
    for i in range(8):
        a = TAU*i/8
        access_anchor(p,key,(.767*cos(a),y-1.931+.767*sin(a),.132),(0,0,1),1.12)
    p.notes[''] = ('Tank floor at wall. Bell crest Y=21, axis Roblox Z=-1.59. '
                   'Floor penetration centred at Z=-3.521. Full tide Y=20.')
    p.views = [(0,9),(54,14),(-74,5)]
    p.detail = (metres(0,y,20.12),1.225,-19,28)
    return p


def flap_valve():
    p = Prop('FlapValve','free',texture_set='FlapValve',density_class='machine')
    def ring(key,profile,seg=48):
        turned(p,key,profile,n=seg,rot=(pi/2,0,0))
    ring('WetIron',[(.639,0),(.881,0),(.904,.018),(.904,.104),(.891,.121),
                    (.757,.121),(.696,.163),(.657,.166),(.632,.151),(.639,0)])
    ring('Seal',[(.637,.148),(.675,.166),(.675,.185),(.632,.185)])
    ring('WetIron',[(0,.18),(.662,.18),(.697,.191),(.7,.243),(.679,.265),
                    (.625,.268),(.608,.249),(.551,.249),(.504,.286),
                    (.327,.319),(.126,.338),(0,.338)])
    for i in range(12):
        a = i*TAU/12
        if i != 3:
            access_anchor(p,'WetIron',(.815*cos(a),-.121,.815*sin(a)),(0,-1,0),1.04)
    for s in (-1,1):
        x = s*.328
        side = [(-.107,.675),(-.232,.675),(-.37,.829),(-.381,.939),
                (-.326,.996),(-.143,.98),(-.109,.846)]
        p.sweep('WetIron',[metres(u,0,0) for u in (x-.061,x+.061)],
                prof=prof_yz_alongX(chamfer([metres(*q) for q in side],.009)))
        p.cyl('WetIron',.031,.041,metres(x,-.285,.90),axis='X',seg=24,bevel=.003)
        p.box('WetIron',metres(.119,.101,.835),metres(.166*s,-.285,.475),
              rot=(0,0,0),bevel=.009,seg=3)
        access_anchor(p,'WetIron',(.166*s,-.335,.245),(0,-1,0),.79)
    p.cyl('WetIron',.035,.15,metres(0,-.285,.9),axis='X',seg=32,bevel=.004)
    p.cyl('Brass',.016,.279,metres(0,-.285,.9),axis='X',seg=24,bevel=.002)
    p.notes[''] = ('Back centre of bolted outlet flange, front -Z in Roblox. '
                   '1.4 diameter flap. Hinge axis parallel to X at Y=.90, Z=-.285.')
    p.views = [(0,3),(-46,18),(62,-14)]
    p.detail = (metres(0,-.196,.78),.395,18,21)
    return p


def sampling_tap():
    p = Prop('SamplingTap','free',texture_set='SamplingTap')
    # Nominal half-inch BSP carries a 21.3 mm OD. Two split saddles grip
    # the 48 mm gallery upright, with the draw-off clear of the rail shoe.
    turned(p,'Zinc',[(.0355,0),(.0355,1.38)],n=24)
    for z in (.472,1.158):
        for x,r in ((-.326,.08),(0,.0355)):
            turned(p,'Foot',[(r,-.052),(r+.018,-.052),(r+.026,-.042),(r+.026,.042),
                             (r+.018,.052),(r,.052)],(x,0,z),24)
        p.box('Zinc',metres(.191,.069,.087),metres(-.14,0,z),bevel=.005)
        access_anchor(p,'Bolt',(-.141,-.0345,z),(0,-1,0),.52)
    turned(p,'Brass',[(.035,1.246),(.066,1.255),(.066,1.321),(.052,1.332),
                      (.052,1.395),(.083,1.43),(.085,1.482),(.071,1.505),
                      (.053,1.51),(.051,1.564),(.037,1.575),(.037,1.635),(0,1.635)])
    for z in (1.284,1.542):
        turned(p,'Brass',[(.054,-.03),(.073,-.022),(.073,.022),(.054,.03)],(0,0,z),6)
    # Unthreaded downturn with an open, rolled mouth above the drip cup.
    path = [(0,-.04,1.466),(0,-.285,1.466)]
    path += [(0,-.306-.115*sin(a),1.351+.115*cos(a)) for a in (i*pi/24 for i in range(13))]
    rod(p,'TapBronze',path+[(0,-.421,1.235)],.044,24,lips=(.031*STUD,.066*STUD))
    turned(p,'Brass',[(.053,-.02),(.058,-.014),(.058,.027),(.044,.041)],
           (0,-.11,1.466),24,rot=(pi/2,0,0))
    # Short forged lever on a square stem with a passivated retaining screw.
    p.box('Brass',metres(.17,.097,.055),metres(.042,0,1.615),bevel=.007)
    rod(p,'TapBronze',[(.087,0,1.615),(.196,0,1.63),(.283,0,1.653),(.421,0,1.661)],
        .028,20)
    turned(p,'Vermilion',[(.022,-.126),(.038,-.106),(.043,.095),(.038,.121),(.025,.134),(0,.138)],
           (.387,0,1.658),24,'X',rot=(0,-.037,0))
    p.screw('Turned',metres(0,0,1.642),(0,0,1),.009)
    turned(p,'Foot',[(.034,.667),(.059,.675),(.059,.769),(.035,.778)])
    rod(p,'Zinc',[(0,-.045,.722),(0,-.273,.722),(0,-.421,.718)],.024,16)
    turned(p,'TapBronze',[(.031,.553),(.04,.553),(.04,.698),(.065,.727),(.139,.751),
                          (.166,.794),(.194,.912),(.209,.943),(.209,.959),(.199,.967),
                          (.184,.96),(.182,.922),(.151,.802),(.13,.772),(.053,.749),(.031,.739),(.031,.553)],
           (0,-.421,0),40)
    # Plain inventory tag with a crimped wire. No invented lettering.
    p.torus('Wire',.061*STUD,.006*STUD,metres(.033,-.04,1.111),axis='X',seg=24,side=8)
    plate_y(p,'Brass',[metres(x,z) for x,z in
            [(-.033,.874),(.101,.874),(.101,1.041),(.051,1.097),(.015,1.097),(-.033,1.041)]],
            -.102*STUD,-.09*STUD)
    p.notes[''] = ('Deck top at riser centre. Mount beside handrail post at Roblox relative '
                   '(+.326,0,0). Valve crown at 1.51, nose faces forward then down. '
                   'Continue with SampleRiser at the same origin.')
    p.views = [(16,7),(-52,22),(68,-10)]
    p.detail = (metres(.06,-.187,1.383),.317,36,19)
    return p


def sample_riser():
    p = Prop('SampleRiser','free',texture_set='SampleRiser',density_class='large')
    key = 'WetSample'
    turned(p,key,[(.026,-26),(.0355,-26),(.0355,-20),(.0355,-14),(.0355,-8),
                  (.0355,-2),(.0355,0)],(0,-.8,0),24)
    turned(p,key,[(.026,-25.54),(.026,-26)],(0,-.8,0),24)
    for z in (-2.25,-8.25,-14.25,-20.25):
        saddle(p,key,-.8,.0355,z,.109)
    # Move the assembly from the wall datum to the pipe axis.
    b = p.bm()
    bmesh.ops.translate(b,verts=list(b.verts),vec=Vector(metres(0,.8,0)))
    p.notes[''] = ('Top centre of pipe, clamp backs at Roblox Z=+.8. Length 26. ' +
                   ('Tide 4 below deck. Use a 2-stud floor socket.' if '--deck-riser' in ARGS else
                    'Tide 20 above foot, 6 below top. See placement note in REPORT.md.'))
    p.views = [(13,0),(-52,9),(67,-7)]
    p.detail = (metres(0,.36,-8.25),.383,61,24)
    return p


# Roof ironwork. Use one moving leaf in both poses, including the cut key slots.
def manhole_frame():
    p = Prop('ManholeFrame', 'ceiling', texture_set='ManholeFrame', density_class='machine')
    profile = [(1.74,-.07),(1.75,-.06),(1.75,-.01),(1.74,0),
               (1.55,0),(1.54,.01),(1.54,3.992),(1.532,4),(1.508,4),
               (1.5,3.992),(1.5,-.048),(1.511,-.064),(1.522,-.07),(1.74,-.07)]
    loft(p,'Sleeve',[[metres(x,y,z) for x,y in roundrect(2*r,2*r,.032,3)]
                     for r,z in profile])
    for s in (-1,1):
        for d in (-1.34,0,1.34):
            for x,y in ((s*1.64,d),(d,s*1.64)):
                p.bolt('Bolt',metres(x,y,-.07),(0,0,-1),r=.014,h=.010)
        for i in (-1,1):
            x = s*.93+i*.171
            p.box('Foot',metres(.125,.32,.036),metres(x,1.752,4.018),bevel=.002)
            p.cyl('Foot',.022,.036,metres(x,1.66,4.08),axis='X',seg=18,bevel=.0013)
            p.screw('Bolt',metres(x,1.842,4.036),(0,0,1),.009)
        p.cyl('Bolt',.011,.155,metres(s*.93,1.66,4.08),axis='X',seg=16,bevel=.002)
    p.notes[''] = ('Soffit centre. Sleeve rises 4 into slab. Allow 3.08 square rough hole '
                   'for 3 clear. Closed cover at (0,4,0), or open hinge at (0,4.08,1.66) Roblox studs.')
    p.views = [(8,-62),(-37,-19),(48,49)]
    p.detail = (metres(.02,-1.6,-.04),.46,19,-43)
    return p


def hatch_sheet(p, opened):
    # Tapered keyholes pass through the plate. Triangulate both skins around
    # their cutouts, then roll only the perimeter edges.
    bm = p.bm()
    loops = [roundrect(3.14,3.14,.06,4)]
    for x in (-.89,.89):
        hole = [(x+.093*cos(a),.044+.093*sin(a))
                for a in (radians(-65+i*310/22) for i in range(23))]
        hole += [(x+.039*cos(pi+i*pi/8),-.119+.039*sin(pi+i*pi/8)) for i in range(9)]
        loops.append(hole[::-1])
    skins = []
    for z,sign in ((0,-1),(.08,1)):
        rings = [[bm.verts.new(metres(x,y,z)) for x,y in outline] for outline in loops]
        skins.append(rings)
        edges = [bm.edges.new((a,b)) for ring in rings for a,b in zip(ring,ring[1:]+ring[:1])]
        bmesh.ops.triangle_fill(bm,edges=edges,normal=Vector((0,0,sign)),use_beauty=True)
    for lower,upper in zip(*skins):
        for i in range(len(lower)):
            bm.faces.new((lower[i-1],lower[i],upper[i],upper[i-1]))
    bm.normal_update()
    bmesh.ops.recalc_face_normals(bm,faces=list(bm.faces))
    rims = [e for e in bm.edges if e.is_manifold and e.calc_face_angle() > 1.3]
    bmesh.ops.bevel(bm,geom=rims,offset=.0017,segments=2,affect='EDGES',clamp_overlap=True)
    bm.normal_update()
    p._finish_faces(list(bm.faces),'Zinc',smooth=True)
    p._finish_faces([f for f in bm.faces if f.normal.z > .999],
                    'OpenChequer' if opened else 'ShutChequer',smooth=False)


def access_lid(opened):
    name = 'HatchLidOpen' if opened else 'ManholeCover'
    p = Prop(name,'free' if opened else 'ceiling',texture_set=name,density_class='machine')
    hatch_sheet(p,opened)
    for s in (-1,1):
        # Pressed hat section stiffeners spot-welded to the underside.
        prof = [(-.16,0),(-.076,0),(-.052,-.116),(.052,-.116),(.076,0),(.16,0),
                (.16,-.018),(.092,-.018),(.068,-.134),(-.068,-.134),(-.092,-.018),(-.16,-.018)]
        y = s*.69
        p.sweep('Foot',[metres(x,y,0) for x in (-1.44,1.44)],
                prof=prof_yz_alongX(chamfer([metres(*a) for a in prof],.0016)))
        for x in (-1.27,0,1.27):
            for d in (-.122,.122):
                p.screw('Bolt',metres(x,y+d,-.018),(0,0,-1),.008)
        x = s*.93
        p.cyl('Foot',.022,.063,metres(x,1.66,.08),axis='X',seg=24,bevel=.0014)
        p.box('Foot',metres(.207,.603,.04),metres(x,1.354,.10),bevel=.004)
        for y in (1.15,1.42):
            p.bolt('Bolt',metres(x,y,.12),(0,0,1),r=.012,h=.01)
    if opened:
        b = p.bm()
        transform = Matrix.Rotation(radians(-100),4,'X') @ Matrix.Translation(metres(0,-1.66,-.08))
        bmesh.ops.transform(b,matrix=transform,verts=list(b.verts))
        # Pivot shoe sits on the slab just outside the frame. The free end is
        # pinned through the edge of the plate, clear of the stepped hinge.
        a = Vector((1.64,-1.18,.019))
        end = (transform @ Vector(metres(1.64,.2,.04))) * S
        p.box('Foot',metres(.25,.39,.048),metres(a.x,a.y,-.056),bevel=.003)
        p.box('Foot',metres(.07,.2,.106),metres(1.575,a.y,.018),bevel=.004)
        p.sweep('Zinc',[metres(*a),metres(*end)],prof=roundrect(.015,.038,.005,3),ref=(1,0,0))
        for pt in (a,end):
            p.cyl('Bolt',.012,.048,metres(1.614,pt.y,pt.z),axis='X',seg=18,bevel=.001)
            p.cyl('Foot',.022,.015,metres(*pt),axis='X',seg=18,bevel=.001)
        p.notes[''] = 'Hinge pin midpoint. Place at (0,4.08,1.66) from frame in Roblox studs. 100 degrees open.'
        p.views = [(-24,15),(57,29),(147,23)]
        p.detail = (metres(.89,.24,1.64),.52,32,2)
    else:
        p.notes[''] = 'Underside centre. Place at (0,4,0) from frame in Roblox studs. Hinge on +Z.'
        p.views = [(11,-61),(-36,-23),(25,48)]
        p.detail = (metres(-.89,0,0),.47,-24,-53)
    return p


def manhole_cover():
    return access_lid(False)


def hatch_lid_open():
    return access_lid(True)


def sodium_lamp():
    p = Prop('SodiumLamp','wall',texture_set='SodiumLamp',density_class='machine')
    # Wall saddle, cast ballast case, swept bracket and bracing strut.
    p.box('LtCast',metres(.98,.08,1.32),metres(0,-.04,0),bevel=.009,cull=[(0,1,0)])
    for s in (-1,1):
        for t in (-1,1):
            gallery_nut(p,s*.37,-.08,t*.51,1.09)
    p.box('LtCast',metres(.68,.48,.846),metres(0,-.31,-.077),bevel=.031,seg=4)
    p.box('LtRubber',metres(.705,.032,.87),metres(0,-.54,-.077),bevel=.004)
    p.box('LtCast',metres(.728,.087,.89),metres(0,-.594,-.077),bevel=.011)
    for s in (-1,1):
        for t in (-1,1):
            p.screw('Bolt',metres(.269*s,-.6375,-.077+.347*t),(0,-1,0),.013)
        for i in range(5):
            p.box('LtCast',metres(.044,.296,.041),metres(s*.352,-.30,-.274+.096*i),
                  bevel=.004,seg=2)
    p.cyl('LtCast',.052,.074,metres(0,-.194,.482),axis='Y',seg=24,bevel=.005)
    p.sweep('Zinc',[metres(0,-.27,.482),metres(0,-1.795,.482)] +
            [metres(0,-1.795-.305*sin(a),.177+.305*cos(a))
             for a in (i*pi/20 for i in range(1,11))]+[metres(0,-2.1,.072)],
            .028,seg=24,caps=False)
    p.sweep('LtGuard',[metres(0,-.628,-.117),metres(0,-1.504,.475)],.013,seg=16,caps=False)
    for y in (-1.51,-.426):
        p.cyl('LtGuard',.034,.039,metres(0,y,.482),axis='Y',seg=18,bevel=.003)

    def shell(mat,levels,top=False,bottom=False):
        rings = [[metres(x,y-2.1,z) for x,y in roundrect(w,d,r,7)] for w,d,r,z in levels]
        faces = loft(p,mat,rings)
        if bottom:
            rim = [f.verts[0] for f in faces[:32]]
            p._finish_faces([p.bm().faces.new(rim[::-1])],mat,smooth=False)
        if top:
            rim = [f.verts[3] for f in faces[-32:]]
            p._finish_faces([p.bm().faces.new(rim)],mat,smooth=False)

    # Rolled open edge returns up inside the reflector.
    shell('LtCast',[(4.05,.94,.44,-.34),(4.075,.965,.454,-.367),
                    (4.10,.99,.46,-.383),(4.235,1.125,.49,-.383),
                    (4.26,1.15,.496,-.37),(4.26,1.15,.496,-.337),
                    (4.23,1.12,.49,-.317),(4.16,1.05,.47,-.31),
                    (4.08,.97,.445,-.145),(3.94,.83,.39,-.05),
                    (3.75,.64,.29,.008),(3.48,.37,.162,.032)],top=True)
    p.lathe('LtCast',[metres(*q) for q in ((.20,.018),(.20,.06),(.18,.08),(.14,.09),
                                         (.132,.175),(.119,.19),(.09,.19))],metres(0,-2.1,0),seg=28)
    p.box('Reflector',metres(3.86,.795,.092),metres(0,-2.1,-.295),bevel=.013)
    p.box('LtRubber',metres(.27,.53,.21),metres(-1.667,-2.1,-.426),bevel=.013)
    for s in (-1,1):
        p.cyl('LtBrass',.024,.057,metres(-1.477,-2.1+s*.138,-.461),axis='X',seg=20,bevel=.002)
        for x in (-1.42,1.42):
            p.sweep('LtIron',[metres(x,-2.1+s*y,z) for y,z in
                    ((.44,-.224),(.568,-.30),(.59,-.38),(.56,-.41),(.476,-.414))],
                    prof=roundrect(.008,.031,.002,2),ref=(1,0,0),miter=True)
    arc = [metres(1.548+.138*sin(i*pi/20),-2.1+.138*cos(i*pi/20),-.461) for i in range(21)]
    p.sweep('SoxArc',[metres(-1.424,-1.962,-.461)]+arc+[metres(-1.424,-2.238,-.461)],
            .018,seg=20,caps=False)
    p.part('_Bowl','Same bracket origin. Prismatic diffuser, preserve transparency and warm emission.')
    shell('SoxBowl',[(3.35,.19,.085,-.711),(3.59,.43,.19,-.687),(3.82,.66,.296,-.633),
                     (3.946,.786,.36,-.565),(4.016,.856,.409,-.462),
                     (4.044,.884,.427,-.411),(4.14,.98,.44,-.4),(4.14,.98,.44,-.383)],bottom=True)
    p.notes[''] = ('Wall plane at saddle centre. Place light at (0,-.77,-2.1) Roblox studs. '
                   'Drive tube and prismatic diffuser together.')
    p.views = [(13,-16),(-42,-29),(42,29)]
    p.detail = (metres(-1.47,-2.1,-.449),.47,-27,-22)
    return p


def sleeve_oxide(nb):
    c,r,m,h = steel(nb,'Zinc')
    v = nb.noise(22,5,.64,stretch=(1,1,.052),dist=.24)
    grain = nb.noise(78,3,.67)
    z = nb.xyz()[2]
    run = nb.mul(nb.smooth(nb.add(v,nb.mul(grain,.13)),.622,.764),
                 nb.math('MAXIMUM',nb.smooth(z,.28,1.15),nb.smooth(z,.23,0)))
    rust = nb.mixc(grain,(.057,.019,.007),(.52,.157,.028))
    return nb.mixc(run,c,rust),nb.mixf(run,r,.84),nb.mixf(run,m,.03),nb.sub(h,nb.mul(run,.19))


def lid_plate(nb,opened):
    if opened:
        # Undo the hinge rotation for the stamping pattern in plate space.
        x,y,z = nb.xyz()
        a = radians(100)
        nb._co = nb.n('ShaderNodeCombineXYZ',X=x,
                      Y=nb.add(1.66*STUD,nb.sub(nb.mul(y,cos(a)),nb.mul(z,sin(a)))),
                      Z=nb.add(.08*STUD,nb.add(nb.mul(z,cos(a)),nb.mul(y,sin(a)))))
    return steel(nb,'Nosing')


def sodium_optic(nb,arc=False):
    x,y,z = nb.xyz()
    dust = nb.noise(68,5,.65)
    flutes = nb.math('PINGPONG',nb.mul(x,149),1)
    ribs = nb.math('PINGPONG',nb.mul(nb.add(y,z),182),1)
    ridge = nb.add(nb.mul(flutes,.83),nb.mul(ribs,.17))
    glow = nb.mixc(ridge,(.61,.203,.027),(1,.593,.144))
    if arc:
        return nb.mixc(dust,(1,.64,.19),(1,.876,.54)),.16,0,.009
    return nb.scalec(glow,nb.smooth(dust,.16,.85,.72,1.06)),nb.mixf(dust,.16,.33),0,nb.mul(ridge,.57)


def roof_specs():
    return {**lighting_specs(),
            'Sleeve': (sleeve_oxide,{}),
            'ShutChequer': (lid_plate,dict(opened=False)),
            'OpenChequer': (lid_plate,dict(opened=True)),
            'Reflector': (enamel,dict(base=(.694,.647,.486))),
            'SoxArc': surface(sodium_optic,arc=True,emissive=2.2,tint=(1,.55,.12)),
            'SoxBowl': surface(sodium_optic,clear=.34,emissive=1.35,tint=(1,.55,.12))}



def short_grating(p, d, length, z, reverse):
    """Welded bearing bars with four longitudinal binders and a folded chequer lip.
    Parameter u runs from the exposed nosing to the back of this pan.
    """
    def at(u):
        return -d-length+u if reverse else -d-u

    def strip(mat, section):
        profile = prof_yz_alongX(chamfer([metres(at(u), h) for u, h in section], .0017))
        p.sweep(mat, [metres(x, 0, z) for x in (-1.75, 1.75)], prof=profile, caps=False)

    strip('Nosing', [(0, 0), (.17, 0), (.17, -.025), (.024, -.025),
                     (.024, -.138), (0, -.138)])
    count = round((length-.17)/.132)
    for i in range(count):
        u = .17+(length-.211)*i/count
        strip('Tread', [(u, 0), (u+.041, 0), (u+.041, -.104), (u, -.104)])
    strip('Zinc', [(length-.041, 0), (length, 0), (length, -.138), (length-.041, -.138)])
    for x in (-1.23, -.41, .41, 1.23):
        p.sweep('Zinc', [metres(x, at(u), z-.121) for u in (.024, length-.041)],
                prof=chamfer([metres(i, j) for i, j in
                              [(-.022,-.017), (.022,-.017), (.022,.017), (-.022,.017)]], .0015),
                caps=False)


def short_flight(bridge):
    name = 'SumpBridge' if bridge else 'WalkSteps'
    p = Prop(name, 'free', texture_set=name, density_class='large')
    length = 8 if bridge else 3
    note = ('Blender studs, d=-Y, 4 wide. ' +
            ('Origin at walk edge (26 above floor). d 0..5 level at Z=0. '
             'd 5..6, 6..7, 7..8 at Z=-2/3, -4/3, -2. Butt gallery at d=8. '
             'Ramp (d,Z)=(5,0) to (8,-2).' if bridge else
             'Origin on deck under first nosing. d 0..1, 1..2, 2..3 at Z=2/3, 4/3, 2. '
             'Butt walk at d=3. Ramp (d,Z)=(0,0) to (3,2).') +
            ' Disable mesh collisions. Keep the ramp inside X=+/-1.75.')
    p.notes[''] = note
    p.views = [(28,22),(-57,19),(113,-12)] if bridge else [(148,26),(-121,24),(38,-12)]
    p.detail = (metres(.85,-5.1,-.18),1.03,38,31) if bridge else (metres(.34,-.93,1.1),.94,158,36)
    pitch = (-2 if bridge else 2)/3

    def level(d):
        return pitch * (max(0, d-5) if bridge else min(d+1, 3))

    # Outward-facing channel with a level cut against the bottom shoe.
    # Split both sides of the web where the vertical and level cuts meet.
    cut = .06-2/3
    profile = chamfer([(0, -.93), (.25, -.93), (.25, -.887), (.043, -.887),
                       (.043, .001), (.25, .001), (.25, .044), (0, .044)], .008)
    if not bridge:
        profile.insert(8, (.043, cut))
        profile.append((0, cut))
    for side in (-1, 1):
        x = side*1.875
        rings = []
        for d in ((0, 5, 8) if bridge else (0, 2, 3)):
            ring = []
            for u, h in profile:
                depth, z = d, level(d)+h
                if not bridge and d == 0 and z < .06:
                    depth, z = (.06-z)/pitch, .06
                ring.append(metres(side*(1.75+u), -depth, z))
            rings.append(ring if side > 0 else ring[::-1])
        fs = loft(p, 'Zinc', rings)
        if not bridge:
            heel = [f.verts[0] for f in fs[:len(profile)]]
            toe = [v for v in heel if abs(v.co.y) < 1e-6]
            p._finish_faces([p.bm().faces.new(toe[::-1])], 'Zinc', smooth=False)
        if not bridge:
            p.box('Foot', metres(.25, .87, .06), metres(x, -.435, .03), bevel=.0024)
            access_anchor(p, 'Bolt', (x, -.714, .06), (0, 0, 1), .91)
        # Inset end plates close the channels and bear against the adjoining web.
        ends = [(0, 1), (8, -1)] if bridge else [(3, -1)]
        for d, sign in ends:
            mid = d+sign*.03
            p.box('Foot', metres(.207, .06, .828), metres(side*1.8965, -mid, level(mid)-.443),
                  bevel=.002, seg=1)
            for h in (-.205, -.68):
                access_anchor(p, 'Bolt', (side*1.895, -d-sign*.06, level(mid)+h), (0, -sign, 0))
    if bridge:
        # Cross-girders directly beneath all four binders.
        for d in (.14, 2.5, 4.86):
            p.box('Zinc', metres(3.5, .16, .31), metres(0, -d, -.293), bevel=.003)
    p.part('_Grating', note)
    if bridge:
        short_grating(p, 0, 5, 0, True)
    for i in range(3):
        short_grating(p, 5+i if bridge else i, 1, (i+1)*pitch, bridge)

    p.part('_Guard', note)
    def slope(d):
        return pitch if (d > 5 if bridge else d < 2) else 0

    def align(d, sign=1):
        axis = Vector((0, -sign, sign*slope(d))).normalized()
        return Vector((0, 0, 1)).rotation_difference(axis).to_matrix()

    for side in (-1, 1):
        x = side*1.875
        def pt(d, h):
            return metres(x, -d, level(d)+h)

        knee = 5 if bridge else 2
        for h, mat in [(3.67, 'Grip'), (1.83, 'Yellow')]:
            a, b = .1, length-.1
            path = [pt(d, h) for d in (a, knee-.15, knee, knee+.15, b)]
            p.sweep(mat, path, .024, seg=24, caps=False, miter=True)
            for d, sign in [(a, -1), (b, 1)]:
                p.lathe('Yellow', [metres(r, z) for r, z in
                                   [(.08, -.03), (.09, -.022), (.09, .004), (.076, .024), (0, .03)]],
                        pt(d, h), rot=align(d, sign), seg=20)

        for d in ((.42, 4.61, 7.58) if bridge else (.42, 2.58)):
            p.sweep('Yellow', [pt(d, .16), pt(d, 3.67)], .024, seg=20, caps=False)
            # Round post shoes sit on the flange plane even on the pitched portion.
            rings = []
            for r, h in [(.115, .044), (.115, .174), (.096, .195), (.096, .275), (.08, .286)]:
                ring = []
                for j in range(18):
                    a = j*pi/9
                    y = r*sin(a)
                    dz = -slope(d)*y if h == .044 else 0
                    ring.append(Vector(pt(d, h)) + Vector(metres(r*cos(a), y, dz)))
                rings.append(ring)
            loft(p, 'Foot', rings)
            access_anchor(p, 'Bolt', (x+side*.090, -d, level(d)+.225), (side, 0, 0), .58)
            for h in (1.83, 3.67):
                p.lathe('Yellow', [metres(r, z) for r, z in
                                   [(.079, -.18), (.102, -.162), (.102, -.14), (.097, -.13),
                                    (.097, .13), (.102, .14), (.102, .162), (.079, .18)]],
                        pt(d, h), rot=align(d), seg=16)
                access_anchor(p, 'Bolt', (x+side*.091, -d, level(d)+h), (side, 0, 0), .56)
    return p.main()


def walk_steps():
    return short_flight(False)


def sump_bridge():
    return short_flight(True)



# Objects recovered from the drained bed

def bed_finish(nb, base, rough=.54, scar=(.08,.073,.056), metalness=0, film=.24):
    # Only patches of the deposit remain on loose objects. Keep the wet
    # concrete's sediment colour on the underside, where water drained last.
    z = nb.mul(nb.xyz()[2], S)
    n = nb.noise(19, 6, .65, seed=2.1)
    grit = nb.noise(280, 3, .63)
    scratch = nb.noise(84, 3, .58, stretch=(.15,1,2.6), dist=.38)
    wear = nb.add(nb.mul(nb.edge(.0023),nb.smooth(n,.27,.74)),
                  nb.smooth(scratch,.68,.79,0,.78))
    col = nb.mixc(wear,nb.scalec(base,nb.smooth(n,.16,.79,.57,1.14)),scar)
    col = nb.scalec(col,nb.smooth(nb.ao(.021),.12,1,.34,1))
    h = nb.sub(nb.mul(grit,.078),nb.mul(wear,.075))
    substrate = (col,nb.mixf(wear,rough,.66),metalness,h)
    slime, rr, mm, hh = wet(nb,z,substrate)
    mask = nb.add(nb.mul(film,nb.smooth(n,.21,.75,.2,1)),
                  nb.smooth(nb.add(z,nb.mul(nb.sub(grit,.5),.052)),.078,.005,0,.65))
    return (nb.mixc(mask,col,slime),nb.mixf(mask,substrate[1],rr),
            nb.mixf(mask,metalness,mm),nb.mixf(mask,h,hh))


def dipped_glove(nb):
    z = nb.mul(nb.xyz()[2],S)
    crinkle = nb.noise(48,6,.71,stretch=(1,.42,1.2),dist=.73)
    scuff = nb.smooth(nb.noise(104,4,.6,stretch=(.16,1,1.8)),.615,.728)
    rough = nb.mixf(crinkle,.27,.59)
    col = nb.mixc(crinkle,(.004,.006,.007),(.022,.027,.026))
    col = nb.mixc(nb.mul(scuff,.6),col,(.09,.074,.048))
    bed = wet(nb,z,(col,rough,0,0))
    grit = nb.noise(155,4,.69,seed=4)
    sediment = nb.smooth(nb.add(nb.noise(18,5,.68),nb.mul(grit,.24)),.64,.79,0,.76)
    sediment = nb.add(sediment,nb.smooth(z,.043,0,0,.53))
    colour = nb.mixc(sediment,col,bed[0])
    return (nb.scalec(colour,nb.smooth(nb.ao(.022),.11,1,.27,1)),
            nb.mixf(sediment,rough,.74),0,nb.add(nb.mul(crinkle,.114),nb.mul(grit,.066)))


def worn_fibre(nb):
    col,r,m,h = bed_finish(nb,(.68,.65,.53),.43,(.29,.20,.103),0,.27)
    scratch = nb.noise(138,3,.62,stretch=(.09,1,1.6),dist=.24)
    grain = nb.noise(23,6,.67,seed=7)
    abrasion = nb.mul(nb.smooth(grain,.51,.676),nb.smooth(scratch,.577,.723))
    return (nb.mixc(abrasion,col,(.12,.081,.026)),nb.mixf(abrasion,r,.78),
            m,nb.sub(h,nb.mul(abrasion,.091)))


def lost_specs():
    specs = {key:(bed_finish,dict(base=base,rough=r,scar=sc,metalness=m,film=f))
            for key,base,r,sc,m,f in (
        ('Ebonite',(.021,.026,.023),.46,(.125,.115,.089),0,.38),

        ('Phenolic',(.37,.074,.019),.43,(.17,.063,.024),0,.29),
        ('DarkOptic',(.022,.041,.044),.12,(.23,.26,.22),.24,.16),
        ('LampTrim',(.48,.41,.28),.35,(.24,.113,.034),.8,.34),
        ('Suspension',(.147,.099,.052),.78,(.26,.21,.13),0,.54))}
    return dict(specs,Dipped=(dipped_glove,{}),GlassFibre=(worn_fibre,{}))


def bed_rest(p, tilt=None):
    # Balance both ends on the bed by finding their common tangent, then
    # recenter the actual mesh bounds. No reliance on nominal profile radii.
    bm = p.bm()
    verts = list(bm.verts)
    if tilt:
        axis, idx, split, lo, hi = tilt
        a = [v.co for v in verts if v.co[idx] <= split*STUD]
        b = [v.co for v in verts if v.co[idx] > split*STUD]
        def gap(angle):
            turn = Matrix.Rotation(radians(angle),3,axis)
            return min((turn @ v).z for v in a) - min((turn @ v).z for v in b)
        start = gap(lo)
        assert start * gap(hi) <= 0, p.name
        for _ in range(24):
            angle = (lo+hi)/2
            if gap(angle)*start > 0:
                lo = angle
            else:
                hi = angle
        assert abs(gap(angle)) < .00001, p.name
        turn = Matrix.Rotation(radians(angle),3,axis)
        bmesh.ops.rotate(bm,verts=verts,cent=(0,0,0),matrix=turn)
    low = [min(v.co[i] for v in verts) for i in range(3)]
    mid = [(low[i]+max(v.co[i] for v in verts))/2 for i in range(2)]
    bmesh.ops.translate(bm,verts=verts,vec=Vector((-mid[0],-mid[1],-low[2])))
    bm.normal_update()
    p.notes[''] = 'Bottom centre of bounds. Set directly on tank floor at Y=0.'
    return p


def hand_lamp():
    p = Prop('HandLamp','free',texture_set='HandLamp')
    def turned(mat,profile,n=40):
        p.lathe(mat,[metres(r,x) for r,x in profile],axis='X',seg=n)
    # Twin dry-cell body, rolled heel, moulded grip and wide bumper.
    turned('Ebonite',[(0,-.427),(.081,-.427),(.091,-.424),(.099,-.41),
                      (.099,-.379),(.093,-.371),(.087,-.369),(.087,-.348),
                      (.092,-.343),(.092,-.327),(.086,-.322),(.086,.121),
                      (.092,.134),(.105,.14),(.105,.17),(.099,.175),
                      (.103,.185),(.162,.277),(.174,.289),(.174,.303),
                      (.165,.31),(.165,.318),(.183,.326),(.188,.335),
                      (.188,.405),(.183,.417),(.172,.423),(.154,.423),
                      (.143,.414),(.143,.374)])
    for i in range(16):
        a = TAU*i/16
        path = [metres(x,r*cos(a),r*sin(a)) for x,r in
                ((-.312,.08),(-.294,.086),(-.027,.086),(-.012,.08))]
        p.sweep('Ebonite',path,.0075*STUD,seg=8,caps=False)
    for x in (.347,.392):
        p.torus('Ebonite',.187*STUD,.006*STUD,metres(x,0,0),axis='X',seg=40,side=8)
    turned('LampTrim',[(.097,.175),(.104,.176),(.106,.181),(.106,.19),(.105,.193)])
    turned('LampTrim',[(.144,.392),(.139,.398),(.13,.398),(.126,.395),(.126,.382)])
    turned('DarkOptic',[(.129,.388),(.098,.392),(.065,.394),(0,.395)],48)
    # Slide switch recessed between two raised rubber cheeks.
    p.box('Ebonite',metres(.157,.106,.035),metres(.058,0,.081),bevel=.0044,seg=3)
    for y in (-.042,.042):
        p.box('Ebonite',metres(.14,.021,.034),metres(.058,y,.101),bevel=.0026)
    p.box('Phenolic',metres(.079,.06,.027),metres(.039,0,.111),bevel=.0025)
    for i in range(4):
        p.box('Phenolic',metres(.008,.05,.007),metres(.017+.015*i,0,.126),bevel=.0006,seg=1)
    # Captive brass bail folded against the rear.
    p.cyl('LampTrim',.017*STUD,.207*STUD,metres(-.393,0,0),axis='Y',seg=16,bevel=.0009)
    path = [metres(-.393,-.101,0)]
    path += [metres(-.432-.081*sin(i*pi/16),-.101*cos(i*pi/16),0) for i in range(17)]
    path.append(metres(-.393,.101,0))
    p.sweep('LampTrim',path,.007*STUD,seg=10,caps=False)
    p.views = [(52,25),(-28,47),(116,15)]
    bed_rest(p,('Y',0,0,-17,0))
    p.detail = (metres(.34,0,.19),.183,63,27)
    return p


def dip_form(p):
    # Fuse the forms like a dipped rubber mould. Closing the inner cuff deep
    # inside the gauntlet preserves the hollow return during voxel remeshing.
    mesh = bpy.data.meshes.new('Glove mould')
    p.bm().to_mesh(mesh)
    ob = bpy.data.objects.new('Glove mould',mesh)
    SCN.collection.objects.link(ob)
    set_mode([ob],'OBJECT')
    mesh.remesh_voxel_size = .00165
    bpy.ops.object.voxel_remesh()
    smooth = ob.modifiers.new('Dipped webs','SMOOTH')
    smooth.iterations = 6
    smooth.factor = .62
    bpy.ops.object.modifier_apply(modifier=smooth.name)
    mesh = ob.data
    mesh.calc_loop_triangles()
    simplify = ob.modifiers.new('Preserve folds','DECIMATE')
    simplify.ratio = min(1,7700/len(mesh.loop_triangles))
    bpy.ops.object.modifier_apply(modifier=simplify.name)
    mesh = ob.data
    while mesh.uv_layers:
        mesh.uv_layers.remove(mesh.uv_layers[0])
    p.parts.pop('').free()
    b = p.bm()
    b.from_mesh(mesh)
    b.normal_update()
    p._finish_faces(list(b.faces),'Dipped',smooth=True)
    bpy.data.objects.remove(ob,do_unlink=True)
    bpy.data.meshes.remove(mesh)


def glove1974():
    p = Prop('Glove1974','free',texture_set='Glove1974')
    def skin(rows, count, ripple=0):
        loops = []
        for x,y,z,w,h in rows:
            loop = []
            for j in range(count):
                a = TAU*j/count
                # A crushed, nearly flat underside and buckled back.
                dz = sin(a)*h + ripple*(.42*sin(5*a+7*x)+.58*cos(3*a-13*x))
                loop.append(metres(x+ripple*cos(3*a+4*x),y+w*cos(a),max(.001,z+dz)))
            loops.append(loop)
        faces = loft(p,'Dipped',loops)
        start = [f.verts[0] for f in faces[:count]]
        p._finish_faces([p.bm().faces.new(start[::-1])],'Dipped',smooth=True)
        ends = [f.verts[3] for f in faces[-count:]]
        p._finish_faces([p.bm().faces.new(ends)],'Dipped',smooth=True)
    # Start inside the flared cuff, roll over the lip, then taper to the
    # collapsed wrist. Two diagonal compression folds cross the knuckles.
    skin([(-.245,0,.046,.122,.031),(-.38,.008,.05,.156,.037),
          (-.606,.012,.066,.199,.048),(-.626,.012,.066,.2,.05),
          (-.634,.012,.066,.209,.059),(-.629,.012,.066,.217,.066),
          (-.615,.012,.066,.219,.068),(-.602,.012,.066,.212,.061),
          (-.56,.009,.067,.206,.062),(-.422,.007,.057,.18,.056),
          (-.317,.007,.047,.154,.05),(-.262,0,.046,.147,.044),
          (-.24,0,.051,.149,.053),(-.226,0,.05,.145,.05),
          (-.201,0,.043,.142,.041),(-.183,.002,.051,.149,.052),
          (-.15,.002,.049,.146,.049),(-.124,.002,.041,.143,.043),
          (-.09,0,.05,.157,.05),(-.024,0,.058,.181,.061),
          (.066,0,.061,.19,.064),(.13,.004,.055,.188,.056),
          (.179,.006,.056,.182,.052),(.204,.004,.056,.168,.041),
          (.216,.002,.056,.14,.024),(.218,0,.056,.099,.011)],28,.008)
    # Each digit has different spread, crease positions and final curl.
    for y,length,spread,r,curl in ((-.127,.295,-.042,.044,.023),
                                    (-.039,.331,-.014,.044,.048),
                                    (.048,.303,.015,.041,.071),
                                    (.129,.243,.039,.036,.055)):
        rows = []
        for t,k in ((-.17,.68),(0,1.07),(.14,1),(.35,.98),(.39,.89),(.44,1),
                    (.59,.94),(.65,.85),(.69,.91),(.81,.87),(.89,.82),(.96,.59),(1,.23)):
            z = .052-.016*sin(pi*t)+curl*t*t
            rows.append((.181+t*length,y+spread*t,z,r*k,.86*r*k))
        skin(rows,14,.0019)
    skin([(-.095,-.111,.05,.039,.031),(-.052,-.153,.052,.061,.048),
          (.009,-.199,.05,.058,.047),(.048,-.236,.043,.049,.039),
          (.073,-.249,.044,.045,.037),(.101,-.259,.052,.047,.041),
          (.149,-.272,.067,.042,.037),(.177,-.273,.08,.035,.031),
          (.194,-.27,.091,.015,.014)],16,.003)
    dip_form(p)
    p.views = [(-19,61),(-108,20),(44,28)]
    p.detail = (metres(.28,0,.065),.211,-13,39)
    return bed_rest(p)


def hard_hat():
    p = Prop('HardHat','free',texture_set='HardHat')
    # The oval brim projects further over the face. Build a continuous
    # hollow return with a rolled edge and a moulded crown ridge.
    def ring(r,z,visor=0):
        loop = []
        for j in range(64):
            a = TAU*j/64
            x,y = .425*r*cos(a),.358*r*sin(a)
            peak = visor*max(0,-cos(a))**3
            rib = .025*math.exp(-(y/.047)**4)*max(0,min(1,(z-.195)/.12))
            loop.append(metres(x-peak,y,z-.24*peak+rib))
        return loop
    dome = [(1,.06),(.99,.126),(.96,.204),(.90,.275),(.81,.338),
            (.69,.388),(.54,.429),(.38,.452),(.24,.465),(.115,.469),(.03,.470)]
    rings = [ring(r*.974,z-.013) for r,z in reversed(dome)]
    rings += [ring(.984,.014),ring(1.01,-.002),ring(1.10,-.018,.093),
              ring(1.115,-.017,.097),ring(1.12,-.009,.098),
              ring(1.116,0,.096),ring(1.103,.003,.094),ring(1.025,.016,.005),
              ring(1.009,.024),ring(1.017,.04),ring(1.014,.05)]
    faces = loft(p,'GlassFibre',rings+[ring(r,z) for r,z in dome])
    bm = p.bm()
    for row,index in ((faces[:64],0),(faces[-64:],3)):
        vs = [f.verts[index] for f in row]
        p._finish_faces([bm.faces.new(vs[::-1] if index==0 else vs)],'GlassFibre',smooth=True)
    # Rolled sweatband, crossed canvas suspension and six riveted clips.
    def oval(a,r,z):
        return metres(.425*r*cos(a),.358*r*sin(a),z)
    band = [[oval(TAU*i/40,r,z) for i in range(40)]
            for r,z in ((.82,.014),(.84,.008),(.86,.014),(.86,.10),
                        (.85,.108),(.824,.104),(.82,.014))]
    loft(p,'Suspension',band)
    for i in range(6):
        a = i*pi/3
        p.box('Suspension',metres(.051,.061,.075),oval(a,.894,.074),
              rot=(0,0,a),bevel=.0028)
        p.lathe('LampTrim',[metres(r,d) for r,d in
                           ((.021,-.016),(.021,.002),(.018,.007),(.012,.011),(0,.012))],
                oval(a,1,.073),axis='X',rot=(0,0,a),seg=16)
        if i < 3:
            path = [oval(a,.848*cos(j*pi/18),.073+(.282+.014*i)*sin(j*pi/18))
                    for j in range(19)]
            p.sweep('Suspension',path,prof=roundrect(.020,.0032,.001,1),
                    ref=(cos(a),sin(a),0),caps=False)
    p.views = [(101,28),(-36,21),(41,58)]
    bed_rest(p,('X',2,.135,90,138))
    bmesh.ops.rotate(bm,verts=list(bm.verts),cent=(0,0,0),matrix=Matrix.Rotation(pi,3,'Z'))
    bm.normal_update()
    p.detail = (metres(0,-.16,.35),.287,-23,19)
    return p


def bare_deck():
    # Start from the complete gallery including all joists, ledgers and rivets.
    p = gallery_deck()
    p.name = p.texture_set = 'GalleryDeckBare'
    b = p.bm()
    toe = p._mat('Yellow')
    bmesh.ops.delete(b, geom=[f for f in b.faces if f.material_index == toe], context='FACES')
    p.notes[''] += ' No toe. Reinstate ToeBoard only along protected edges.'
    return p


def toe_board():
    p = Prop('ToeBoard', 'free', texture_set='ToeBoard', density_class='machine')
    p.box('ToeYellow', metres(12, .035, .5), metres(0, 0, .25), bevel=.0025)
    p.notes[''] = ('Deck top, toe centreline, length centred on X. Blender (0,-7.6375,0) '
                   'on GalleryDeckBare. Scale X only, 0.4 to 1.6.')
    p.detail = (metres(5.64, 0, .25), .29, 29, 15)
    p.views = [(0, 5), (52, 11), (-77, 7)]
    return p


def toe_paint(nb):
    # Stretch the existing paint breakup along the rolling direction. Avoid
    # transverse chips or fasteners that change shape when sizing a gap.
    nb._co = nb.vmul(nb.co(), (.28, 1, 1))
    return steel(nb, 'Yellow')


def end_right():
    p = handrail_end()
    p.name = 'HandrailEndR'
    p.texture_set = 'HandrailsR'
    p.density_class = 'rail'
    b = p.bm()
    for v in b.verts:
        v.co.x *= -1
    bmesh.ops.reverse_faces(b, faces=list(b.faces))
    b.normal_update()
    p.notes[''] = ('Deck top under end post. Mate at Blender X=+1. Closed return to X=-.64. '
                   'Shoe bears on the channel at Y=-.1, identical to HandrailEnd.')
    return p


def door_panel():
    # Make the arrises in one pass, then bisect the casting for two continuous
    # 23 x 34 charts. There is no extra jamb, bevel or return at the join.
    p = Prop('WallPanelDoor', 'free', texture_set='WallPanelDoor', density_class='wall')
    note = ('Floor centre of exposed face. Span Blender X +/-23, return into wall +Y .5. '
            'Clear opening X +/-4, Z 24..32. Keep both halves on the same origin. Water at 20.')
    for sign, suffix in ((-1, ''), (1, '_Right')):
        p.part(suffix, note)
        b = p.bm()
        slab_hole(p, 'WallA', *metres(46,34,.5), metres(-4,7,4,15),
                  pos=metres(0,.25,17), bevel=.009)
        bmesh.ops.delete(b, geom=[f for f in b.faces if f.normal.y > .999], context='FACES')
        bmesh.ops.bisect_plane(b, geom=list(b.verts)+list(b.edges)+list(b.faces),
                               plane_co=(0,0,0), plane_no=(sign,0,0), clear_inner=True, dist=1e-6)
        b.normal_update()
    p.views = [(0,0),(-46,6),(38,-12)]
    p.detail = (metres(3.85,0,23.2), 2.55, -26, 10)
    return p.main()


# Kit A's section unfolding keeps long folded steel true to scale. Here the
# split wall also needs a continuous projection across its construction edges.
DENSITY_TARGET['wall'] = 48
section_props = {'GalleryDeckBare', 'SumpBridge', 'WalkSteps', 'WallPanelDoor',
                 'HandrailEndR', 'ToeBoard', 'StillingTube', 'SampleRiser', 'OverflowBox',
                 'LevelBoard'}


def unwrap_and_pack(objects, output_size, bake_size):
    if objects[0]['prop'] not in section_props:
        return standard_unwrap(objects, output_size, bake_size)
    units = []
    for o in objects:
        me = o.data
        uv = me.uv_layers['Atlas'].data
        panels, wall = [], []
        for f in me.polygons:
            k = me.materials[f.material_index].name[2:]
            loops = list(f.loop_indices)
            if k == 'WallA' and f.normal.y < -.99999:
                for i in loops:
                    v = me.vertices[me.loops[i].vertex_index].co
                    uv[i].uv = v.x, v.z
                wall.extend(loops)
                continue
            u = f.normal.orthogonal().normalized()
            v = f.normal.cross(u)
            for i in loops:
                q = me.vertices[me.loops[i].vertex_index].co
                uv[i].uv = (q.dot(u), q.dot(v))
            w = 1
            if k in ('DeckPlate','Nosing','Tread') and f.normal.z > .99:
                w = 2.02 if k == 'DeckPlate' else 1.75
            if k == 'Scale':
                w = 1.55
            panels.append((f,w))
        if wall:
            units.append((o, wall, 1))
        units.extend(develop_sections(o, panels))
        o['hidden_faces'] = []
    scale, places, units, rotated, _, margin = fit_islands(units, output_size)
    for (o,loops,_), coords, (x,y,turn) in zip(units,rotated,places):
        uv = o.data.uv_layers['Atlas'].data
        if turn:
            coords = np.stack([coords[:,1],coords[:,0].max()-coords[:,0]],1)
        for i, q in zip(loops, coords*scale + [x+margin,y+margin]):
            uv[i].uv = q
    return False


# Keep the authored pivot for each piece even when a second sheet is needed.
def bake_set(objects, name, bake_size, output_size):
    primary = []
    values = {}
    for o in objects:
        if o.name not in ('WallPanelDoor_Right', 'SumpBridge_Grating'):
            primary.append(o)
            continue
        files, d = standard_bake([o], o.name, bake_size, output_size)
        extra_sets[o.name] = dict(bake_px=bake_size,output_px=output_size,maps=files)
        values.update(d)
    files, d = standard_bake(primary, name, bake_size, output_size)
    values.update(d)
    return files, values


def delivery_notes():
    path = os.path.join(OUT,'manifest.json')
    with open(path,encoding='utf-8') as f:
        doc = json.load(f)
    assert doc['kit'] == KIT
    doc['texture_sets'].update(extra_sets)
    for m in doc['meshes']:
        if m['name'] in extra_sets:
            m['texture_set'] = m['name']
    with open(path+'.tmp','w',encoding='utf-8') as f:
        json.dump(doc,f,indent=2)
    os.replace(path+'.tmp',path)
    lines = ['# Clearwell B', '', 'All dimensions are in studs. Blender uses Z up and -Y front. '
             'Roblox local coordinates are (-x, z, y). All pieces of a prop share its origin. '
             'Apply the individual pivot offsets in manifest.json before placing the group.',
             '', 'Each square set includes Color, OpenGL Normal, Rough and Metal PNGs. '
             'Density excludes reduced hidden faces.', '',
             '| Prop | Triangles | Visible px/stud, min / median | Sets and output pixels |',
             '| --- | ---: | ---: | --- |']
    notes = ['', '## Mounting and material settings', '']
    for name, d in doc['density'].items():
        parts = [m for m in doc['meshes'] if m['prop'] == name]
        sets = list(dict.fromkeys(m['texture_set'] for m in parts))
        sizes = ', '.join('%s %d' % (k, doc['texture_sets'][k]['output_px']) for k in sets)
        lines.append('| %s | %d | %.2f / %.2f | %s |' %
                     (name, sum(m['tris'] for m in parts), d['visible_minimum'], d['visible_median'], sizes))
        notes += ['### '+name, '']
        notes.extend(dict.fromkeys(m['mounting'] for m in parts if m['mounting']))
        for m in parts:
            if 'roblox' in m:
                notes += ['', m['name']+' uses '+ ' · '.join('%s = %s' % item for item in m['roblox'].items())]
        notes.append('')
    notes += ['## Placement notes', '',
              'SampleRiser has a 26-stud drop and the specified water mark 20 above its bottom. '
              'At deck height 24 this puts its tip two studs below floor and its mark two below '
              'the main tank line. Provide a floor socket and use the 24-stud head option '
              '(`--deck-riser`) when rebuilding for this placement. Check the mounting entry '
              'above for the current datum.', '',
              'HandrailEndR uses the Kit A post, return and finishes with an independent UV sheet. '
              'The original Handrails atlas is unchanged.', '',
              '## Review status', '', 'Pending review and round-trip verification. Studio placement, lighting, '
              'collision ramps and animated overlays are outside this asset build.']
    with open(os.path.join(OUT,'REPORT.md'),'w',encoding='utf-8') as f:
        f.write('\n'.join(lines+notes)+'\n')


def review_kit(kit, props, groups):
    # Clear the support plane and keep the tall items inside the review backdrop.
    if '--shape' not in ARGS and '--review-only' not in ARGS:
        delivery_notes()
    for p in props:
        pts = np.array([v.co[:] for o in groups[p.name] for v in o.data.vertices])
        offset = Vector((0, 0, -pts[:,2].min() if p.kind != 'wall' else -pts[:,2].mean()))
        if p.kind == 'wall' and pts[:,1].max() > 0:
            offset.y = -pts[:,1].max()
        scale = min(1, 3.6/np.ptp(pts, axis=0).max())
        for o in groups[p.name]:
            o.data.transform(Matrix.Scale(scale,4) @ Matrix.Translation(offset))
            o.data.update()
        if p.detail:
            p.detail = ((Vector(p.detail[0])+offset)*scale,p.detail[1]*scale,*p.detail[2:])
    SCN.render.use_persistent_data = True
    standard_review(kit,props,groups)


def main():
    builders = {
        'GalleryDeckBare':bare_deck, 'ToeBoard':toe_board, 'HandrailEndR':end_right,
        'WallPanelDoor':door_panel, 'ManholeFrame':manhole_frame, 'ManholeCover':manhole_cover,
        'HatchLidOpen':hatch_lid_open, 'SodiumLamp':sodium_lamp,
        'HandLamp':hand_lamp, 'Glove1974':glove1974, 'HardHat':hard_hat,
        'WalkSteps':walk_steps, 'SumpBridge':sump_bridge,
        'DrainValveStand':pedestal, 'Handwheel':wheel, 'StandGauge':stand_gauge,
        'LevelBoard':board, 'LevelPointer':counterweight, 'StillingTube':stilling_tube,
        'OverflowBox':overflow, 'FlapValve':flap_valve,
        'SamplingTap':sampling_tap, 'SampleRiser':sample_riser,
    }
    wanted = ARGS[ARGS.index('--only')+1].split(',') if '--only' in ARGS else list(builders)
    props = [builders[k]() for k in wanted]
    if '--review-only' in ARGS:
        return review_export(KIT,props)
    names = {s for p in props for slots in p.slots.values() for s in slots}
    specs = {s:(steel,dict(finish=s)) for s in names}
    specs.update(lighting_specs())
    specs.update(roof_specs())
    specs.update(lost_specs())
    specs.update({'WallA':(concrete,dict(variant=1)), 'ToeYellow':(toe_paint,{})})
    if '--shape' not in ARGS:
        specs.update(instrument_specs(names))
    specs.update({'WetTube':(tank_finish,dict(head=24,zinc=True)),
                  'WetIron':(tank_finish,dict(head=0)),
                  'WetSample':(tank_finish,dict(head=24 if '--deck-riser' in ARGS else 26,zinc=True)),
                  'TapBronze':(bronze,dict(polish_y=-.124))})
    if '--shape' in ARGS:
        specs = {s:(flat,dict(c=(.45,.45,.45))) for s in names}
    compact = {'LevelPointer', 'StandGauge', 'SamplingTap', 'FlapValve', 'SampleRiser'}
    sizes = {p.texture_set: (1024,1024) if p.name in compact else (2048,2048) for p in props}
    run_kit(KIT, props, specs, resolutions=sizes)
    if NORENDER and '--shape' not in ARGS:
        delivery_notes()


if not os.environ.get('BW_NOMAIN'):
    main()
