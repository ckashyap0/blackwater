# blender -b BW_Marty_M6.blend -P scene.py -- out_dir [stills t1,t2,..|film|out t1,..] [WxH]
import bpy,sys,os,math,json
sys.path.insert(0,os.path.dirname(os.path.abspath(__file__))); from core import *
av=sys.argv[sys.argv.index('--')+1:]; OUT=os.path.abspath(av[0]); MODE=av[1] if len(av)>1 else 'stills'; TS=[float(x) for x in av[2].split(',')] if len(av)>2 and av[2]!='-' else []
W,H=[int(x) for x in (av[3] if len(av)>3 else '960x540').split('x')]; os.makedirs(OUT,exist_ok=True)
sc=bpy.context.scene; cfg=json.load(open(os.path.join(os.path.dirname(os.path.abspath(__file__)),'rig.json')))
arm=bpy.data.objects[cfg['arm']]; keep=set(cfg['meshes'])|{cfg['arm']}
for o in list(bpy.data.objects):
    if o.name not in keep: bpy.data.objects.remove(o,do_unlink=True)
for o in bpy.data.objects: o.hide_render=False; o.hide_viewport=False; o.hide_set(False)
arm.animation_data_clear(); arm.data.pose_position='POSE'
for pb in arm.pose.bones:
    for c in list(pb.constraints): pb.constraints.remove(c)
ou=bpy.data.objects['Outfit']; fixed=0                                   # the points that close the sleeves from inside hang on the arm, in the middle of the chest
for v in ou.data.vertices:
    if abs((ou.matrix_world@v.co).x)<.15 and any(ou.vertex_groups[x.group].name.endswith('UpperArm') and x.weight>.5 for x in v.groups):
        for x in list(v.groups): ou.vertex_groups[x.group].remove([v.index])
        ou.vertex_groups['UpperTorso'].add([v.index],1,'REPLACE'); fixed+=1
print('sleeve points moved to the chest:',fixed)
S=Space(cfg['height']); st=build_set(S); rig=Rig(arm); rig.restpole={n:V((0,1,0)) for n in rig.rest}
X,Z=V((1,0,0)),V((0,0,1)); rad=math.radians
def R3(a,ax): return M.Rotation(rad(a),3,ax)
KN=cfg.get('pose',{}); HANDAT=KN.get('handat',(.4,0,.3))
def g(n,d): return KN.get(n,d)
def pose(t):
    """his whole body at time t; returns what the checks need"""
    lean=mj(t,.35,1.72); push=sm(t,PUSH,BOTTOM); settle=sm(t,2.15,2.9); brout=sm(t,BREATH,RELEASE); out=cl((t-RELEASE)/.13)**2
    k=lean*(1-out)
    breath=.9*sm(t,1.2,1.95)-2.4*brout                          # he holds his breath over the button, then lets it go
    hip=V(g('hip0',(1.9,-.10,5.3))).lerp(V(g('hip1',(1.72,-.32,3.72))),k)+V((0,-.03*push,-.10*push))*(1-out)
    yaw=mix(14,g('yaw',20),k); low=mix(4,g('low',28),k)+1.5*push*(1-out); up=mix(8,g('up',36),k)+2.0*push*(1-out)+.5*breath
    Ry=R3(yaw,Z); rig.begin()
    rig.put('HumanoidRootPart',Ry,S.p(hip.x,hip.y,hip.z)); rig.put('LowerTorso',Ry@R3(low*.7,X)); tor=Ry@R3(g('side',-4)*k,V((0,1,0)))@R3(low*.7+up,X)
    rig.put('UpperTorso',tor)
    # the head: first along with the chest, then it looks at the button. His cheek leans to you a little
    hk=sm(t,.9,1.8)*(1-out); hp=rig.head('Head'); eye0=hp+(tor@V((0,-.13,.12)))
    cp=camera(EYES)[0]; eR=V(cfg['eyesat'])-arm.data.bones['Head'].matrix_local.translation; q=tor
    for _ in range(4):                                                     # his eyes sit in front of the neck: settle where they end up
        eye0=hp+q@eR; toB=(S.p(*HANDAT)-eye0).normalized(); toC=(S.p(*cp)-eye0).normalized(); want=(toB*(1-g('headmix',.5))+toC*g('headmix',.5)).normalized()
        q=frame(want,V((0,0,1))*.8+(tor@Z)*.2)@frame(V((0,-1,0)),Z).transposed()
    nod=R3(g('nod',-3)+4*sm(t,2.12,2.45)*(1-out),q@X)                      # a small nod at the work: that will do
    look=(nod@q).to_quaternion(); roll=Q((nod@q)@V((0,-1,0)),rad(g('tilt',9)*hk)); rest=(tor@R3(-low-up*.6,X)).to_quaternion()
    rig.put('Head',(rest.slerp(roll@look,hk)).to_matrix())
    # the left hand: wrist path, slow and even, stands still, then straight down
    w=[V(p) for p in g('path',[(1.05,.10,4.3),(.95,1.05,3.1),(.78,1.05,2.0),(.52,.78,.98)])]
    x=cl((t-.45)/(STOP-.45)); u=mix(x,x*x*(3-2*x),.6); wr=bez(w,u)
    down=g('down',.43); wr=wr+V((0,-down*push+.02*settle,-.02*push))
    back=V(w[1])+V((.5,0,1.2)); wr=wr.lerp(back,out)
    flat=sm(t,1.05,1.58)*(1-out)
    fingers=S.d(*V(g('fin0',(-.25,-.55,-1))).lerp(V(g('fin1',(-.28,-.10,-1))),flat)); palm=S.d(*V(g('palm0',(-.35,-1,.25))).lerp(V(g('palm1',(0,-1,.06))),flat))
    ht=frame(fingers,palm)@frame(V(cfg['fingers']),V(cfg['palm'])).transposed()
    reach=rig.limb('LeftUpperArm','LeftLowerArm','LeftHand',S.p(*wr),S.d(*g('elbow',(.9,-.8,.5))),ht,.6)
    # the right hand rests on the edge of the desk and takes his weight
    rw=V(g('rw0',(2.9,-.35,4.8))).lerp(V(g('rw1',(2.35,-.20,1.55))),mj(t,.7,1.7)*(1-out)); rf=S.d(*V((.1,-1,-.25)).lerp(V((-.25,-.22,-1)),mj(t,.9,1.7)*(1-out)))
    rt=frame(rf,S.d(-.5,-.8,.3))@frame(V(cfg['fingers'])*V((1,1,1)) if 0 else V((-cfg['fingers'][0],*cfg['fingers'][1:])),V((-cfg['palm'][0],*cfg['palm'][1:]))).transposed()
    r2=rig.limb('RightUpperArm','RightLowerArm','RightHand',S.p(*rw),S.d(1,-.3,.8),rt,.6)
    for sd,fx in(('Left',(1.95,mix(4.9,2.75,sm(t,.2,1.0)))),('Right',(3.05,mix(5.6,4.1,sm(t,.45,1.25))))):
        ank=S.p(fx[0],-4.0+.37,fx[1]); turn=R3(yaw+(4 if sd=='Left' else -14),Z); rig.limb(sd+'UpperLeg',sd+'LowerLeg',sd+'Foot',ank,S.d(.1 if sd=='Left' else .5,0,-1),turn,0)
    rig.fill(); return dict(reach=reach,r2=r2,head=rig.P['Head'].copy(),hand=rig.P['LeftHand'].copy(),sh=rig.head('LeftUpperArm'))
def studs(p): return (-p.x/S.k,p.z/S.k-4,p.y/S.k)
def camera(t):
    own=V((-.55,.95,3.7)); A=V((0,.95,2.95)); B=V((0,.95,2.85)); C=V((0,.90,2.71))
    p=own.lerp(A,mj(t,0,.60)).lerp(B,sm(t,.6,PUSH)).lerp(C,sm(t,PUSH,PUSH+.10)); p=p.lerp(own,mj(t,RELEASE,END))
    yaw=mix(-9,0,mj(t,0,.6))+g('turn',16)*mj(t,2.05,EYES)*(1-mj(t,RELEASE+.03,END)); pit=mix(-11,-15,mj(t,0,.6))+6*mj(t,2.05,EYES)+1*mj(t,RELEASE,END)
    return p,yaw,pit,mix(70,66,mj(t,0,.6))-g('push',7)*mj(t,2.05,EYES+.1)*(1-mj(t,RELEASE,END))+4*mj(t,RELEASE,END)
cd=bpy.data.cameras.new('Eyes'); cam=bpy.data.objects.new('Eyes',cd); sc.collection.objects.link(cam); cd.sensor_fit='VERTICAL'; cd.clip_start=.01; cam.rotation_mode='QUATERNION'
def setcam(t):
    p,yaw,pit,fov=camera(t); cam.location=S.p(*p); d=V((-math.sin(rad(yaw))*math.cos(rad(pit)),-math.cos(rad(yaw))*math.cos(rad(pit)),math.sin(rad(pit)))); cam.rotation_quaternion=d.to_track_quat('-Z','Y'); cd.angle=rad(fov)
def inview(P):                                                            # where a point stands in the picture: -1..1 across and up, and how far in studs
    q=cam.matrix_world.inverted()@P; h=math.tan(cd.angle/2); return (q.x/-q.z/h/(W/H),q.y/-q.z/h,-q.z/S.k) if q.z<0 else (9,9,q.z/S.k)
# ------------------------------------------------------------- light. Nothing is brighter than the game's own torch and screen
def lamp(kind,name,at,col,**kw):
    l=bpy.data.lights.new(name,kind); o=bpy.data.objects.new(name,l); sc.collection.objects.link(o); o.location=S.p(*at); l.color=col
    for a,b in kw.items(): setattr(l,a,b)
    return o
def aim(o,at): o.rotation_mode='QUATERNION'; o.rotation_quaternion=(S.p(*at)-o.location).to_track_quat('-Z','Y')
L=cfg.get('light',{})
torch=lamp('SPOT','Torch',(.75,-.1,3.3),(1,.93,.80),spot_size=rad(L.get('beam',50)),spot_blend=.6,shadow_soft_size=.02); aim(torch,(.05,.1,0))
red=lamp('AREA','Red',(5,9,8),(1,.10,.06),size=3); aim(red,(0,0,0)); red2=lamp('AREA','Red2',(-9,8,2),(1,.10,.06),size=3); aim(red2,(0,0,0))
under=lamp('POINT','Under',tuple(L.get('underat',(-.5,.55,1.15))),(1,.74,.50),shadow_soft_size=.1,use_shadow=False)
glow=lamp('POINT','Glow',(.1,.45,.5),(1,.08,.04),shadow_soft_size=.15); scl=lamp('AREA','ScreenLight',(0,5.3,-1.9),(1,.90,.70),shape='RECTANGLE',size=11*S.k,size_y=4*S.k); aim(scl,(.8,.6,2.6))
wd=sc.world or bpy.data.worlds.new('w'); sc.world=wd; wd.use_nodes=True; bg=next(n for n in wd.node_tree.nodes if n.type=='BACKGROUND'); bg.inputs[0].default_value=(1,.1,.07,1)
capn=next(n for n in st['capmat'].node_tree.nodes if n.type=='BSDF_PRINCIPLED'); scn=next(n for n in st['screenmat'].node_tree.nodes if n.type=='BSDF_PRINCIPLED')
def lights(t):
    room=1-sm(t,LAMPS,LAMPS+.25)+sm(t,RELEASE+.15,END); blink=1 if not RELEASE<=t<RELEASE+.12 else 0; on=sm(t,PUSH+.05,FACE+.02)*blink
    red.data.energy=L.get('red',26)*room; red2.data.energy=L.get('red',26)*.6*room; bg.inputs[1].default_value=.006+.012*room
    torch.data.energy=L.get('torch',7); gl=(.15+.85*sm(t,LAMPS,.7))*(1-.6*sm(t,PUSH,FACE)); glow.data.energy=L.get('glow',.35)*gl; capn.inputs['Emission Strength'].default_value=.35*gl
    under.data.energy=L.get('under',.5)*on
    scl.data.energy=L.get('screen',16)*on; scn.inputs['Emission Strength'].default_value=.9*on+(.25*(1-sm(t,LAMPS,LAMPS+.06)))
def cap(t,i):
    low=studs(arm.matrix_world@i['hand'].translation)[1]-g('thick',.13); half=sm(t,0,.06)*.10; u=-half
    if STOP<=t<RELEASE: u=max(-.26,min(-half,low))
    elif t>=RELEASE: u=-.26*(1-sm(t,RELEASE+.1,END))
    st['cap'].location=S.p(0,u,0); i['cap']=u
# eyes: on the button, then on you. In the game the same two turns go on the eye bones
EO=bpy.data.objects['Eyes']; E0=[v.co.copy() for v in EO.data.vertices]; EC={}
for sg in(1,-1):
    vs=[EO.matrix_world@c for c in E0 if c.x*sg>0]; EC[sg]=V((sum(v.x for v in vs)/len(vs),min(v.y for v in vs)+(max(v.z for v in vs)-min(v.z for v in vs))/2,(min(v.z for v in vs)+max(v.z for v in vs))/2))
def eyes(t,info):
    """both eyes look at his hand, then at you; measured against what an eye can do"""
    k=sm(t,EYES,EYES+.034)*(1-sm(t,RELEASE,RELEASE+.02)); H=info['head']; R=H.to_3x3()@arm.data.bones['Head'].matrix_local.to_3x3().inverted(); eye=H@(arm.data.bones['Head'].matrix_local.inverted()@V(cfg['eyesat']))
    a=(S.p(*HANDAT)-eye).normalized(); b=(cam.location-eye).normalized(); loc=lambda d:R.transposed()@d
    info['to_hand']=math.degrees(V((0,-1,0)).angle(loc(a))); info['to_you']=math.degrees(V((0,-1,0)).angle(loc(b)))
    m=lambda d,mx:(V((0,-1,0)).lerp(d,1) if V((0,-1,0)).angle(d)<=rad(mx) else (M.Rotation(rad(mx),3,V((0,-1,0)).cross(d).normalized())@V((0,-1,0))))
    da,db=m(loc(a),g('eyehand',24)),m(loc(b),g('eyeyou',32)); info['eye']=[round(math.degrees(math.atan2(x.x,-x.y))) for x in(da,db)]+[round(math.degrees(math.asin(x.z))) for x in(da,db)]; d=da.lerp(db,k).normalized(); q=V((0,-1,0)).rotation_difference(d); ax,an=q.to_axis_angle(); an=min(an,rad(g('eyemax',38))); M3=M.Rotation(an,3,ax) if an>1e-4 else M.Identity(3); iv=EO.matrix_world.inverted()
    for v,c in zip(EO.data.vertices,E0): sg=1 if c.x>0 else -1; w=EO.matrix_world@c; v.co=iv@(EC[sg]+M3@(w-EC[sg]))
    EO.data.update()
for o in(bpy.data.objects['Skin'],bpy.data.objects['FaceCards']):
    o.data.shape_keys.key_blocks['Smirk'].value=g('smirk',.8)
def frame_at(t):
    i=pose(t); rig.key(1); sc.frame_set(1); setcam(t); lights(t); cap(t,i); bpy.context.view_layer.update(); eyes(t,i); bpy.context.view_layer.update(); return i
try: sc.render.engine='BLENDER_EEVEE'
except TypeError: sc.render.engine='BLENDER_EEVEE_NEXT'
sc.render.resolution_x,sc.render.resolution_y,sc.render.resolution_percentage=W,H,100; sc.render.image_settings.file_format='PNG'; sc.camera=cam; sc.eevee.taa_render_samples=32
sc.view_settings.view_transform='Standard'; sc.view_settings.exposure=0; sc.view_settings.gamma=1
def report(t,i):
    tip=i['hand'].translation+(i['hand'].to_3x3()@arm.data.bones['LeftHand'].matrix_local.to_3x3().inverted()@V(cfg['fingers'])).normalized()*.19; hd=i['head']@(arm.data.bones['Head'].matrix_local.inverted()@V(cfg['eyesat']))
    f=lambda P:'%.2f %.2f d%.2f'%inview(arm.matrix_world@P); g3=lambda P:'(%.2f %.2f %.2f)'%studs(arm.matrix_world@P)
    print('   eye sideways hand/you, up hand/you',i.get('eye')) if i.get('eye') else None; print('   cap %.2f eyes to hand %.0f to you %.0f'%(i['cap'],i.get('to_hand',0),i.get('to_you',0)))
    print('T %.2f reach %.2f/%.2f tip %s eyes %s | wrist %s eyes %s shoulder %s'%(t,i['reach'],i['r2'],f(tip),f(hd),g3(i['hand'].translation),g3(hd),g3(i['sh'])))
if MODE=='out':                                                          # what a friend behind you sees: a grey player at the desk
    pm=mat('Player',(.28,.30,.33)); [box(S,0,*a,pm,'you',.08) for a in((0,.95,3.05,1.1,1.1,1.1),(0,-.55,3.15,1.9,1.9,1.0),(-.5,-2.75,3.15,.9,2.4,.9),(.5,-2.75,3.15,.9,2.4,.9),(-1.35,-.6,3.1,.8,2.0,.9),(1.3,-.6,2.9,.8,2.0,.9))]
if MODE in('stills','out'):
    for t in TS:
        i=frame_at(t)
        if MODE=='out': cam.location=S.p(-6.5,1.6,10.5); cam.rotation_quaternion=(S.p(.6,-.3,2.0)-cam.location).to_track_quat('-Z','Y'); cd.angle=rad(50); bpy.context.view_layer.update()
        report(t,i); sc.render.filepath=os.path.join(OUT,'%s_%03d.png'%(MODE,round(t*100))); bpy.ops.render.render(write_still=True)
elif MODE=='film':
    n=round((END+.5)*FPS)
    for f in range(n+1):
        t=f/FPS; i=frame_at(t); report(t,i); sc.render.filepath=os.path.join(OUT,'f_%04d.png'%f); bpy.ops.render.render(write_still=True)
elif MODE=='numbers':
    for f in range(round(END*FPS)+1): t=f/FPS; report(t,frame_at(t))
if MODE=='edges':                                                        # which shirt points are pulled out of place
    i=frame_at(TS[0]); dg=bpy.context.evaluated_depsgraph_get(); o=bpy.data.objects['Outfit']; e=o.evaluated_get(dg); me=e.data; print('mods',[(m.type,m.name) for m in o.modifiers],len(o.data.vertices),len(me.vertices))
    rows=[]
    for ed in o.data.edges:
        a,b=ed.vertices; l0=(o.data.vertices[a].co-o.data.vertices[b].co).length; l1=(me.vertices[a].co-me.vertices[b].co).length; rows.append((l1,l0,a,b))
    rows.sort(reverse=True); W=lambda v:{o.vertex_groups[g.group].name:round(g.weight,2) for g in o.data.vertices[v].groups}
    for l1,l0,a,b in rows[:9]: print('E %.3f was %.3f'%(l1,l0),[round(x,2) for x in o.matrix_world@o.data.vertices[a].co],W(a),[round(x,2) for x in o.matrix_world@o.data.vertices[b].co],W(b))
