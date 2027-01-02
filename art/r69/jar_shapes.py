import numpy as np, math
from PIL import Image, ImageDraw
from scipy.ndimage import distance_transform_edt
rng=np.random.default_rng(7); S=600
def fill(draw_fn,n,exist=None,mind=None):
    im=Image.new('L',(S,S),0); draw_fn(ImageDraw.Draw(im)); m=np.array(im)>0; ys,xs=np.nonzero(m); P=[] 
    c=np.stack([xs,ys],1).astype(float); d=np.full(len(c),1e9)
    dist=distance_transform_edt(m)
    if exist is not None and len(exist):
        for e in exist: d=np.minimum(d,((c-e)**2).sum(1))
    k=rng.integers(len(c))
    for _ in range(n): P.append(c[k]); d=np.minimum(d,((c-c[k])**2).sum(1)); k=int(np.argmax(d+rng.random(len(c))*8))
    return np.array(P)
def cap(d,a,b,r): d.line([a,b],fill=255,width=int(2*r)); [d.ellipse([p[0]-r,p[1]-r,p[0]+r,p[1]+r],fill=255) for p in(a,b)]
def hand(d):
    d.rounded_rectangle([210,330,400,520],55,fill=255)
    for a,b,r in(((232,350),(150,150),26),((282,340),(258,70),27),((332,340),(352,78),27),((380,362),(452,160),24),((230,450),(75,330),27)): cap(d,a,b,r)
    d.rectangle([245,500,365,590],fill=255)
N=112
import cv2
def outline(draw_fn,n):
    im=Image.new('L',(S,S),0); draw_fn(ImageDraw.Draw(im)); c=max(cv2.findContours(np.array(im),cv2.RETR_EXTERNAL,cv2.CHAIN_APPROX_NONE)[0],key=len)[:,0,:].astype(float)
    k=10; c=np.stack([np.convolve(np.r_[c[-k:,i],c[:,i],c[:k,i]],np.ones(2*k+1)/(2*k+1),'valid') for i in(0,1)],1)
    L=np.r_[0,np.cumsum(np.linalg.norm(np.diff(np.r_[c,c[:1]],axis=0),axis=1))]; t=np.linspace(0,L[-1],n,endpoint=False); cc=np.r_[c,c[:1]]; return np.stack([np.interp(t,L,cc[:,i]) for i in(0,1)],1)
H=outline(hand,N)
# face: outline, eye pits, nose, mouth
def ell(cx,cy,rx,ry,n,a0=0,a1=2*math.pi): t=np.linspace(a0,a1,n,endpoint=False); return np.stack([cx+rx*np.cos(t),cy+ry*np.sin(t)],1)
o=ell(300,285,178,232,40); j=o[:,1]>330; o[j,0]=300+(o[j,0]-300)*(1-.0011*(o[j,1]-330))
eL=fill(lambda d:d.ellipse([175,195,262,262],fill=255),16); eR=fill(lambda d:d.ellipse([338,195,425,262],fill=255),16)
ns=np.array([[300,285],[294,315],[280,340],[320,340]])
m1=ell(300,415,78,9,36); m2=ell(300,420,82,78,36)
F1=np.concatenate([o,eL,eR,ns,m1]); 
eL2=(eL-[218,228])*1.18+[218,232]; eR2=(eR-[382,228])*1.18+[382,232]; F2=np.concatenate([o+[0,0],eL2,eR2,ns,m2]); print(len(H),len(F1))
# the hand: open, then pressed flat on the glass (wider, bigger)
H2=(H-300)*1.24+[300,318]
def nm(P): return np.stack([(P[:,0]-300)/300,(300-P[:,1])/300],1)
sets={'Hand':nm(H),'HandEnd':nm(H2),'Face':nm(F1),'FaceEnd':nm(F2)}
z=np.sign(rng.random(N)-.5)*(.25+.65*rng.random(N))
s="--!strict\n-- (R69, Dec 27) what the specks in a water sample line up into (made by art/r69/jar_shapes.py; do not hand-edit). Three numbers a\n-- speck: x, y in -1..1 as seen when the jar is turned right, and its depth in the jar. <name>End = where they jump to after.\nlocal Z = { "+", ".join('%.2f'%v for v in z)+" }\nlocal function read(t: { number }): { Vector3 }\n\tlocal out = {}\n\tfor i = 1, #t, 2 do\n\t\ttable.insert(out, Vector3.new(t[i], t[i + 1], Z[(i + 1) // 2]))\n\tend\n\treturn out\nend\nreturn table.freeze({\n"
for k,P in sets.items(): s+="\t%s = read({ %s }),\n"%(k,", ".join('%.2f, %.2f'%tuple(p) for p in P))
s+="})\n"
open('/home/claude/blackwater/places/game/src/ReplicatedStorage/Game/Shared/Config/JarShapes.luau','w').write(s)
# preview on the jar
bg=Image.open('/mnt/user-data/outputs/BW_SampleJar.png').convert('RGB'); W=Image.new('RGB',(1144*2,624*3))
for r,(a,b) in enumerate((('Hand',55),('Hand',0),('HandEnd',0))):
    for c,nme in enumerate((a,a.replace('Hand','Face'))):
        im=bg.copy(); d=ImageDraw.Draw(im,'RGBA'); P=sets[nme]; t=math.radians(b)
        for (x,y),q in zip(P,z):
            X=x*math.cos(t)+q*math.sin(t); D=-x*math.sin(t)+q*math.cos(t); R=5+2*D; cx=572+X*225; cy=325-y*265
            d.ellipse([cx-R,cy-R,cx+R,cy+R],fill=(18,15,8,int(255*(.80+.15*D))))
        W.paste(im,(1144*c,624*r))
W.resize((1144,936)).save('/tmp/jar/prev.png')
