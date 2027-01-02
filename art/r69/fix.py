import sys; sys.path.insert(0,'/tmp/mf'); from lib import *
from scipy.spatial import cKDTree
import scipy.sparse as sp
def weld(co):
    key={}; pid=np.zeros(len(co),int)
    for i,c in enumerate(co): pid[i]=key.setdefault(tuple(np.round(c,4)),len(key))
    return pid,len(key)
def comps(me,pid,n):
    par=list(range(n))
    def f(x):
        while par[x]!=x: par[x]=par[par[x]]; x=par[x]
        return x
    for p in me.polygons:
        v=[pid[x] for x in p.vertices]
        for x in v[1:]: par[f(x)]=f(v[0])
    return np.array([f(pid[i]) for i in range(len(pid))])
def smoothstep(x): x=np.clip(x,0,1); return x*x*(3-2*x)
def newweights(out,N1=60,N2=30):
    co=verts(out); me=out.data; pid,n=weld(co); cp=comps(me,pid,n); A=W(out,BN)
    P=np.zeros((n,3)); P[pid]=co; Q=np.zeros((n,len(BN))); Q[pid]=A; C=np.zeros(n,int); C[pid]=cp
    main=np.bincount(cp).argmax(); isM=C==main
    I=[];J=[]
    for e in me.edges:
        a,b=pid[e.vertices[0]],pid[e.vertices[1]]
        if a!=b: I+=[a,b]; J+=[b,a]
    d=np.linalg.norm(P[I]-P[J],axis=1); K=1/np.maximum(d,.006)
    M=sp.csr_matrix((K,(I,J)),shape=(n,n)); M=sp.diags(1/np.maximum(np.asarray(M.sum(1)).ravel(),1e-9))@M
    z=P[:,2]; x=np.abs(P[:,0])
    hip=smoothstep((z-.72)/.12)*(1-smoothstep((z-1.22)/.12))*(x<.30)
    arm=smoothstep((z-1.34)/.08)*smoothstep((x-.10)/.05)
    # hands hang beside the hips: never touch them
    hand=Q[:,[BN.index(b) for b in BN if 'Hand' in b or 'LowerArm' in b]].sum(1)>.05
    hip[hand]=0; arm[hand]=0
    for it in range(N1): Q=np.where(hip[:,None]>0,Q*(1-.8*hip[:,None])+.8*hip[:,None]*(M@Q),Q)
    for it in range(N2): Q=np.where(arm[:,None]>0,Q*(1-.8*arm[:,None])+.8*arm[:,None]*(M@Q),Q)
    # every loose piece (sleeve lining, collar, badge cord) follows the cloth it lies on
    kd=cKDTree(P[isM]); QM=Q[isM]
    ids=np.where(~isM&(z>1.0)&~hand)[0]
    d,j=kd.query(P[ids],k=6); k=1/(d+.004); k/=k.sum(1,keepdims=True); Q[ids]=(QM[j]*k[:,:,None]).sum(1)
    # four bones at most
    s=np.sort(Q,1)[:,-4][:,None]; Q=np.where(Q>=s,Q,0); Q/=Q.sum(1,keepdims=True)
    return Q[pid],pid,cp,main
def stretch(co,w,me,sel):
    r=[]
    e=np.array([e.vertices[:] for e in me.edges]); e=e[sel[e[:,0]]&sel[e[:,1]]]; L=np.linalg.norm(co[e[:,0]]-co[e[:,1]],axis=1); ok=L>.004
    for p in PO:
        v=skin(co,w,p); l=np.linalg.norm(v[e[:,0]]-v[e[:,1]],axis=1); q=(l/np.maximum(L,1e-6))[ok]; r.append((p,np.percentile(q,99),q.max(),(q>2).sum()))
    return r
if __name__=='__main__':
    out,sk=load('/mnt/user-data/uploads/BlackWater/Assets/Models/BW_Marty_Body_Dec25b.fbx'); co=verts(out); A=W(out,BN); z=co[:,2]
    sel=(z>.75)&(z<1.25)&(np.abs(co[:,0])<.3); sel2=(z>1.34)
    for n1,n2 in((0,0),(30,15),(60,30),(120,60)):
        Q=newweights(out,n1,n2)[0] if n1 else A
        for s,nm in((sel,'hip'),(sel2,'arm')):
            r=stretch(co,Q,out.data,s); print(n1,nm,'mean99 %.2f'%np.mean([x[1] for x in r]),'max %.1f'%max(x[2] for x in r),'over2',sum(x[3] for x in r),max(r,key=lambda x:x[3])[0])
