import sys,json; sys.path.insert(0,'.')
from kit import *
def build(names=None):
    bpy.ops.wm.read_factory_settings(use_empty=True); info={}; objs={}
    for n in names or R:
        for o in R[n]().finish():
            c=[v.co for v in o.data.vertices]; mn=[min(q[i] for q in c) for i in range(3)]; mx=[max(q[i] for q in c) for i in range(3)]
            info[o.name]={'c':[round((mn[0]+mx[0])/2,4),round((mn[2]+mx[2])/2,4),round(-(mn[1]+mx[1])/2,4)],'s':[round(mx[0]-mn[0],4),round(mx[2]-mn[2],4),round(mx[1]-mn[1],4)],'t':len(o.data.polygons)}; objs[o.name]=o
    return info,objs
if __name__=='__main__':
    i,o=build(sys.argv[1:] or None); t={}
    for k,v in i.items(): t[k.split('__')[0]]=t.get(k.split('__')[0],0)+v['t']
    print(t,sum(t.values()),len(i))
    bpy.ops.object.select_all(action='DESELECT')
    for x in o.values(): x.select_set(True)
    bpy.ops.export_scene.gltf(filepath='/mnt/user-data/outputs/f3push/BW_ClearwellKit2.glb',export_format='GLB',use_selection=True,export_yup=True,export_materials='NONE',export_texcoords=False,export_apply=False)
    f=lambda v:','.join(('%.3f'%x).rstrip('0').rstrip('.') for x in v)
    open('/tmp/r101_K.lua','w').write("{"+','.join(f"['{k}']={{{f(v['c'])},{f(v['s'])}}}" for k,v in i.items())+"}")
