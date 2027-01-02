# wet bare footprint (own drawing): heel, arch, ball, five toes, soft wet rim. 512x512, toes up
import numpy as np
from PIL import Image
from scipy import ndimage as nd
N=1024; y,x=np.mgrid[0:N,0:N]/N
def el(cx,cy,rx,ry,a=0):
    a=np.radians(a); dx,dy=x-cx,y-cy; u=dx*np.cos(a)+dy*np.sin(a); v=-dx*np.sin(a)+dy*np.cos(a); return 1-np.sqrt((u/rx)**2+(v/ry)**2)
def un(*f,k=.05):
    s=sum(np.exp(np.clip(q/k,-60,60)) for q in f); return k*np.log(s)
sole=un(el(.5,.84,.115,.12),el(.535,.66,.06,.2,4)-.02,el(.5,.43,.19,.13,-14),k=.06)
toes=[(.365,.215,.062,.078,-6),(.475,.185,.042,.055,0),(.56,.20,.038,.05,6),(.632,.232,.035,.045,12),(.695,.28,.032,.04,20)]
m=np.maximum(sole,np.max([el(*t) for t in toes],0))
r=np.random.default_rng(4); n=nd.gaussian_filter(r.standard_normal((N,N)),14); n/=n.std(); n2=nd.gaussian_filter(r.standard_normal((N,N)),4); n2/=n2.std()
m=m+.03*n+.012*n2
a=np.clip(m/.09,0,1); a=a*a*(3-2*a)
rim=np.exp(-((m-.05)/.05)**2)
al=a*(.62+.10*n.clip(-1,1))+.18*rim*a
al=np.clip(nd.gaussian_filter(al,1.5),0,.86)
# a few drops
for _ in range(9):
    cx,cy,q=r.uniform(.2,.8),r.uniform(.1,.95),r.uniform(.004,.011); al=np.maximum(al,np.clip(el(cx,cy,q,q)*3,0,1)*.55)
c=np.stack([np.full((N,N),v) for v in(14,17,18)],-1)
im=Image.fromarray(np.dstack([c,al*255]).astype('u1')).resize((512,512),Image.LANCZOS); im.save('/mnt/user-data/outputs/r68/BW_WetFootprint.png')
bg=Image.new('RGBA',(512,512),(150,150,145,255)); bg.alpha_composite(im); bg.save('/tmp/fp/p.png')
