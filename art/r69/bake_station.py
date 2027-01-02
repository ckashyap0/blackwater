import bpy,math
bpy.ops.wm.open_mainfile(filepath='/tmp/mf/station.blend'); sc=bpy.context.scene; o=bpy.data.objects['BW5_R69_Station']
for q in list(sc.objects):
    if q!=o: bpy.data.objects.remove(q)
bpy.context.view_layer.objects.active=o
fb=[i for i,m in enumerate(o.material_slots) if m.material is None]; print('empty slots',fb,sum(p.material_index in fb for p in o.data.polygons))
good=[i for i,m in enumerate(o.material_slots) if m.material and m.material.name=='R68_Sink'][0]
for p in o.data.polygons:
    if p.material_index in fb: p.material_index=good
bpy.ops.object.select_all(action='DESELECT'); o.select_set(True); bpy.ops.object.material_slot_remove_unused()
src=open('/home/claude/blackwater/art/r68/bake.py').read()
a=src.index("    bpy.ops.object.select_all(action='DESELECT'); o.select_set(True)"); z=src.index("bpy.ops.wm.save_as_mainfile")
body=src[a:z]
sc.render.engine='CYCLES'; sc.cycles.samples=12; sc.render.bake.margin=6; sc.render.bake.use_clear=True; d='/tmp/mf/out/'; import os; os.makedirs(d+'Textures',exist_ok=True); os.makedirs(d+'Models',exist_ok=True); out={}
code="for n,res in (('Station',2048),):\n"+body.replace('R68','R69')
code=code.replace("im['Normal']); bpy","im['Normal']); bpy")
exec(code); print(out)
