# kit-requires: works_finish.py
"""R51 Floor 3. Portable works receiver. Body centred XY, base Z=0,
front -Y. Preserve Studio lamp and prompt. Antenna has its own base pivot.
"""


SURF_W = {'Dial':1.8,'Badge':1.6,'Holes':1.35}

def receiver():
    p = Prop('MartysRadio', texture_set='MartysRadio')
    p.notes[''] = 'Align case centre at (0,0,0.15 m) with original body; retain external Lamp.'
    b = p.box
    c = p.cyl
    # Rexine trunk, rolled edge piping, pressed alloy faceplate.
    b('Hide', (.48,.186,.29), (0,.012,.155), bevel=.024, seg=5)
    for x in (-.177,.177):
        for y in (-.064,.064):
            c('Rubber', .017,.012,(x,y,.006),seg=12,bevel=.002)
    b('Nickel',(.451,.018,.253),(0,-.088,.155),bevel=.008,seg=3)
    b('Paint',(.44,.009,.241),(0,-.098,.155),bevel=.004)
    for x in (-.206,.206):
        for z in (.041,.262):
            p.screw('Nickel',(x,-.1025,z),(0,-1,0),.004)
            b('Shadow',(.005,.001,.001),(x,-.1045,z),rot=(0,x+z,0),bevel=0)
    # Punched speaker grille with nickel reveals and protective slats.
    b('Brass',(.278,.01,.188),(.078,-.105,.136),bevel=.004)
    b('Shadow',(.27,.007,.18),(.078,-.111,.136),bevel=.003,front_surf='Holes')
    for i in range(9):
        b('Nickel',(.268,.005,.003),(.078,-.116,.061+i*.0186),bevel=.001,seg=1)
    b('Nickel',(.089,.005,.023),(.148,-.120,.086),bevel=.002,front_surf='Badge')
    # Vernier scale and hairline pointer.
    b('Brass',(.386,.009,.034),(0,-.106,.249),bevel=.004)
    b('Shadow',(.378,.005,.028),(0,-.112,.249),bevel=.002,front_surf='Dial')
    b('Red',(.002,.002,.026),(.073,-.115,.249),bevel=.0005,seg=1)
    for z,angle in ((.095,-.85),(.188,.5)):
        x=-.142
        for surf,r,h,y in [('Nickel',.041,.006,-.105),('Shadow',.037,.006,-.110),
                           ('Rubber',.032,.025,-.124),('Brass',.026,.004,-.137),
                           ('Paint',.022,.003,-.140)]:
            c(surf,r,h,(x,y,z),axis='Y',seg=28,bevel=.0012)
        for i in range(20):
            a=i*TAU/20
            b('Rubber',(.003,.017,.002),(x+.032*math.sin(a),-.124,z+.032*math.cos(a)),
              rot=(0,a,0),bevel=.0005,seg=1)
        b('Ivory',(.003,.002,.016),(x+.013*math.sin(angle),-.142,z+.013*math.cos(angle)),
          rot=(0,angle,0),bevel=.0005,seg=1)
    # Carry bail with shouldered pivots and leather sleeve.
    for sign in (-1,1):
        x=sign*.242
        c('Brass',.023,.014,(x,0,.225),axis='X',seg=16)
        b('Nickel',(.008,.032,.136),(sign*.251,0,.29),bevel=.003)
        c('Nickel',.013,.008,(sign*.258,0,.225),axis='X',seg=16)
        b('Shadow',(.002,.017,.002),(sign*.262,0,.225),bevel=0)
    b('Nickel',(.51,.032,.009),(0,0,.359),bevel=.004)
    b('Hide',(.305,.043,.026),(0,0,.36),bevel=.011,seg=4)
    for x in (-.148,.148):
        b('Brass',(.012,.045,.028),(x,0,.36),bevel=.005)
    # Battery door and spring latch on the reverse.
    b('Shadow',(.345,.005,.119),(0,.105,.106),bevel=.002)
    b('Hide',(.34,.006,.114),(0,.108,.106),bevel=.002)
    b('Nickel',(.052,.009,.019),(0,.112,.155),bevel=.003)
    for i in range(3):
        b('Rubber',(.039,.002,.0015),(0,.117,.15+.005*i),bevel=0)
    p.part('_Aerial', 'Pivot at socket bottom, (-.225,.03,.300) m. Extend upward 1.64 studs.')
    for z,h,r,mat in [(0,.018,.017,'Rubber'),(.018,.013,.013,'Brass'),
                      (.031,.16,.006,'Nickel'),(.191,.15,.0045,'Nickel'),
                      (.341,.14,.003,'Nickel'),(.481,.011,.005,'Rubber')]:
        c(mat,r,h,(-.225,.03,.3+z+h/2),seg=12,bevel=.0008)
    p.main()
    return p


def receiver_prints():
    y,x=np.indices((540,810))
    holes=((x+6*(y//12%2))%12-6)**2+(y%12-6)**2
    g=to_bpy('Perforations',np.clip((19-holes)/7,0,1),'Non-Color')
    dial=np.zeros((112,1512,3))+(.075,.109,.095)
    for i in range(101):
        u=56+i*14
        dial[10:48 if i%5==0 else 29,u:u+3]=(.86,.77,.49)
    mask=text_raster(1512,112,[(str(v),57+i*140,77,44,FONTB,0,0,'CENTER')
                               for i,v in enumerate(range(88,109,2))])
    dial+=mask[:,:,None]*(.83,.76,.53)
    label=text_raster(534,138,[('MARTY',267,70,114,FONTB,0,0,'CENTER')])
    badge=(.11,.13,.10)+label[:,:,None]*(.8,.7,.50)
    return {'Holes':(grille,dict(im=g)),
            'Badge':(imagesurf,dict(im=to_bpy('Owner',badge),rough=.5)),
            'Dial':(imagesurf,dict(im=to_bpy('FM',dial),rough=.21))}


def main():
    specs={'Nickel':(metal,dict(base=(.66,.66,.61),brushed=.6,pit=.23,tarnish=.7)),
           'Brass':(metal,dict(base=(.72,.53,.29),rough=.38,tarnish=.8)),
           'Hide':(vinyl,dict(base=(.18,.235,.20))),
           'Paint':(paint,dict(base=(.26,.32,.29),hammer=.6,grime=.8)),
           'Shadow':(rubber,dict(base=(.022,.023,.02))),
           'Ivory':(enamel,dict(base=(.9,.8,.59))),
           'Red':(enamel,dict(base=(.89,.19,.06))),
           'Rubber':(rubber,{})}
    if '--shape' in ARGS:
        specs.update({k:(flat,dict(c=(.5,.5,.5))) for k in ['Holes','Badge','Dial']})
    else:
        specs.update(receiver_prints())
    works_kit('F3_Radio',[receiver()],specs,resolutions={'MartysRadio':(2048,2048)})


if not os.environ.get('BW_NOMAIN'):
    main()


