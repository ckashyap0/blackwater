import bpy,numpy as np,collections,math
from mathutils import Vector,Matrix,Quaternion
S=6.58861780166626/1.8418580293655396
def load(path):
    bpy.ops.wm.read_factory_settings(use_empty=True); bpy.ops.import_scene.fbx(filepath=path); return bpy.data.objects['Outfit'],bpy.data.objects['Skin']
def verts(o): return np.array([o.matrix_world@v.co for v in o.data.vertices])
def fit(out):
    c=verts(out); m=(c.min(0)+c.max(0))/2; o=np.array([-.02863,3.294,-.1348]); return o-np.array([-m[0],m[2],m[1]])*S
def toR(c,off): return np.stack([-c[:,0],c[:,2],c[:,1]],1)*S+off
def toB(r): return np.stack([-r[:,0],r[:,2],r[:,1]],1)/S
def W(o,names):
    A=np.zeros((len(o.data.vertices),len(names))); g=[x.name for x in o.vertex_groups]
    for v in o.data.vertices:
        for q in v.groups:
            if g[q.group] in names: A[v.index,names.index(g[q.group])]+=q.weight
    s=A.sum(1,keepdims=True); s[s==0]=1; return A/s
import re
BN='Head HumanoidRootPart LeftFoot LeftHand LeftLowerArm LeftLowerLeg LeftUpperArm LeftUpperLeg LowerTorso RightFoot RightHand RightLowerArm RightLowerLeg RightUpperArm RightUpperLeg UpperTorso'.split(); PO={}
def add(n,it):
    M=[(np.eye(3),np.zeros(3)) for _ in BN]
    for b,v in it:
        a=[float(x) for x in v.split(',')]
        if b in BN: M[BN.index(b)]=(np.array(Quaternion((a[3],a[0],a[1],a[2])).normalized().to_matrix()),np.array(a[4:7]))
    PO[n]=M
for l in open('/tmp/mf/raw.txt'):
    t=l.split(); add(t[0],[x.split('=') for x in t[1:]])
src=open('/home/claude/blackwater/places/game/src/ReplicatedStorage/Game/Shared/Config/MartyF3Poses.luau').read()
for m in re.finditer(r"^\s*(\w+)=\{(HumanoidRootPart|LowerTorso|Head|UpperTorso)=.*$",src,re.M):
    add(m.group(1),re.findall(r"(\w+)=\{([-\d.,e ]+)\}",m.group(0)))
def toR(c,off): return c
def toB(c): return c
def skin(R,w,pose):
    o=np.zeros_like(R)
    for k,(M,t) in enumerate(PO[pose]): o+=w[:,k:k+1]*(R@M.T+t)
    return o
