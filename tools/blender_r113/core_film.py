# Grey film of the cut at 100 percent. blender -b -P core_film.py -- out_dir [stills t,t,..|film] [WxH] [fps]. 1 unit = 1 stud, Blender (x, -z, y)
import bpy,sys,os,math
sys.path.insert(0,os.path.dirname(os.path.abspath(__file__))); import core_shot as K
from mathutils import Vector as V
av=sys.argv[sys.argv.index('--')+1:]; OUT=os.path.abspath(av[0]); MODE=av[1]; TS=[float(x) for x in av[2].split(',')] if av[2]!='-' else []; W,H=map(int,(av[3] if len(av)>3 else '640x360').split('x')); FPS=int(av[4]) if len(av)>4 else 24; os.makedirs(OUT,exist_ok=True)
bpy.ops.wm.read_factory_settings(use_empty=True); sc=bpy.context.scene
def mat(n,c,r=.6,e=None):
    m=bpy.data.materials.new(n); m.use_nodes=True; b=next(x for x in m.node_tree.nodes if x.type=='BSDF_PRINCIPLED'); b.inputs['Base Color'].default_value=(*c,1); b.inputs['Roughness'].default_value=r
    if e: b.inputs['Emission Color'].default_value=(*e,1)
    return m,b
G,_=mat('g',(.22,.22,.21)); D,_=mat('d',(.09,.09,.09)); L,_=mat('l',(.36,.36,.34)); R,ring=mat('ring',(.05,.2,.2),.4,(.25,.95,1)); Y,_=mat('y',(.40,.31,.10)); S,scr=mat('scr',(.01,.01,.01),.3,(1,.85,.55))
def box(x0,x1,y0,y1,z0,z1,m):
    bpy.ops.mesh.primitive_cube_add(size=1,location=((x0+x1)/2,-(z0+z1)/2,(y0+y1)/2)); o=bpy.context.object; o.scale=(x1-x0,z1-z0,y1-y0); o.data.materials.append(m)
def cyl(r,y0,y1,m,x=0,z=-165,n=48):
    bpy.ops.mesh.primitive_cylinder_add(radius=r,depth=y1-y0,vertices=n,location=(x,-z,(y0+y1)/2)); o=bpy.context.object; o.data.materials.append(m); bpy.ops.object.shade_smooth_by_angle() if hasattr(bpy.ops.object,'shade_smooth_by_angle') else None
for x in range(-5,5): box(x*8+.04,x*8+7.96,-130.3,-130,-184,-136,G)                       # slabs and wall bays, so that the speed can be seen
box(-40,40,-114,-113.6,-184,-152,D)
for x in range(-5,5): box(x*8+.06,x*8+7.94,-130,-114,-184.2,-183.6,G); (box(x*8+.06,x*8+7.94,-130,-114,-152.4,-152,G) if x not in(-1,0) else None)
box(-8,-5,-130,-114,-152.4,-152,G); box(5,8,-130,-114,-152.4,-152,G); box(-5,5,-120.5,-114,-152.4,-152,G); box(-5,5,-130,-120.5,-137,-136.8,D)
cyl(5.3,-132,-115.4,L); [cyl(.35,-131,-116,D,5.3*math.cos(a*math.pi/6),-165+5.3*math.sin(a*math.pi/6),8) for a in range(12)]; [cyl(5.55,y-.2,y+.2,R) for y in(-129.1,-126.3,-123.5,-120.7)]; cyl(7,-130,-129.2,D); cyl(6.6,-118.2,-117.2,D); cyl(8.6,-116.3,-115.4,D)
box(-7,7.3,-119,-118.5,-162,-156.9,D); [box(x-.1,x+.1,-118.5,-116.6,-157.1,-156.9,Y) for x in(-7,-3.5,0,3.5,7.2)]; box(-7,7.2,-116.8,-116.6,-157.1,-156.9,Y); [box(x-.15,x+.15,-130,-118.5,-157.2,-156.9,D) for x in(-7,7.2)]
box(-3.3,3.3,-130,-126.6,-182.8,-179.5,L); cyl(1.15,-126.4,-126,mat('cap',(.6,.03,.02))[0],0,-181.1); box(-5.7,5.7,-122.6,-118.4,-183.2,-183.1,S); [box(x-.25,x+.25,-130,-118,-183.5,-183,D) for x in(-6,6)]; box(-6.2,6.2,-118.3,-117.9,-183.5,-183,D)
for x0,x1,y0,y1,z0,z1,n in K.BOX:
    if n.startswith(('Pump','Pressure','Filter','Cubicle','Actuator','Cooling')): box(x0,x1,max(y0,-130),y1,z0,z1,L if 'Cub' in n else G)
box(-30,-10,-115.2,-114.2,-171.2,-169.9,Y); box(-20.4,-19.6,-122,-115.2,-170.8,-170.2,D)
def lamp(k,at,c,e,**kw):
    l=bpy.data.lights.new(k,k); l.color=c; l.energy=e; o=bpy.data.objects.new(k,l); sc.collection.objects.link(o); o.location=at; [setattr(l,a,b) for a,b in kw.items()]; return l
red=[lamp('POINT',(x,y,-116),(1,.12,.07),0,shadow_soft_size=.5) for x,y in((-22,178),(22,178),(0,154))]; core=[lamp('POINT',(9*math.cos(a),165+9*math.sin(a),-122),(.45,.95,1),0,shadow_soft_size=1) for a in(.6,2.2,3.9,5.4)]; room=[lamp('AREA',(x,176,-114.4),(1,.80,.55),0,size=5) for x in(-20,0,20)]+[lamp('AREA',(x,155,-114.4),(1,.80,.55),0,size=4) for x in(-14,14)]
w=bpy.data.worlds.new('w'); sc.world=w; w.use_nodes=True; bg=next(n for n in w.node_tree.nodes if n.type=='BACKGROUND')
cd=bpy.data.cameras.new('c'); cam=bpy.data.objects.new('c',cd); sc.collection.objects.link(cam); sc.camera=cam; cd.sensor_fit='VERTICAL'; cd.clip_start=.1; cam.rotation_mode='QUATERNION'
try: sc.render.engine='BLENDER_EEVEE'
except TypeError: sc.render.engine='BLENDER_EEVEE_NEXT'
sc.render.resolution_x,sc.render.resolution_y=W,H; sc.eevee.taa_render_samples=12; sc.view_settings.view_transform='Standard'; st=(0,K.EYE,-177.6)
def at(t):
    q=K.pos(t,st,1); y,p,f=K.aim(t,st,(0,8)); y,p=math.radians(y),math.radians(p); cam.location=(q[0],-q[2],q[1]); cam.rotation_quaternion=V((math.sin(y)*math.cos(p),math.cos(y)*math.cos(p),math.sin(p))).to_track_quat('-Z','Y'); cd.angle=math.radians(f)
    c=K.sm(t,K.CATCH,K.CATCH+.35); k=c*(1+.5*(1-K.sm(t,K.CATCH+.3,K.CATCH+1.4))); wr=K.sm(t,K.CATCH+.6,K.CATCH+3.2); ring.inputs['Emission Strength'].default_value=.05+2.2*k
    for l in red: l.energy=420*(1-wr)
    for l in core: l.energy=10+300*k
    for l in room: l.energy=330*wr
    bg.inputs[0].default_value=(.2+.1*wr,.25,.3,1); bg.inputs[1].default_value=.03+.05*wr; scr.inputs['Emission Strength'].default_value=.8
for i,t in enumerate(TS if MODE=='stills' else [j/FPS for j in range(round((K.DUR+.3)*FPS))]):
    at(min(t,K.DUR)); sc.render.filepath=os.path.join(OUT,('s_%04d.png'%round(t*100)) if MODE=='stills' else 'f_%04d.png'%i); bpy.ops.render.render(write_still=True)
