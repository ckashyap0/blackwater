import sys; from lib import *; import lib
import gen
OUT='/home/claude/f3m/surf/'
def finish(name,c,h,R,ao=.3):
    c=c*(1-ao*np.clip(np.clip(blur(h,3)-h,0,4)/1.5,0,1))[...,None]; c=np.clip(c,0,1); R=np.clip(R*np.ones((N,N),np.float32),.12,1)
    gx=(np.roll(h,-1,1)-np.roll(h,1,1))/2; gy=(np.roll(h,-1,0)-np.roll(h,1,0))/2; n=np.stack([-gx,gy,np.ones_like(gx)],-1); n/=np.linalg.norm(n,axis=-1,keepdims=True)
    rng=np.random.default_rng(1); q=lambda a:(np.clip(a*255+rng.uniform(0,1,a.shape),0,255)).astype('u1')
    Image.fromarray(q(c)).save(OUT+name+'_Color.png'); Image.fromarray((n*127.5+128).clip(0,255).astype('u1')).save(OUT+name+'_Normal.png'); Image.fromarray(q(R)).convert('RGB').save(OUT+name+'_Rough.png'); print(name,(c.mean((0,1))*255).astype(int),flush=True)
def HallConc():            # 27 studs a tile: four pours of 6.75, panels 9 wide, tie holes, rust and lime runs, damp patches. Closes top to bottom
    s=2600; med,fine,big=gen.nz(s); rr=np.random.default_rng(s); row,col,fu,fv,dx,dy=grid(3,4,.5); T=rr.normal(0,1,(4,3)).astype(np.float32)[row,col]; bd=np.floor(((Y*4)%1)*9).astype(int)+row*9; Tb=rr.normal(0,1,40).astype(np.float32)[bd]; ply=noise(s+7,20,300,1.,ax=.07,ay=1.)
    pit=np.maximum(sst(2.6,3.0,noise(s+4,60,150,.4)),.6*sst(3.,3.3,noise(s+5,150,330,.3)))
    c=solid('86827a')*(1+.050*T+.014*Tb+.045*big+.03*med+.022*fine+.02*ply)[...,None]; h=noise(s+6,3,20,1.6)*.6+med*.14+fine*.14+T*.5+Tb*.18+ply*.12-pit*1.2; c=lerp(c,c*.6,pit*.6)
    bl=np.exp(-((np.abs(((Y*4)%1*9)%1-.5)-.5)*N/36/1.3)**2); h-=bl*.7; c=lerp(c,c*.86,bl*.5)
    j=np.exp(-((np.minimum(dx,dy)+noise(s+8,10,100,1.2)*.6)/2.6)**2); h-=j*2.4; c=lerp(c,c*.55,j*.6)
    st=np.zeros((N,N),np.float32); lm=st.copy(); wob=noise(s+40,2,10,1.4)*.002
    for i in range(4):
        for k in range(6):
            tx=((k+.5)/6+(.0 if i%2 else 1/12))%1; ty=(i+.62)/4; ddx=((X-tx+.5)%1)-.5; ddy=((Y-ty+.5)%1)-.5; d=np.hypot(ddx,ddy)*N; ho=1-sst(5.5,7,d); h+=-ho*2.4; c=lerp(c,c*(.6 if rr.random()<.6 else .85),ho*.8)
            l=rr.uniform(.06,.30); dn=(Y-ty)%1; W=.0032*(1+1.8*np.clip(dn/l,0,1)); a=np.exp(-((ddx+wob*np.clip(dn/.04,0,1))/W)**2)*(1-sst(.2,1,dn/l))*rr.uniform(.0,1); (lm if rr.random()<.3 else st).__iadd__(a)
    gg=.6+.4*sst(-1,1,noise(s+41,12,300,.8,ax=1.5,ay=.1)); c=lerp(c,c*A(.80,.62,.46),np.clip(st*gg,0,1)*.75); c=lerp(c,solid('b3afa6'),np.clip(lm*gg,0,1)*.45)
    for q,(yy0,n,L) in enumerate(((.0,14,.20),(.25,11,.26),(.5,13,.18),(.75,10,.28))):
        b,rm=runs(s+61+q*7,n,L,.0085,yy0); b=b*sst(0,.004,(Y-yy0)%1); c=lerp(c,c*A(.62,.59,.53),b*.62); c=lerp(c,c*A(.60,.57,.50),rm*.35)
    b,rm=runs(s+99,7,.36,.006,.25); c=lerp(c,c*A(.86,.62,.44),b*.7)
    dm=sst(.7,1.8,noise(s+70,2,7,1.5)+.18*noise(s+71,20,160,1.2)); c=lerp(c,c*A(.70,.69,.66),dm*.7); c,_=tides(c,s+72,[(.9,1),(1.3,.8)],.45,(.80,.77,.71)); cr=cracks(s+50,9,700,.3,.004,1.); c=lerp(c,c*.5,cr*.8); h-=cr*1.5
    finish('HallConc',c,h,.84+.03*med-.18*dm)
def PlantBlock():          # 28.5 studs a tile, top at the ceiling line: painted blockwork, two tones of old cream, peeled, damp under the ceiling
    s=2800; med,fine,big=gen.nz(s); w=(noise(s+4,6,60,1.2)*.0003,noise(s+5,6,60,1.2)*.0003); row,col,fu,fv,dx,dy=grid(14,28,.5,w); rr=np.random.default_rng(s); T=rr.normal(0,1,(28,14)).astype(np.float32)[row,col]; Hh=rr.normal(0,1,(28,14)).astype(np.float32)[row,col]
    chip=np.clip(noise(s+6,20,200,1.)-1.6,0,1)*4; d=rrect(dx-2.6,dy-2.6,3)-chip; m=sst(0,5,d); pore=sst(1.9,2.6,noise(s+7,150,360,.3))
    c=solid('aaa48f')*(1+.016*T+.035*big+.025*med+.012*fine)[...,None]; c=lerp(c,c*.80,(1-m)*.8); c=lerp(c,c*.75,pore*.4*m); h=m*2.4+m*(fine*.2+med*.15-pore*.8+Hh*.14); r=.62+.03*med
    a,b=flake(s+40,(.10,.065),(5,22),.6,.9*np.exp(-Y/.10)+.5*noise(s+44,2,5,1.4)); c,h=layer(c,h,a,solid('8f9a98')*(1+.03*med)[...,None],.3); c,h=layer(c,h,b,solid('7f7b73')*(1+.05*med+.06*fine)[...,None],.45); r+=.22*b
    e=noise(s+60,3,30,1.3)*.012; g=np.exp(-np.maximum(Y+e,0)/.06)+np.exp(-np.maximum(1-Y,0)/.010); c=lerp(c,c*A(.62,.58,.51),np.clip(g*.75,0,1))
    for y0,n,L,k in((0.,16,.30,.7),(0.,6,.62,.5)): bb,rm=runs(s+61+int(L*100),n,L,.0075,y0); bb=bb*sst(0,.004,Y); c=lerp(c,c*A(.68,.60,.50),bb*k); c=lerp(c,c*A(.62,.55,.45),rm*k*.6)
    q=sst(.2,1.2,noise(s+52,2,6,1.3))*np.exp(-(np.minimum(dx,dy)/1.1)**2); c=lerp(c,c*.62,q*.5); h-=q*.9; c,_=tides(c,s+70,[(1.0,1),(1.5,.8)],.4,(.80,.77,.70)); finish('PlantBlock',c,h,r)
def BigFloor():            # 32 studs a tile = one hall slab: saw cuts at its edge and middle, oil, drips, old wheel lanes, patched spots, dull puddle marks
    s=3300; med,fine,big=gen.nz(s); g=noise(s+4,200,420,.2); c=solid('6d6963')*(1+.05*big+.04*med+.03*fine)[...,None]; c=lerp(c,c*A(.74,.73,.71),sst(1.,1.6,g)*.7); c=lerp(c,c*1.16,sst(1.2,1.7,-g)*.5); h=noise(s+6,3,20,1.6)*.35+med*.12+fine*.10+np.abs(g)*.08
    row,col,fu,fv,dx,dy=grid(2,2); T=np.random.default_rng(s).normal(0,1,(2,2)).astype(np.float32)[row,col]; c*=(1+.035*T)[...,None]; j=1-sst(1.4,2.6,np.minimum(dx,dy)+noise(s+8,30,200,1.)*.4); r=.72+.05*med
    p,pt=patches(s+31,4,.04,.11); c=lerp(c,solid('75726d')*(1+.05*pt+.03*med+.03*fine)[...,None],p*.9); h=h*(1-.8*p)+p*(.4+.2*med); ed=np.abs(p-blur(p,3)); c*=(1-.35*ed)[...,None]
    oil=sst(.4,2.1,noise(s+20,5,26,1.3)+.35*noise(s+21,20,160,1.2)); c=lerp(c,c*A(.62,.60,.58),oil*.65); r-=.26*oil
    lane=np.exp(-((X-.30+.01*noise(s+7,2,8,1.4))/.05)**2)+np.exp(-((X-.52+.01*noise(s+9,2,8,1.4))/.05)**2); c=lerp(c,c*1.10,np.clip(lane*sst(-.4,1.2,noise(s+10,20,300,1.,ax=2.,ay=.25)),0,1)*.6); r-=.06*lane
    dr=np.zeros((N,N),np.float32); rr=np.random.default_rng(s+2)
    for _ in range(220):
        x,y=rr.random(2); R=rr.uniform(1.,6.5); d=np.hypot(((X-x+.5)%1)-.5,((Y-y+.5)%1)-.5)*N; dr=np.maximum(dr,(1-sst(R*.7,R,d))*rr.uniform(.3,1))
    c=lerp(c,c*.55,dr*.55); r-=.15*dr; pit=sst(2.6,2.95,noise(s+22,60,150,.4)); h-=pit*1.3; c=lerp(c,c*.55,pit*.7); ru=sst(1.2,2.4,noise(s+23,4,34,1.3)); c=lerp(c,c*A(1.02,.84,.68),ru*.55)
    c,h=gen.scuff(c,h,s+35,30,.35); c,h=gen.scuff(c,h,s+37,22,.45,True); h-=j*2.2; c=lerp(c,solid('2c2a28'),j*.8); cr=cracks(s+50,9,760,.32,.005,1.); c=lerp(c,c*.42,cr*.85); h-=cr*1.6
    wt=sst(1.0,1.7,noise(s+70,2,6,1.6)+.10*noise(s+71,10,90,1.2)); c=lerp(c,c*A(.70,.70,.69),wt*.6); r=r*(1-wt*.45); c,_=tides(c,s+72,[(1.0,1),(1.35,.8)],.55,(.78,.76,.72)); finish('BigFloor',c,h,r)
for f in sys.argv[1:]: globals()[f]()
