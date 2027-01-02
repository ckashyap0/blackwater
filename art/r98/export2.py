import kit2, build as b, place; from kit2 import *
b.R=kit2.R; info,objs=b.build(); bpy.ops.object.select_all(action='DESELECT')
for o in objs.values(): o.select_set(True)
bpy.ops.export_scene.gltf(filepath='/mnt/user-data/outputs/f3push/BW_LobbyKit2.glb',export_format='GLB',use_selection=True,export_yup=True,export_materials='NONE',export_texcoords=False)
f=lambda v:','.join(('%.3f'%x).rstrip('0').rstrip('.') for x in v)
print('K={'+','.join(f"['{k}']={{{f(v['c'])},{f(v['s'])}}}" for k,v in info.items())+'}'); print(sum(v['t'] for v in info.values()),max(v['t'] for v in info.values()))
from preview import *
M={k:mat(k,h,.35,1 if m=='Metal' else 0) for k,(h,m) in place.C.items()}
for n,o in objs.items():
    o.data.materials.append(M[n.split('__')[1]]); q=n.split('__')[0]; o.hide_render=q not in('HoistBody','HoistWheel','HoistShaft','Stanchion')
    if q=='HoistWheel': o.location=V(0,8.6,58.4)
    if q=='HoistShaft': o.location=V(0,8.6,60.05)
    if q=='Stanchion': o.location=V(-7,0,44)
sc,co=setup(900,560,20); sc.world.node_tree.nodes['Background'].inputs[1].default_value=4; light((-8,16,40),'ffffff',6000,1); light((12,10,50),'ffffff',2500,1); sc.view_settings.exposure=.5
shot(sc,co,(-15,9,37),(0,6,54),'/tmp/hoist.jpg',52)
