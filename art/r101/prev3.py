import sys,importlib.util
import kit3, build as B; B.R=kit3.R
from build import *; from colors import C
src=open('../r98/preview.py').read().split("if __name__")[0].replace("from place import P,C",""); exec(src)
info,objs=B.build()
M={k:mat(k,v[0],.4 if v[1]=='Metal' else .75,.35 if v[1]=='Metal' else 0,3 if k=='Glow' else 0) for k,v in C.items()}
for n,o in objs.items(): o.data.materials.append(M[n.split('__')[1]]); o.hide_render=True
g=mat('g','55585a',.8); bx('f',30,-.1,-10,160,.2,120,g)
def put(n,x,y,z,r=0):
    for k,o in objs.items():
        if k.split('__')[0]==n: q=bpy.data.objects.new(k,o.data); q.location=V(x,y,z); q.rotation_euler=(0,0,radians(r)); bpy.context.collection.objects.link(q)
for n,x,y,z,r in (('Arcade',0,0,-30,0),('Arcade',24,0,-30,0),('Hatch',46,18,-22,0),('Roots',14,20,-8,0),('Drips',22,14,-6,0),('Chain',28,16,-6,0),('Boat',6,0,0,60),('Rubble',18,0,2,0),('Silt',28,0,3,0),('SamplePost',34,0,4,-20),('Bottles',34,0,4,-20),('Tester',41,0,3,-20),('Crack',48,0,4,0),('ColumnTide',54,0,0,0),('Clamp',60,0,3,0),('Grate',50,1,12,20)): put(n,x,y,z,r)
sc,co=setup(1500,800,20)
for x in (0,25,50):
    for z in (12,-8): light((x,18,z),'fff4e0',2600,2)
shot(sc,co,(28,16,42),(28,9,-10),'/tmp/r104_a.jpg',66)
