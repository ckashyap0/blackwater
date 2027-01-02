from gen3 import *
import gen3
def DeckPlate():           # 16 studs a tile: walkway of 4 x 8 tread plates, raised lozenges worn bright on the lane, old grey paint, bolts at the joints
    s=3100; med,fine,big=gen.nz(s); row,col,fu,fv,dx,dy=grid(4,2,.5); rr=np.random.default_rng(s); T=rr.normal(0,1,(2,4)).astype(np.float32)[row,col]
    n=40; u=X*n; v=Y*n; loz=np.zeros((N,N),np.float32)
    for k,(ox,oy) in enumerate(((0,0),(.5,.5))):
        a=((u+ox)%1)-.5; b=((v+oy)%1)-.5; ang=.785 if k==0 else -.785; p=a*np.cos(ang)+b*np.sin(ang); q=-a*np.sin(ang)+b*np.cos(ang); loz=np.maximum(loz,1-sst(.75,1.05,np.hypot(p/.36,q/.095)))
    lane=np.exp(-((Y-.5+.02*noise(s+7,2,6,1.4))/.24)**2)
    c=solid('5d6468')*(1+.05*T+.05*big+.04*med+.02*fine)[...,None]; h=loz*2.6+med*.12+fine*.1; r=.58+.04*med
    a,b=flake(s+40,(.20,.10),(7,26),.6,.9*lane); c,h=layer(c,h,a,solid('6f7274')*(1+.05*med)[...,None],.25); c,h=layer(c,h,b,solid('5a4c42')*(1+.09*med+.07*fine)[...,None],.35); r=r*(1-b)+.82*b
    top=loz*sst(-.6,1.2,noise(s+30,20,200,1.)+1.2*lane); c=lerp(c,solid('9a9fa1')*(1+.04*fine)[...,None],top*.62); r=r*(1-top*.5)+.34*top*.5
    dirt=(1-loz)*np.clip(blur(loz,5)*1.6,0,1); c=lerp(c,c*.62,dirt*.75)
    j=np.exp(-(np.minimum(dx,dy)/2.4)**2); c=lerp(c,solid('1d1c1b'),j*.85); h-=j*2.2; ed=np.exp(-((np.minimum(dx,dy)-7)/5)**2); c=lerp(c,solid('5b4638'),ed*sst(-.2,1.4,noise(s+21,10,140,1.))*.55)
    for bx in(.0,.25,.5,.75):
        for by in(.03,.22,.47,.53,.72,.97):
            for o in(-.012,.012):
                d=np.hypot(((X-bx-(.125 if by>.5 else 0)-o+.5)%1)-.5,((Y-by+.5)%1)-.5)*N; g=1-sst(6.5,8,d); h=h*(1-g)+g*1.8*np.sqrt(np.clip(1-(d/8)**2,0,1)); c=lerp(c,solid('7d8183'),g*.8); rg=np.exp(-((d-9.5)/2.2)**2); c=lerp(c,c*.55,rg*.6)
    c=lerp(c,c*A(.72,.70,.66),sst(.8,1.9,noise(s+70,2,8,1.4))*.6); c,_=tides(c,s+72,[(1.1,1),(1.5,.8)],.4,(.80,.76,.70)); finish('DeckPlate',c,h,r)
if __name__=='__main__': DeckPlate()
