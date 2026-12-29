import build as b; from kit import *
b.R=R; info,objs=b.build(['Portal','Clock']); bpy.ops.object.select_all(action='DESELECT')
for n,o in objs.items():
    if n in('Portal__Ivory','Clock__Ivory','Clock__Dark'): o.select_set(True); print(n,info[n])
bpy.ops.export_scene.gltf(filepath='/mnt/user-data/outputs/f3push/BW_LobbyKit3.glb',export_format='GLB',use_selection=True,export_yup=True,export_materials='NONE',export_texcoords=False)
