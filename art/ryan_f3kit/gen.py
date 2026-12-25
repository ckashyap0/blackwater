import sys; from lib import *
# wall tiles are 16 studs: 1 stud = 1/16. Roblox anchors the tile at the top-left of the face, so v=0 is the ceiling line.
U=1/16
def nz(s): return noise(s+1,14,120,1.2),noise(s+2,140,700,.5),noise(s+3,3,9,1.2)
def ceilband(c,s,dep,tint,k=1.):
    """grime under the ceiling with an uneven lower edge; mirrored for .3 stud at the bottom so the tile closes"""
    e=noise(s,3,30,1.3)*.012; g=np.exp(-np.maximum(Y+e,0)/dep)+np.exp(-np.maximum(1-Y,0)/.012)
    return lerp(c,c*A(*tint),np.clip(g*k,0,1))
def wet(c,h,r,s,n,L,w,tint=(.70,.64,.55),k=.7,y0=0.):
    b,rm=runs(s,n,L,w,y0); c=lerp(c,c*A(*tint),b*k*.7); c=lerp(c,c*A(*tint)*.92,rm*k*.55); return c,h+rm*.15,r-.08*b
def plaster(s,base,under,cov=(.022,.012),npatch=2,tr=.3):
    med,fine,big=nz(s); trow=noise(s+4,10,90,1.4,ax=.5,ay=1.3)+noise(s+5,10,90,1.4,ax=1.3,ay=.5)
    c=solid(base)*(1+.022*big+.016*med+.012*fine)[...,None]; h=noise(s+6,3,16,1.8)*.8+trow*tr*.6+med*.1+fine*.10
    p,pt=patches(s+30,npatch,.09,.17,(.12,.6)); sw=noise(s+33,26,300,1.,ax=.4,ay=1.3); c=lerp(c,c*(.955+.025*sw+.03*pt)[...,None],p); h=h*(1-.5*p)+p*(.3+sw*.2); ed=np.abs(p-blur(p,3)); c*=(1-.16*ed)[...,None]
    a,b=flake(s+40,cov,(7,24),.6); c,h=layer(c,h,a,solid(base)*A(.90,.92,.95)*(1+.02*med)[...,None],.45); c,h=layer(c,h,b,solid(under)*(1+.05*fine+.04*med)[...,None],.8); h+=b*fine*.2
    cr=cracks(s+50,8,430,.35,.006,.8); c=lerp(c,c*.55,cr*.75); h-=cr*1.3
    return c,h,.62+.03*med+.25*b+.06*p
def TanPlaster():
    s=100; c,h,r=plaster(s,'b3a694','a39c91')
    c=ceilband(c,s+60,.16,(.80,.72,.62),.75); c,h,r=wet(c,h,r,s+61,13,.22,.010); c,h,r=wet(c,h,r,s+65,5,.42,.006,(.62,.56,.50),.6)
    c,_=tides(c,s+70,[(1.2,1),(1.6,.8)],.35); finish('TanPlaster',c,h,r)
def BoardPaint():
    s=200; med,fine,big=nz(s); nb=24; rr=np.random.default_rng(s); v=(Y*nb)%1; row=(Y*nb).astype(int)%nb; off=rr.normal(0,1,nb).astype(np.float32)[row]; sh=rr.integers(0,N,nb)[row]
    g=nd.map_coordinates(noise(s+8,30,420,.9,ax=.07,ay=1.),[yy,(xx+sh)%N],order=1,mode='grid-wrap')
    px=np.minimum(v,1-v)*N/nb+noise(s+10,10,110,1.2)*.5; bx=rr.random(nb).astype(np.float32)[row]; dj=np.abs(((X-bx+.5)%1)-.5)*N
    line=np.maximum(np.exp(-(px/1.6)**2)*(.5+.5*sst(-1,1,noise(s+11,4,24,1))),.8*np.exp(-(dj/1.4)**2))
    pit=sst(2.6,2.95,noise(s+12,60,150,.4)); h=off*.4+g*.18+fine*.08+med*.12-line*1.3-pit*1.2
    c=solid('a2a3a3')*(1+.010*off+.016*g+.02*big+.018*med+.01*fine)[...,None]; c=lerp(c,c*.80,line*.5); c=lerp(c,c*.7,pit*.6); r=.60+.03*med
    a,b=flake(s+40,(.042,.028),(7,24),.6); c,h=layer(c,h,a,solid('b4aa98')*(1+.02*med)[...,None],.35); c,h=layer(c,h,b,solid('86837d')*(1+.05*med+.05*fine+.03*g)[...,None],.55); r=r+.25*b
    c=ceilband(c,s+60,.10,(.78,.75,.70),.6); c,h,r=wet(c,h,r,s+61,11,.26,.008,(.70,.67,.61)); c,h,r=wet(c,h,r,s+66,4,.55,.005,(.60,.56,.50),.55)
    cr=cracks(s+50,5,380,.3,.004,.8); c=lerp(c,c*.55,cr*.75); h-=cr*1.2; finish('BoardPaint',c,h,r)
def BluePanel():
    s=300; med,fine,big=nz(s); rr=np.random.default_rng(s); npn=4; u=X*npn; col=np.floor(u).astype(int)%npn; dx=np.abs(((u+.5)%1)-.5)/npn*N   # px from strip centre
    ty=(rr.normal(0,1,npn)).astype(np.float32)[col]; peel=noise(s+4,120,420,.7)
    c=solid('8e9ba4')*(1+.018*ty+.016*big+.014*med+.010*fine)[...,None]; h=noise(s+6,2,7,1.8)*.9+peel*.10+med*.08; r=.50+.03*med+.02*ty
    hw=.115*U*N; st=1-sst(hw-1.5,hw+.5,dx); h+=st*2.2; c=lerp(c,solid('87939b')*(1+.02*med)[...,None],st*.8); sh=np.exp(-np.maximum(dx-hw,0)/4)*(1-st); c*=(1-.22*sh)[...,None]
    sy=np.abs(((Y*8)%1)-.5)/8*N; scr=(1-sst(2.6,3.8,np.hypot(dx,sy))); h-=scr*.9; c=lerp(c,c*.6,scr)
    rail=np.abs(Y-.5*U*8-4*U)*N  # horizontal joint at 8 studs, behind desks
    j=np.exp(-(rail/1.6)**2)*(1-st); h-=j*1.6; c=lerp(c,c*.62,j*.7)
    a,b=flake(s+40,(.012,.007),(5,16),.6); edge=np.exp(-np.maximum(dx-hw,0)/14); c,h=layer(c,h,a,solid('a9aeb0')*(1+.02*med)[...,None],.3); c,h=layer(c,h,b,solid('8d7d69')*(1+.05*fine)[...,None],.45); r+=.25*b
    c=ceilband(c,s+60,.22,(.86,.80,.69),.8); c,h,r=wet(c,h,r,s+61,6,.20,.008,(.74,.70,.62),.6)
    sc=cracks(s+51,14,120,.04,0,.6,ang=.15,ylim=(.45,.72)); c=lerp(c,c*1.15,sc*.35); rub=sst(.9,2.2,noise(s+53,4,40,1.2)+1.2*np.exp(-((Y-.66)/.07)**2)); c=lerp(c,c*A(.87,.86,.83),rub*.4); r-=.05*rub
    finish('BluePanel',c,h,r)
def Block():
    s=400; med,fine,big=nz(s); w=(noise(s+4,6,60,1.2)*.0003,noise(s+5,6,60,1.2)*.0003); row,col,fu,fv,dx,dy=grid(12,24,.5,w); rr=np.random.default_rng(s); T=rr.normal(0,1,(24,12)).astype(np.float32)[row,col]; Hh=rr.normal(0,1,(24,12)).astype(np.float32)[row,col]
    chip=np.clip(noise(s+6,20,200,1.)-1.6,0,1)*5; d=rrect(dx-3.2,dy-3.2,3)-chip; m=sst(0,5,d); pore=sst(1.9,2.6,noise(s+7,150,360,.3)); 
    c=solid('a9a7a2')*(1+.014*T+.022*big+.02*med+.012*fine)[...,None]; c=lerp(c,c*.86,(1-m)*.8); c=lerp(c,c*.72,pore*.55*m); h=m*2.6+m*(fine*.22+med*.15-pore*.9+Hh*.12); r=.66+.03*med
    a,b=flake(s+40,(.032,.020),(8,26),.6); c,h=layer(c,h,a,solid('b6ab97')*(1+.02*med)[...,None],.3); c,h=layer(c,h,b,solid('86847f')*(1+.05*med+.06*fine)[...,None],.4); r+=.22*b
    c=ceilband(c,s+60,.09,(.76,.73,.67),.6); c,h,r=wet(c,h,r,s+61,12,.18,.009,(.70,.66,.59)); c,h,r=wet(c,h,r,s+66,4,.45,.005,(.62,.58,.52),.55)
    # step crack along joints
    q=sst(.2,1.2,noise(s+52,2,6,1.3))*np.exp(-(np.minimum(dx,dy)/1.2)**2); c=lerp(c,c*.62,q*.5); h-=q*.9
    c,_=tides(c,s+70,[(1.3,1)],.35,(.82,.80,.75)); finish('Block',c,h,r)
def tilework(s,nx,base,alt,grout,cr=.35,jw=1.7,wearc=1.0):
    med,fine,big=nz(s); row,col,fu,fv,dx,dy=grid(nx,nx); rr=np.random.default_rng(s); q=lambda:rr.normal(0,1,(nx,nx)).astype(np.float32)[row,col]; S=rr.random((nx,nx)).astype(np.float32)[row,col]
    T,tx,ty=q(),q(),q(); chip=np.clip(noise(s+6,24,240,1.)-2.3,0,1)*9; d=rrect(dx-jw,dy-jw,2.)-chip; m=sst(0,2.2,d)
    c=solid(base)*(1+.028*T+.012*med+.018*big)[...,None]; c=lerp(c,solid(alt)*(1+.03*T+.02*med)[...,None],(S>.965)*1.)
    g=solid(grout)*(1+.06*med+.08*fine)[...,None]; c=lerp(c,c*.90,np.exp(-(np.maximum(d,0)/3.5)**2)); c=lerp(g,c,m)
    h=m*1.5+m*(noise(s+7,12,70,1.)*.10+(tx*(fu-.5)+ty*(fv-.5))*.45)+(1-m)*fine*.25
    return c,h,m,S,med,fine,big,T
def WallTile():
    s=500; c,h,m,S,med,fine,big,T=tilework(s,32,'b9b3a4','a9a18f','6c675f'); cz=cracks(s+9,90,60,.5,.03,.55)*m; c=lerp(c,c*.80,cz*.45); r=.24*m+.8*(1-m)+.03*med
    # lost glaze on a few tiles
    a,=flake(s+44,(.02,),(8,24),.6); a=a*m*(S<.35); c=lerp(c,solid('9c8f7e')*(1+.06*fine)[...,None],a*.9); h-=a*.7; r=r*(1-a)+.85*a
    tp=4*U; pc,ph,pr=plaster(s+1000,'aeaaa0','96928a',(.09,.055),1); e=Y-tp; cap=(np.abs(e+.18*U)<.18*U)*1.; k=(e<-.36*U)*1.
    bc=solid('8c8a83')*(1+.02*med)[...,None]; bx=np.minimum((X*32)%1,1-(X*32)%1)*64; bj=np.exp(-(bx/1.6)**2); bc=lerp(bc,bc*.6,bj*.7); u=np.clip((e+.36*U)/(.36*U),0,1)
    c=lerp(c,pc,k); h=h*(1-k)+(ph-1.)*k; r=r*(1-k)+pr*k; c=lerp(c,bc,cap); h=h*(1-cap)+cap*(1.2+2.2*np.sin(np.pi*u)-bj*.8); r=r*(1-cap)+.3*cap
    c*=(1-.25*np.exp(-np.maximum(e,0)/.004)*(e>0))[...,None]
    c=ceilband(c,s+60,.07,(.74,.70,.62),.7); c,h,r=wet(c,h,r,s+61,12,.14,.009,(.66,.60,.50),.7); c,h,r=wet(c,h,r,s+66,9,.30,.004,(.70,.62,.50),.6,y0=tp)
    soap=sst(.5,2.,noise(s+68,4,50,1.2)); c=lerp(c,c*A(.90,.88,.83),soap*.35); r=r+.18*soap*m; finish('WallTile',c,h,r)
def CastConcrete():
    s=600; med,fine,big=nz(s); pit=np.maximum(sst(2.5,2.9,noise(s+4,60,150,.4)),.6*sst(2.9,3.2,noise(s+5,150,330,.3))); rr=np.random.default_rng(s)
    row,col,fu,fv,dx,dy=grid(2,4); T=rr.normal(0,1,(4,2)).astype(np.float32)[row,col]; ply=noise(s+7,20,300,1.,ax=.08,ay=1.)
    c=solid('8c8a87')*(1+.022*T+.03*big+.03*med+.022*fine+.012*ply)[...,None]; h=noise(s+6,3,20,1.6)*.6+med*.14+fine*.14+T*.3+ply*.07-pit*1.4; c=lerp(c,c*.55,pit*.75)
    j=np.exp(-((np.minimum(dx,dy)+noise(s+8,10,100,1.2)*.5)/1.7)**2); fin=sst(.8,1.6,noise(s+9,6,30,1.)); h+=j*(fin*3.2-1.6); c=lerp(c,c*(.66+.4*fin)[...,None],j*.7)
    st=np.zeros((N,N),np.float32);lm=st.copy(); wob=noise(s+40,2,10,1.4)*.002
    for i,ty in enumerate((.0625,.1875,.3125,.4375,.5625,.6875,.8125,.9375)):
        for k,tx in enumerate((.125,.375,.625,.875)):
            if i%2==0: continue
            ddx=((X-tx+.5)%1)-.5;ddy=Y-ty;d=np.hypot(ddx,ddy)*N;ho=1-sst(8,9.5,d);h+=-ho*3+np.exp(-((d-11)/2)**2)*.4;c=lerp(c,c*(.55 if rr.random()<.7 else .85),ho*.85)
            l=rr.uniform(.05,.30);dn=Y-ty;W=.0045*(1+1.6*np.clip(dn/l,0,1));a=np.exp(-((ddx+wob*np.clip(dn/.04,0,1))/W)**2)*(1-sst(.2,1,dn/l))*(dn>0)*rr.uniform(.2,1)
            if rr.random()<.35: lm+=a
            else: st+=a
    gg=.6+.4*sst(-1,1,noise(s+41,12,300,.8,ax=1.5,ay=.1)); c=lerp(c,c*A(.72,.68,.61),np.clip(st*gg,0,1)*.7); c=lerp(c,solid('aeaca6'),np.clip(lm*gg,0,1)*.45)
    c=ceilband(c,s+60,.08,(.78,.76,.72),.6); c,h,r=wet(c,h,.86+.03*med,s+61,12,.30,.010,(.72,.70,.66)); lb,_=runs(s+66,6,.35,.007); c=lerp(c,solid('b1afa9'),lb*.35)
    cr=cracks(s+50,6,480,.3,.004,.9); c=lerp(c,c*.5,cr*.8); h-=cr*1.4; c,_=tides(c,s+70,[(.9,1),(1.4,.8)],.4,(.84,.82,.78)); finish('CastConcrete',c,h,r)
def OfficePaper():
    s=700; med,fine,big=nz(s); n=8; u=X*n; col=np.floor(u).astype(int)%n; rr=np.random.default_rng(s); T=rr.normal(0,1,n).astype(np.float32)[col]; dx=np.abs(((u+.5)%1)-.5)/n*N
    th=noise(s+4,190,460,.2,ax=.06,ay=1.)+noise(s+5,190,460,.2,ax=1.,ay=.06); slub=np.maximum(sst(1.9,3.,noise(s+7,90,240,.4,ax=.10,ay=1.)),sst(1.9,3.,noise(s+8,90,240,.4,ax=1.,ay=.10)))
    c=solid('9b8d7b')*(1+.018*T+.022*big+.016*med+.030*th)[...,None]; c=lerp(c,c*1.13,slub*.5); h=noise(s+6,3,14,1.7)*.5+th*.20+slub*.35
    j=np.exp(-(dx/1.1)**2)*(.5+.5*sst(-.5,1,noise(s+9,5,30,1.,ax=.3,ay=1.))); c=lerp(c,c*.62,j*.7); h-=j*.8
    lift=sst(1.0,1.6,noise(s+10,5,18,1.2))*np.exp(-(dx/9)**2)*(((u+.5)%1)>.5); h+=lift*2.2; c=lerp(c,c*1.10,lift*.5)
    bub=sst(1.7,2.6,noise(s+11,10,26,1.)); h+=bub*1.5
    a,=flake(s+40,(.010,),(4,14),.6); c,h=layer(c,h,a,solid('b3aca0')*(1+.03*med+.03*fine)[...,None],.6,.7); r=.58+.03*med+.25*a
    c=ceilband(c,s+60,.24,(.78,.69,.58),.75); c,h,r=wet(c,h,r,s+61,7,.24,.012,(.70,.62,.52),.6); c,_=tides(c,s+70,[(1.1,1),(1.5,.8)],.5,(.78,.71,.62)); finish('OfficePaper',c,h,r)
# --- dados: tile 13.8 studs, three 4.6-stud strips; v 0 = top edge, 1 = skirting
def dado(name,s,paint,under,plast,k=1.,amb=.03):
    med,fine,big=nz(s); v=(Y*3)%1; br=noise(s+4,50,460,.8,ax=.25,ay=1.); wear=1.1*np.exp(-((v-.30)/.09)**2)+1.7*sst(.80,1.,v)-.4*np.exp(-(v/.06)**2)
    a,b=flake(s+40,(.050*k,.022*k),(10,34),.7,.75*wear)
    c=solid(paint)*(1+.03*big+.022*med+.012*fine)[...,None]; h=noise(s+6,4,24,1.6)*.6+br*.10+fine*.05
    c,h=layer(c,h,a,solid(under)*(1+.03*med)[...,None],.45); c,h=layer(c,h,b,solid(plast)*(1+.05*fine+.05*med)[...,None],.75); h+=b*fine*.2
    r=.36+.03*med+.02*big; pol=np.exp(-((v-.30)/.10)**2)*sst(-.6,1.4,noise(s+20,5,60,1.2)); c=lerp(c,c*1.14+amb*.4,pol*.45*(1-b)); r-=.06*pol
    hz=cracks(s+51,34,230,.02,0,.7,ang=0.); band=np.exp(-((v-.34)/.13)**2); c=lerp(c,c*1.3+amb,hz*band*.6); h-=hz*band*.4
    ft=sst(.74,.92,v+.03*noise(s+21,8,60,1.2)); mark=np.maximum(cracks(s+52,60,90,.05,0,.9,ang=.35),cracks(s+53,60,80,.05,0,.9,ang=2.8)); c=lerp(c,solid('1d1b1a'),mark*ft*.65)
    mop=sst(.86,1.,v+.018*noise(s+22,6,50,1.2)); c=lerp(c,solid('4c4640')*(1+.05*med)[...,None],mop*.55); r+=.22*mop
    b2,rm=[np.maximum.reduce([np.roll(q,int(i*N/3),0)*((Y*3).astype(int)==i) for i in range(3)]) for q in runs(s+61,12,.10,.005)]; c=lerp(c,c*A(.80,.77,.72)+.012,np.clip(b2*.5+rm*.5,0,1)*.6)
    tp=np.exp(-(v/.010)**2); c=lerp(c,c*1.18+.02,tp*.4); h-=tp*.8
    r=r*(1-b)+.88*b; finish(name,c,h,r)
def DadoBrown(): dado('DadoBrown',800,'4b3a30','6b5e51','857c70')
def DadoNavy(): dado('DadoNavy',900,'303b49','566069','807c77')
def DadoGrey(): dado('DadoGrey',1000,'7f8080','918d86','827e78',.9)
def DadoTile():
    s=1100; nx=28; med,fine,big=nz(s); v=(Y*3)%1; ry=9; vv=v*4.6/.5; row=np.floor(vv).astype(int); fv=vv-row; u=X*nx; col=np.floor(u).astype(int)%nx; fu=u-np.floor(u); st=(Y*3).astype(int)
    P=.5/13.8*N; dx=(.5-np.abs(fu-.5))*N/nx; dy=(.5-np.abs(fv-.5))*P; rr=np.random.default_rng(s); sh=(30,nx); q=lambda:rr.normal(0,1,sh).astype(np.float32)[row+st*10,col]; S=rr.random(sh).astype(np.float32)[row+st*10,col]
    T,tx,ty=q(),q(),q(); d=rrect(dx-1.7,dy-1.7,2.)-np.clip(noise(s+6,24,240,1.)-2.1+.8*sst(.75,1,v),0,1)*9; m=sst(0,2.2,d)
    c=solid('6b7a86')*(1+.035*T+.014*med+.02*big)[...,None]; c=lerp(c,solid('7c8890'),(S>.95)*1.); base=(row>=8)*1.; c=lerp(c,solid('2f3032')*(1+.05*T)[...,None],base); capr=(row==0)*1.; c=lerp(c,solid('4b545c')*(1+.04*T)[...,None],capr)
    c=lerp(c,c*.88,np.exp(-(np.maximum(d,0)/3.5)**2)); c=lerp(solid('5f5a53')*(1+.06*med+.08*fine)[...,None],c,m); h=m*1.5+m*(noise(s+7,12,70,1.)*.1+(tx*(fu-.5)+ty*(fv-.5))*.45); cz=cracks(s+9,110,60,.5,.03,.55)*m; c=lerp(c,c*1.2,cz*.3)
    r=.24*m+.8*(1-m); mop=sst(.70,1.,v+.03*noise(s+22,6,50,1.2)); c=lerp(c,solid('57514a'),mop*.32); lime=sst(.9,2.2,noise(s+23,4,60,1.2)+.8*mop); c=lerp(c,solid('9b9891'),lime*.16); r+=.2*lime+.15*mop
    finish('DadoTile',c,h,r)
# --- floors (16 studs)
def flbase(s,base,ag=.6):
    med,fine,big=nz(s); g=noise(s+4,140,300,.2); c=solid(base)*(1+.03*big+.035*med+.03*fine)[...,None]; c=lerp(c,c*A(.72,.71,.69),sst(1.,1.6,g)*ag); c=lerp(c,c*1.18,sst(1.2,1.7,-g)*ag*.8); return c,noise(s+6,3,20,1.6)*.35+med*.12+fine*.10+np.abs(g)*.10,med,fine,big
def scuff(c,h,s,n=26,k=.4,dark=False):
    q=np.maximum(cracks(s,n,170,.06,0,.7,ang=.3),cracks(s+1,n,150,.06,0,.7,ang=2.)); return lerp(c,(c*.45 if dark else c*1.18+.01),q*k),h-q*.2
def HallFloor():
    s=1200; conc,h,med,fine,big=flbase(s,'7a7670'); lane=np.exp(-((Y-.5+.012*noise(s+7,2,8,1.4))/.20)**2); wall=np.exp(-np.minimum(Y,1-Y)/.045)
    c=solid('5f6063')*(1+.022*big+.018*med+.010*fine)[...,None]; a,b=flake(s+40,(.17,.11),(9,30),.6,1.5*lane-.3*wall); c,h=layer(c,h,a,solid('6e6a63')*(1+.03*med)[...,None],.3); c,h=layer(c,h,b,conc*.95,.45)
    rub=sst(.2,1.5,noise(s+30,30,400,.8,ax=.35,ay=1.)+1.3*lane-.5)*(1-b); c=lerp(c,conc*.98,rub*.42); r=.50+.03*med; r=(r-.06*rub)*(1-b)+(.70+.04*med)*b
    p,pt=patches(s+31,2,.06,.12,(.15,.85)); c=lerp(c,solid('686764')*(1+.03*pt+.03*med+.03*fine)[...,None],p*.9); h=h*(1-.7*p)+p*.35; ed=np.abs(p-blur(p,3)); c*=(1-.3*ed)[...,None]; r=r*(1-p)+.78*p
    c,h=scuff(c,h,s+35); c,h=scuff(c,h,s+37,20,.5,True); wh=cracks(s+39,7,1500,.012,0,.8,ang=0.,ylim=(.33,.67)); c=lerp(c,c*.62,wh*.45)
    g=np.clip(wall*(1.05+.3*noise(s+38,4,60,1.2)),0,1); c=lerp(c,solid('3c3834')*(1+.08*med)[...,None],g*.62); r+=.22*g; h+=g*fine*.15
    cr=cracks(s+50,5,600,.3,.004,1.); c=lerp(c,c*.45,cr*.85); h-=cr*1.5; c,_=tides(c,s+70,[(1.1,1),(1.5,.9)],.45,(.80,.78,.74)); finish('HallFloor',c,h,r)
def PlantFloor():
    s=1300; c,h,med,fine,big=flbase(s,'716e69',.75); row,col,fu,fv,dx,dy=grid(2,2); j=1-sst(1.6,2.8,np.minimum(dx,dy)+noise(s+8,30,200,1.)*.4); r=.74+.05*med
    p,pt=patches(s+31,3,.05,.12); c=lerp(c,solid('757370')*(1+.04*pt+.03*med+.03*fine)[...,None],p*.9); h=h*(1-.8*p)+p*(.4+.2*med); ed=np.abs(p-blur(p,3)); c*=(1-.35*ed)[...,None]
    oil=sst(.5,2.2,noise(s+20,9,34,1.2)+.35*noise(s+21,20,160,1.2)); c=lerp(c,c*A(.68,.66,.64),oil*.55); r-=.22*oil
    dr=np.zeros((N,N),np.float32); rr=np.random.default_rng(s)
    for _ in range(150):
        x,y=rr.normal(.5,.3,2)%1; R=rr.uniform(1.2,8); d=np.hypot(((X-x+.5)%1)-.5,((Y-y+.5)%1)-.5)*N; dr=np.maximum(dr,(1-sst(R*.7,R,d))*rr.uniform(.3,1))
    c=lerp(c,c*.55,dr*.55); r-=.15*dr; pit=sst(2.6,2.95,noise(s+22,60,150,.4)); h-=pit*1.3; c=lerp(c,c*.55,pit*.7)
    ru=sst(1.4,2.4,noise(s+23,5,40,1.2)); c=lerp(c,c*A(1.02,.88,.76),ru*.40); c,h=scuff(c,h,s+35,24,.35); h-=j*2.2; c=lerp(c,solid('2c2a28'),j*.8)
    cr=cracks(s+50,7,620,.32,.005,1.); c=lerp(c,c*.42,cr*.85); h-=cr*1.6; c,_=tides(c,s+70,[(.8,1),(1.3,.9)],.45,(.80,.78,.75)); finish('PlantFloor',c,h,r)
def RaisedFloor():
    s=1400; med,fine,big=nz(s); n=8; row,col,fu,fv,dx,dy=grid(n,n); rr=np.random.default_rng(s); q=lambda:rr.normal(0,1,(n,n)).astype(np.float32)[row,col]; T,tx,ty,H=q(),q(),q(),q(); d=np.minimum(dx,dy)
    sp=noise(s+4,160,420,.1); c=solid('85878a')*(1+.030*T+.016*big+.018*med)[...,None]; c=lerp(c,c*.72,sst(1.1,1.8,sp)*.55); c=lerp(c,c*1.16,sst(1.3,1.9,-sp)*.5)
    old=((rr.random((n,n))>.95)[row,col])*1.; c=lerp(c,c*A(.93,.91,.88),old); h=H*.35+(tx*(fu-.5)+ty*(fv-.5))*1.2+med*.05+sp*.03; r=.38+.03*med+.03*T
    pf=np.zeros((n,n));pf[1,5]=pf[4,2]=pf[6,6]=1; pf=pf[row,col]; k=11; ddx=((fu*k)%1-.5)/k/n*N; ddy=((fv*k)%1-.5)/k/n*N; ho=(1-sst(3.4,4.6,np.hypot(ddx,ddy)))*pf*(d>22); c=lerp(c,solid('141414'),ho*.95); h-=ho*2.2
    tr=(1-sst(5.,6.,d)); c=lerp(c,solid('2b2b2c')*(1+.06*med)[...,None],tr*.9); g=1-sst(1.,2.2,d); h-=g*2.4; c=lerp(c,solid('0f0f0f'),g*.8)
    wr=sst(.2,1.8,noise(s+20,3,14,1.2)+.3*med); c=lerp(c,c*A(.86,.85,.83),wr*.5); r+=.12*wr; c,h=scuff(c,h,s+35,40,.4,True); c,h=scuff(c,h,s+37,22,.35)
    dust=np.exp(-d/16)*(.6+.4*sst(-1,1,med)); c=lerp(c,solid('5b5751'),dust*.32*(1-tr)); finish('RaisedFloor',c,h,r)
def VinylTile():
    s=1500; med,fine,big=nz(s); n=16; row,col,fu,fv,dx,dy=grid(n,n); rr=np.random.default_rng(s); q=lambda:rr.normal(0,1,(n,n)).astype(np.float32)[row,col]; T,tx,ty,H=q(),q(),q(),q(); d=np.minimum(dx,dy); S=rr.random((n,n)).astype(np.float32)[row,col]
    f1=noise(s+4,20,260,.9,ax=.3,ay=1.);f2=noise(s+5,20,260,.9,ax=1.,ay=.3); mb=np.where((row+col)%2==0,f1,f2); c=solid('74787d')*(1+.028*T+.018*big)[...,None]; c=lerp(c,solid('8f9396'),sst(.6,2.,mb)*.55); c=lerp(c,solid('585c61'),sst(.7,2.,-mb)*.5)
    c=lerp(c,c*A(.88,.87,.86),(S>.94)*1.); c=lerp(c,c*A(1.06,1.03,.97),(S<.05)*1.); h=H*.18+(tx*(fu-.5)+ty*(fv-.5))*.5+med*.05; r=.36+.02*med+.02*T
    chip=np.clip(noise(s+6,24,240,1.)-2.2,0,1)*12; g=1-sst(.5,1.8,d-chip); c=lerp(c,solid('35322e')*(1+.08*med)[...,None],g*.8); h-=g*1.
    wr=sst(.1,2.,noise(s+20,6,24,1.2)+.3*med); c=lerp(c,c*A(.90,.87,.81),wr*.55); r+=.18*wr; c,h=scuff(c,h,s+35,44,.45,True); c,h=scuff(c,h,s+37,24,.3); dt=np.exp(-d/7); c=lerp(c,c*.78,dt*.4*wr)
    c,_=tides(c,s+70,[(1.2,1)],.4,(.82,.78,.70)); finish('VinylTile',c,h,r)
def LinoBrown():
    s=1600; med,fine,big=nz(s); u=X*2; dx=np.abs(((u+.5)%1)-.5)/2*N; sd=(np.floor(u).astype(int)%2)*2-1; j1=noise(s+4,12,320,.9,ax=1.,ay=.10); j2=noise(s+5,30,420,.7,ax=1.,ay=.16)
    c=solid('5e4c40')*(1+.014*sd+.03*big+.014*med)[...,None]; c=lerp(c,solid('7a6554'),sst(.3,2.,j1)*.6); c=lerp(c,solid('43362e'),sst(.4,2.,-j2)*.55); h=noise(s+6,3,14,1.7)*.5+j2*.05+fine*.05; r=.42+.02*med
    wr=sst(0,2.,noise(s+20,6,26,1.2)+.35*med); c=lerp(c,solid('6f6054')*(1+.02*j2+.02*fine)[...,None],wr*.36); r+=.16*wr
    a,=flake(s+40,(.008,),(5,16),.6); c,h=layer(c,h,a,solid('3b322b')*(1+.10*fine)[...,None],.7); r+=.3*a; g=np.exp(-(dx/1.5)**2); c=lerp(c,solid('241e1a'),g*.75); h-=g*1.1; ds=np.exp(-dx/9); c=lerp(c,c*.8,ds*.45); curl=np.exp(-((dx-7)/6)**2)*sst(.8,1.6,noise(s+9,4,12,1.2,ax=.2,ay=1.)); h+=curl*1.3
    c,h=scuff(c,h,s+35,40,.4,True); c,h=scuff(c,h,s+37,26,.35); c,_=tides(c,s+70,[(1.2,1),(1.6,.8)],.45,(.80,.77,.73)); finish('LinoBrown',c,h,r)
def QuarryTile():
    s=1700; c,h,m,S,med,fine,big,T=tilework(s,32,'8b8175','75695e','3f3b37',jw=2.2); rr=np.random.default_rng(s); c*=(1+.035*T)[...,None]; c=lerp(c,c*.93,sst(.5,1.5,noise(s+8,150,400,.3))*.6*m); h+=m*fine*.12; r=.52*m+.85*(1-m)+.03*med
    wr=sst(.1,2.,noise(s+20,6,24,1.2)+.35*med); c=lerp(c,c*A(.84,.82,.79),wr*.55); r+=.10*wr; lime=sst(1.,2.3,noise(s+23,4,60,1.2)); c=lerp(c,solid('a09b92'),lime*.22); c,h=scuff(c,h,s+35,30,.35,True)
    cr=cracks(s+50,6,420,.25,.004,1.)*m; c=lerp(c,c*.5,cr*.8); h-=cr; c,_=tides(c,s+70,[(1.,1),(1.5,.8)],.45,(.80,.76,.70)); finish('QuarryTile',c,h,r)
# --- ceilings (16 studs)
def FibreCeiling():
    s=1800; med,fine,big=nz(s); n=8; row,col,fu,fv,dx,dy=grid(n,n); rr=np.random.default_rng(s); q=lambda:rr.normal(0,1,(n,n)).astype(np.float32)[row,col]; T,tx,ty,H=q(),q(),q(),q(); d=np.minimum(dx,dy)
    rot=(rr.random((n,n))>.5)[row,col]; f1=noise(s+4,40,260,.5,ax=.45,ay=1.);f2=noise(s+5,40,260,.5,ax=1.,ay=.45); fi=np.where(rot,f1,f2); fis=sst(1.45,1.95,fi); pin=sst(1.9,2.4,noise(s+7,230,520,.1)); 
    c=solid('aaa69d')*(1+.028*T+.016*big+.014*med+.015*fine)[...,None]; c=lerp(c,c*.46,np.maximum(fis,.8*pin)*.8); h=(tx*(fu-.5)+ty*(fv-.5))*1.6+H*.4+fine*.12-fis*1.8-pin*.8
    # leaks: rings that start inside single tiles and stop at the grid
    w=noise(s+20,6,60,1.3); br=np.zeros((N,N),np.float32); ring=br.copy()
    for i,(a,b,R) in enumerate(((1.3,1.7,.075),(5.6,2.3,.055),(3.2,5.4,.085),(6.7,6.6,.06),(.4,4.6,.045),(4.4,7.5,.05))):
        d0=np.hypot(((X-a/n+.5)%1)-.5,((Y-b/n+.5)%1)-.5)*(1+.16*w); keep=((np.floor(row)+col*3+i)%4!=0)*1.
        for f,kk in((1,1.),(.66,.7),(.4,.55)): ring=np.maximum(ring,np.exp(-np.maximum(R*f-d0,0)/.006)*(d0<R*f)*kk*(.35+.65*keep)); 
        br=np.maximum(br,(1-sst(R*.3,R,d0))*(.35+.65*keep))
    c=lerp(c,c*A(.80,.68,.52),np.clip(br*.32+ring*.55,0,1)*.72); sag=br*np.clip(d/60,0,1); h-=sag*1.2
    new=((rr.random((n,n))>.955)[row,col])*1.; c=lerp(c,c*1.045,new); 
    e=.085*U*N; bar=1-sst(e-1,e+.4,d); sh=np.exp(-np.maximum(d-e,0)/5)*(1-bar); c*=(1-.30*sh)[...,None]; ru=sst(.7,1.9,noise(s+21,10,140,1.)); bc=lerp(solid('989690'),solid('75604e'),ru*.55); c=lerp(c,bc,bar); h=h*(1-bar)+bar*2.4; r=.92*(1-bar)+.5*bar
    c=lerp(c,c*A(.90,.86,.78),sst(0,2,noise(s+22,2,7,1.3))*.5); finish('FibreCeiling',c,h,r)
def PaintedSoffit():
    s=1900; med,fine,big=nz(s); nb=24; rr=np.random.default_rng(s); v=(Y*nb)%1; row=(Y*nb).astype(int)%nb; off=rr.normal(0,1,nb).astype(np.float32)[row]; px=np.minimum(v,1-v)*N/nb+noise(s+10,10,110,1.2)*.5; line=np.exp(-(px/1.7)**2)*(.5+.5*sst(-1,1,noise(s+11,4,24,1)))
    g=noise(s+8,30,420,.9,ax=.07,ay=1.); h=off*.4+g*.22+med*.12+fine*.1-line*1.2; c=solid('96948f')*(1+.014*off+.014*g+.025*big+.02*med+.014*fine)[...,None]; c=lerp(c,c*.75,line*.5)
    c,_=tides(c,s+70,[(.7,1),(1.1,.9),(1.6,.8)],.5,(.80,.74,.66),4,11); a,b=flake(s+40,(.09,.065),(8,26),.55); c,h=layer(c,h,a,solid('a6a39c')*(1+.02*med)[...,None],.35,.5); c,h=layer(c,h,b,solid('807d78')*(1+.05*med+.05*fine)[...,None],.6,.5)
    cr=cracks(s+50,6,520,.3,.005,.9); ef=np.clip(blur(cr,5)*5,0,1); c=lerp(c,solid('b3b0a9'),ef*.35); c=lerp(c,c*.5,cr*.8); h+=ef*.3-cr*1.4; finish('PaintedSoffit',c,h,.86+.03*med)
def SprayedSoffit():
    s=2000; med,fine,big=nz(s); l1=noise(s+4,40,130,.6);l2=noise(s+5,110,330,.4); lump=np.abs(l1)*.9+np.abs(l2)*.55+.4*l1; h=lump*1.5+noise(s+6,3,14,1.6)*.8+fine*.25
    c=solid('807d79')*(1+.07*np.clip(lump-1,-1,1.5)+.03*big+.03*med+.03*fine)[...,None]; soot=sst(.2,2.2,noise(s+20,7,30,1.2)+.25*med); c=lerp(c,c*A(.78,.77,.76),soot*.5)
    c,_=tides(c,s+70,[(.9,1),(1.4,.9)],.45,(.80,.75,.68),6,14); a,=flake(s+40,(.045,),(4,14),.5); c,h=layer(c,h,a,solid('6d6a66')*(1+.05*med+.05*fine)[...,None],2.2,.3); h=np.where(a>.5,h*.5+.2,h); h=blur(h,.8); finish('SprayedSoffit',c,h,.95,.45)
if __name__=='__main__':
    for k in sys.argv[1:]: globals()[k]()
