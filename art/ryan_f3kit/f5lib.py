# BLACKWATER FLOOR 5 KIT (Dec 21). Original models, built by code in Blender 5.2. 1 unit = 1 stud.
# Props are written in the Roblox pivot frame (x right, y up, FRONT = -Z) and mapped to Blender with M.
# finish(): one mesh, one 1K/512 atlas -> ColorMap / NormalMap / ORM baked from the shared finishes below, then a GLB.
import bpy, bmesh, math, os, random, json
from mathutils import Matrix, Vector
M = Matrix(((-1,0,0,0),(0,0,1,0),(0,1,0,0),(0,0,0,1)))
V = Vector
HERE = os.path.dirname(os.path.abspath(__file__))
def srgb(h): return tuple(((int(h[i:i+2],16)/255)/12.92 if int(h[i:i+2],16)/255<=.04045 else ((int(h[i:i+2],16)/255+.055)/1.055)**2.4) for i in (0,2,4))
# base, second tone, metal, rough, chip amount, chip colour, chip metal, rust, grain axis
F = {
 'green':('74897a','66796b',0,.62,.5,'4b4e4c',.7,.30,None), 'grey':('6d777b','5e676b',0,.6,.5,'44474a',.7,.32,None),
 'dgreen':('46594e','3b4c43',0,.62,.5,'4b4e4c',.7,.3,None),
 'cream':('c4bca3','b0a88f',0,.58,.4,'5a5348',.4,.28,None), 'dsteel':('3d4347','32373a',.55,.55,.55,'74797b',.9,.35,None),
 'galv':('8f9697','7d8486',.75,.48,.2,'5f6466',.8,.22,None), 'bolt':('6f7476','565b5d',.85,.42,.5,'9a9ea0',1,.35,None),
 'yellow':('c39a4a','ad8740',0,.58,.6,'4a4a46',.6,.3,None), 'red':('86403a','743530',0,.55,.5,'55504a',.6,.25,None),
 'orange':('b25c34','99502f',0,.72,.15,'7a4530',0,.0,None), 'black':('26282a','1d1f20',0,.5,.25,'4a4c4d',.2,.0,None),
 'rubber':('242526','2e2f30',0,.85,.1,'3a3a3a',0,.0,None), 'brass':('a07c3e','846531',.85,.4,.4,'c6a05a',1,.0,None),
 'white':('bdbcb2','a9a89e',0,.35,.3,'4d4a45',.2,.16,None), 'paper':('c3bba4','b0a68c',0,.9,.0,'8f8468',0,.0,None),
 'card':('94754f','80623f',0,.9,.25,'b3946a',0,.0,None), 'canvas':('6e6c55','5b5946',0,.92,.0,'55523f',0,.0,None),
 'rag':('7d8a92','68747c',0,.95,.0,'55606a',0,.0,None), 'rope':('9c8a68','7f6f50',0,.95,.0,'6a5c42',0,.0,None),
 'cable':('2a2b2c','353637',0,.7,.1,'454545',0,.0,None), 'blue':('55697a','475a69',0,.6,.5,'4a4d50',.6,.28,None),
 'rust':('6b4430','4f3529',.2,.85,.3,'86583a',.1,.6,None), 'dark':('0f1112','151718',0,.9,.0,'151718',0,.0,None),
 'glass':('1c2a28','22322f',0,.18,.0,'22322f',0,.0,None), 'lens':('e8dfc2','dcd2b2',0,.3,.0,'dcd2b2',0,.0,None),
 'cork':('8f6d47','795a39',0,.92,.0,'6b4e32',0,.0,None), 'tile':('a9aca2','9a9d93',0,.3,.25,'6a6a62',0,.12,None),
 'cotton':('a39e8e','89836f',0,.95,.0,'736d5a',0,.0,None),
}
for ax in 'xyz':
    F['wood'+ax]=('7b6246','5f4a34',0,.8,.35,'9a805f',0,.0,ax); F['dwood'+ax]=('54422f','413323',0,.78,.35,'7d6547',0,.0,ax)
for ax in 'xyz':   # old sawn planks, three boards' worth of tone (Dec 22)
    F['owA'+ax]=('6a5540','4a3a2a',0,.88,.42,'8d7759',0,.0,ax); F['owB'+ax]=('5b4b3b','40342a',0,.9,.42,'83705a',0,.0,ax); F['owC'+ax]=('776450','574635',0,.88,.42,'97826a',0,.0,ax)
F['tarp']=('5c584b','545044',0,.94,.12,'6f6a5a',0,.0,None)
NOTEXT=set()   # Floor 4 props (props_n/o/q): printed words are left off, only instrument faces stay (Ryan, Dec 22)
KEEP={'clock740','ma','mv','ma0','g1','g2','gdial','dial','iso','strip4','annun','perf','voltbolt','stripe'}
class Prop:
    def __init__(s,name,tex=1024,floor=True,yaw=0,offset=(0,0,0),seed=1):
        s.name=name; s.duv=[]; s.tex=tex; s.floor=floor; s.bm=bmesh.new(); s.mats=[]; s.dec=[]; s.rng=random.Random(seed*7919+len(name)); s.seed=seed
        s.lay=s.bm.faces.layers.int.new('dec'); s.T=Matrix.Translation(offset)@Matrix.Rotation(math.radians(yaw),4,'Y'); s.stack=[Matrix()]
    # ---- frame helpers: with p.at(x,y,z,ry=..): local sub-frames
    def push(s,x=0,y=0,z=0,rx=0,ry=0,rz=0,sc=1):
        s.stack.append(s.stack[-1]@Matrix.Translation((x,y,z))@Matrix.Rotation(math.radians(ry),4,'Y')@Matrix.Rotation(math.radians(rx),4,'X')@Matrix.Rotation(math.radians(rz),4,'Z')@Matrix.Scale(sc,4)); return s
    def pop(s): s.stack.pop()
    def __enter__(s): return s
    def __exit__(s,*a): s.pop()
    def mi(s,m):
        if m not in s.mats: s.mats.append(m)
        return s.mats.index(m)
    def _add(s,verts,faces,mat,dec=0,uv=None):
        X=M@s.T@s.stack[-1]; vs=[s.bm.verts.new(X@V(v)) for v in verts]; i=s.mi(mat); out=[]
        for f in faces:
            try: q=s.bm.faces.new([vs[k] for k in f])
            except ValueError: continue
            q.material_index=i; q[s.lay]=dec; out.append(q)
        return out
    def box(s,x,y,z,sx,sy,sz,mat,b=None,rx=0,ry=0,rz=0,skip=''):
        if mat in('wood','dwood','owA','owB','owC'): mat+='xyz'[[sx,sy,sz].index(max(sx,sy,sz))]
        if b is None: b=min(.045,min(sx,sy,sz)*.22)
        s.push(x,y,z,rx,ry,rz); h=(sx/2,sy/2,sz/2)
        if b<=.004 or skip:
            v=[(i*h[0],j*h[1],k*h[2]) for i in(-1,1) for j in(-1,1) for k in(-1,1)]
            fs={'l':(0,1,3,2),'r':(4,6,7,5),'d':(0,4,5,1),'u':(2,3,7,6),'f':(0,2,6,4),'k':(1,5,7,3)}
            s._add(v,[f for k,f in fs.items() if k not in skip],mat)
        else:   # chamfered box: 24 verts, 6 faces + 12 edge quads + 8 corner tris = 44 tris
            v=[];idx={}
            for a in range(3):
                for sg in(-1,1):
                    o=[q for q in range(3) if q!=a]
                    for i in(-1,1):
                        for j in(-1,1):
                            p=[0]*3; p[a]=sg*h[a]; p[o[0]]=i*(h[o[0]]-b); p[o[1]]=j*(h[o[1]]-b)
                            sgn=[0]*3; sgn[a]=sg; sgn[o[0]]=i; sgn[o[1]]=j; idx[(a,tuple(sgn))]=len(v); v.append(p)
            fc=[]
            for a in range(3):
                o=[q for q in range(3) if q!=a]
                for sg in(-1,1):
                    r=[]
                    for i,j in((-1,-1),(1,-1),(1,1),(-1,1)):
                        g=[0]*3; g[a]=sg; g[o[0]]=i; g[o[1]]=j; r.append(idx[(a,tuple(g))])
                    fc.append(r)
            for a in range(3):   # edges running along a
                o=[q for q in range(3) if q!=a]
                for i in(-1,1):
                    for j in(-1,1):
                        def g(face,e): t=[0]*3; t[a]=e; t[o[0]]=i; t[o[1]]=j; return idx[(face,tuple(t))]
                        fc.append([g(o[0],-1),g(o[0],1),g(o[1],1),g(o[1],-1)])
            for i in(-1,1):
                for j in(-1,1):
                    for k in(-1,1): fc.append([idx[(a,(i,j,k))] for a in range(3)])
            s._add(v,fc,mat)
        s.pop()
    def lathe(s,prof,mat,x=0,y=0,z=0,axis='y',n=16,caps=True,arc=1):   # prof [(r,h),...]
        s.push(x,y,z,**({'x':{'rz':-90},'y':{},'z':{'rx':90}}[axis])); v=[];f=[]; m=n if arc==1 else n+1
        for r,h in prof:
            for i in range(m): t=2*math.pi*arc*i/n; v.append((r*math.cos(t),h,r*math.sin(t)))
        for k in range(len(prof)-1):
            for i in range(n): j=(i+1)%m if arc==1 else i+1; f.append([k*m+i,k*m+j,(k+1)*m+j,(k+1)*m+i])
        if caps:
            if prof[0][0]>.002: f.append(list(range(m)))
            if prof[-1][0]>.002: f.append([(len(prof)-1)*m+i for i in range(m)])
        s._add(v,f,mat); s.pop()
    def cyl(s,x,y,z,r,L,mat,axis='y',n=12,b=0,r2=None):
        r2=r if r2 is None else r2; h=L/2
        s.lathe([(r-b,-h),(r,-h+b),(r2,h-b),(r2-b,h)] if b else [(r,-h),(r2,h)],mat,x,y,z,axis,n)
    def tube(s,pts,r,mat,n=8,closed=False,caps=True):
        P=[V(p) for p in pts]; k=len(P); v=[];f=[]; up=None
        for i,p in enumerate(P):
            a=P[(i-1)%k] if (closed or i>0) else p; c=P[(i+1)%k] if (closed or i<k-1) else p
            t=(c-a).normalized()
            if up is None: up=t.orthogonal().normalized()
            else: up=(up-t*up.dot(t)).normalized()
            w=t.cross(up)
            d1=(p-a).normalized() if (p-a).length>1e-6 else t; sc=1/max(.5,abs(d1.dot(t)))
            for j in range(n): q=2*math.pi*j/n; v.append(p+(up*math.cos(q)+w*math.sin(q))*r*(sc if False else 1))
        R=k if closed else k-1
        for i in range(R):
            for j in range(n): f.append([i*n+j,i*n+(j+1)%n,((i+1)%k)*n+(j+1)%n,((i+1)%k)*n+j])
        if caps and not closed: f.append(list(range(n))); f.append([(k-1)*n+j for j in range(n)])
        s._add(v,f,mat)
    def arc(s,c,R,a0,a1,plane='xy',k=8):
        o=[]
        for i in range(k+1):
            t=math.radians(a0+(a1-a0)*i/k); a,b=R*math.cos(t),R*math.sin(t)
            o.append({'xy':(c[0]+a,c[1]+b,c[2]),'xz':(c[0]+a,c[1],c[2]+b),'yz':(c[0],c[1]+a,c[2]+b)}[plane])
        return o
    def ring(s,x,y,z,R,r,mat,axis='y',n=20,m=6):
        pl={'y':'xz','x':'yz','z':'xy'}[axis]; s.tube(s.arc((x,y,z),R,0,360-360/n,pl,n-1),r,mat,m,closed=True)
    def bolt(s,x,y,z,d='-z',r=.06,mat='bolt',h=.045):   # washer + hex head
        ax=d[1]; sg=-1 if d[0]=='-' else 1; a={'x':(sg,0,0),'y':(0,sg,0),'z':(0,0,sg)}[ax]
        s.cyl(x+a[0]*h*.18,y+a[1]*h*.18,z+a[2]*h*.18,r*1.45,h*.36,mat,ax,8)
        s.cyl(x+a[0]*h*.8,y+a[1]*h*.8,z+a[2]*h*.8,r,h,mat,ax,6)
    def bolts(s,pts,d='-z',r=.06,mat='bolt'):
        for p in pts: s.bolt(*p,d,r,mat)
    def louvres(s,x,y,z,w,h,n,mat,d=.05):   # pressed louvres on a -Z face
        for i in range(n): s.box(x,y-h/2+h*(i+.5)/n,z-d/2,w,h/n*.62,d,mat,b=min(.02,h/n*.2),rx=-24)
    def hinge(s,x,y,z,h=.32,mat='bolt'):
        s.cyl(x,y,z,.05,h,mat,'y',8)
        for k in(-.18,.18): s.cyl(x,y+k*h,z,.057,.02,'dark','y',8)
    def plate(s,x,y,z,w,h,img,d='-z',rz=0,t=.02,back='bolt',screws=True):  # thin plate with a printed face (img in ./dec) facing -Z or -d
        if s.name in NOTEXT and img not in KEEP: return
        ry={'-z':0,'+z':180,'-x':90,'+x':-90}.get(d,0); s.push(x,y,z,0,ry,rz)
        if back: s.box(0,0,-t/2,w,h,t,back,b=min(.012,t*.4))
        q=t+.004 if back else .006; s.dec.append(img)
        s._add([(w/2*.97,-h/2*.95,-q),(-w/2*.97,-h/2*.95,-q),(-w/2*.97,h/2*.95,-q),(w/2*.97,h/2*.95,-q)],[(0,1,2,3)],'img:'+img,dec=1)
        if screws and back:
            for i in(-1,1): s.cyl(i*(w/2-.045),0,-t-.008,.018,.02,'bolt','z',6)
        s.pop()
    def disc(s,x,y,z,r,img,n=24):   # round printed face looking towards -Z (Dec 22, Floor 4 clock)
        s.dec.append(img); q=lambda i:(r*math.cos(2*math.pi*i/n),r*math.sin(2*math.pi*i/n)); u=lambda a:(.5-a[0]/(2*r),.5+a[1]/(2*r)); s.push(x,y,z)
        for i in range(0,n,2):
            P=[(0,0),q(i+2),q(i+1),q(i)]; s.duv.append([u(a) for a in P]); s._add([(a[0],a[1],0) for a in P],[(0,1,2,3)],'img:'+img,dec=len(s.duv)+1)
        s.pop()
    def tris(s): return sum(len(f.verts)-2 for f in s.bm.faces)
    def bounds(s):
        c=[M.inverted()@v.co for v in s.bm.verts]; return [round(min(p[i] for p in c),2) for i in range(3)],[round(max(p[i] for p in c),2) for i in range(3)]

# ------------------------------------------------------------------ finishes
def _nodes(m): m.use_nodes=True; t=m.node_tree; t.nodes.clear(); return t
def make_mat(key,floor,seed,baseline):
    m=bpy.data.materials.new('bk_'+key); t=_nodes(m); N=t.nodes.new; L=t.links.new; out=N('ShaderNodeOutputMaterial'); em=N('ShaderNodeEmission')
    S={}
    def math_(op,a,b=None,c=None,cl=False):
        n=N('ShaderNodeMath'); n.operation=op; n.use_clamp=cl
        for i,q in enumerate((a,b,c)):
            if q is None: continue
            if isinstance(q,(int,float)): n.inputs[i].default_value=q
            else: L(q,n.inputs[i])
        return n.outputs[0]
    def ss(v,a,b): 
        n=N('ShaderNodeMapRange'); n.interpolation_type='SMOOTHSTEP'; L(v,n.inputs[0]); n.inputs[1].default_value=a; n.inputs[2].default_value=b; return n.outputs[0]
    def mix(f,a,b):
        n=N('ShaderNodeMix'); n.data_type='RGBA'
        if isinstance(f,(int,float)): n.inputs[0].default_value=f
        else: L(f,n.inputs[0])
        for i,q in ((6,a),(7,b)):
            if isinstance(q,tuple): n.inputs[i].default_value=(*q[:3],1)
            else: L(q,n.inputs[i])
        return n.outputs[2]
    tc=N('ShaderNodeTexCoord'); mp=N('ShaderNodeMapping'); L(tc.outputs['Object'],mp.inputs[0]); mp.inputs[1].default_value=(seed*3.7,seed*1.9,seed*5.3); P=mp.outputs[0]
    def noise(sc,det=4,ro=.55,vec=None,dist=0):
        n=N('ShaderNodeTexNoise'); L(vec or P,n.inputs['Vector']); n.inputs['Scale'].default_value=sc; n.inputs['Detail'].default_value=det; n.inputs['Roughness'].default_value=ro; n.inputs['Distortion'].default_value=dist; return n.outputs[0]
    ao=N('ShaderNodeAmbientOcclusion'); ao.samples=4; ao.inputs['Distance'].default_value=.55; AO=ao.outputs['AO']
    bv=N('ShaderNodeBevel'); bv.samples=3; bv.inputs['Radius'].default_value=.035
    geo=N('ShaderNodeNewGeometry'); sep=N('ShaderNodeSeparateXYZ'); L(geo.outputs['Normal'],sep.inputs[0]); up=sep.outputs[2]
    if key.startswith('img:'):
        im=N('ShaderNodeTexImage'); im.image=bpy.data.images.load(os.path.join(HERE,'dec',key[4:]+'.png'),check_existing=True); uv=N('ShaderNodeUVMap'); uv.uv_map='decuv'; L(uv.outputs[0],im.inputs[0])
        g=ss(noise(5,5,.65),.52,.8); col=mix(math_('MULTIPLY',g,.45),im.outputs[0],srgb('5b5446')); 
        sc=ss(noise(26,3,.7),.66,.74); col=mix(math_('MULTIPLY',sc,.5),col,srgb('6c6a62')); S=dict(col=col,rough=.6,metal=0.0,bump=None)
        nrm=None
    else:
        base,b2,me,ro,chip,cc,cm,rust,grain=F[key]
        big=noise(.9,3); mid=noise(4.5,5,.62); fine=noise(22,3,.6)
        if grain:
            st=N('ShaderNodeMapping'); L(P,st.inputs[0]); s_={'x':(.35,5,5),'y':(5,5,.35),'z':(5,.35,5)}[grain]; st.inputs[3].default_value=s_
            ow=key.startswith('ow'); g=noise(4.2 if ow else 1.6,8 if ow else 6,.72 if ow else .65,st.outputs[0],.9 if ow else .6); fine=noise(13 if ow else 5,4,.65,st.outputs[0]); col=mix(ss(g,.36,.64),srgb(b2),srgb(base)); col=mix(math_('MULTIPLY',ss(fine,.55 if ow else .6,.68 if ow else .75),.7 if ow else .45),col,srgb('241a11'))
        else: col=mix(ss(mid,.38,.66),srgb(base),srgb(b2))
        col=mix(math_('MULTIPLY',ss(big,.45,.75),.28),col,tuple(q*.55 for q in srgb(b2)))
        # convex edges: bevel normal differs from the face normal where AO is open
        dt=N('ShaderNodeVectorMath'); dt.operation='DOT_PRODUCT'; L(bv.outputs[0],dt.inputs[0]); L(geo.outputs['Normal'],dt.inputs[1])
        edge=math_('MULTIPLY',ss(dt.outputs['Value'],.995,.93),ss(AO,.55,.8))
        wear=math_('MULTIPLY_ADD',edge,.56,math_('MULTIPLY',mid,1.0)); ch=ss(wear,.80-chip*.18,.86-chip*.18) if chip>0 else 0.0
        spot=math_('MULTIPLY',ss(noise(9,2,.5),.735-chip*.05,.755-chip*.05),1.0 if chip>=.3 else 0.0)
        ch=math_('MAXIMUM',ch,spot) if chip>0 else 0.0
        # rust: rims of chips, seams (low AO), and runs below them
        rs=0.0
        if rust>0:
            stv=N('ShaderNodeMapping'); L(P,stv.inputs[0]); stv.inputs[3].default_value=(7,7,.5); run=noise(1,3,.55,stv.outputs[0])
            seam=math_('MULTIPLY',ss(AO,.72,.38),ss(mid,.44,.62)); rim=math_('MULTIPLY',ss(wear,.74-chip*.18,.80-chip*.18),ss(big,.4,.62))
            runs=math_('MULTIPLY',ss(run,.6,.74),ss(big,.48,.66)); rs=math_('MULTIPLY',math_('MAXIMUM',math_('MAXIMUM',seam,rim),runs),min(1,rust*3),cl=True)
        if chip>0: col=mix(ch,col,srgb(cc))
        if rust>0: col=mix(math_('MULTIPLY',rs,.8),col,mix(ss(fine,.4,.65),srgb('5a3423'),srgb('8a5231')))
        if key.endswith('R'):     # big plant (Floor 3, Dec 25): rain and rust runs, sun-bleached patches, grime at the foot
            def vm(sc): q=N('ShaderNodeMapping'); L(P,q.inputs[0]); q.inputs[3].default_value=sc; return q.outputs[0]
            side=ss(math_('ABSOLUTE',up),.80,.45); patch=ss(noise(.22,3,.6),.40,.62); col=mix(math_('MULTIPLY',patch,.30),col,tuple(min(1,q*1.35) for q in srgb(base)))
            w1=math_('MULTIPLY',ss(noise(1,4,.6,vm((1.5,1.5,.07))),.50,.68),ss(noise(1,3,.55,vm((.5,.5,.35))),.42,.60)); col=mix(math_('MULTIPLY',math_('MULTIPLY',w1,side),.50),col,srgb('3d382d'))
            w2=math_('MULTIPLY',ss(noise(1,4,.62,vm((3.6,3.6,.10))),.60,.70),ss(noise(1,2,.5,vm((.8,.8,.28))),.50,.62)); w2=math_('MULTIPLY',w2,side); col=mix(math_('MULTIPLY',w2,.78),col,mix(ss(fine,.4,.65),srgb('5e3521'),srgb('87502f')))
            rs=math_('MAXIMUM',rs,math_('MULTIPLY',w2,.7)) if rust>0 else rs
            sz=N('ShaderNodeSeparateXYZ'); L(tc.outputs['Object'],sz.inputs[0]); foot=math_('SUBTRACT',math_('SUBTRACT',sz.outputs[2],baseline),math_('MULTIPLY',mid,2.4)); col=mix(math_('MULTIPLY',ss(foot,2.6,-.8),.55),col,srgb('2c2a22'))
        # grime in recesses, dust on tops, damp at the foot
        gr=math_('MULTIPLY',ss(AO,.85,.3),.72); col=mix(gr,col,srgb('1d1c18'))
        du=math_('MULTIPLY',math_('MULTIPLY',ss(up,.7,.95),ss(mid,.35,.7)),.26 if key not in('dark','lens','glass') else .08); col=mix(du,col,srgb('9b9687'))
        if floor:
            sp=N('ShaderNodeSeparateXYZ'); L(tc.outputs['Object'],sp.inputs[0]); hz=math_('SUBTRACT',math_('SUBTRACT',sp.outputs[2],baseline),math_('MULTIPLY',mid,.9))
            damp=math_('MULTIPLY',ss(hz,.55,-.25),.55); col=mix(damp,col,srgb('23221c')); line=math_('MULTIPLY',math_('MULTIPLY',ss(hz,.35,.5),ss(hz,.68,.5)),.22); col=mix(line,col,srgb('8d8874'))
        rgh=math_('MULTIPLY_ADD',mid,.26,ro-.13,cl=True); rgh=math_('MAXIMUM',rgh,math_('MULTIPLY',gr,1.1),cl=True)
        if rust>0: rgh=math_('MAXIMUM',rgh,math_('MULTIPLY',rs,.88),cl=True)
        mt=me
        if chip>0: mt=math_('MULTIPLY_ADD',ch,cm-me,me,cl=True)
        if rust>0: mt=math_('MULTIPLY',mt,math_('SUBTRACT',1.0,rs,cl=True),cl=True)
        hgt=math_('MULTIPLY_ADD',fine,.25 if not grain else .5,math_('MULTIPLY',ch,-.5) if chip>0 else 0.0)
        if rust>0: hgt=math_('MULTIPLY_ADD',rs,math_('MULTIPLY',fine,.8),hgt)
        S=dict(col=col,rough=rgh,metal=mt,bump=hgt)
    def setpass(k):
        for l in list(out.inputs[0].links): t.links.remove(l)
        for l in list(em.inputs[0].links): t.links.remove(l)
        if k=='col': L(S['col'],em.inputs[0]); L(em.outputs[0],out.inputs[0])
        elif k=='orm':
            c=N('ShaderNodeCombineColor'); c.inputs[0].default_value=1
            for i,q in ((1,S['rough']),(2,S['metal'])):
                if isinstance(q,(int,float)): c.inputs[i].default_value=q
                else: L(q,c.inputs[i])
            L(c.outputs[0],em.inputs[0]); L(em.outputs[0],out.inputs[0])
        else:
            d=N('ShaderNodeBsdfDiffuse'); L(bv.outputs[0],d.inputs['Normal'])
            if S['bump'] is not None:
                b=N('ShaderNodeBump'); b.inputs['Strength'].default_value=.35; b.inputs['Distance'].default_value=.02; L(S['bump'],b.inputs['Height']); L(bv.outputs[0],b.inputs['Normal']); L(b.outputs[0],d.inputs['Normal'])
            L(d.outputs[0],out.inputs[0])
    return m,setpass,(t,N)

def finish(p,outdir,samples=6,tex=None):
    tex=tex or p.tex; os.makedirs(outdir,exist_ok=True); bm=p.bm
    bmesh.ops.recalc_face_normals(bm,faces=[f for f in bm.faces if not f[p.lay]])
    me=bpy.data.meshes.new(p.name); bm.to_mesh(me); o=bpy.data.objects.new(p.name,me); bpy.context.scene.collection.objects.link(o)
    bpy.context.view_layer.objects.active=o; o.select_set(True)
    base=min(v.co.z for v in me.vertices); sets=[]
    for k in p.mats: m,sp,_=make_mat(k,p.floor,p.seed,base); me.materials.append(m); sets.append(sp)
    # decal uv
    du=me.uv_layers.new(name='decuv'); dl=me.attributes['dec' ] if False else None
    lay=[f[p.lay] for f in bm.faces]
    for f in me.polygons:
        if lay[f.index]:
            for li,uv in zip(f.loop_indices,p.duv[lay[f.index]-2] if lay[f.index]>1 else ((0,0),(1,0),(1,1),(0,1))): du.data[li].uv=uv
    uvl=me.uv_layers.new(name='UVMap'); me.uv_layers.active=uvl; uvl.active_render=True
    # recalc may flip a decal quad: keep it facing its plate (-Z local) by checking vertex order against uv is not needed (two-sided bake)
    me.polygons.foreach_set('use_smooth',[True]*len(me.polygons)); me.set_sharp_from_angle(angle=math.radians(32))
    bpy.ops.object.mode_set(mode='EDIT'); bpy.ops.mesh.select_all(action='SELECT'); bpy.ops.uv.smart_project(angle_limit=math.radians(60),island_margin=.0,area_weight=0,scale_to_bounds=False)
    bpy.ops.uv.select_all(action='SELECT'); bpy.ops.uv.average_islands_scale(); bpy.ops.object.mode_set(mode='OBJECT')
    uvl=me.uv_layers['UVMap']
    for f in me.polygons:      # printed faces get more texels
        if lay[f.index]==1:
            uv=[uvl.data[i].uv.copy() for i in f.loop_indices]; c=sum(uv,V((0,0)))/4
            for i,q in zip(f.loop_indices,uv): uvl.data[i].uv=c+(q-c)*2.6
    bpy.ops.object.mode_set(mode='EDIT'); bpy.ops.mesh.select_all(action='SELECT'); bpy.ops.uv.select_all(action='SELECT'); bpy.ops.uv.pack_islands(rotate=True,margin=3.0/tex,margin_method='FRACTION'); bpy.ops.object.mode_set(mode='OBJECT')
    sc=bpy.context.scene; sc.render.engine='CYCLES'; sc.cycles.samples=samples; sc.cycles.use_denoising=False; sc.render.bake.margin=max(3,tex//170); sc.render.bake.use_clear=True
    I={}
    for k,cs in (('col','sRGB'),('orm','Non-Color'),('nrm','Non-Color')):
        im=bpy.data.images.new('BW5_%s_%s'%(p.name,{'col':'ColorMap','orm':'ORM','nrm':'NormalMap'}[k]),tex,tex,alpha=False); im.colorspace_settings.name=cs; I[k]=im
        for m,sp in zip(me.materials,sets):
            sp(k); t=m.node_tree; n=t.nodes.get('BAKE') or t.nodes.new('ShaderNodeTexImage'); n.name='BAKE'; n.image=im; t.nodes.active=n; n.select=True
        bpy.ops.object.bake(type='NORMAL' if k=='nrm' else 'EMIT')
        im.filepath_raw=os.path.join(outdir,im.name+'.png'); im.file_format='PNG'; im.save()
    fm=bpy.data.materials.new('BW5_'+p.name); t=_nodes(fm); N=t.nodes.new; L=t.links.new; b=N('ShaderNodeBsdfPrincipled'); q=N('ShaderNodeOutputMaterial'); L(b.outputs[0],q.inputs[0])
    a=N('ShaderNodeTexImage'); a.image=I['col']; L(a.outputs[0],b.inputs['Base Color'])
    a=N('ShaderNodeTexImage'); a.image=I['orm']; s=N('ShaderNodeSeparateColor'); L(a.outputs[0],s.inputs[0]); L(s.outputs[1],b.inputs['Roughness']); L(s.outputs[2],b.inputs['Metallic'])
    a=N('ShaderNodeTexImage'); a.image=I['nrm']; nm=N('ShaderNodeNormalMap'); L(a.outputs[0],nm.inputs[1]); L(nm.outputs[0],b.inputs['Normal'])
    me.materials.clear(); me.materials.append(fm); me.polygons.foreach_set('material_index',[0]*len(me.polygons)); me.uv_layers.remove(me.uv_layers['decuv'])
    o.select_set(False); return o

def export(objs,path):
    bpy.ops.object.select_all(action='DESELECT')
    for o in objs: o.select_set(True)
    bpy.ops.export_scene.gltf(filepath=path,use_selection=True,export_format='GLB',export_yup=True,export_apply=False,export_animations=False,export_image_format='AUTO',export_materials='EXPORT',export_tangents=False)

def studio(res=420,samples=20):
    sc=bpy.context.scene; sc.render.engine='CYCLES'; sc.render.resolution_x=sc.render.resolution_y=res; sc.view_settings.view_transform='AgX'
    if 'pv' not in bpy.data.worlds:
        w=bpy.data.worlds.new('pv'); w.use_nodes=True; w.node_tree.nodes['Background'].inputs[0].default_value=(.30,.31,.33,1); w.node_tree.nodes['Background'].inputs[1].default_value=.9; sc.world=w
        for n,e,r in (('key',3.2,(.85,.15,-.7)),('fill',1.0,(1.0,-.1,1.0))):
            l=bpy.data.objects.new(n,bpy.data.lights.new(n,'SUN')); l.data.energy=e; l.data.angle=.12; l.rotation_euler=r; sc.collection.objects.link(l)
        c=bpy.data.objects.new('cam',bpy.data.cameras.new('cam')); c.data.type='PERSP'; c.data.lens=70; c.data.clip_end=2000; sc.collection.objects.link(c); sc.camera=c
        g=bpy.data.meshes.new('gnd'); g.from_pydata([(-200,-200,0),(200,-200,0),(200,200,0),(-200,200,0)],[],[(0,1,2,3)]); gm=bpy.data.materials.new('gnd'); gm.use_nodes=True; gm.node_tree.nodes['Principled BSDF'].inputs[0].default_value=(.16,.165,.17,1); g.materials.append(gm); sc.collection.objects.link(bpy.data.objects.new('gnd',g))
    sc.cycles.samples=samples; sc.cycles.use_denoising=True
def shot(o,path,yaw=32,pitch=20,front=-1):
    for q in bpy.context.scene.objects:
        if q.type=='MESH' and q.name!='gnd': q.hide_render=(q!=o)
    b=[o.matrix_world@V(c) for c in o.bound_box]; lo=V([min(v[i] for v in b) for i in range(3)]); hi=V([max(v[i] for v in b) for i in range(3)]); c=(lo+hi)/2; R=(hi-lo).length/2
    y=math.radians(yaw); pt=math.radians(pitch); d=V((math.sin(y)*math.cos(pt),front*math.cos(y)*math.cos(pt),math.sin(pt))); cam=bpy.data.objects['cam']
    cam.location=c+d*R*4.6; cam.rotation_euler=(-d).to_track_quat('-Z','Y').to_euler(); bpy.data.objects['gnd'].location.z=lo.z-.002
    bpy.context.scene.render.filepath=path; bpy.ops.render.render(write_still=True)
