"""Chemical Plant finishes. Object-space metres, heights in mm. R53 kits only.
This fragment is included via kit-requires. All effects are baked into the
existing four PBR channels. No layered materials or runtime scripts.
"""

class Works:
    def __init__(self, nb, values):
        self.n = nb
        self.c, self.r, self.m, self.h = values
        self.x, self.y, self.z = nb.xyz()

    def layer(self, mask, col=None, rough=None, metallic=None, relief=0):
        n = self.n
        if col is not None: self.c = n.mixc(mask,self.c,col)
        if rough is not None: self.r = n.mixf(mask,self.r,rough)
        if metallic is not None: self.m = n.mixf(mask,self.m,metallic)
        if relief: self.h = n.add(self.h, n.mul(mask,relief))

    def band(self, q, centre, radius, fade):
        n = self.n
        return n.smooth(n.math('ABSOLUTE',n.sub(q,centre)),radius+fade,radius)

    def dist(self, a,b,x0=0,y0=0):
        n=self.n
        u,v=n.sub(a,x0),n.sub(b,y0)
        return n.math('SQRT',n.add(n.mul(u,u),n.mul(v,v)))

    def fade(self, a, amount):
        n = self.n
        # Disturb colour, roughness and relief together instead of printing
        # the same monochrome grunge on rubber, enamel and polished steel.
        self.c = n.mixc(n.mul(a,amount), self.c, (.018,.015,.010))

    def transfer(self, a,b,origin,dims,items,ink=(.86,.78,.52),under=None,wear=.5,gate=None):
        # a runs left to right on the surface and b runs bottom to top.
        n=self.n
        width,height=dims
        w=768
        h=max(64,int(round(w*height/width)))
        artwork=sans_mask(w,h,[(s,x*w,y*h,size*h) for s,x,y,size in items])
        im=to_bpy('Print_%s_%d' % (n.mat.name, len(n.N)),artwork,'Non-Color')
        u=n.add(.5,n.mul(n.sub(a,origin[0]),1/width))
        v=n.add(.5,n.mul(n.sub(b,origin[1]),1/height))
        uv=n.n('ShaderNodeCombineXYZ',X=u,Y=v)
        image=n.n('ShaderNodeTexImage','Color',_image=im,_extension='CLIP',Vector=uv)
        typ=n.n('ShaderNodeSeparateColor',0,Color=image)
        inking=n.sub(1,n.smooth(n.noise(224,3,.68,seed=12),.56,.72,0,wear))
        if gate is not None: inking=n.mul(inking,gate)
        if under:
            plate=n.mul(self.band(u,.5,.482,.014),self.band(v,.5,.46,.035))
            self.layer(n.mul(plate,inking),under,.52,0,.022)
        self.layer(n.mul(typ,inking),ink,.41,0,.022)

    def output(self):
        n=self.n
        return self.c,n.math('ADD',self.r,0,clamp=True),n.math('ADD',self.m,0,clamp=True),self.h


def works_material(n, *, kit, slot, original, kwargs):
    # Switch only inside a background process launched with --cuda.
    if '--cuda' in ARGS and SCN.cycles.device != 'GPU':
        prefs=bpy.context.preferences.addons['cycles'].preferences
        prefs.compute_device_type='CUDA'
        prefs.refresh_devices()
        if not any(d.type=='CUDA' for d in prefs.devices):
            raise RuntimeError('No CUDA device. Re-run without --cuda.')
        for d in prefs.devices: d.use = d.type=='CUDA'
        SCN.cycles.device='GPU'
        log('CUDA bake')
    if original is vinyl:
        # Fine pebbled bookcloth on the receiver, no large Voronoi cracks.
        base=kwargs['base']
        values=(n.rgb(tuple(c*.54 for c in base)), .49, 0, 0)
    else:
        values=original(n,**kwargs)
    f=Works(n,values)
    x,y,z=f.x,f.y,f.z
    add,mul,sub,s=n.add,n.mul,n.sub,n.smooth
    noise=n.noise
    dot=lambda a,b,c: add(add(mul(x,a),mul(y,b)),mul(z,c))
    low=noise(8,5,.65,seed=2.14)
    bruise=noise(28,4,.68,seed=5.61)
    grain=noise(250,2,.53,seed=9.31)
    grit=noise(112,4,.63,seed=3.62)
    # Several scales of wear. Narrow, broken scoring along a pair of oblique
    # planes intersects the surface continuously across packed UV seams.
    def score(vec,seed,rate):
        v=add(mul(vec,rate),mul(noise(41,2,seed=seed),.085))
        line=s(n.math('ABSOLUTE',n.math('SINE',v)),.135,.022)
        return mul(line,s(noise(35,3,.66,seed=seed+2),.535,.67))
    knife=n.math('MAXIMUM',score(dot(.23,.71,1),114,116),score(dot(1,-.21,-.44),243,172))
    patch=s(add(mul(bruise,.64),mul(grit,.36)),.475,.64)
    micro=sub(grain,.50)
    recess=sub(1,n.ao(.016))
    edge=n.edge(.004,.004,.16)
    if original in (paint,enamel):
        cast=slot=='Cast'
        # Chipped top coat, red oxide ground, dark steel core and bright scrapes.
        f.fade(s(low,.30,.71),.31)
        f.fade(patch,.24)
        salt=mul(s(grit,.575,.715),s(bruise,.45,.65))
        f.layer(mul(salt,.42),(.46,.389,.26),.84,.01,.045)
        f.r=add(f.r,add(mul(sub(bruise,.50),.48),mul(micro,.38)))
        f.h=add(f.h,mul(micro,.21 if cast else .094))
        if cast:
            f.h=add(f.h,mul(sub(grit,.50),.29))
            f.layer(s(grain,.676,.75),(.039,.028,.020),.83,.09,-.115)
        # Paint failure concentrates near fasteners, cast seams and water tracks.
        join=n.math('MAXIMUM',edge,mul(recess,.88))
        hazard=add(add(mul(join,.52),mul(bruise,.68)),mul(grit,.62))
        streak=noise(60,4,.62,stretch=(1,1,.09),seed=29)
        rust=s(add(hazard,mul(streak,.24)),1.07,1.30)
        f.layer(mul(rust,.66),n.mixc(grit,(.059,.021,.007),(.39,.11,.027)),.80,.04,.026)
        nick=s(hazard,.988,1.067)
        f.layer(nick,(.12,.044,.015),.64,.24,-.10)
        f.layer(mul(s(hazard,1.075,1.17),s(low,.29,.49)),(.27,.243,.186),.395,.87,-.037)
        f.layer(mul(knife,.65),(.322,.286,.214),.36,.62,-.067)
        f.layer(mul(s(streak,.536,.70),mul(rust,.55)),(.095,.034,.011),.74,.10)
        f.fade(mul(recess,s(low,.22,.56)),.61)
    elif original is metal:
        brass='Brass' in slot
        # Drawn lines, polished edges, dried water bloom and fretting.
        grooves=noise(405,2,.55,stretch=(.13,.21,1),seed=7.32)
        f.h=add(f.h,add(mul(sub(grooves,.50),.115),mul(micro,.057)))
        f.r=add(f.r,add(mul(sub(grooves,.5),.64),mul(sub(grit,.5),.34)))
        f.layer(mul(patch,.31),(.045,.119,.092) if brass else (.153,.09,.047),.65,.34)
        f.layer(mul(recess,.79),(.042,.04,.023) if brass else (.055,.023,.013),.74,.12,-.026)
        f.layer(mul(edge,.45),(.73,.48,.185) if brass else (.58,.56,.51),.23,.92)
        f.layer(mul(knife,.8),(.70,.61,.41) if brass else (.63,.60,.52),.29,.93,-.082)
        f.layer(mul(s(grain,.63,.73),patch),(.035,.023,.017),.79,.16,-.105)
    elif original in (rubber,vinyl):
        # Compressed grain, breaking down at the edges, dust in the valleys.
        pebbles=n.vor(295 if original is vinyl else 354)
        f.h=add(f.h,add(mul(micro,.101),mul(sub(.5,pebbles),.147)))
        f.r=add(.57,add(mul(sub(grit,.5),.49),mul(sub(low,.5),.38)))
        f.fade(s(pebbles,.22,.82),.19)
        f.fade(recess,.62)
        f.layer(mul(mul(s(bruise,.49,.69),s(grain,.54,.68)),.55),(.163,.139,.104),.73,0,.039)
        f.layer(mul(edge,mul(s(grit,.46,.585),.63)),(.207,.164,.109),.45,0,-.055)
        f.layer(mul(knife,.34),(.24,.207,.162),.60,0,-.046)
    if kit=='F3_MartysTorch':
        if slot=='Recess':
            # Polished fluted reflector and central tungsten lamp socket, behind
            # the original game's separate transparent Lens and actual light.
            r=f.dist(x,z)
            face=s(y,-.15,-.17)
            ring=f.band(r,0,.066,.003)
            flutes=n.math('COSINE',mul(n.math('ARCTAN2',z,x),36))
            f.layer(mul(face,ring),n.mixc(add(.55,mul(flutes,.23)),(.134,.122,.098),(.82,.786,.663)),.24,.89)
            f.layer(mul(face,f.band(r,.061,.0005,.001)),(.103,.092,.07),.31,.91,.043)
            f.layer(mul(face,f.band(r,0,.016,.002)),(.045,.026,.017),.31,.43,-.06)
            f.layer(mul(face,f.band(r,.012,.001,.001)),(.36,.19,.057),.32,.94,.05)
            f.layer(mul(face,f.band(r,0,.009,.001)),(.53,.40,.207),.145,.44,.075)
            f.layer(mul(face,mul(f.band(x,0,.005,.001),f.band(z,0,.00054,.0005))),(.95,.76,.445),.23,.46)
        if slot=='Grip':
            # A shallow diamond mould rolled around the handle.
            az=n.math('ARCTAN2',x,z)
            a=mul(az,64)
            b=mul(y,1070)
            peaks=mul(n.math('COSINE',a),n.math('COSINE',b))
            knurl=s(peaks,-.51,.68)
            f.fade(knurl,.21)
            f.layer(knurl,None,.495,.0,.165)
            f.fade(s(bruise,.34,.65),.32)
        if slot=='Enamel':
            # A pair of rubbed-through rings in the yellow identification band.
            for centre in (-.1236,-.1329):
                f.layer(mul(f.band(y,centre,.00073,.00053),s(grit,.34,.52)),(.039,.027,.016),.47,.03,.025)
        if slot=='Barrel':
            f.transfer(mul(y,-1),z,(.024,.001),(.062,.028),
                       [('B W   /   0 3',.50,.325,.31),('SERVICE',.5,.724,.204)],
                       under=(.036,.042,.033),gate=s(x,-.042,-.053))
        if slot=='Boot':
            # Scuffed rim before the reflector.
            f.layer(mul(f.band(y,-.151,.0007,.001),s(grit,.38,.60)),(.177,.135,.088),.53,0,.024)
    if kit=='F3_Radio':
        if slot=='Paint':
            # Index dots and screen prints on the front fascia around the two
            # controls. Behind the moving indices, never on their caps.
            face=f.band(y,-.1025,.0005,.0006)
            for at in (.095,.188):
                dist=f.dist(x,z,-.142,at)
                phase=n.math('ARCTAN2',add(x,.142),sub(z,at))
                rim=f.band(dist,.0455,.0023,.0009)
                marks=mul(s(n.math('COSINE',mul(phase,32)),.65,.94),s(n.math('ABSOLUTE',add(x,.142)),.012,.026))
                f.layer(mul(face,mul(rim,mul(marks,s(z,at-.028,at-.026)))),(.78,.689,.445),.62,0,.023)
                f.layer(mul(face,mul(f.band(dist,.049,.00042,.0004),mul(s(z,at-.008,at-.006),s(n.math('ABSOLUTE',add(x,.142)),.016,.027)))),(.12,.068,.027),.68,0)
            for label,h in [('VOL',.046),('TUNE',.141)]:
                f.transfer(x,z,(-.142,h),(.059,.012),[(label,.50,.50,.78)],ink=(.012,.013,.010),gate=face,wear=.17)
        if slot=='Hide':
            # Stitched sleeve and a rubbed edge lacquer on the bail.
            grip=s(z,.312,.329)
            f.layer(mul(grip,.51),(.083,.041,.022),.52,0)
            stitches=mul(grip,mul(f.band(z,.355,.00067,.00056),
                       s(n.math('COSINE',mul(x,TAU/.0056)),-.43,.03)))
            f.layer(stitches,(.625,.439,.208),.69,0,.114)
            f.layer(mul(grip,f.band(z,.357,.00035,.00035)),(.024,.014,.010),.74,0,-.091)
            f.transfer(mul(x,-1),z,(0,.105),(.185,.067),[('BLACKWATER',.5,.31,.29),('WORKS RADIO   R-7',.5,.697,.185)],
                       gate=s(y,.109,.110),under=(.039,.046,.038))
        if slot=='Nickel':
            f.layer(mul(s(y,-.105,-.113),s(z,.205,.24)),(.47,.348,.128),.29,.91)
    if kit=='F3_PipeHardware' and slot=='Cast':
        radius=f.dist(y,z)
        face=mul(f.band(x,0,.018,.001),s(n.math('ABSOLUTE',x),.014,.016))
        # Fretting rings around the bolt seats in the split flange.
        q=n.math('ARCTAN2',y,z)
        gap=n.math('ABSOLUTE',n.math('COSINE',mul(q,4)))
        seating=mul(mul(f.band(radius,.166,.015,.011),s(gap,.57,.31)),face)
        f.layer(mul(seating,s(grit,.32,.61)),(.141,.052,.018),.76,.23,.12)
        f.layer(mul(face,mul(f.band(radius,.188,.0012,.0009),s(grit,.32,.59))),(.30,.264,.196),.5,.83,-.082)
        f.layer(mul(face,mul(f.band(radius,.144,.00072,.00086),s(grit,.32,.59))),(.048,.037,.018),.71,.08,-.12)
        for sign in (-1,1):
            side=mul(face,s(mul(x,sign),.013,.016))
            f.transfer(mul(y,sign),z,(0,.166),(.085,.024),[('DN 250',.50,.5,.7)],gate=side,wear=.65)
            f.transfer(mul(y,sign),z,(0,-.166),(.068,.022),[('PN 16',.50,.5,.68)],gate=side,wear=.62)
    if kit=='F3_Extinguisher' and slot=='F3Oxide':
        bottom=f.band(z,0,.00044,.001)
        # Steel extinguisher foot wears a circular ring through the red oxide.
        r=f.dist(x,y,0,-.0965)
        f.layer(mul(bottom,mul(f.band(r,.073,.002,.004),s(grit,.26,.60))),(.068,.025,.014),.68,.21,-.088)
        f.layer(mul(bottom,mul(f.band(r,.074,.00084,.00075),s(grain,.34,.63))),(.275,.261,.231),.32,.85)
        f.transfer(x,z,(0,.197),(.091,.023),[('B.W.  /  F3',.5,.5,.52)],wear=.60,gate=f.band(y,-.005,.0005,.001))
    if kit=='F3_Vents':
        if slot=='VentScreen':
            # Deposits collect at blade height and brown below each opening.
            nx=add(mul(x,TAU/.033),mul(z,TAU*1.65/.033))
            nz=sub(mul(x,TAU/.033),mul(z,TAU*1.65/.033))
            wire=s(n.math('MAXIMUM',n.math('COSINE',nx),n.math('COSINE',nz)),.70,.97)
            f.layer(mul(wire,s(grit,.40,.68)),(.30,.195,.093),.54,.56,.094)
            f.fade(s(low,.35,.60),.44)
        if slot=='VentBlade':
            # A dusty band on the lee of each slat, clear streaks beneath leaks.
            dust=mul(s(n.nrm()[2],.14,.95),s(low,.28,.61))
            f.layer(mul(dust,.46),(.24,.183,.107),.87,.0,.066)
            f.fade(s(noise(74,5,.59,stretch=(1,.15,.085),seed=41),.50,.71),.36)
        if slot=='VentFrame':
            # Screen printed industrial air service marking, red keyline.
            face=f.band(y,-.039,.00071,.00068)
            f.transfer(x,z,(-.327,.519),(.342,.036),[('EXTRACT     /     BW  03',.5,.5,.58)],under=(.058,.067,.049),gate=face)
            f.layer(mul(face,mul(f.band(x,-.515,.013,.0006),f.band(z,.519,.015,.0007))),(.39,.045,.011),.56,0)
            drip=noise(96,5,.62,stretch=(1,.19,.060),seed=17)
            f.layer(mul(s(drip,.51,.71),mul(s(low,.45,.66),.69)),(.132,.058,.016),.77,.04)
    if kit=='F3_Station':
        if slot=='Steel':
            r=f.dist(x,y,.045,-.27)
            # Brushed circular machining marks and calcium tide lines above the drain.
            ring=mul(s(z,.87,.91),s(z,.99,.98))
            turning=n.math('SINE',mul(r,TAU/.0027))
            f.r=add(n.mixf(.52,f.r,.37),mul(.044,mul(turning,ring)))
            f.h=add(mul(f.h,.60),mul(.007,mul(turning,ring)))
            line=add(z,mul(grit,.008))
            f.layer(mul(mul(ring,f.band(line,.941,.0012,.002)),s(low,.30,.51)),(.49,.449,.344),.63,.32,.034)
        if slot=='Green':
            wet=mul(s(noise(74,4,.68,stretch=(1,1,.21),seed=18),.57,.68),
                    n.math('MAXIMUM',s(z,.38,.06),s(z,2.51,2.39)))
            f.layer(mul(wet,.53),(.462,.427,.321),.74,.015,.087)
            f.transfer(x,z,(0,1.334),(.052,.184),[('EYE',.5,.20,.10),('WASH',.5,.39,.085),('03',.5,.71,.234)],
                       gate=s(y,-.016,-.028),under=(.012,.094,.04),ink=(.917,.89,.72))
            for h in (1.213,1.455):
                f.layer(mul(f.band(z,h,.006,.001),s(grit,.26,.44)),(.824,.726,.397),.5,0,.048)
        if slot=='Red':
            # Arrow stamped into the back of the paddle just below the valve arm.
            f.transfer(mul(y,-1),z,(.401,.898),(.102,.027),[('PUSH',.5,.5,.68)],
                       gate=f.band(x,.29505,.0004,.001))
    return f.output()


def works_kit(kit,props,specs,*,resolutions=None):
    wrapped={k:(works_material,dict(kit=kit,slot=k,original=spec[0],kwargs=spec[1]),*spec[2:])
             for k,spec in specs.items()}
    run_kit(kit,props,wrapped,resolutions=resolutions)
