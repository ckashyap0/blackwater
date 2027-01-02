# Lobby kit (R98): small geometry kit. Everything is written in ROBLOX axes (x right, y up, z out of the wall / toward
# the viewer), one mesh per item per material bucket, converted to Blender axes only at the end.
import bpy, bmesh, math
from math import sin,cos,pi,radians
from mathutils import Matrix,Vector
class Item:
    def __init__(s,name): s.name=name; s.b={}
    def bm(s,k):
        if k not in s.b: s.b[k]=bmesh.new()
        return s.b[k]
    def _add(s,k,V,F,M=None):
        bm=s.bm(k); vs=[bm.verts.new(M@Vector(v) if M else v) for v in V]
        for f in F:
            try: bm.faces.new([vs[i] for i in f])
            except ValueError: pass
    def box(s,k,x0,x1,y0,y1,z0,z1,bev=.03,seg=1,M=None):
        t=bmesh.new(); bmesh.ops.create_cube(t,size=1)
        for v in t.verts: v.co=Vector((x0+(v.co.x+.5)*(x1-x0),y0+(v.co.y+.5)*(y1-y0),z0+(v.co.z+.5)*(z1-z0)))
        if bev>0:
            bev=min(bev,(x1-x0)*.45,(y1-y0)*.45,(z1-z0)*.45); bmesh.ops.bevel(t,geom=t.edges[:],offset=bev,segments=seg,affect='EDGES',profile=.5)
        s.merge(k,t,M)
    def merge(s,k,t,M=None):
        t.verts.index_update(); s._add(k,[v.co.copy() for v in t.verts],[[v.index for v in f.verts] for f in t.faces],M); t.free()
    def lathe(s,k,prof,seg=24,c=(0,0,0),a0=0,a1=2*pi,flute=0,fd=0,M=None):
        """prof [(r,y)] turned about y; flute = number of flutes, fd = their depth (fraction of r)"""
        full=abs(a1-a0-2*pi)<1e-6; n=seg if full else seg+1; V=[];F=[]
        for r,y in prof:
            for i in range(n):
                a=a0+(a1-a0)*i/seg; q=r*(1-fd*(.5-.5*cos(a*flute))) if flute else r
                V.append((c[0]+q*sin(a),c[1]+y,c[2]+q*cos(a)))
        for j in range(len(prof)-1):
            for i in range(seg):
                p=(i+1)%n; F.append((j*n+i,j*n+p,(j+1)*n+p,(j+1)*n+i))
        s._add(k,V,F,M)
    def tube(s,k,P,r,seg=8,M=None,cap=True):
        P=[Vector(p) for p in P]; R=r if isinstance(r,(list,tuple)) else [r]*len(P); V=[];F=[]; up=None
        for i,p in enumerate(P):
            t=(P[min(i+1,len(P)-1)]-P[max(i-1,0)]).normalized()
            if up is None: up=t.orthogonal().normalized()
            up=(up-t*up.dot(t)).normalized(); w=t.cross(up)
            for j in range(seg): a=2*pi*j/seg; V.append(p+(up*cos(a)+w*sin(a))*R[i])
        for i in range(len(P)-1):
            for j in range(seg): F.append((i*seg+j,i*seg+(j+1)%seg,(i+1)*seg+(j+1)%seg,(i+1)*seg+j))
        if cap: F.append(tuple(range(seg))[::-1]); F.append(tuple((len(P)-1)*seg+j for j in range(seg)))
        s._add(k,V,F,M)
    def sweep(s,k,prof,path,closed=False,M=None,caps=True):
        """prof [(out,z)] swept along a flat path [(x,y)] with mitred corners; out = to the LEFT of the path"""
        n=len(path); V=[];F=[]; m=len(prof)
        for i in range(n):
            p=Vector(path[i]); a=Vector(path[(i-1)%n]) if (closed or i>0) else None; b=Vector(path[(i+1)%n]) if (closed or i<n-1) else None
            d1=(p-a).normalized() if a is not None else None; d2=(b-p).normalized() if b is not None else None
            d1=d1 or d2; d2=d2 or d1; n1=Vector((-d1.y,d1.x)); n2=Vector((-d2.y,d2.x)); w=(n1+n2); w=w/(1+n1.dot(n2))
            for o,z in prof: V.append((p.x+w.x*o,p.y+w.y*o,z))
        for i in range(n if closed else n-1):
            q=(i+1)%n
            for j in range(m-1): F.append((i*m+j,q*m+j,q*m+j+1,i*m+j+1))
        if not closed and caps: F.append(tuple(range(m))); F.append(tuple((n-1)*m+j for j in range(m))[::-1])
        s._add(k,V,F,M)
    def extrude(s,k,prof,x0,x1,M=None):
        """prof [(z,y)] pulled along x"""
        m=len(prof); V=[(x0,y,z) for z,y in prof]+[(x1,y,z) for z,y in prof]
        F=[(j,j+1,m+j+1,m+j) for j in range(m-1)]+[(m-1,0,m,2*m-1)]+[tuple(range(m))[::-1],tuple(range(m,2*m))]
        s._add(k,V,F,M)
    def frame(s,k,x0,y0,x1,y1,prof,M=None): s.sweep(k,prof,[(x0,y0),(x0,y1),(x1,y1),(x1,y0)],closed=True,M=M)
    def grid(s,k,f,nu,nv,M=None):
        V=[f(i/nu,j/nv) for j in range(nv+1) for i in range(nu+1)]; w=nu+1
        s._add(k,V,[(j*w+i,j*w+i+1,(j+1)*w+i+1,(j+1)*w+i) for j in range(nv) for i in range(nu)],M)
    def finish(s,angle=34):
        out=[]
        for k,bm in s.b.items():
            bmesh.ops.remove_doubles(bm,verts=bm.verts,dist=.0008); bmesh.ops.dissolve_degenerate(bm,dist=.0005,edges=bm.edges)
            for v in bm.verts: v.co=Vector((v.co.x,-v.co.z,v.co.y))
            bmesh.ops.recalc_face_normals(bm,faces=bm.faces); bmesh.ops.triangulate(bm,faces=bm.faces)
            me=bpy.data.meshes.new(f'{s.name}__{k}'); bm.to_mesh(me); bm.free(); o=bpy.data.objects.new(me.name,me); bpy.context.collection.objects.link(o)
            me.shade_smooth(); me.set_sharp_from_angle(angle=radians(angle)); out.append(o)
        return out
def T(x=0,y=0,z=0): return Matrix.Translation((x,y,z))
def RY(d): return Matrix.Rotation(radians(d),4,'Y')
def RZ(d): return Matrix.Rotation(radians(d),4,'Z')
def RX(d): return Matrix.Rotation(radians(d),4,'X')
