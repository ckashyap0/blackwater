import sys,importlib.util
import kit4, build as B; B.R=kit4.R
from build import *; from colors import C
src=open('../r98/preview.py').read().split("if __name__")[0].replace("from place import P,C",""); exec(src)
info,objs=B.build()
M={k:mat(k,v[0],.4 if v[1]=='Metal' else .75,.35 if v[1]=='Metal' else 0,3 if k=='Glow' else 0) for k,v in C.items()}
for n,o in objs.items(): o.data.materials.append(M[n.split('__')[1]]); o.hide_render=True
g=mat('g','55585a',.8); bx('f',30,-.1,-10,160,.2,120,g)
def put(n,x,y,z,r=0):
    for k,o in objs.items():
        if k.split('__')[0]==n: q=bpy.data.objects.new(k,o.data); q.location=V(x,y,z); q.rotation_euler=(0,0,radians(r)); bpy.context.collection.objects.link(q)
for n,x,y,z,r in (('Flywheel',0,2,0,25),('FuseBox',4,2,0,-15),('Fuse',4,2,0,-15),('HookStand',9,0,0,-50),('Winch',9,2.2,0,-50),('Clog',14,1.4,0,0)): put(n,x,y,z,r)
sc,co=setup(1300,500,24)
for x in (0,8,16): light((x,9,8),'fff4e0',900,2)
shot(sc,co,(7,4.5,13),(7,2,0),'/tmp/r105_a.jpg',62)
