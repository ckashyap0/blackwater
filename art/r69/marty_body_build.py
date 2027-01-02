import sys; sys.path.insert(0,'/tmp/mf'); from fix import *
def apply(o,Q,ids=None):
    g={x.name:x for x in o.vertex_groups}
    for b in BN:
        if b not in g: g[b]=o.vertex_groups.new(name=b)
    ids=range(len(Q)) if ids is None else ids
    for i in ids:
        for q in list(o.data.vertices[i].groups): o.vertex_groups[q.group].remove([int(i)])
        for k in np.where(Q[i]>.003)[0]: g[BN[k]].add([int(i)],float(Q[i][k]),'REPLACE')
def fixall(out,sk,N=(60,40)):
    Q,pid,cp,main=newweights(out,*N); co=verts(out); apply(out,Q)
    cs=verts(sk); ws=W(sk,BN); m=np.where((cp==main)&(co[:,2]>1.3))[0]; kd=cKDTree(co[m]); hands=[BN.index(b) for b in BN if 'Hand' in b]
    ch=[]
    for S_,sg in(('Left',1),('Right',-1)):
        a=np.array(ARM.matrix_world@ARM.data.bones[S_+'UpperArm'].head_local); b=np.array(ARM.matrix_world@ARM.data.bones[S_+'LowerArm'].head_local); L=np.linalg.norm(b-a); ax=(b-a)/L; ts=(co-a)@ax
        sl=(Q[:,BN.index(S_+'UpperArm')]>.3)&(co[:,2]>1.3); hem=np.percentile(ts[sl],99); print(S_,'hem',round(hem,3),'len',round(L,3))
        t=(cs-a)@ax
        for i in np.where((t<hem+.004)&(np.sign(a[0])*cs[:,0]>.05)&(ws[:,BN.index(S_+'UpperArm')]+ws[:,BN.index(S_+'LowerArm')]>.05))[0]:
            d,j=kd.query(cs[i],k=5); k=1/(d+.004); k/=k.sum(); tot=(Q[m[j]]*k[:,None]).sum(0); u=min(1,max(0,(hem+.004-t[i])/.05)); ws[i]=tot*u+ws[i]*(1-u); s=np.sort(ws[i])[-4]; ws[i][ws[i]<s]=0; ws[i]/=ws[i].sum(); ch.append(i)
    apply(sk,ws,sorted(set(ch))); return pid,cp,main
if __name__=='__main__':
    src,dst=sys.argv[1:3]; out,sk=load(src); import fix; ARM=bpy.data.objects['MartyScreamRig']; pid,cp,mn=fixall(out,sk,(42,40))
    import bmesh
    co=verts(out); LIN=set()
    lab=cp
    for g in set(lab):
        i=np.where(lab==g)[0]; c=co[i]
        if g!=mn and c[:,2].min()>1.4 and np.abs(c[:,0]).min()>.19: LIN|=set(i.tolist())
    print('lining verts',len(LIN))
    UV=out.data.uv_layers[0].data
    for p in out.data.polygons:
        if p.vertices[0] in LIN:
            for l in p.loop_indices: UV[l].uv=(.18+.02*(co[out.data.loops[l].vertex_index][0]),.70+.02*co[out.data.loops[l].vertex_index][2]-.03)
    bm=bmesh.new(); bm.from_mesh(out.data); bm.verts.ensure_lookup_table()
    def want(f):
        i=[v.index for v in f.verts]; c=co[i].mean(0); 
        return lab[i[0]]==mn and ((abs(c[0])>.13 and c[2]>1.40) or (.74<c[2]<1.14 and abs(c[0])<.27))
    F=[f for f in bm.faces if want(f)]; r=bmesh.ops.duplicate(bm,geom=F); nf=[x for x in r['geom'] if isinstance(x,bmesh.types.BMFace)]; nv=[x for x in r['geom'] if isinstance(x,bmesh.types.BMVert)]; bm.normal_update(); mv=[(v,v.normal.copy()) for v in nv]; [setattr(v,'co',v.co-n*.0012) for v,n in mv]; bmesh.ops.reverse_faces(bm,faces=nf); bm.to_mesh(out.data); bm.free(); print('inner faces',len(nf),'total',len(out.data.polygons))
    bpy.ops.object.select_all(action='DESELECT'); ARM.select_set(True); sk.select_set(True); out.select_set(True); bpy.context.view_layer.objects.active=ARM
    bpy.ops.export_scene.fbx(filepath=dst,use_selection=True,apply_unit_scale=True,apply_scale_options='FBX_SCALE_UNITS',axis_forward='-Z',axis_up='Y',object_types={'ARMATURE','MESH'},use_mesh_modifiers=False,mesh_smooth_type='OFF',bake_space_transform=True,add_leaf_bones=False,use_armature_deform_only=True,bake_anim=False)
