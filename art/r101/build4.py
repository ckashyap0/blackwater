import sys; sys.path.insert(0,'.')
import kit4, build as B
B.R=kit4.R; from build import bpy
i,o=B.build(); t={}
for k,v in i.items(): t[k.split('__')[0]]=t.get(k.split('__')[0],0)+v['t']
print('TRIS',t,len(i))
bpy.ops.object.select_all(action='DESELECT')
for x in o.values(): x.select_set(True)
bpy.ops.export_scene.gltf(filepath='/mnt/user-data/outputs/f3push/BW_ClearwellKit4.glb',export_format='GLB',use_selection=True,export_yup=True,export_materials='NONE',export_texcoords=False)
f=lambda v:','.join(('%.3f'%x).rstrip('0').rstrip('.') for x in v)
open('/tmp/r105_K.lua','w').write(','.join(f"['{k}']={{{f(v['c'])},{f(v['s'])}}}" for k,v in i.items()))
