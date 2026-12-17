# --!strict
"""Floor 2, Clearwell C. Assemble with art/hq/assemble.py and use --cycles-review.

Dimensions in the setting-out tables are studs. All vertices, bevels and review
distances are in metres. Blender front -Y, up Z. The assembler resolves only
direct dependencies, so include A before B for its water and steel finishes.
"""
# kit-requires: f2_room2_clearwell_a.py
# kit-requires: f2_room2_clearwell_b.py

KIT = 'F2_Room2_Clearwell_C'
FRONT = (pi/2, 0, 0)
OUTWARD = (0, -1, 0)
UP = (0, 0, 1)


def fitting(name, kind='wall', density='machine'):
    return Prop(name, kind, texture_set=name, density_class=density)


def facing(p, key, profile, at=(0,0,0), n=40):
    """Turn towards the crew. Profile pairs are radius, distance towards -Y."""
    return turned(p, key, profile, at, n, rot=FRONT)


def hex_cap(p, key, profile, at=(0,0,0), rot=FRONT):
    for f in turned(p, key, profile, at, 6, rot=rot):
        f.smooth = False


def web(p, key, outline, front, back):
    return plate_y(p, key, [metres(*q) for q in outline], -front*STUD, -back*STUD)


def penstock_wheel():
    p = fitting('PenstockWheel', 'free', 'hand')
    p.torus('Rim', 1.11*STUD, .09*STUD, (0,0,0), axis='Y', seg=96, side=16)
    # Oval arms flare into the hub and rim with a radius at each toe.
    for i in range(6):
        a = TAU*i/6
        rings = []
        for r,w,d in [(.201,.142,.083),(.228,.121,.076),(.251,.099,.066),
                      (.282,.086,.059),(.341,.077,.052),(.876,.059,.044),
                      (.96,.063,.046),(.996,.073,.049),(1.025,.093,.055),(1.063,.128,.064)]:
            rings.append([metres(r*cos(a)-w*sin(a)*cos(b), -d*sin(b),
                                 r*sin(a)+w*cos(a)*cos(b)) for b in (j*TAU/16 for j in range(16))])
        faces = loft(p,'CastSpoke',rings)
        p._finish_faces(faces[:48]+faces[-32:], 'PumpGreen')
    facing(p,'CastSpoke',[(.098,-.19),(.158,-.19),(.176,-.172),(.176,-.125),
                           (.188,-.106),(.227,-.089),(.235,-.065),(.235,.063),
                           (.222,.083),(.187,.097),(.098,.097),(.098,-.19)], n=48)
    facing(p,'Turned',[(.155,.097),(.155,.11),(.148,.119),(.083,.119)], n=40)
    hex_cap(p,'Rim',[(.123,.119),(.128,.129),(.128,.169),(.113,.182),(.07,.182)])
    facing(p,'Turned',[(.075,.179),(.069,.19),(0,.19)], n=32)
    p.box('Brass',metres(.056,.224,.055),metres(0,-.004,.161),bevel=.002)
    for i in range(3):
        axis = [v.co[i] for v in p.bm().verts]
        assert abs(min(axis)+max(axis)) < 1e-6
    p.notes[''] = ('Hub and bounding-box centre coincide. Spin about Roblox local Z '
                   '(outward -Z, Blender -Y). Mount at (0,3.2,-1.3) from Headstock.')
    p.views = [(0,0),(-44,22),(137,-14)]
    p.detail = (metres(.135,-.04,.02),.316,29,24)
    return p


def reduction_gear(p, z, teeth, phase):
    # Shared .045 module. The pitch circles touch at 3.47, half a tooth
    # out of phase. Relieved tips, flat lands and grease in the root fillets.
    r = .0225*teeth
    rings = []
    for depth, relief in [(.571,.008),(.582,0),(.765,0),(.777,.008)]:
        ring = []
        for i in range(teeth):
            for u,h in [(-.5,-.052),(-.335,-.052),(-.225,.002),(-.116,.041),
                        (.116,.041),(.225,.002),(.335,-.052)]:
                a = TAU*(i+u+phase)/teeth
                ring.append(metres((r+h-relief)*cos(a),-depth,z+(r+h-relief)*sin(a)))
        rings.append(ring)
    faces = loft(p,'Gunmetal',rings)
    for j,f in enumerate(faces):
        f.smooth = False
        if j%7 in (2,3,4):
            p._finish_faces([f],'Turned')
    # Close the webs with a recessed face on either side of the teeth.
    for row, reverse in [(faces[:7*teeth],True),(faces[-7*teeth:],False)]:
        ring = [f.verts[0 if reverse else 3] for f in row]
        face = p.bm().faces.new(ring[::-1] if reverse else ring)
        p._finish_faces([face],'Gunmetal',smooth=False)
    at = (0,0,z)
    facing(p,'Gunmetal',[(r-.095,.777),(r-.095,.794),(r-.105,.805),
                         (r-.137,.805),(r-.147,.777)],at,teeth*2)
    facing(p,'Brass',[(.157,.777),(.152,.807),(.133,.824),(.092,.824)],at,32)
    if teeth == 24:
        for j in range(6):
            a = j*pi/3
            access_anchor(p,'Bolt',(.31*cos(a),-.777,z+.31*sin(a)),OUTWARD,1.02)
        hex_cap(p,'Turned',[(.119,.824),(.119,.877),(.101,.897),(0,.897)],at)


def stem_cover(p):
    base = 4.72
    turned(p,'Pedestal',[(.34,base),(.34,4.79),(.323,4.81),(.26,4.83),
                         (.228,4.885),(.222,4.97),(.187,4.985),(.181,4.985)])
    for i in range(4):
        a = TAU*i/4+pi/4
        access_anchor(p,'Bolt',(.292*cos(a),.292*sin(a),4.81),UP,.74)
    # Open longitudinal inspection slot, including the returns into the bore.
    start,end = -pi/2+.39, 1.5*pi-.39
    profile = [(.161,4.968),(.188,4.968),(.188,9.034),(.161,9.034),(.161,4.968)]
    p.lathe('PumpGreen',[metres(*v) for v in profile],seg=44,a0=start,a1=end)
    for a in (start,end):
        p.box('PumpGreen',metres(.027,.011,4.066),metres(.1745*cos(a),.1745*sin(a),7.001),
              rot=(0,0,a),bevel=.0014)
    turned(p,'Seal',[(.145,4.959),(.145,9.062)])
    turned(p,'Pedestal',[(.171,9.028),(.215,9.028),(.222,9.04),(.222,9.105),
                         (.196,9.124),(.168,9.171),(.117,9.204),(.05,9.22),(0,9.22)])
    for z in (5.12,7.01,8.89):
        p.box('PumpGreen',metres(.503,.111,.12),metres(.33,-.089,z),bevel=.009)
    p.box('Brass',metres(.54,.05,3.966),metres(.369,-.169,7.005),bevel=.005,
          front_surf='Position')
    for z in (5.121,8.889):
        p.screw('Turned',metres(.567,-.194,z),OUTWARD,.009)
    # Shut index anchored inside the slot. Keep the plate legible past the tip.
    p.box('Vermilion',metres(.104,.082,.112),metres(0,-.162,5.411),bevel=.004)
    web(p,'Vermilion',[(-.057,5.353),(.049,5.353),(.204,5.411),
                       (.049,5.469),(-.057,5.469)],.221,.20)


def headstock():
    p = fitting('Headstock','free')
    p.box('Pedestal',metres(1.8,1.8,.151),metres(0,0,.0755),bevel=.015,seg=4)
    for x in (-.708,.708):
        for y in (-.708,.708):
            access_anchor(p,'Bolt',(x,y,.151),UP,1.94)
            turned(p,'Turned',[(.047,.262),(.047,.315),(.04,.326),(0,.326)],(x,y,0),16)
    turned(p,'Pedestal',[(.716,.151),(.716,.219),(.70,.244),(.612,.26),(.568,.296),
                         (.495,.468),(.461,.524),(.444,.646),(.344,2.287),(.36,2.342),
                         (.418,2.389),(.521,2.487),(.616,2.506),(.625,2.52),
                         (.625,2.589),(.601,2.6),(.421,2.6)],n=48)
    for j in range(8):
        a = TAU*j/8
        rings = []
        for z,r,w,b in [(.217,.671,.149,.344),(.30,.656,.14,.323),(.48,.567,.115,.234),
                        (.665,.506,.102,.169),(2.174,.41,.086,.153),
                        (2.316,.432,.093,.169),(2.507,.581,.143,.25)]:
            rings.append([metres((r-b/2+x)*cos(a)-y*sin(a),(r-b/2+x)*sin(a)+y*cos(a),z)
                          for x,y in roundrect(b,w,.029,3)])
        loft(p,'Pedestal',rings)
    # Sand-cast gear case and rolled lip around the inspection recess.
    p.box('Pedestal',metres(1.491,1.20,.551),metres(0,.025,2.8755),bevel=.041,seg=4)
    p.box('Seal',metres(1.42,1.08,.057),metres(0,.047,3.14),bevel=.007)
    p.box('Pedestal',metres(1.377,1.114,.944),metres(0,.057,3.608),bevel=.059,seg=5)
    facing(p,'Pedestal',[(0,-.592),(.633,-.592),(.683,-.557),(.705,-.486),(.705,.478),
                          (.691,.518),(.644,.553),(0,.553)],(0,0,4.01),64)
    p.box('Pedestal',metres(.891,.835,.235),metres(0,0,4.6025),bevel=.024,seg=3)
    for z,r in [(3.2,.413),(4.01,.65)]:
        facing(p,'Seal',[(0,.483),(r,.483),(r,.56),(r-.022,.572),(0,.572)],(0,0,z),48)
    # Rim of the figure-eight casting, tangential flanks joining the two arcs.
    rim = []
    for z,r,a0,a1,count in [(4.01,.661,-.285,pi+.285,36),(3.2,.399,pi+.285,TAU-.285,30)]:
        rim.extend([(r*cos(a),-.58,z+r*sin(a)) for a in
                    (a0+(a1-a0)*j/count for j in range(count+1))])
    p.sweep('Pedestal',[metres(*q) for q in rim],closed=True,ref=OUTWARD,
            prof=roundrect(.082*STUD,.317*STUD,.005,3))
    reduction_gear(p,3.2,12,0)
    reduction_gear(p,4.01,24,.5)
    facing(p,'Turned',[(.104,.811),(.104,.96),(.128,.978),(.128,1.083),
                       (.111,1.11),(.096,1.11),(.096,1.30),(0,1.30)],(0,0,3.2),36)
    p.box('Pedestal',metres(1.278,.243,.332),metres(0,-.685,2.736),bevel=.022,seg=4)
    p.box('PumpGreen',metres(.965,.053,.204),metres(0,-.8295,2.728),bevel=.006,seg=3)
    for side in (-1,1):
        access_anchor(p,'Bolt',(side*.552,-.8065,2.722),OUTWARD,1.15)
        for z in (3.384,3.91):
            access_anchor(p,'Bolt',(side*.69,.055,z),(side,0,0),1.04)
    turned(p,'Brass',[(.077,.666),(.083,.739),(.047,.756),(.044,.817),
                      (.055,.839),(.033,.865),(0,.865)],(0,-.145,4.088),16,'X')
    stem_cover(p)
    p.notes[''] = ('Deck top at spindle centre, 0.9 from wall, deck elevation 24. '
                   'Wheel hub at Roblox (0,3.2,-1.3), axle local Z. 12 to 24 tooth reduction. '
                   'Blank boss centre (0,2.728,-.856), usable .86 x .15. '
                   'Stem cover 4.72 to 9.22. Scale shows SHUT.')
    p.views = [(0,3),(-43,18),(63,-8)]
    p.detail = (metres(0,-.548,3.85),.914,21,10)
    return p



def penstock_gate():
    p = fitting('PenstockGate')
    # The machined seat sets the shut plane. The leaf slides between the
    # seat at .224 and the phosphor bronze wear strips at .405.
    slab_hole(p,'WetIron',*metres(4.6,3.85,.175),metres(-1.5,-1.625,1.5,1.375),
              metres(0,-.0875,1.925),bevel=.008)
    slab_hole(p,'WetSeat',*metres(3.285,3.285,.049),metres(-1.5,-1.5,1.5,1.5),
              metres(0,-.1995,1.80),bevel=.0019)
    for s in (-1,1):
        x = s*1.856
        p.box('WetIron',metres(.201,.387,5.175),metres(x,-.3635,2.7825),bevel=.01,seg=3)
        p.box('WetIron',metres(.649,.182,1.58),metres(s*1.975,-.091,4.609),bevel=.008)
        p.box('WetSeat',metres(.15,.04,5.133),metres(s*1.68,-.425,2.79),bevel=.002)
        p.box('WetIron',metres(.473,.16,5.252),metres(s*1.81,-.525,2.806),bevel=.009)
        for z in (.291,1.165,2.04,2.915,3.785,4.656,5.202):
            access_anchor(p,'WetBolt',(s*2.17,-(.175 if z<3.85 else .182),z),OUTWARD,1.62)
        for z in (.602,1.80,3.009,4.408):
            # Adjustable wedge shoes, with the jack screws reached from above.
            x = s*1.813
            outline = [(x-.18,z-.25),(x+.18,z-.25),(x+.18,z-.165),
                       (x+.118,z+.222),(x+.087,z+.249),(x-.18,z+.249)]
            web(p,'WetSeat',outline,.685,.604)
            p.box('WetIron',metres(.28,.163,.37),metres(x,-.753,z-.028),
                  rot=(.162,0,0),bevel=.008)
            access_anchor(p,'WetBolt',(x,-.839,z-.048),OUTWARD,1.45)
            hex_cap(p,'WetBolt',[(.084,.136),(.084,.222),(.069,.239),(0,.239)],
                    (x,-.784,z),(0,0,0))
        for z in (.137,3.582):
            for t in (.354,1.055):
                access_anchor(p,'WetBolt',(s*t,-.175,z),OUTWARD,1.453)
        p.box('WetIron',metres(.387,.519,.637),metres(s*1.811,-.856,5.096),
              bevel=.018,seg=3)
        access_anchor(p,'WetBolt',(s*1.814,-1.115,4.984),OUTWARD,1.82)
        p.box('WetIron',metres(1.72,.333,.147),metres(s*1.112,-.90,5.328),
              bevel=.009)
        # Arched lower chord leaves headroom for the rising lug.
        profile = [(.259,5.253),(.271,5.131),(.832,5.095),(1.256,5.027),
                   (1.603,4.903),(1.704,4.835),(1.776,4.835),(1.776,5.305)]
        web(p,'WetIron',[(s*u,v) for u,v in profile],.972,.828)
        rod(p,'WetIron',[(s*u,-.90,v) for u,v in profile[1:-1]],.091,12)
    turned(p,'WetIron',[(.159,5.109),(.275,5.109),(.31,5.134),(.347,5.221),
                         (.351,5.388),(.34,5.408),(.159,5.408),(.159,5.109)],(0,-.9,0),44)
    hex_cap(p,'WetSeat',[(.156,5.38),(.265,5.38),(.272,5.402),(.272,5.534),
                          (.25,5.562),(.156,5.562),(.156,5.38)],(0,-.9,0),(0,0,0))
    p.notes[''] = ('Tank floor, wall plane on opening centreline. Cut a 3 x 3 wall port '
                   'from Y=.3 to 3.3. Share origin with PenstockDoor. Yoke at 5.4, '
                   'stem centred at Roblox Z=-.9. Place Headstock at (0,24,-.9).')
    p.views = [(0,0),(-39,23),(61,-11)]
    p.detail = (metres(1.723,-.5,4.71),.656,28,22)
    return p


def penstock_door():
    p = fitting('PenstockDoor')
    p.box('WetIron',metres(3.424,.124,3.359),metres(0,-.33,1.8),bevel=.009,seg=3)
    slab_hole(p,'WetSeat',*metres(3.286,3.286,.044),metres(-1.5,-1.5,1.5,1.5),
              metres(0,-.246,1.8),bevel=.0019)
    slab_hole(p,'WetIron',*metres(3.094,3.21,.125),metres(-1.429,-1.481,1.429,1.481),
              metres(0,-.451,1.8),bevel=.009)
    # Tapered cast ribs, with a short return to the reinforced perimeter.
    for z in (.672,1.399,2.178,2.915):
        ribs = []
        for x,d in [(-1.456,.487),(-1.275,.513),(0,.598),(1.275,.513),(1.456,.487)]:
            ribs.append([metres(x,y-(d+.381)/2,z+t) for y,t in roundrect(d-.381,.105,.023,3)])
        loft(p,'WetIron',ribs)
    for s in (-1,1):
        p.box('WetIron',metres(.109,.154,3.008),metres(s*.893,-.459,1.799),
              bevel=.009,seg=3)
        p.box('WetSeat',metres(.107,.031,3.277),metres(s*1.648,-.387,1.8),bevel=.002)
        for z in (.603,1.8,3.009):
            access_anchor(p,'WetBolt',(s*1.49,-.5135,z),OUTWARD,.845)
    p.box('WetIron',metres(.647,.227,.943),metres(0,-.4985,1.414),bevel=.015,seg=3)
    for s in (-1,1):
        shape = [(-.599,1.006),(-.664,1.023),(-1.034,1.532),(-1.046,1.639),(-.6,1.64)]
        p.sweep('WetIron',[metres(s*.218+x,0,0) for x in (-.054,.054)],
                prof=prof_yz_alongX(chamfer([metres(*q) for q in shape],.005)))
    p.box('WetIron',metres(.664,.63,.184),metres(0,-.861,1.676),bevel=.017,seg=4)
    p.cyl('WetSeat',.204*STUD,.143*STUD,metres(0,-.90,1.815),bevel=.005,seg=32)
    p.cyl('WetBolt',.104*STUD,.713*STUD,metres(0,-.9,1.679),axis='X',bevel=.003)
    for s in (-1,1):
        access_anchor(p,'WetSeat',(s*.356,-.9,1.679),(s,0,0),1.163)
    turned(p,'StemLower',[(.15,1.86),(.15,5.4)],(0,-.9,0),32)
    p.notes[''] = ('Shut position, same floor and wall datum as PenstockGate. '
                   'Lift 3.2 along Roblox +Y with the upper rod. The lower stem joins '
                   'the rod inside the yoke at (0,5.4,-.9). Leave the guide shoes fixed.')
    p.views = [(0,4),(-44,13),(143,-14)]
    p.detail = (metres(0,-.742,1.547),.579,33,19)
    return p


def penstock_spindle():
    p = fitting('PenstockSpindle')
    # Two short collars remain on the wall when the central rod rises.
    turned(p,'Stem',[(.15,0),(.15,6.7),(.15,13.4),(.15,20.1)],(0,-.9,0),36)
    p.part('_Guides','Same wall datum, 5.4 up. Fixed guides at floor Y=11 and 18. '
           'Only the rod rises with PenstockDoor.')
    for height in (11,18):
        z = height-5.4
        saddle(p,'WetGuide',-.9,.209,z,.357)
        turned(p,'GuideSeat',[(.154,-.231),(.206,-.231),(.221,-.216),(.221,-.18),
                              (.209,-.17),(.209,.174),(.223,.185),(.223,.213),
                              (.208,.232),(.154,.232),(.154,-.231)],(0,-.9,z),32)
    p.notes[''] = ('Bottom end at the wall, 5.4 above floor. Spindle axis offset '
                   'Roblox (0,0,-.9), diameter .3. Top at 25.5 through deck at 24. '
                   'Water line at local Y=14.6. Lift rod by the same amount as PenstockDoor.')
    p.views = [(0,0),(-45,4),(63,11)]
    p.detail = (metres(0,-.663,13.64),1.046,42,6)
    return p.main()


def immersed(nb, finish, head=0):
    level = nb.add(head,nb.mul(nb.xyz()[2],S))
    if finish == 'seat':
        base = metal(nb,(.502,.294,.087),.37,.77,grime=.63,pit=.63)
    elif finish == 'stem':
        col,r,m,h = metal(nb,(.352,.335,.285),.263,.43,brushed=1,pit=.21)
        grease = nb.smooth(nb.noise(24,6,.69,stretch=(1,1,.11)),.421,.61,.16,.83)
        # Trapezoidal screw thread in the travelling length, with dark oil in the grooves.
        x,y,z = nb.xyz()
        theta = nb.math('ARCTAN2',nb.add(y,.9*STUD),x)
        phase = nb.sub(nb.mul(z,1/.018),nb.mul(theta,1/TAU))
        groove = nb.smooth(nb.math('FRACT',phase),.44,.63)
        groove = nb.mul(groove,nb.smooth(level,20.85,21.12))
        film = nb.add(grease,nb.mul(groove,.47))
        base = (nb.mixc(film,col,(.022,.017,.009)),nb.mixf(film,r,.19),m,nb.sub(h,nb.mul(groove,.69)))
    else:
        base = steel(nb,finish)
    return wet(nb,level,base)


section_props.update(('PenstockSpindle','StaffGauge','SiltStop'))


section_skyline = skyline


def skyline(rects, width, margin):
    # A's shelf packer can extend the shelves beside a large first island
    # into the rows above it. Use the framework skyline for that case (oak
    # backboard), keeping the fast path for small, repeated sections.
    if len(rects) >= 500 and any((w+margin)*(h+margin) > .2 for w,h in rects):
        return standard_skyline(rects,width,margin)
    return section_skyline(rects,width,margin)


def lip_finish(nb):
    col,r,m,h = tank_finish(nb,0)
    # Hard scale on the rolled edge, moss on the underside and in the pits.
    n = nb.noise(23,7,.71,dist=.6,seed=17)
    outer = nb.smooth(nb.mul(nb.xyz()[1],-S),2.20,2.48)
    deposit = nb.smooth(nb.add(n,nb.mul(outer,.135)),.593,.753)
    chalk = nb.mixc(nb.smooth(n,.473,.69),(.054,.077,.033),(.43,.389,.238))
    return (nb.mixc(deposit,col,chalk),nb.mixf(deposit,r,.763),
            nb.mixf(deposit,m,.01),nb.add(h,nb.mul(deposit,.84)))


def throat(nb):
    x,_,z = nb.xyz()
    d = nb.sub(z,6*STUD)
    radial = nb.add(nb.mul(x,x),nb.mul(d,d))
    edge = nb.smooth(radial,.056,.363)
    return nb.mixc(edge,(.001,.002,.002),(.012,.019,.014)),.87,0,0


def inlet_mouth():
    p = fitting('InletMouth','free','large')
    mouth = (0,0,6)
    # Cast wall socket with back gasket, bolt circle and a swept quarter bell.
    facing(p,'WetIron',[(2.026,0),(2.778,0),(2.812,.042),(2.812,.193),
                         (2.79,.217),(2.39,.217),(2.335,.252),(2.28,.312),
                         (2.247,.421),(2.217,.445),(2.016,.445),(2.016,0)],mouth,80)
    for i in range(20):
        a = TAU*(i+.5)/20
        access_anchor(p,'WetBolt',(2.58*cos(a),-.217,6+2.58*sin(a)),OUTWARD,2.11)
    facing(p,'WetIron',[(2.174,.398),(2.174,.754),(2.185,1.076),
                         (2.224,1.361),(2.297,1.636),(2.413,1.847),(2.593,2.028),
                         (2.786,2.134),(2.873,2.168)],mouth,88)
    facing(p,'Lip',[(2.873,2.168),(2.971,2.176),(3,2.201),(3,2.45),
                     (2.979,2.49),(2.95,2.5),(2.756,2.5),(2.692,2.47),
                     (2.594,2.394),(2.46,2.288)],mouth,88)
    facing(p,'WetIron',[(2.46,2.288),(2.281,2.081),(2.156,1.861),(2.08,1.647),
                         (2.034,1.378),(2.016,1.057),(2.016,.445)],mouth,88)
    # Recessed shadow stop covers the solid tank wall behind the bore.
    facing(p,'Bore',[(2.017,.021),(0,.021)],mouth,88)
    facing(p,'WetBolt',[(2.677,2.50),(2.851,2.50),(2.87,2.519),(2.87,2.629),
                         (2.857,2.642),(2.673,2.642),(2.65,2.622),(2.65,2.523),
                         (2.677,2.50)],mouth,88)
    for i in range(-5,6):
        x = i*.5
        h = math.sqrt(2.721**2-x*x)
        rod(p,'WetBolt',[(x,-2.57,6-h),(x,-2.57,6+h)],.06,18,caps=False)
    for s in (-1,1):
        # Two clevis hinges and the bent straps riveted to the screen.
        x = .692*s
        p.box('WetIron',metres(.57,.425,.242),metres(x,-2.308,8.926),bevel=.014,seg=3)
        p.box('WetBolt',metres(.244,.127,.441),metres(x,-2.654,8.804),
              rot=(.108,0,0),bevel=.009)
        for dx,w in [(-.226,.167),(0,.254),(.226,.167)]:
            turned(p,'WetSeat' if dx==0 else 'WetIron',
                   [(.062,-w/2),(.119,-w/2),(.133,.013-w/2),(.133,w/2-.013),
                    (.117,w/2),(.062,w/2)],(x+dx,-2.558,8.993),24,'X')
        p.cyl('WetBolt',.069*STUD,.682*STUD,metres(x,-2.558,8.993),axis='X',seg=20,bevel=.002)
        access_anchor(p,'WetBolt',(x,-2.712,8.676),OUTWARD,1.08)
        # Dogs swivel on the lower part of the lip.
        x,z = s*1.745,3.713
        p.box('WetIron',metres(.222,.181,.321),metres(x,-2.575,z-.073),
              rot=(0,-s*.632,0),bevel=.011)
        p.box('WetSeat',metres(.143,.106,.493),metres(x,-2.692,z+.059),
              rot=(0,-s*.632,0),bevel=.006)
        access_anchor(p,'WetBolt',(x,-2.745,z),OUTWARD,1.32)
    # Six by four sheet. The folded leading edge and longitudinal swages
    # keep it flat against the bed under the falling jet.
    p.box('Apron',metres(6,4,.073),metres(0,-4.5,.0365),bevel=.008,seg=3,cull=[(0,0,-1)])
    for x in (-2.22,-1.48,-.74,0,.74,1.48,2.22):
        rings = []
        for y,w,h in [(-6.29,.026,.004),(-6.192,.087,.029),(-6.05,.091,.05),
                      (-2.93,.091,.05),(-2.80,.087,.029),(-2.708,.026,.004)]:
            rings.append([metres(x+w*cos(a),y,.071-h*sin(a)) for a in
                          (j*TAU/16 for j in range(16))])
        loft(p,'Apron',rings)
    for s in (-1,1):
        for y in (-2.739,-4.50,-6.261):
            access_anchor(p,'WetBolt',(s*2.795,y,.073),UP,1.333)
    p.notes[''] = ('Tank floor at wall, centreline of inlet. Mouth centre (0,6,-2.5), '
                   'diameter 6. Fixed closed screen with hinge axis X. A dark throat backs '
                   'the screen against an uncut wall. Floor apron extends from Z=-2.5 to -6.5.')
    p.views = [(0,8),(-39,27),(62,9)]
    p.detail = (metres(.65,-2.514,8.671),.93,23,17)
    return p

def oak(nb):
    # Quarter-sawn board, water-darkened at the pipe connection. Old shellac
    # survives in the valleys of the grain but has worn off the routed edges.
    x,_,z = nb.xyz()
    n = nb.noise(5,6,.67,stretch=(1,1,.22),dist=.73)
    fibre = nb.noise(138,4,.61,stretch=(1,1,.076))
    angle = nb.add(nb.mul(x,452),nb.mul(n,23))
    late = nb.smooth(nb.math('SINE',angle),.36,.92)
    col = nb.mixc(n,(.066,.016,.005),(.297,.126,.035))
    col = nb.scalec(col,nb.add(nb.sub(.94,nb.mul(late,.237)),nb.mul(nb.sub(fibre,.43),1.61)))
    rub = nb.mul(nb.edge(.008),nb.smooth(fibre,.27,.62))
    col = nb.mixc(rub,col,(.335,.194,.083))
    water = nb.mul(nb.smooth(z,.17,0),nb.smooth(nb.add(n,nb.mul(nb.math('ABSOLUTE',x),2)),.85,.366))
    col = nb.mixc(water,col,(.032,.018,.009))
    return nb.scalec(col,nb.ao(.03)),nb.mixf(rub,.38,.668),0,nb.add(nb.mul(late,-.105),nb.mul(fibre,.179))


def trunk_dial():
    p = fitting('TrunkMainDial','wall','hand')
    p.box('Oak',metres(1.6,.096,2.4),metres(0,-.048,1.2),bevel=.012,seg=4,cull=[(0,1,0)])
    p.box('Oak',metres(1.526,.068,2.326),metres(0,-.109,1.2),bevel=.009,seg=4)
    for x in (-.664,.664):
        for z in (.167,2.233):
            facing(p,'Brass',[(.068,.143),(.064,.158),(.036,.162)],(x,0,z),24)
            p.screw('Turned',metres(x,-.161,z),OUTWARD,.012)
            p.box('Seal',metres(.054,.004,.009),metres(x,-.180,z),rot=(0,x+z,0),bevel=.00045)
    # Copper tail and a plug cock with squared spindle, taper key and union.
    pipe = (0,-.265,0)
    turned(p,'Copper',[(.029,-.8),(.048,-.8),(.048,1.029),(.029,1.029),(.029,-.8)],pipe,28)
    for z in (-.677,-.127,.881):
        hex_cap(p,'Brass',[(.052,-.075),(.084,-.055),(.084,.049),(.062,.067),(.045,.067)],
                (0,-.265,z),(0,0,0))
    turned(p,'Gunmetal',[(.046,-.619),(.074,-.573),(.075,-.519),(.113,-.474),
                         (.114,-.339),(.078,-.3),(.078,-.24),(.045,-.198)],pipe)
    facing(p,'Brass',[(.095,.051),(.113,.118),(.096,.144),(.046,.154),(.046,.242),(0,.242)],
           (0,-.265,-.401),32)
    p.box('Vermilion',metres(.575,.069,.095),metres(.182,-.466,-.366),
          rot=(0,-.189,0),bevel=.009,seg=4)
    hex_cap(p,'Turned',[(.054,.492),(.054,.531),(.046,.544),(0,.544)],(0,0,-.401))
    # The nameplate bridges the copper impulse line on two turned spacers.
    for x in (-.546,.546):
        facing(p,'Brass',[(.079,.143),(.071,.164),(.045,.181),(.045,.321),(.066,.349)],(x,0,.461),24)
    p.box('Brass',metres(1.319,.054,.335),metres(0,-.376,.461),bevel=.006,seg=3,
          front_surf='TrunkPlate')
    for x in (-.546,.546):
        p.screw('Turned',metres(x,-.403,.461),OUTWARD,.009)
    at = (0,0,1.545)
    facing(p,'Bezel',[(0,.143),(.614,.143),(.62,.154),(.62,.177),(.61,.191),(.56,.202),
                      (.552,.237),(.552,.415),(.581,.438),(.588,.466),(.588,.507),
                      (.573,.529),(.543,.535),(.51,.532),(.5,.52),(.5,.479)],at,80)
    p.torus('Brass',.562*STUD,.009*STUD,metres(0,-.532,1.545),axis='Y',seg=80,side=8)
    fs = facing(p,'Dial',[(.501,.48),(0,.48)],at,80)
    p._finish_faces(fs,'Dial',lambda q:(.5+q.x/STUD,.5+q.z/STUD-1.545),False)
    p.part('_Glass','Same board datum. Domed crystal to Z=-.537. Centre the overlay at (0,1.545,-.54).')
    facing(p,'Crystal',[(.506,.511),(.431,.517),(.301,.528),(.157,.535),(0,.537)],at,80)
    p.notes[''] = ('Board bottom centre at wall. Tail ends .8 below. Dial centre in Roblox '
                   '(0,1.545,-.48), radius .5, normal -Z. Tick ring only. Add numbers and needle in SurfaceGui.')
    p.views = [(0,0),(-43,17),(57,-13)]
    p.detail = (metres(0,-.471,1.21),.623,3,3)
    return p.main()

def alarm_bell():
    p = fitting('AlarmBell','wall','hand')
    p.box('Gunmetal',metres(.416,.052,.844),metres(0,-.026,0),bevel=.007,seg=3,cull=[(0,1,0)])
    for x in (-.143,.143):
        for z in (-.367,.367):
            access_anchor(p,'Bolt',(x,-.052,z),OUTWARD,.635)
    p.box('Bezel',metres(.351,.237,.607),metres(0,-.166,-.011),bevel=.014,seg=4)
    p.box('Seal',metres(.339,.035,.546),metres(0,-.273,-.025),bevel=.004)
    p.box('Gong',metres(.364,.087,.565),metres(0,-.321,-.025),bevel=.012,seg=4)
    for x in (-.129,.129):
        p.screw('Turned',metres(x,-.365,-.26),OUTWARD,.007)
    for z in (-.22,-.257):
        p.box('Bezel',metres(.135,.009,.012),metres(0,-.365,z),bevel=.0013)
    # Cable gland and return into the wall behind the mounting shoe.
    hex_cap(p,'Brass',[(.047,-.371),(.058,-.363),(.058,-.317),(.041,-.302)],
            (0,-.182,0),(0,0,0))
    cable = [(0,-.182,-.351)]
    cable += [(0,-.107-.075*cos(a),-.391-.075*sin(a)) for a in (i*pi/16 for i in range(9))]
    rod(p,'Seal',cable+[(0,0,-.466)],.024,14,caps=False)
    centre = (0,0,.186)
    facing(p,'Gunmetal',[(.091,.353),(.083,.424),(.055,.445),(.05,.55)],centre,32)
    # Drawn steel shell with rolled striking edge, hollow right back to the crown.
    facing(p,'Gong',[(.045,.527),(.135,.522),(.207,.507),(.267,.481),
                     (.304,.448),(.325,.401),(.33,.345),(.338,.331),(.348,.339),
                     (.35,.374),(.346,.415),(.331,.458),(.308,.492),(.267,.52),
                     (.202,.543),(.119,.555),(.089,.559),(.074,.566),(.043,.566),
                     (.043,.527)],centre,72)
    facing(p,'Brass',[(.068,.565),(.066,.578),(.056,.583),(.024,.583)],centre,32)
    hex_cap(p,'Turned',[(.049,.58),(.05,.608),(.042,.616),(0,.616)],centre)
    # Spring hammer sweeps past the side of the housing to the rolled rim.
    rod(p,'Turned',[(.15,-.225,-.231),(.209,-.225,-.231),(.246,-.244,-.213),
                   (.268,-.294,-.187),(.268,-.373,-.159)],.018,16)
    turned(p,'Brass',[(0,-.199),(.037,-.199),(.045,-.188),(.045,-.12),
                      (.039,-.109),(0,-.109)],(.268,-.373,0),28)
    p.notes[''] = ('Wall at bracket centre. Red gong diameter .7, centre (0,.186,-.44). '
                   'Striker on Roblox -X. Leave .49 below for the feed cable.')
    p.views = [(0,3),(-48,24),(66,-12)]
    p.detail = (metres(.185,-.372,-.142),.169,36,-9)
    return p


def amber_glass(nb):
    haze = nb.noise(52,6,.68)
    x,y,z = nb.xyz()
    az = nb.math('ARCTAN2',nb.add(y,.8*STUD),x)
    flutes = nb.math('SINE',nb.mul(az,64))
    groove = nb.smooth(flutes,-.75,.76)
    colour = nb.mixc(groove,(.705,.153,.009),(1,.465,.038))
    return nb.scalec(colour,nb.smooth(haze,.12,.85,.76,1)),nb.mixf(haze,.12,.29),0,nb.mul(groove,.23)


def amber_beacon():
    p = fitting('AmberBeacon','wall','hand')
    p.box('Bezel',metres(.394,.069,.608),metres(0,-.0345,0),bevel=.009,seg=3,cull=[(0,1,0)])
    for x in (-.131,.131):
        for z in (-.228,.228):
            access_anchor(p,'Bolt',(x,-.069,z),OUTWARD,.694)
    p.box('Bezel',metres(.228,.825,.085),metres(0,-.466,.1325),bevel=.007,seg=3)
    for s in (-1,1):
        triangle = [(-.064,-.233),(-.126,-.23),(-.49,.028),(-.676,.092),(-.064,.097)]
        p.sweep('Bezel',[metres(s*.073+x,0,0) for x in (-.022,.022)],
                prof=prof_yz_alongX(chamfer([metres(*q) for q in triangle],.006)))
    at = (0,-.8,0)
    turned(p,'Bezel',[(0,.171),(.318,.171),(.351,.182),(.353,.214),(.335,.231),
                      (.304,.242),(.304,.381),(.325,.405),(.325,.442),(.314,.453),(0,.453)],at,56)
    turned(p,'Seal',[(.303,.269),(.309,.272),(.309,.29),(.303,.294)],at,56)
    for i in range(3):
        a = TAU*i/3
        p.screw('Brass',metres(.304*cos(a),-.8+.304*sin(a),.343),(cos(a),sin(a),0),.008)
    turned(p,'Brass',[(.165,.452),(.165,.494),(.134,.51),(.081,.51)],at,36)
    turned(p,'Gunmetal',[(.075,.485),(.075,.718),(.103,.738),(.102,.774),(0,.774)],at,28)
    p.part('_Rotor','Bracket origin. Rotate the reflector around local Y through (0,.85,-.8).')
    facing(p,'Rim',[(0,-.194),(.079,-.183),(.164,-.157),(.207,-.109),
                    (.233,-.039),(.236,.012),(.228,.019),(.219,.012),
                    (.208,-.053),(.17,-.112),(.09,-.158),(0,-.166)],(0,-.8,.849),48)
    facing(p,'Brass',[(.066,-.173),(.067,-.081),(.045,-.055),(0,-.055)],(0,-.8,.849),28)
    facing(p,'BulbGold',[(.048,-.06),(.068,-.035),(.084,.009),(.085,.048),
                         (.066,.084),(.033,.111),(0,.117)],(0,-.8,.849),32)
    p.part('_Dome','Bracket origin. Fixed glass, centreline Z=-.8. Set EmissiveStrength to zero when off.')
    profile = [(.277,.452),(.296,.462),(.30,.478),(.30,.505),(.29,.521)]
    for i in range(11):
        z = .522+i*.047
        profile += [(.287,z),(.30,z+.017),(.298,z+.029),(.287,z+.041)]
    profile += [(.285,1.041),(.28,1.085),(.264,1.133),(.24,1.174),(.197,1.211),
                (.145,1.237),(.089,1.248),(.031,1.252),(0,1.252)]
    turned(p,'AmberGlass',profile,at,64)
    p.notes[''] = ('Wall at bracket centre. Arm projects .8 to lens axis. '
                   'Dome diameter .6, height .8 above base at Y=.452.')
    p.views = [(0,3),(-47,19),(68,-17)]
    p.detail = (metres(0,-.84,.792),.337,12,9)
    return p.main()


def staff_print():
    # 480 px/stud. Register every decimetre to the floor, including the
    # baseline of the first E. Only the zero numeral has to clear the sill.
    w, h, pitch = 240, 10560, 160
    mask = sans_mask(w,h,[(str(i),172,h-max(78,10*i*pitch),109) for i in range(7)])
    for i in range(66):
        y = h-i*pitch
        length = 121 if i%10 == 0 else 108 if i%5 == 0 else 94
        mask[y-112:y,14:33] = 1
        for d,end in [(0,length),(46,78),(92,94)]:
            mask[y-d-20:y-d,14:end] = 1
    mask[:13,14:94] = 1
    return to_bpy('InletStaff',mask,'Non-Color')


def staff_enamel(nb, im):
    x,_,z = [nb.mul(v,S) for v in nb.xyz()]
    uv = nb.n('ShaderNodeCombineXYZ',X=nb.add(.5,nb.mul(2,x)),Y=nb.mul(z,1/22))
    ink = nb.n('ShaderNodeTexImage','Color',_image=im,_extension='EXTEND',Vector=uv)
    # Iron bleeds from under the washers. A fractured black rim separates
    # the oxide from sound enamel, with thinner chips along the folded edges.
    grain = nb.noise(89,4,.68,seed=7)
    flake = nb.noise(31,6,.69,dist=.46)
    dx = nb.sub(x,.145)
    dz = nb.math('PINGPONG',nb.sub(z,.5),1.75)
    radius = nb.math('SQRT',nb.add(nb.mul(dx,dx),nb.mul(dz,dz)))
    bolt = nb.smooth(radius,.106,.033)
    edge = nb.smooth(nb.math('ABSOLUTE',x),.208,.25)
    damage = nb.add(nb.mul(bolt,.49),nb.mul(edge,.26))
    damage = nb.add(damage,nb.add(flake,nb.mul(nb.sub(grain,.5),.49)))
    rim = nb.smooth(damage,.719,.76)
    rust = nb.smooth(damage,.787,.832)
    below = nb.math('FRACT',nb.mul(nb.sub(.5,z),1/3.5))
    drift = nb.noise(45,5,.64,stretch=(1,1,.12))
    run = nb.math('ABSOLUTE',nb.add(dx,nb.mul(nb.sub(drift,.5),.091)))
    stain = nb.mul(nb.smooth(below,.133,0),nb.smooth(run,.046,.007))
    oxide = nb.mixc(grain,(.104,.026,.008),(.53,.151,.021))
    white = nb.mixc(grain,(.684,.677,.598),(.91,.90,.85))
    col = nb.mixc(ink,white,(.006,.007,.006))
    col = nb.mixc(nb.mul(stain,.75),col,oxide)
    col = nb.mixc(rim,col,(.012,.009,.006))
    col = nb.mixc(rust,col,oxide)
    base = col,nb.mixf(rim,.24,.81),0,nb.sub(nb.mul(grain,.064),nb.mul(rim,.43))
    film,rr,m,h = wet(nb,z,base,.76)
    # Keep the ink legible under the calcium band at 6 m and silt at zero.
    keep = nb.add(nb.mul(ink,.76),nb.mul(rim,.55))
    keep = nb.add(keep,nb.smooth(z,1.17,0,0,.40))
    return nb.mixc(keep,film,col),rr,m,h


def staff_gauge():
    p = fitting('StaffGauge','wall','hand')
    # Folded channel, returns to the wall, vitreous face rolled over its
    # edges. One continuous perimeter omits both buried contact faces.
    half = [(.141,-.135),(.148,-.132),(.151,-.125),(.151,-.004),(.155,0),
            (.162,0),(.166,-.004),(.166,-.14),(.17,-.147),(.177,-.15),
            (.241,-.15),(.247,-.153),(.25,-.159),(.25,-.166),(.247,-.172),(.241,-.174)]
    profile = half+[(-x,y) for x,y in reversed(half)]
    path = [metres(0,0,22*i/6) for i in range(7)]
    faces = p.sweep('WetIron',path,prof=[metres(*q) for q in profile],ref=(0,-1,0))
    front = [f for f in faces if f.calc_center_median().y < -.15*STUD]
    p._finish_faces(front,'StaffEnamel')
    for i in range(7):
        access_anchor(p,'WetBolt',(.145,-.174,.5+3.5*i),OUTWARD,.72)
    p.notes[''] = ('Tank floor at wall, bottom centre. Channel projects .15, enamel face at '
                   'Roblox Z=-.174. Black E every .1 m, numerals 0 to 6 m. The 6 m line '
                   'is at Y=20, with .6 m of staff above full water.')
    p.views = [(0,0),(-38,12),(64,-14)]
    p.detail = (metres(0,-.174,19.68),.735,9,1)
    return p


def sump_finish(nb, finish):
    # The bed and lip retain the column's brown silt and green biofilm.
    # Wiped high spots on metal and exposed aggregate break through the film.
    x,y,z = [nb.mul(v,S) for v in nb.xyz()]
    grit = nb.noise(83,4,.65)
    patch = nb.noise(7,6,.67,dist=.49,seed=4.1)
    if finish == 'kerb':
        pores = nb.smooth(nb.vor(47),.207,.068)
        sand = nb.noise(19,5,.63,seed=2.3)
        col = nb.mixc(patch,(.125,.134,.122),(.409,.384,.314))
        col = nb.scalec(col,nb.smooth(grit,.17,.83,.51,1.29))
        col = nb.mixc(pores,col,(.026,.022,.014))
        h = nb.sub(nb.add(nb.mul(grit,.79),nb.mul(sand,.67)),nb.mul(pores,1.36))
        # Short pour joints and oxide runs from the embedded steel angle.
        u = nb.mixf(nb.math('GREATER_THAN',nb.sub(-8,y),nb.math('ABSOLUTE',x)),y,x)
        joint = nb.math('PINGPONG',u,2)
        joint = nb.smooth(nb.add(joint,nb.mul(nb.sub(sand,.5),.023)),.027,.006)
        col = nb.mixc(joint,col,(.058,.047,.03))
        h = nb.sub(h,nb.mul(joint,1.14))
        bleed = nb.noise(21,5,.63,stretch=(1,1,.118),dist=.29)
        streak = nb.mul(nb.smooth(bleed,.56,.71),nb.smooth(z,.13,.61))
        col = nb.mixc(streak,col,(.226,.059,.011))
        base = col,nb.mixf(grit,.63,.89),0,h
    elif finish == 'bell':
        base = paint(nb,(.087,.108,.097),under=(.174,.071,.029),chips=.97,
                     rough=.57,hammer=.91,rust=.73,streak=.69,grime=.9)
    else:
        base = steel(nb,finish)
    col,r,m,h = base
    film,rr,mm,hh = wet(nb,z,base)
    cover = nb.smooth(patch,.29,.71,.31 if finish == 'kerb' else .16,.82)
    cover = nb.add(cover,nb.smooth(z,.33,0,0,.49))
    col = nb.mixc(cover,col,film)
    # Sediment accumulates on upward faces, particularly at the feet of
    # fasteners and the ledge inside the grate seat.
    ao = nb.ao(.047)
    pool = nb.add(patch,nb.mul(nb.sub(1,ao),.28))
    pool = nb.mul(nb.smooth(pool,.531,.694),nb.smooth(nb.nrm()[2],.18,.88))
    col = nb.mixc(pool,col,nb.mixc(grit,(.069,.046,.024),(.25,.182,.083)))
    col = nb.scalec(col,nb.smooth(ao,0,1,.39,1))
    return (col,nb.mixf(pool,nb.mixf(cover,r,rr),.81),nb.mixf(pool,nb.mixf(cover,m,mm),0),
            nb.add(nb.mixf(cover,h,hh),nb.mul(pool,.63)))


def silt_stop():
    p = fitting('SiltStop','floor','large')
    # Distance out from the pit, height. The rolled angle sits in a rebate
    # on the wet side. Mitre both materials at the same corner stations.
    section = [(.016,0),(.016,.516),(.019,.529),(.006,.529),(0,.536),
               (0,.701),(.005,.719),(.017,.733),(.033,.738),(.201,.738),
               (.212,.732),(.218,.721),(.229,.734),(.24,.75),(.55,.75),
               (.564,.746),(.595,.715),(.6,.701),(.6,.019),(.592,0)]
    stations = [(-8,-d,-1,0) for d in (0,4,8,12)]
    stations += [(-8,-16,-1,-1),(-4,-16,0,-1),(0,-16,0,-1),(4,-16,0,-1),(8,-16,1,-1)]
    stations += [(8,-d,1,0) for d in (12,8,4,0)]
    rings = [[metres(x+u*dx,y+u*dy,z) for u,z in section] for x,y,dx,dy in stations]
    faces = loft(p,'Kerb',rings)
    p._finish_faces([f for i,f in enumerate(faces) if 2 <= i%len(section) < 11],'PitAngle')
    for i,f in enumerate(faces):
        if i%len(section) in (0,5,8,13,15,17,19):
            f.smooth = False
    # Low peened heads on the top leg finish flush with the kerb crown.
    row = [(side*8.119,-d) for side in (-1,1) for d in range(1,16,2)]
    row += [(x,-16.119) for x in range(-7,8,2)]
    for x,y in row:
        turned(p,'PitBolt',[(.052,.738),(.05,.743),(.039,.748),(.021,.75),(0,.75)],(x,y,0),16)
    p.notes[''] = ('Tank floor on wall at opening centreline. Open back at Z=0. Keep the '
                   '16 x 16 pit clear from X=-8 to 8 and Z=-16 to 0. Kerb runs outside '
                   'the opening, .6 thick and .75 high. Sump centre is (0,0,-8) in plan.')
    p.views = [(0,57),(-32,26),(145,21)]
    p.detail = (metres(7.63,-15.92,.48),1.23,-37,31)
    return p


def outlet_bellmouth():
    p = fitting('OutletBellmouth','floor')
    # Splayed casting with a toroidal return and an annular ledge for
    # the lift-out basket. Keep the bore open down to a recessed shadow.
    turned(p,'PitIron',[(1.071,0),(1.553,0),(1.59,.027),(1.59,.105),
                        (1.571,.126),(1.34,.126),(1.287,.142),(1.249,.184),
                        (1.242,.25),(1.261,.347),(1.302,.437),(1.389,.546),
                        (1.506,.638),(1.652,.708),(1.802,.746),(1.94,.767),
                        (1.984,.792),(2,.838),(2,1.13),(1.992,1.167),(1.97,1.191),
                        (1.939,1.2),(1.854,1.2),(1.824,1.19),(1.81,1.165),
                        (1.81,.948),(1.791,.93),(1.565,.93),(1.493,.904),
                        (1.346,.828),(1.231,.725),(1.146,.589),(1.095,.448),
                        (1.071,.306),(1.071,0)],n=88)
    turned(p,'PitBore',[(1.072,.016),(0,.016)],n=88)
    for i in range(16):
        a = TAU*(i+.5)/16
        access_anchor(p,'PitBolt',(1.453*cos(a),1.453*sin(a),.126),UP,1.71)

    p.part('_Grating','Same sump-floor origin. Lift the rim, bars and both recessed eyes '
                       'as one mesh along local +Y. Underside seats at Y=.93.')
    turned(p,'PitAngle',[(1.591,.947),(1.606,.93),(1.771,.93),(1.786,.948),
                         (1.786,1.144),(1.774,1.167),(1.752,1.177),(1.624,1.177),
                         (1.602,1.17),(1.591,1.144),(1.591,.947)],n=88)
    # The two eye carriers dip below tread level. Both bows and their
    # upset feet stay within the lip height, leaving the grate walkable.
    for i in range(-7,8):
        x = i*.219
        end = math.sqrt(1.663**2-x*x)
        levels = [(-end,1.173),(end,1.173)]
        if abs(i) == 5:
            levels[1:1] = [(-.306,1.173),(-.272,1.162),(-.203,1.041),(-.18,1.026),
                           (.18,1.026),(.203,1.041),(.272,1.162),(.306,1.173)]
            for y in (-.128,.128):
                turned(p,'PitBolt',[(.043,1.026),(.041,1.041),(.027,1.054)],(x,y,0),20)
            bow = [(x,.128*cos(a),1.039+.128*sin(a)) for a in (j*pi/24 for j in range(25))]
            rod(p,'PitBolt',bow,.031,16,caps=False)
        rings = []
        for y,top in levels:
            section = chamfer([(-.045,.994),(-.045,top),(.045,top),(.045,.994)],.009)
            rings.append([metres(x+u,y,z) for u,z in section])
        loft(p,'PitAngle',rings)
    for y in (-.51,.51):
        end = math.sqrt(1.633**2-y*y)
        rod(p,'PitBolt',[(-end,y,.963),(end,y,.963)],.033,18,caps=False)
    p.notes[''] = ('Sump floor at bore centre, axis Roblox +Y. Lip diameter 4, top Y=1.2 '
                   'including grating. Place at (0,-8,-8) relative to SiltStop in the '
                   '8-deep pit. Recessed dark stop covers the solid floor.')
    p.views = [(0,36),(-38,67),(63,10)]
    p.detail = (metres(1.105,0,1.04),.465,-27,34)
    return p.main()


def delivery_notes():
    """Keep a usable mounting schedule even on a partial --only delivery."""
    with open(os.path.join(OUT,'manifest.json'),encoding='utf-8') as f:
        doc = json.load(f)
    assert doc['kit'] == KIT
    lines = ['# Clearwell C', '',
             'Dimensions are in studs, 0.3 m each. Roblox local axes are (-x, z, y) from '
             'Blender, with Y up and -Z forward. Apply each manifest pivot offset before '
             'placing the meshes of a prop together. All its parts share one origin.', '',
             'Each square texture set contains Color, OpenGL Normal, Rough and Metal PNGs. '
             'Only parts with a setting listed below use transparency or emission. '
             'Visible density excludes reduced hidden faces.', '',
             '| Prop | Triangles | Visible px/stud, min / median | Texture sets and output px |',
             '| --- | ---: | ---: | --- |']
    notes = ['', '## Mounting and material settings', '']
    for name,d in doc['density'].items():
        parts = [m for m in doc['meshes'] if m['prop']==name]
        sets = dict.fromkeys(m['texture_set'] for m in parts)
        sizes = ', '.join('%s %d' % (k,doc['texture_sets'][k]['output_px']) for k in sets)
        lines.append('| %s | %d | %.2f / %.2f | %s |' %
                     (name,sum(m['tris'] for m in parts),d['visible_minimum'],d['visible_median'],sizes))
        notes += ['### '+name,'']
        for part in parts:
            notes += [part['mounting'],'']
            if 'roblox' in part:
                notes += [part['name']+' uses '+', '.join('%s = %s' % item for item in part['roblox'].items()),'']
        if d['warn']:
            notes += ['Below %d px/stud for %s.' % (d['target'],' and '.join(d['warn'])),'']
    notes += ['## Review status','','Review and round-trip checks pending. '
              'Studio placement, animation and in-game lighting are outside this asset build.']
    with open(os.path.join(OUT,'REPORT.md'),'w',encoding='utf-8') as f:
        f.write('\n'.join(lines+notes)+'\n')


def main():
    builders = {
        'PenstockWheel':penstock_wheel, 'Headstock':headstock,
        'PenstockGate':penstock_gate, 'PenstockDoor':penstock_door,
        'PenstockSpindle':penstock_spindle,
        'InletMouth':inlet_mouth, 'TrunkMainDial':trunk_dial,
        'AlarmBell':alarm_bell, 'AmberBeacon':amber_beacon,
        'StaffGauge':staff_gauge, 'SiltStop':silt_stop, 'OutletBellmouth':outlet_bellmouth,
    }
    wanted = ARGS[ARGS.index('--only')+1].split(',') if '--only' in ARGS else list(builders)
    props = [builders[k]() for k in wanted]
    if '--review-only' in ARGS:
        return review_export(KIT,props)
    names = {s for p in props for slots in p.slots.values() for s in slots}
    specs = {s:(steel,dict(finish=s)) for s in names}
    if '--shape' in ARGS:
        specs = {s:(flat,dict(c=(.45,.45,.45))) for s in names}
    else:
        specs.update(instrument_specs(names))
        specs.update({'WetIron':(tank_finish,dict(head=0)),
                      'WetSeat':(immersed,dict(finish='seat')),
                      'WetBolt':(immersed,dict(finish='Bolt')),
                      'WetGuide':(tank_finish,dict(head=5.4)),
                      'GuideSeat':(immersed,dict(finish='seat',head=5.4)),
                      'StemLower':(immersed,dict(finish='stem')),
                      'Stem':(immersed,dict(finish='stem',head=5.4))})
        specs.update({'Lip':(lip_finish,{}), 'Bore':(throat,{}),
                      'Apron':(immersed,dict(finish='Zinc')), 'Oak':(oak,{}),
                      'Gong':(paint,dict(base=(.531,.021,.009),rough=.3,under=(.174,.037,.017),
                                         bare=(.42,.402,.374),chips=.83,grime=.67,rust=.44)),
                      'BulbGold':(enamel,dict(base=(.94,.713,.369))),
                      'AmberGlass':surface(amber_glass,emissive=1.65,tint=(1,.5,.05),clear=.43)})
        if 'StaffEnamel' in names:
            specs['StaffEnamel'] = staff_enamel,dict(im=staff_print())
        for key,finish in [('Kerb','kerb'),('PitAngle','Zinc'),('PitBolt','Bolt'),('PitIron','bell')]:
            specs[key] = sump_finish,dict(finish=finish)
        specs['PitBore'] = flat,dict(c=(.002,.004,.003))
        if 'TrunkPlate' in names:
            mask = sans_mask(1392,320,[('TRUNK MAIN',696,160,121)])
            specs['TrunkPlate'] = marking,dict(im=to_bpy('MainPlate',mask,'Non-Color'),plate=True)
        if 'Position' in names:
            mask = sans_mask(512,3920,[('OPEN',255,262,119),('SHUT',255,3658,119)])
            for i in range(33):
                y = 360+100*i
                draw_line(mask,(14,y),(287 if i%4==0 else 154,y),18 if i%4==0 else 10)
            specs['Position'] = marking,dict(im=to_bpy('Position',mask,'Non-Color'),plate=True)
    # The fluted lens, reflector and bracket together fall below hand density at 1K.
    sizes = {p.texture_set: (1024,1024) if p.name == 'AlarmBell' else (2048,2048) for p in props}
    run_kit(KIT,props,specs,resolutions=sizes)
    if NORENDER and '--shape' not in ARGS:
        delivery_notes()


if not os.environ.get('BW_NOMAIN'):
    main()
