# R86 kit (Dec 28, Ryan): a waste can that stands in the hall all the time (body + loose lid), and a new top for the bypass hatch ladder.
# 1 unit = 1 stud here; exported at .01. usage: kit.py out.fbx [preview.png]. All our own geometry.
import bpy,bmesh,math,sys,numpy as np
from mathutils import Vector,Matrix,noise
bpy.ops.wm.read_factory_settings(use_empty=True)
TILE=2.6
def finish(name,bm,smooth=35,bevel=0):
    bmesh.ops.remove_doubles(bm,verts=bm.verts,dist=1e-5);bmesh.ops.recalc_face_normals(bm,faces=bm.faces)
    m=bpy.data.meshes.new(name);bm.to_mesh(m);bm.free();o=bpy.data.objects.new(name,m);bpy.context.scene.collection.objects.link(o)
    for p in m.polygons:p.use_smooth=True
    bpy.context.view_layer.objects.active=o;o.select_set(True);bpy.ops.object.shade_auto_smooth(angle=math.radians(smooth)) if False else m.set_sharp_from_angle(angle=math.radians(smooth))
    if not m.uv_layers:
        uv=m.uv_layers.new(name='UVMap').data
        for p in m.polygons:
            n=p.normal;a=max(range(3),key=lambda i:abs(n[i]))
            for l in p.loop_indices:
                c=m.vertices[m.loops[l].vertex_index].co;uv[l].uv=((c.y,c.z) if a==0 else (c.x,c.z) if a==1 else (c.x,c.y));uv[l].uv=Vector(uv[l].uv)/TILE
    o.select_set(False);return o
def revolve(bm,prof,n,rad=None,uvl=None,arc=None):
    # prof = [(r,z)], rad(theta,r,z)->r
    rings=[]
    for r,z in prof:
        ring=[]
        for i in range(n):
            t=2*math.pi*i/n;rr,zz=(rad(t,r,z) if rad else (r,z));ring.append(bm.verts.new((rr*math.cos(t),rr*math.sin(t),zz)))
        rings.append(ring)
    uv=bm.loops.layers.uv.verify();s=0
    for k in range(len(prof)-1):
        d=math.hypot(prof[k+1][0]-prof[k][0],prof[k+1][1]-prof[k][1]);R=max(prof[k][0],prof[k+1][0],.3)
        for i in range(n):
            j=(i+1)%n;f=bm.faces.new((rings[k][i],rings[k][j],rings[k+1][j],rings[k+1][i]))
            for l,(a,b) in zip(f.loops,((i,s),(i+1,s),(i+1,s+d),(i,s+d))):l[uv].uv=(a/n*2*math.pi*R/TILE,b/TILE)
        s+=d
    return rings
def tube(bm,pts,r,n=12,cap=True):
    pts=[Vector(p) for p in pts];up=Vector((1,0,0)) if abs((pts[1]-pts[0]).normalized().x)<.9 else Vector((0,0,1));rings=[];uv=bm.loops.layers.uv.verify();s=[0]
    for i in range(1,len(pts)):s.append(s[-1]+(pts[i]-pts[i-1]).length)
    for i,p in enumerate(pts):
        t=((pts[min(i+1,len(pts)-1)]-p).normalized()+(p-pts[max(i-1,0)]).normalized()).normalized();a=(up-t*up.dot(t)).normalized();up=a;b=t.cross(a)
        rings.append([bm.verts.new(p+(a*math.cos(2*math.pi*k/n)+b*math.sin(2*math.pi*k/n))*r) for k in range(n)])
    for i in range(len(pts)-1):
        for k in range(n):
            j=(k+1)%n;f=bm.faces.new((rings[i][k],rings[i][j],rings[i+1][j],rings[i+1][k]))
            for l,(a,b) in zip(f.loops,((k,s[i]),(k+1,s[i]),(k+1,s[i+1]),(k,s[i+1]))):l[uv].uv=(a/n*2*math.pi*r/TILE,b/TILE)
    if cap:
        for q in(rings[0],rings[-1]):bm.faces.new(q)
def box(bm,c,s,bev=.012):
    b=bmesh.new();bmesh.ops.create_cube(b,size=1);bmesh.ops.scale(b,vec=s,verts=b.verts);bmesh.ops.bevel(b,geom=b.edges[:],offset=bev,segments=2,affect='EDGES');bmesh.ops.translate(b,vec=c,verts=b.verts)
    m=bpy.data.meshes.new('t');b.to_mesh(m);b.free();uv=bm.loops.layers.uv.verify();n0=len(bm.faces);bm.from_mesh(m);bm.faces.ensure_lookup_table()
    for f in bm.faces[n0:]:
        n=f.normal;a=max(range(3),key=lambda i:abs(n[i]))
        for l in f.loops:
            c_=l.vert.co;l[uv].uv=((c_.y/TILE,c_.z/TILE) if a==0 else (c_.x/TILE,c_.z/TILE) if a==1 else (c_.x/TILE,c_.y/TILE))
def hexbolt(bm,c,axis,r=.045,h=.04):
    q=Vector((0,0,1)).rotation_difference(Vector(axis));b=bmesh.new();bmesh.ops.create_cone(b,cap_ends=True,segments=6,radius1=r,radius2=r*.94,depth=h);bmesh.ops.rotate(b,matrix=q.to_matrix(),verts=b.verts);bmesh.ops.translate(b,vec=Vector(c)+Vector(axis)*h/2,verts=b.verts)
    m=bpy.data.meshes.new('t');b.to_mesh(m);b.free();bm.from_mesh(m)
# ------------------------------------------------ the can: H 3.05, 1.92 across at the rim, narrower at the foot, pressed ribs, two dents, rolled rim
H=3.05;RT,RB=.93,.80;N=120
def wall(t,r,z):
    k=z/H;rib=0
    if .30<z<H-.32:rib=.028*max(0,math.cos(t*20))**.6*min(1,(z-.30)/.12,(H-.32-z)/.12)
    p=Vector((math.cos(t),math.sin(t),z*.8))
    d=.012*noise.noise(p*1.7)
    for (ct,cz,w,dep) in((.7,1.15,.42,.10),(3.9,2.0,.34,.075),(5.2,.62,.3,.05)):
        a=math.atan2(math.sin(t-ct),math.cos(t-ct));q=math.hypot(a*.85/w,(z-cz)/(w*1.1));d-=dep*math.exp(-q*q*2.2)
    return r+rib*(0 if r<RB+k*(RT-RB)-.03 else 1)+d*min(1,(H-z)/.25),z
R=lambda z:RB+(RT-RB)*z/H
bm=bmesh.new();zs=[.10,.16,.24,.30,.36,.42]+list(np.linspace(.55,H-.52,20))+[H-.44,H-.38,H-.32,H-.26]
prof=[(.0001,.10),(RB-.06,.10),(RB-.03,.02),(RB+.02,0),(RB+.045,.03),(RB+.045,.10),(R(.14)+.005,.13)]+[(R(z),z) for z in zs[1:]]
rim=[(RT-.005,H-.12),(RT+.02,H-.09)]+[(RT+.035+.045*math.cos(a),H-.045+.045*math.sin(a)) for a in np.linspace(-1.3,3.4,9)]
prof+=rim+[(RT-.045,H-.12)]+[(R(z)-.05,z) for z in (H-.4,H-1.2,.9,.16)]+[(.0001,.16)]
revolve(bm,prof,N,wall)
for s in(1,-1):# bail handles, each in two riveted ears
    x=R(2.2)*s;tube(bm,[(x+.02*s,-.30,2.28),(x+.10*s,-.30,2.26),(x+.17*s,-.27,2.20),(x+.19*s,-.2,2.14),(x+.19*s,0,2.10),(x+.19*s,.2,2.14),(x+.17*s,.27,2.20),(x+.10*s,.30,2.26),(x+.02*s,.30,2.28)],.036,10)
    for y in(-.30,.30):box(bm,(R(2.28)*s*.965+.03*s,y,2.28),(.07,.20,.17));hexbolt(bm,(R(2.28)*s*.965+.065*s,y-.06,2.28),(s,0,0),.022,.02);hexbolt(bm,(R(2.28)*s*.965+.065*s,y+.06,2.28),(s,0,0),.022,.02)
can=finish('WasteCanBody',bm)
# lid: origin at the rim (z 0 = the top of the can)
def lid(t,r,z):
    d=.02*noise.noise(Vector((r*math.cos(t)*1.4+9,r*math.sin(t)*1.4,0)));a=math.atan2(math.sin(t-2.2),math.cos(t-2.2));q=math.hypot(a*r/.4,(r-.6)/.32);return r,z+(d-.06*math.exp(-q*q*2))*min(1,(1.0-r)/.2 if r<1 else 0)
bm=bmesh.new();top=[(.0001,.26),(.18,.258),(.24,.25),(.27,.225),(.36,.215),(.55,.185),(.72,.135),(.80,.105),(.83,.115),(.88,.105),(.95,.06),(1.0,.03),(1.02,.0),(1.02,-.13),(1.035,-.145),(1.03,-.16),(1.005,-.155),(.995,-.13),(.995,-.01),(.94,.02),(.8,.075),(.55,.15),(.2,.22),(.0001,.225)]
revolve(bm,top,96,lid)
tube(bm,[(-.27,0,.235),(-.25,0,.33),(-.19,0,.39),(-.08,0,.41),(.08,0,.41),(.19,0,.39),(.25,0,.33),(.27,0,.235)],.034,10)
for s in(1,-1):box(bm,(.28*s,0,.232),(.15,.13,.03),.008)
finish('WasteCanLid',bm)
# ------------------------------------------------ the hatch hoops. Origin: floor level (y -292.5), x 0, z -125.87 (the middle of the posts). +y = away from the hatch
BX,BACK,TOP=.9,1.6,3.95;r=.125;bm=bmesh.new();dk=bmesh.new();FR=.155 # (the hatch frame is .155 proud of the floor)
for s in(1,-1):
    rad=BACK/2;arc=[(BX*s,rad-rad*math.cos(a),TOP-rad+rad*math.sin(a)) for a in np.linspace(0,math.pi,17)]
    tube(bm,[(BX*s,0,FR+.05),(BX*s,0,1.2),(BX*s,0,2.2)]+arc+[(BX*s,BACK,2.0),(BX*s,BACK,1.0),(BX*s,BACK,.05)],r,16)
    box(dk,(BX*s,0,FR+.035),(.52,.30,.07));box(dk,(BX*s,BACK,.035),(.52,.52,.07))
    for x in(-.19,.19):
        hexbolt(dk,(BX*s+x,0,FR+.07),(0,0,1))
        for y in(-.19,.19):hexbolt(dk,(BX*s+x,BACK+y,.07),(0,0,1))
    for y,z in((0,FR+.07),(BACK,.07)):tube(dk,[(BX*s,y,z),(BX*s,y,z+.14)],r+.03,16) # sockets
for y,z in((BACK,1.45),(BACK,TOP-rad)):tube(bm,[(-BX,y,z),(BX,y,z)],.09,12)
finish('HatchHoops',bm);finish('HatchFeet',dk)
for o in bpy.data.objects:print(o.name,[round(x,3) for x in o.dimensions],len(o.data.polygons))
if len(sys.argv)>2:
    S=bpy.context.scene;off={'WasteCanBody':(-2.2,0,0),'WasteCanLid':(-2.2,0,H),'HatchHoops':(1.8,0,0),'HatchFeet':(1.8,0,0)}
    for k,(n,p) in enumerate(off.items()):
        o=bpy.data.objects[n];o.location=p;m=bpy.data.materials.new(n);m.use_nodes=True;b=m.node_tree.nodes['Principled BSDF'];b.inputs['Base Color'].default_value=[(.35,.36,.36,1),(.33,.34,.34,1),(.6,.42,.05,1),(.06,.06,.07,1)][k];b.inputs['Metallic'].default_value=.6 if k<2 else .1;b.inputs['Roughness'].default_value=.45;o.data.materials.append(m)
    c=bpy.data.cameras.new('c');c.lens=48;C=bpy.data.objects.new('c',c);C.location=(-.8,-9,4.2);C.rotation_euler=(math.radians(74),0,math.radians(-4));S.collection.objects.link(C);S.camera=C
    l=bpy.data.lights.new('l','AREA');l.energy=700;l.size=2;x=bpy.data.objects.new('l',l);x.location=(-5,-4,7);x.rotation_euler=(math.radians(45),0,math.radians(-50));S.collection.objects.link(x)
    S.world=bpy.data.worlds.new('w');S.world.use_nodes=True;S.world.node_tree.nodes['Background'].inputs[0].default_value=(.2,.2,.22,1)
    S.render.engine='CYCLES';S.cycles.samples=24;S.cycles.use_denoising=False;S.render.resolution_x=1100;S.render.resolution_y=700;S.render.filepath=sys.argv[2];S.view_settings.view_transform='Standard';bpy.ops.render.render(write_still=True)
    for o in bpy.data.objects:
        if o.type=='MESH':o.location=(0,0,0);o.data.materials.clear()
for i,n in enumerate(('WasteCanBody','WasteCanLid','HatchHoops','HatchFeet')):bpy.data.objects[n].location=(i*6,0,0)
bpy.ops.object.select_all(action='DESELECT');[o.select_set(o.type=='MESH') for o in bpy.data.objects]
bpy.ops.export_scene.fbx(filepath=sys.argv[1],use_selection=True,object_types={'MESH'},global_scale=.01,axis_forward='-Z',axis_up='Y',mesh_smooth_type='OFF',bake_anim=False,bake_space_transform=True)
