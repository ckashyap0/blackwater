import kit4, build as b; from kit4 import *
b.R=kit4.R; info,objs=b.build(); bpy.ops.object.select_all(action='DESELECT')
for o in objs.values(): o.select_set(True)
bpy.ops.export_scene.gltf(filepath='/mnt/user-data/outputs/f3push/BW_LobbyYard.glb',export_format='GLB',use_selection=True,export_yup=True,export_materials='NONE',export_texcoords=False)
f=lambda v:','.join(('%.3f'%x).rstrip('0').rstrip('.') for x in v)
open('/tmp/r100.lua','w').write('local K={'+','.join(f"['{k}']={{{f(v['c'])},{f(v['s'])}}}" for k,v in info.items())+"}\nlocal P={"+','.join("{'%s',%s}"%(n,f(r)) for n,*r in P4)+"}\nlocal C={"+','.join(f"{k}={{'{h}','{m}'}}" for k,(h,m) in C4.items())+"}\n")
t={}
for k,v in info.items(): t[k]=v['t']
print('TRI',sum(t.values()),sorted(((v,k) for k,v in t.items()),reverse=True)[:6]); print('INST',sum(sum(v for k,v in t.items() if k.split('__')[0]==p[0]) for p in P4))
from preview import *
M={k:mat(k,h,.4 if m=='Metal' else .8,.7 if m=='Metal' else 0,3 if m=='Neon' else 0) for k,(h,m) in C4.items()}
for n,o in objs.items(): o.data.materials.append(M[n.split('__')[1]]); o.hide_render=True
for n,x,y,z,r,sx,sy,sz in P4:
    for k,o in objs.items():
        if k.split('__')[0]==n: q=bpy.data.objects.new(k,o.data); q.location=V(x,y,z); q.rotation_euler=(0,0,radians(r)); q.scale=(sx,sz,sy); bpy.context.collection.objects.link(q)
g=mat('g','2a2a2c',.35); bx('ground',160,19.5,10,250,1,360,g)
sc,co=setup(900,520,20); sc.world.node_tree.nodes['Background'].inputs[0].default_value=(.02,.024,.032,1)
s=bpy.data.lights.new('m','SUN'); s.energy=.35; s.color=(.75,.84,1); so=bpy.data.objects.new('m',s); so.rotation_euler=(radians(50),0,radians(60)); bpy.context.collection.objects.link(so)
for z in (60,10,-40): light((72.6,30.6,z),'f4ecda',2500,.4)
for x,z in ((96,32),(95,-12),(95,-48)): light((x-6,30,z),'e6e8ec',3500,.6)
sc.view_settings.exposure=1.3
import sys
for i,(p_,t_) in enumerate((((52.5,31,14),(120,36,2)),((52.5,31,30),(120,36,44)))): shot(sc,co,p_,t_,f'/tmp/yard{i}.jpg',80)
