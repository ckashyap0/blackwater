# Our own smoke: a small three-dimensional fluid simulation (stable fluids, FFT pressure, MacCormack advection, vorticity confinement), lit from
# above through itself, 64 frames in an 8 x 8 sheet of 1024 px. RGB = light on the smoke, A = how much of it there is.
import numpy as np,sys
from scipy.ndimage import map_coordinates,gaussian_filter
from scipy import fft
from PIL import Image
kind=sys.argv[1];rng=np.random.default_rng(int(sys.argv[2]));N=112;P=128;STEPS=76;F=np.float32
I=np.stack(np.meshgrid(*[np.arange(N,dtype=F)]*3,indexing='ij')) # axis0 = up
g=(I-(N-1)/2)/(N/2)
k=[np.fft.fftfreq(N)*2*np.pi]*2+[np.fft.rfftfreq(N)*2*np.pi];K=np.meshgrid(*k,indexing='ij');K2=sum(q*q for q in K);K2[0,0,0]=1
W=4 # threads
def project(u):
    U=[fft.rfftn(c,workers=W) for c in u];d=sum(q*c for q,c in zip(K,U))/K2
    return np.stack([fft.irfftn(c-q*d,s=(N,)*3,workers=W) for q,c in zip(K,U)]).astype(F)
def samp(f,c,o=1):return map_coordinates(f,c,order=o,mode='nearest',prefilter=False).astype(F)
def adv(f,u,dt):return samp(f,I-dt*u)
def mac(f,u,dt):
    a=adv(f,u,dt);b=samp(a,I+dt*u);r=a+.5*(f-b)
    from scipy.ndimage import minimum_filter,maximum_filter
    return np.clip(r,minimum_filter(a,3),maximum_filter(a,3))
def grad(f):return np.stack(np.gradient(f)).astype(F)
def curl(u):
    d=[np.gradient(c) for c in u];return np.stack([d[2][1]-d[1][2],d[0][2]-d[2][0],d[1][0]-d[0][1]]).astype(F)
def ball(c,r,s=.5):
    d=np.sqrt(((g[0]-c[0])/r[0])**2+((g[1]-c[1])/r[1])**2+((g[2]-c[2])/r[2])**2);return np.clip((1-d)/s,0,1).astype(F)
lump=gaussian_filter(rng.standard_normal((N,)*3),3.2).astype(F);lump/=lump.std()
turb=project(np.stack([gaussian_filter(rng.standard_normal((N,)*3),6) for _ in range(3)]));turb/=turb.std()
u=np.zeros((3,N,N,N),F);d=np.zeros((N,)*3,F);T=d.copy()
srcs=[]
def cn(sig):
    t=project(np.stack([gaussian_filter(rng.standard_normal((N,)*3),sig) for _ in range(3)]).astype(F));return t/t.std()
if kind=='puff':
    b=ball((-.06,0,0),(.43,.43,.43),.42);rough=gaussian_filter(rng.standard_normal((N,)*3),5);rough/=rough.std();d=np.clip(b*1.5+.42*rough*(b>0)-.28,0,1.15).astype(F)
    T=d*.5;u=1.05*cn(9)+.75*cn(4.5)+(g*1.5).astype(F);u[0]+=.55*b
else:
    b=ball((0,0,0),(.62,.3,.3),.5);h=[gaussian_filter(rng.standard_normal((N,)*3),(11,5,5)) for _ in range(2)];h=[x/x.std() for x in h]
    d=np.clip(1.25-np.sqrt(h[0]**2+h[1]**2)*2.1,0,1.1)*b;d=d.astype(F)*1.5;T=d*.6;u=.95*cn(8)+.8*cn(4)+(g*.5).astype(F);u[0]+=.9*b
u=project(u*(gaussian_filter(np.clip(b,0,1),6)*1.3+.1)).astype(F)
frames=[]
DT=1.0
for s in range(STEPS):
    for c,r,v,stop in srcs:
        if s<stop:
            b=ball(c,r)*np.clip(1+.55*lump,0,2);d=np.maximum(d,b*1.15);T=np.maximum(T,b)
            for i in range(3):u[i]+=b*(v[i]*1.15-u[i])*.6
    w=curl(u);m=np.sqrt((w**2).sum(0));n=grad(m);n/=np.sqrt((n**2).sum(0))+1e-3
    u+=DT*.34*np.stack([n[1]*w[2]-n[2]*w[1],n[2]*w[0]-n[0]*w[2],n[0]*w[1]-n[1]*w[0]])
    u[0]+=DT*(.03*T);u+=.018*turb*(d>.02)
    u=project(u);u=np.stack([adv(c,u,DT) for c in u])*.985;u=project(u)
    d=mac(d,u,DT);T=adv(T,u,DT)*.97
    d=np.clip(d-(.0022 if s<26 else .0052)*(1+.5*np.clip(lump,-1,1)),0,None)*(.998 if s<40 else .984) # it wears through at the thin places first
    if s>=STEPS-64:frames.append(d.copy())
sheet=np.zeros((8*P,8*P,4))
tot=sum(frames).sum(2);print('extent',np.argwhere(tot>tot.max()*.01).min(0),np.argwhere(tot>tot.max()*.01).max(0))
q=np.argwhere(tot>tot.max()*.006);lo,hi=q.min(0),q.max(0);c=(lo+hi)/2;half=max((hi-lo).max()/2+3,20)
yy,xx=np.meshgrid(c[0]+half*np.linspace(1,-1,P),c[1]+half*np.linspace(-1,1,P),indexing='ij')
for f,D in enumerate(frames):
    D=D[::-1];dens=D*(.22 if kind=='puff' else .3) # top first
    up=np.exp(-np.cumsum(dens,0)*.75);side=np.exp(-np.cumsum(dens,1)*.55);fr=np.exp(-np.cumsum(dens,2)*.8);L=.6*up+.22*side+.18*fr
    Tr=np.exp(-np.cumsum(dens,2));Tp=np.concatenate([np.ones((N,N,1)),Tr[:,:,:-1]],2);a=Tp*(1-np.exp(-dens));A=a.sum(2);C=(a*(.16+1.0*L)).sum(2)/np.maximum(A,1e-4)
    A=A[::-1];C=C[::-1];C=np.where(A>.004,C,.5)
    big=np.stack([map_coordinates(z,[yy,xx],order=1,mode='nearest') for z in(C,A)],-1)
    e=np.arange(P);e=np.minimum(e,P-1-e);big[...,1]*=np.clip((np.minimum(e[:,None],e[None])-1)/7,0,1)
    r,cc=f//8,f%8;sheet[r*P:(r+1)*P,cc*P:(cc+1)*P,:3]=big[...,:1];sheet[r*P:(r+1)*P,cc*P:(cc+1)*P,3]=big[...,1]
s=np.clip(sheet,0,1);s[...,:3]=np.clip((s[...,:3]-.1)/.85,0,1)
Image.fromarray((s*255).astype(np.uint8),'RGBA').save(f'/mnt/user-data/outputs/snd/bw_smoke_{kind}.png')
pv=.42*(1-s[...,3:])+s[...,:3]*.6*s[...,3:];Image.fromarray((pv*255).astype(np.uint8)).save(f'prev_{kind}.png')
