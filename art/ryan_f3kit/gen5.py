from gen3 import *
def DuctSheet():           # 8 studs a tile: galvanised duct panels 4 x 4 with a shallow cross break, pop rivets along folded seams, dull zinc, white bloom, a little rust at the seams
    s=3300; med,fine,big=gen.nz(s); row,col,fu,fv,dx,dy=grid(2,2); rr=np.random.default_rng(s); T=rr.normal(0,1,(2,2)).astype(np.float32)[row,col]; H=N/2; u=(X*2)%1; v=(Y*2)%1
    sp=noise(s+4,20,90,1.); sp=np.floor(sp*3)/3
    c=solid('83898a')*(1+.035*T+.05*big+.025*sp+.02*med+.012*fine)[...,None]; r=.56+.03*med+.03*sp
    a=np.abs(u-.5); b=np.abs(v-.5); cr=np.abs(a-b)*H; h=np.maximum(a,b)*-7+med*.10+fine*.05+big*.5; ridge=np.exp(-(cr/3.)**2); h+=ridge*.35; c=lerp(c,c*1.10,ridge*.4)
    d=np.minimum(dx,dy); seam=np.exp(-(d/2.2)**2); lap=1-sst(26,28,dx); h+=lap*1.6; c=lerp(c,c*.93,lap*.8); h-=seam*2.2; c=lerp(c,c*.38,seam*.75); e2=np.exp(-((dx-27)/2.)**2); c=lerp(c,c*.62,e2*.6)
    for k in range(16):
        for sx in(0,.5):
            for o in(-1,1):
                dd=np.hypot((((X-sx-o*.0068+.5)%1)-.5),(((Y-(k+.5)/16+.5)%1)-.5))*N; g=1-sst(4.5,6,dd); h=h*(1-g)+g*(2.4+1.4*np.sqrt(np.clip(1-(dd/6)**2,0,1))); c=lerp(c,solid('949a9b'),g*.7); c=lerp(c,c*.6,np.exp(-((dd-7.5)/2)**2)*.6)
    bl=sst(.9,2.0,noise(s+20,6,70,1.3)); c=lerp(c,solid('a5a9a6'),bl*.35); r+=.12*bl
    ru=sst(.7,1.9,noise(s+21,10,140,1.)+1.3*np.exp(-d/16)-.5); c=lerp(c,solid('6e4a34')*(1+.1*med+.08*fine)[...,None],ru*.62); r+=.2*ru
    bb,rm=runs(s+61,12,.25,.006,.0); c=lerp(c,c*A(.72,.66,.58),bb*.5); dm=sst(.8,1.9,noise(s+70,2,7,1.4)); c=lerp(c,c*A(.80,.79,.77),dm*.6); c,h=gen.scuff(c,h,s+35,22,.35); finish('DuctSheet',c,h,r)
DuctSheet()
