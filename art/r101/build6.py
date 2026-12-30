import sys; sys.path.insert(0,'.')
import kit6,bpy,bmesh
from geo import Item
bpy.ops.wm.read_factory_settings(use_empty=True)
only=sys.argv[1].split(',') if len(sys.argv)>1 else None; K={}; tot={}; allo=[]
for n,f in kit6.R.items():
    if only and n not in only: continue
    it=Item(n); f(it)
    for k,bm in it.b.items():      # long edges are cut so the dirt has points to sit on
        for _ in range(3):
            E=[e for e in bm.edges if e.calc_length()>2.6]
            if not E or n in('GalleryBracket','RoofEdge'): break
            bmesh.ops.subdivide_edges(bm,edges=E,cuts=1,use_grid_fill=True)
    single=n.startswith('BVault') or n in('BBlind','BArcadeOpen')
    for o in it.finish(20 if n=='BPier' else 38):
        me=o.data; k=me.name.split('__')[1]
        if single:         # open shells: look the right way
            fl=[]
            for p in me.polygons:
                c=p.center; q=(c.x,c.z,-c.y); nn=(p.normal.x,p.normal.z,-p.normal.y)
                if n.startswith('BVault') and k!='Stone' and nn[1]*-1+(-q[0]*nn[0])*.12<0 and q[1]>27.3: fl.append(p.index)
                if n=='BBlind' and k in('Back',) and nn[2]<0: fl.append(p.index)
            if fl:
                b=bmesh.new(); b.from_mesh(me); b.faces.ensure_lookup_table(); bmesh.ops.reverse_faces(b,faces=[b.faces[x] for x in fl]); b.to_mesh(me); b.free()
            print(n,k,'flipped',len(fl),'of',len(me.polygons))
        ca=me.color_attributes.new('Col','BYTE_COLOR','CORNER'); nr=[tuple(v.normal) for v in me.vertices]
        for l in me.loops:
            v=me.vertices[l.vertex_index].co; m=nr[l.vertex_index]; ca.data[l.index].color_srgb=(*kit6.dirt(n,k,(v.x,v.z,-v.y),(m[0],m[2],-m[1])),1)
        c=[(v.co.x,v.co.z,-v.co.y) for v in me.vertices]; lo=[min(q[j] for q in c) for j in range(3)]; hi=[max(q[j] for q in c) for j in range(3)]
        K[me.name]=[*[(lo[j]+hi[j])/2 for j in range(3)],*[hi[j]-lo[j] for j in range(3)]]; tot[n]=tot.get(n,0)+len(me.polygons); allo.append(o)
print(tot,sum(tot.values()))
for o in allo: o.select_set(True)
bpy.ops.export_scene.gltf(filepath='/mnt/user-data/outputs/f3push/BW_ClearwellKit6.glb',export_format='GLB',use_selection=True,export_yup=True,export_materials='NONE',export_texcoords=False,export_vertex_color='ACTIVE',export_active_vertex_color_when_no_material=True)
f=lambda v:','.join(('%.3f'%x).rstrip('0').rstrip('.') for x in v)
open('/tmp/r106_K.lua','w').write(','.join(f"['{k}']={{{f(v)}}}" for k,v in K.items()))
bpy.ops.wm.save_as_mainfile(filepath='/tmp/kit6.blend')
