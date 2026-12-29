import sys,importlib.util
from build import *; from colors import C
sp=importlib.util.spec_from_file_location('pv','../r98/preview.py'); src=open('../r98/preview.py').read().split("if __name__")[0].replace("from place import P,C",""); exec(src)
info,objs=build(); 
M={k:mat(k,v[0],.4 if v[1]=='Metal' else .7,.35 if v[1]=='Metal' else 0,3 if k=='Glow' else 0) for k,v in C.items()}
for n,o in objs.items(): o.data.materials.append(M[n.split('__')[1]]); o.hide_render=True
rows=[['Headstock','Wheel','BigWheel','LampSwitch','Intercom','Bulkhead','Batten','Gauge'],['Cylinder','Chlorinator','Shower','Starter','Lifebuoy','Bench','Extinguisher','Door'],['Pump','Column','Inlet','Stair','Rail','WallPipe']]
g=mat('g','55585a',.8); bx('f',30,-.1,-20,160,.2,120,g)
def put(n,x,y,z,r=0):
    for k,o in objs.items():
        if k.split('__')[0]==n: q=bpy.data.objects.new(k,o.data); q.location=V(x,y,z); q.rotation_euler=(0,0,radians(r)); bpy.context.collection.objects.link(q)
up={'Wheel':2,'BigWheel':2,'LampSwitch':2,'Intercom':2,'Bulkhead':3,'Batten':3,'Inlet':7,'WallPipe':3,'Lifebuoy':2}
for j,(r,w) in enumerate(zip(rows,(5,8,14))):
    x=0
    for n in r: put(n,x,up.get(n,0),[0,-16,-44][j],-25 if n in('Pump','Cylinder','Stair') else 0); x+=w
sc,co=setup(1500,800,20)
for x in (0,25,50): 
    for z in (8,-8,-28): light((x,14,z),'fff4e0',2600,2)
shot(sc,co,(22,17,30),(30,4,-22),'/tmp/r101_a.jpg',68)
