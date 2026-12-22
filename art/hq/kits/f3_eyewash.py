# kit-requires: works_finish.py
"""F3 combination drench station. Stud coordinates, Z up, both props share
the riser base datum. Retain external zone, signage and feed above 8.9.
"""


SURF_W = {}

def station():
    def m(v):
        return tuple(x*STUD for x in v)

    def pin(s,r,h,pos,axis='Z',n=16,bevel=.006):
        p.cyl(s,r*STUD,h*STUD,m(pos),axis=axis,seg=n,bevel=bevel*STUD)

    def turn(s,profile,pos=(0,0,0),n=32):
        p.lathe(s,[m(pair) for pair in profile],m(pos),seg=n)

    def tube(s,path,r,n=12):
        p.sweep(s,[m(v) for v in path],radius=r*STUD,seg=n)

    riser = p = Prop('F3Drench',texture_set='F3Drench',density_class='machine')
    riser.detail = ((.12,-.008,2.493),.64,-16,-33)
    p.notes[''] = 'Flange bottom centre. Connect supply at 8.90 studs.'
    turn('Iron',[(0,0),(.44,0),(.46,.02),(.46,.08),(.445,.094),(.24,.094),
                 (.20,.114),(.176,.19),(.176,.28),(.145,.30),(0,.30)])
    for i in range(6):
        a=i*TAU/6
        x,y=.349*math.cos(a),.349*math.sin(a)
        pin('Zinc',.065,.017,(x,y,.10),n=12,bevel=.002)
        pin('Iron',.052,.045,(x,y,.13),n=6,bevel=.003)
        pin('Zinc',.028,.022,(x,y,.156),n=10,bevel=.002)
    pin('Green',.12,8.64,(0,0,4.52),n=24)
    for z in (.31,2.45,3.36,5.96,8.63):
        pin('Iron',.154,.18,(0,0,z))
        for d in (-.085,.085):
            pin('Zinc',.163,.031,(0,0,z+d))
    pin('Zinc',.131,.19,(0,0,8.805))
    # Overhead quarter turn valve, union and pressed bell.
    pin('Green',.095,.69,(.36,0,8.63),'X')
    pin('Brass',.151,.237,(.309,0,8.63),'X',8)
    pin('Brass',.069,.202,(.31,-.119,8.63),'Y')
    pin('Zinc',.084,.053,(.31,-.21,8.63),'Y',6)
    arc=[(.627+.163*math.sin(a),0,8.467+.163*math.cos(a))
         for a in np.linspace(0,math.pi/2,9)]
    tube('Iron',arc+[(.79,0,8.36)],.11,18)
    turn('Green',[(0,8.024),(.50,8.024),(.54,8.033),(.55,8.054),(.544,8.080),
                  (.516,8.096),(.429,8.107),(.315,8.155),(.215,8.25),(.135,8.32),
                  (.132,8.401),(0,8.401)],(.79,0,0),40)
    pin('Zinc',.493,.022,(.79,0,8.02),n=40)
    for r,count in ((.108,7),(.24,14),(.393,21)):
        for i in range(count):
            a=TAU*i/count
            pin('Void',.019,.009,(.79+r*math.cos(a),r*math.sin(a),8.006),n=8,bevel=0)
    # Offset the linkage clear of the riser. Folded triangular pull.
    tube('Red',[(.31,-.244,8.63),(.1,-.244,8.63),(.1,-.244,8.54)],.032)
    pin('Zinc',.021,2.975,(.10,-.244,7.082))
    p.torus('Zinc',.063*STUD,.016*STUD,m((.10,-.244,5.54)),axis='Y',seg=18,side=8)
    tube('Red',[(.10+x,-.217,z) for x,z in [
        (-.015,5.55),(-.344,5.02),(-.351,4.958),(-.30,4.92),(.30,4.92),
        (.351,4.958),(.344,5.02),(.015,5.55),(-.015,5.55)]],.034)
    pin('Void',.052,.517,(.10,-.217,4.92),'X')

    bowl = p = Prop('F3EyeWash',texture_set='F3EyeWash')
    bowl.detail = ((.055,-.275,1.026),.32,38,27)
    p.notes[''] = 'Same datum as F3Drench. Bowl centred (.15,-.90,3.20) studs.'
    # Drain return with cast union beneath the bowl and double rolled lip.
    tube('Iron',[(0,0,2.45),(.12,-.71,2.45),(.14,-.81,2.48),(.15,-.88,2.55),
                 (.15,-.90,2.63),(.15,-.90,3.02)],.079,18)
    pin('Brass',.118,.124,(.15,-.90,2.771),n=8)
    turn('Steel',[(0,2.86),(.118,2.86),(.155,2.92),(.39,2.99),(.513,3.056),
                  (.60,3.15),(.629,3.255),(.66,3.268),(.66,3.29),(.648,3.301),
                  (.617,3.294),(.607,3.27),(.576,3.169),(.497,3.079),(.38,3.018),
                  (.127,2.952),(0,2.952)],(.15,-.90,0),48)
    pin('Void',.105,.016,(.15,-.90,2.954),n=24)
    for j in range(-2,3):
        p.box('Steel',m((.017,.194-.018*j*j,.012)),m((.15+.036*j,-.9,2.965)),bevel=.001)
    # Water feed wraps the rim to the hand valve, then supplies the nozzle bar.
    tube('Green',[(0,0,3.36),(.514,0,3.36),(.671,-.043,3.36),(.836,-.242,3.36),
                  (.871,-.50,3.36),(.871,-.90,3.36)],.046)
    pin('Brass',.088,.248,(.871,-.90,3.36),'X',8)
    pin('Steel',.048,.651,(.483,-.90,3.36),'X')
    pin('Steel',.044,.829,(.15,-.90,3.36),'Y')
    pin('Brass',.066,.17,(.15,-.90,3.36),'Y',8)
    for sign in (-1,1):
        y=-.90+sign*.39
        pin('Brass',.064,.137,(.15,y,3.394),n=8)
        turn('Green',[(0,3.446),(.06,3.446),(.101,3.507),(.104,3.55),
                      (.097,3.566),(0,3.566)],(.15,y,0),24)
        pin('Steel',.08,.018,(.15,y,3.565),n=24)
        for i in range(7):
            a=i*TAU/7
            pin('Void',.009,.006,(.15+.049*math.cos(a),y+.049*math.sin(a),3.575),n=6,bevel=0)
    pin('Iron',.054,.141,(.978,-.90,3.36),'X',8)
    tube('Brass',[(1.01,-.90,3.36),(1.01,-1.11,3.10),(1.01,-1.32,3.10)],.035)
    p.box('Red',m((.053,.45,.39)),m((1.01,-1.32,3.10)),bevel=.007,seg=3)
    for y in (-1.46,-1.18):
        pin('Zinc',.025,.018,(1.039,y,3.10),'X',10)
    for z in (3.015,3.10,3.185):
        p.box('Ivory',m((.014,.17,.021)),m((1.041,-1.32,z)),bevel=.001)
    return [riser,bowl]


def main():
    specs={
        'Zinc':(metal,dict(base=(.61,.62,.61),rough=.38,tarnish=.64,pit=.27)),
        'Steel':(metal,dict(base=(.76,.77,.75),rough=.24,brushed=.78,tarnish=.33)),
        'Iron':(metal,dict(base=(.35,.35,.32),rough=.53,rust=.31,pit=.53)),
        'Green':(paint,dict(base=(.107,.378,.241),chips=.61,grime=.65,rust=.23)),
        'Brass':(metal,dict(base=(.65,.47,.25),rough=.37,tarnish=.79)),
        'Ivory':(enamel,dict(base=(.92,.86,.73))),
        'Red':(paint,dict(base=(.68,.135,.067),chips=.47,rust=.17)),
        'Void':(rubber,dict(base=(.039,.042,.038)))}
    props = station()
    if '--only' in ARGS:
        key = ARGS[ARGS.index('--only') + 1]
        props = [p for p in props if p.name == key]
        if not props:
            raise ValueError(key)
    works_kit('F3_Station',props,specs,resolutions={'F3Drench':(2048,2048),'F3EyeWash':(2048,2048)})


if not os.environ.get('BW_NOMAIN'):
    main()
