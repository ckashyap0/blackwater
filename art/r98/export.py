import sys; from build import *; from place import P,C
info,objs=build(); bpy.ops.object.select_all(action='DESELECT')
for o in objs.values(): o.select_set(True)
bpy.ops.export_scene.gltf(filepath='/mnt/user-data/outputs/f3push/BW_LobbyKit.glb',export_format='GLB',use_selection=True,export_yup=True,export_materials='NONE',export_texcoords=False,export_apply=False)
f=lambda v:','.join(('%.3f'%x).rstrip('0').rstrip('.') for x in v)
lua="K={"+','.join(f"['{k}']={{{f(v['c'])},{f(v['s'])}}}" for k,v in info.items())+"}\nP={"+','.join("{'%s',%s}"%(n,f((x,y,z,r))) for n,x,y,z,r in P)+"}\nC={"+','.join(f"{k}={{'{h}','{m}'}}" for k,(h,m) in C.items())+"}"
open('/tmp/r98.lua','w').write(lua); print(len(lua),sum(v['t'] for v in info.values()))
