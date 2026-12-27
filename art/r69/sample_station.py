# R69 (Dec 27): the water sample point (sink, tap, amber bottles). Units studs. Wall plane y=0, you stand at -Y, floor z=0.
import bpy,math,os,sys
exec(open('/home/claude/blackwater/art/r68/key_switch.py').read().replace('bev=.012,seg=2','bev=.012,seg=1').split('# ---------- THE KEY. Barrel')[0].replace("bpy.data.scenes['R68_Key']","None"))
COL.update({'Sink':((.40,.41,.41),.36,1),'Chrome':((.50,.51,.52),.2,1),'Red':((.36,.035,.025),.45,0),'Glass':((.075,.028,.008),.12,0),'Label':((.62,.60,.52),.7,0),'Cap':((.02,.02,.022),.5,0),'Rubber':((.03,.03,.032),.9,0),'Galv':((.36,.375,.38),.5,.8)})
g='Station'
def tube(m,pts,r,v=18,res=10):
    c=bpy.data.curves.new('t','CURVE'); c.dimensions='3D'; c.bevel_depth=r; c.bevel_resolution=max(2,v//4); c.resolution_u=res; s=c.splines.new('BEZIER'); s.bezier_points.add(len(pts)-1)
    for b,p in zip(s.bezier_points,pts): b.co=p[0]; b.handle_left=p[1]; b.handle_right=p[2]
    c.use_fill_caps=True; o=bpy.data.objects.new('t',c); sc.collection.objects.link(o); bpy.ops.object.select_all(action='DESELECT'); o.select_set(True); bpy.context.view_layer.objects.active=o; bpy.ops.object.convert(target='MESH'); return fin(bpy.context.object,m,0,col=g)
# back plate and basin
box(g,'Sink',(0,-.035,3.35),(2.5,.07,2.3),.02)
b=box(g,'Sink',(0,-.92,2.66),(2.4,1.26,.72),.05); cut(b,(0,-.92,2.80),(2.16,1.04,.72))
for s in((0,-1.53,3.02,2.44,.09),(0,-.32,3.02,2.44,.09)): box(g,'Sink',(s[0],s[1],s[2]),(s[3],s[4],.06),.02)
for x in(-1.18,1.18): box(g,'Sink',(x,-.925,3.02),(.09,1.27,.06),.02)
cyl(g,'Dark',(0,-.80,2.452),.17,.03,'z',28,.006); tor(g,'Chrome',(0,-.80,2.462),.17,.022)
for x in(-.07,0,.07): box(g,'Chrome',(x,-.80,2.468),(.022,.28,.012),.002)
# legs, feet, brace, lower shelf
for x in(-1.08,1.08):
    cyl(g,'Galv',(x,-1.42,1.16),.06,2.3,'z',20,.004); cyl(g,'Rubber',(x,-1.42,.04),.1,.08,'z',20,.015)
    cyl(g,'Galv',(x,-.16,1.16),.06,2.3,'z',20,.004); cyl(g,'Rubber',(x,-.16,.04),.1,.08,'z',20,.015)
    cyl(g,'Galv',(x,-.79,.62),.045,1.26,'y',16,.003)
box(g,'Galv',(0,-.79,.68),(2.16,1.26,.05),.012); box(g,'Galv',(0,-1.41,.72),(2.16,.03,.12),.008)
# waste: trap and out to the wall
cyl(g,'Dark',(0,-.80,2.24),.13,.16,'z',22,.015); tube('Pipe',[((0,-.80,2.2),(0,-.8,2.4),(0,-.8,1.95)),((0,-.62,1.6),(0,-.8,1.6),(0,-.44,1.6)),((0,-.44,1.85),(0,-.44,1.62),(0,-.44,1.95)),((0,-.2,2.0),(0,-.4,2.0),(0,0,2.0)),((0,-.02,2.0),(0,-.1,2.0),(0,0,2.0))],.085)
cyl(g,'Steel',(0,-.03,2.0),.17,.05,'y',24,.01)
# supply up the left of the plate, elbow, valve body, gooseneck
tube('Pipe',[((-.95,-.17,0),(-.95,-.17,-1),(-.95,-.17,1)),((-.95,-.17,3.8),(-.95,-.17,3),(-.95,-.17,3.91)),((-.75,-.17,4.0),(-.86,-.17,4.0),(-.6,-.17,4.0)),((-.25,-.17,4.0),(-.4,-.17,4.0),(-.2,-.17,4.0))],.075,16,6)
for z in(1.3,3.35): box(g,'Steel',(-.95,-.105,z),(.3,.1,.1),.01); tor(g,'Steel',(-.95,-.17,z),.088,.02)
cyl(g,'Dark',(-.95,-.17,.03),.17,.06,'z',24,.01)
cyl(g,'Brass',(-.24,-.17,4.0),.115,.12,'x',6,.012); cyl(g,'Brass',(0,-.17,4.0),.125,.44,'x',26,.02); cyl(g,'Brass',(.24,-.17,4.0),.1,.1,'x',24,.02)
cyl(g,'Brass',(0,-.12,4.0),.075,.2,'y',20,.004); cyl(g,'Steel',(0,-.075,4.0),.16,.05,'y',24,.01)
cyl(g,'Brass',(0,-.36,4.0),.095,.18,'y',6,.012)
tube('Chrome',[((0,-.40,4.0),(0,-.3,4.0),(0,-.62,4.0)),((0,-.80,3.78),(0,-.80,3.98),(0,-.80,3.62)),((0,-.80,3.56),(0,-.80,3.62),(0,-.80,3.5))],.058)
cyl(g,'Chrome',(0,-.80,3.55),.078,.12,'z',24,.012); cyl(g,'Black',(0,-.80,3.489),.05,.012,'z',20,0)
# red quarter turn handle on the top of the body
cyl(g,'Steel',(0,-.17,4.16),.035,.12,'z',14,.003); cyl(g,'Steel',(0,-.17,4.225),.06,.04,'z',6,.006)
box(g,'Red',(0,-.36,4.215),(.13,.52,.045),.018); cyl(g,'Red',(0,-.62,4.215),.069,.052,'z',20,.015)
# bottle shelf on the plate, three amber bottles in it
box(g,'Galv',(.78,-.2,3.42),(.86,.34,.035),.008); box(g,'Galv',(.78,-.365,3.5),(.86,.02,.16),.006)
for x in(.37,1.19): box(g,'Galv',(x,-.2,3.47),(.02,.34,.13),.006)
def bottle(x,y,z,s=1,lab=True,n=26):
    cyl(g,'Glass',(x,y,z+.21*s),.115*s,.42*s,'z',n,.025*s); cyl(g,'Glass',(x,y,z+.455*s),.115*s,.09*s,'z',n,0,.05*s); cyl(g,'Glass',(x,y,z+.53*s),.05*s,.09*s,'z',n,.004)
    cyl(g,'Cap',(x,y,z+.60*s),.062*s,.085*s,'z',n,.01*s)
    if lab: cyl(g,'Label',(x,y,z+.2*s),.1165*s,.2*s,'z',n,0)
for x in(.54,.8,1.05): bottle(x,-.19,3.438)
# crate with more bottles on the shelf below
for y in(-.52,-1.06): box(g,'Galv',(.45,y,.93),(1.1,.03,.44),.008)
for x in(-.09,.99): box(g,'Galv',(x,-.79,.93),(.03,.56,.44),.008)
box(g,'Galv',(.45,-.79,.725),(1.1,.56,.04),.004)
for i,x in enumerate((.1,.35,.6,.84)):
    for j,y in enumerate((-.65,-.92)):
        if (i,j)!=(2,1): bottle(x,y,.745,1.05,(i+j)%2==0,14)
# ---------- materials (R68's worn mix)
src=open('/home/claude/blackwater/art/r68/key_switch.py').read(); a=src.index('for n,(c,r,me) in COL.items():'); z=src.index('# ---------- one mesh per thing')
exec(src[a:z].replace("n in('Brass','Steel')","n in('Brass','Steel','Sink','Galv')"))
bpy.ops.object.select_all(action='DESELECT')
for o in P:
    bpy.context.view_layer.objects.active=o; o.select_set(True)
    for m in list(o.modifiers): bpy.ops.object.modifier_apply(modifier=m.name)
bpy.context.view_layer.objects.active=P[0]; bpy.ops.object.join(); O=bpy.context.object; O.name='BW5_R69_Station'; bpy.ops.object.transform_apply(location=True,rotation=True,scale=True)
print('TRIS',sum(len(p.vertices)-2 for p in O.data.polygons),[round(x,3) for x in O.dimensions])
