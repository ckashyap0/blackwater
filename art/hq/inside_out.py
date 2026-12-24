import bpy,sys
bpy.ops.wm.read_factory_settings(use_empty=True); bpy.ops.import_scene.fbx(filepath=sys.argv[-1],use_image_search=False)
import bmesh
for o in bpy.context.scene.objects:
    if o.type!='MESH' or o.name not in('PedestalBody','PedestalWheel'): continue
    b=bmesh.new(); b.from_mesh(o.data); bmesh.ops.remove_doubles(b,verts=b.verts,dist=1e-5); seen=set()
    for f in b.faces:
        if f in seen: continue
        st=[f]; isl=[]; seen.add(f)
        while st:
            g=st.pop(); isl.append(g)
            for e in g.edges:
                for h in e.link_faces:
                    if h not in seen: seen.add(h); st.append(h)
        vol=0; op=sum(1 for g in isl for e in g.edges if len(e.link_faces)!=2)
        c=sum((g.calc_center_median() for g in isl),isl[0].calc_center_median()*0)/len(isl)
        for g in isl: vol+=(g.calc_center_median()-c).dot(g.normal)*g.calc_area()
        if len(isl)>30: print('ISL',o.name,len(isl),'open',op,'vol %.5f'%vol,[round(x,2) for x in c])
