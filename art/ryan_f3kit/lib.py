import numpy as np, scipy.fft as sfft
from scipy import ndimage as nd
from PIL import Image
N=2048; OUT='/home/claude/f4surf/'
Y,X=(np.mgrid[0:N,0:N].astype(np.float32)+.5)/N
A=lambda *v: np.array(v,np.float32)
def C(h): return np.array([int(h[i:i+2],16) for i in (0,2,4)],np.float32)/255
def solid(h): return np.ones((N,N,3),np.float32)*C(h)
def noise(seed,lo,hi,beta=1.4,ax=1.,ay=1.):
    """periodic band noise lo..hi cycles per tile; ax>1 = finer along x"""
    r=np.random.default_rng(seed); f=sfft.rfft2(r.standard_normal((N,N)).astype(np.float32),workers=1)
    ky=np.fft.fftfreq(N,1/N)[:,None]/ay; kx=np.fft.rfftfreq(N,1/N)[None]/ax
    k=np.hypot(ky,kx).astype(np.float32); k[0,0]=1
    a=k**(-beta)*(1-np.exp(-(k/lo)**4))*np.exp(-(k/hi)**2); a[0,0]=0
    n=sfft.irfft2(f*a.astype(np.float32),s=(N,N)); return ((n-n.mean())/n.std()).astype(np.float32)
def sst(a,b,x):
    t=np.clip((x-a)/(b-a),0,1); return t*t*(3-2*t)
def blur(a,s): return nd.gaussian_filter(a,s,mode='wrap')
yy,xx=np.mgrid[0:N,0:N].astype(np.float32)
def warp(a,dx,dy): return nd.map_coordinates(a,[(yy+dy)%N,(xx+dx)%N],order=1,mode='grid-wrap')
def lerp(a,b,t):
    t=t[...,None] if np.ndim(t)==2 else t
    return a*(1-t)+b*t
def cracks(seed,n,L,wob=.3,branch=.005,wid=1.,ang=None,ylim=None):
    r=np.random.default_rng(seed); c=np.zeros((N,N),np.float32)
    st=[(r.random()*N if ylim is None else r.uniform(*ylim)*N,r.random()*N,(r.random()*6.28 if ang is None else ang+r.normal(0,.3)),L*r.uniform(.5,1.2),wid) for _ in range(n)]
    while st:
        y,x,a,l,w=st.pop(); L0=l;a0=a
        while l>0:
            a+=r.normal(0,wob)*.6; a+=(a0-a)*.05; y+=np.sin(a);x+=np.cos(a);l-=1
            q=int(y)%N,int(x)%N; c[q]=max(c[q],w*min(1,l/L0*2.5))
            if r.random()<branch and w>.5: st.append((y,x,a+r.choice([-1,1])*r.uniform(.5,1.2),l*.45,w*.6))
    return np.clip(blur(c,.95)*3.0,0,1)
def flake(seed,covs,big=(3,11),rough=.42,bias=0):
    f=.85*noise(seed,*big,1.3)+rough*noise(seed+1,10,110,1.35)+.05*noise(seed+2,60,400,.8)
    f=warp(f,noise(seed+3,8,60,1.4)*9,noise(seed+4,8,60,1.4)*9)+bias
    return [sst(t:=np.quantile(f[::4,::4],1-cv),t+.03,f) for cv in covs]
def layer(c,h,m,col,step,lift=.4):
    b=blur(m,3.5); lip=np.clip(b-m,0,1)*(1-m); inn=(1-b)*m
    c=lerp(c,c*1.07+.01,np.clip(lip*1.6,0,1)); c=lerp(c,col,m); c=c*(1-.32*np.clip(inn*1.5,0,1))[...,None]
    return c,h-m*step+lip*lift
def tides(c,seed,levels,k,tint=(.80,.77,.70),lo=2,hi=5):
    f=noise(seed,lo,hi,1.6)+.10*noise(seed+1,10,90,1.2)+.025*noise(seed+2,90,400,.8); t=np.zeros((N,N),np.float32)
    for l,s in levels:
        e=f-l; t+=s*np.where(e>0,np.exp(-np.maximum(e,0)/.05),np.exp(-np.minimum(np.abs(e)/.012,9)**2))+.22*s*sst(0,.25,e)
    br=.45+.55*sst(-.9,.9,noise(seed+3,4,14,1.2)); return lerp(c,c*A(*tint),np.clip(t*br*k,0,1)),np.clip(t*br,0,1)
def patches(seed,n,lo,hi,yr=(0,1)):
    r=np.random.default_rng(seed); wx,wy=noise(seed+1,6,80,1.3)*.0022,noise(seed+2,6,80,1.3)*.0022; m=np.zeros((N,N),np.float32); tone=m.copy(); pn=noise(seed+3,40,400,.8)
    for _ in range(n):
        cx,cy=r.random(),r.uniform(*yr); w,h=r.uniform(lo,hi,2); a=r.normal(0,.05)
        dx=((X-cx+.5+wx)%1)-.5; dy=((Y-cy+.5+wy)%1)-.5; x=dx*np.cos(a)+dy*np.sin(a); y=-dx*np.sin(a)+dy*np.cos(a)
        qx,qy=np.abs(x)-w/2+.008,np.abs(y)-h/2+.008; d=np.hypot(np.maximum(qx,0),np.maximum(qy,0))+np.minimum(np.maximum(qx,qy),0)-.008
        k=1-sst(-.0035,.0012,d+.0014*pn); m=np.maximum(m,k); tone=np.where(k>.5,r.normal(0,1),tone).astype(np.float32)
    return m,tone
def runs(seed,n,L,w,y0=0.,spread=.9):
    """water runs from height y0 down: evenly jittered in x, wobbling, thinning, darker rim. returns body, rim"""
    r=np.random.default_rng(seed); wob=noise(seed+1,2,9,1.6,ax=.6,ay=1.)*.0016+noise(seed+2,10,60,1.2)*.0003; g=.55+.45*sst(-1,1,noise(seed+3,6,200,.9,ax=1.6,ay=.12))
    dn=(Y-y0)%1; body=np.zeros((N,N),np.float32); rim=body.copy()
    for i in range(n):
        x0=(i+r.uniform(-.5,.5)*spread)/n; l=L*r.lognormal(0,.45); ww=w*r.uniform(.5,1.7); s=r.uniform(.35,1)
        d=np.abs(((X-x0+wob*np.minimum(dn/.05,1)*3+.5)%1)-.5); t=dn/l; W=ww*(1.25-.55*np.minimum(t,1)); f=(1-sst(.35,1,t))*s
        body=np.maximum(body,(1-sst(W*.55,W,d))*f); rim=np.maximum(rim,np.exp(-((d-W*.8)/(W*.22+.0004))**2)*f)
    return body*g,rim*g
def grid(nx,ny,off=0.,wob=None):
    v=(Y+(0 if wob is None else wob[1]))%1*ny; row=np.floor(v).astype(int)%ny; u=(X+(0 if wob is None else wob[0]))*nx+off*(row%2)
    col=np.floor(u).astype(int)%nx; fu=u-np.floor(u); fv=v-np.floor(v)
    return row,col,fu,fv,(.5-np.abs(fu-.5))*N/nx,(.5-np.abs(fv-.5))*N/ny      # distances in work px
def rrect(dx,dy,r):
    return np.where((dx<r)&(dy<r),r-np.hypot(np.maximum(r-dx,0),np.maximum(r-dy,0)),np.minimum(dx,dy))
def finish(name,c,h,R,ao=.3):
    d=lambda a:a.reshape(N//2,2,N//2,2,-1).mean((1,3)).squeeze()
    c=c*(1-ao*np.clip(np.clip(blur(h,3)-h,0,4)/1.5,0,1))[...,None]
    c=np.clip(d(c),0,1);H=d(h.astype(np.float32));R=np.clip(d(R*np.ones((N,N),np.float32)),.12,1)
    gx=(np.roll(H,-1,1)-np.roll(H,1,1))/2;gy=(np.roll(H,-1,0)-np.roll(H,1,0))/2
    n=np.stack([-gx,gy,np.ones_like(gx)],-1);n/=np.linalg.norm(n,axis=-1,keepdims=True)
    rng=np.random.default_rng(1); q=lambda a:(np.clip(a*255+rng.uniform(0,1,a.shape),0,255)).astype('u1')
    Image.fromarray(q(c)).save(OUT+name+'_Color.png');Image.fromarray((n*127.5+128).clip(0,255).astype('u1')).save(OUT+name+'_Normal.png')
    Image.fromarray(q(R)).convert('RGB').save(OUT+name+'_Rough.png'); print(name,(c.mean((0,1))*255).astype(int),flush=True)
