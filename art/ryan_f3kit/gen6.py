import sys; _a=sys.argv[1:]; sys.argv=sys.argv[:1]
from gen3 import *
from gen import tilework
def RoofSlab():   # 30 studs a tile, seen from below: ribbed soffit bays, board marks, soot, long black mould fans, lime crust along the cracks
    s=3700; med,fine,big=gen.nz(s); rr=np.random.default_rng(s); row,col,fu,fv,dx,dy=grid(3,3); T=rr.normal(0,1,(3,3)).astype(np.float32)[row,col]; bd=np.floor(((X*3)%1)*10).astype(int)+col*10; Tb=rr.normal(0,1,30).astype(np.float32)[bd]
    gr=noise(s+3,40,400,.5,ax=.12,ay=1.6); c=solid('5f5d58')*(1+.05*T+.045*Tb+.06*big+.04*med+.03*fine+.025*gr)[...,None]; h=noise(s+6,3,20,1.6)*.5+med*.2+fine*.15+Tb*.45+gr*.12
    bl=np.exp(-((np.abs(((X*3)%1*10)%1-.5)-.5)*N/30/1.4)**2); h-=bl*.9; c=lerp(c,c*.78,bl*.6); pit=sst(2.2,2.7,noise(s+4,60,170,.4)); h-=pit*1.4; c=lerp(c,c*.55,pit*.6)
    d=np.minimum(dx,dy)+noise(s+8,10,90,1.2)*1.; j=np.exp(-(d/4.)**2); h-=j*2.8; c=lerp(c,c*.42,j*.75)
    so=sst(.2,1.9,noise(s+10,2,8,1.3)+.25*med); c=lerp(c,c*A(.52,.52,.53),so*.7)
    mo=sst(.75,1.9,noise(s+11,5,60,1.0)+.6*np.exp(-d/45)); c=lerp(c,solid('1f211f')*(1+.1*fine)[...,None],mo*.55)
    cr=cracks(s+50,14,900,.35,.006,1.2); c=lerp(c,c*.35,cr*.85); h-=cr*1.4; li=np.clip(blur(cr,7)*5,0,1)*sst(-.3,1.,noise(s+12,8,60,1.)); c=lerp(c,solid('a9a69b')*(1+.06*med)[...,None],li*.55); h+=li*.9
    ru=sst(1.1,2.2,noise(s+13,12,120,1.)); c=lerp(c,solid('5e412c')*(1+.1*med)[...,None],ru*.55); c,_=tides(c,s+72,[(.8,1),(1.2,.8)],.5,(.74,.71,.65)); finish('RoofSlab',c,h,.9-.04*so+.02*med)
def BedTile():    # 8 studs a tile: half-stud pool tile, off white gone green grey, dirty grout, lost glaze, silt and weed line
    s=3800; c,h,m,S,med,fine,big,T=tilework(s,16,'9fa79c','87958c','3f423b',1.9); r=.26*m+.8*(1-m)+.03*med; cz=cracks(s+9,70,60,.5,.03,.6)*m; c=lerp(c,c*.7,cz*.5)
    lo=(S<.020)*1.; c=lerp(c,solid('5d574b')*(1+.1*med+.08*fine)[...,None],lo*.95); h-=lo*1.7; r=lerp(r[...,None],np.full((N,N,1),.86,np.float32),lo)[...,0]
    al=sst(.3,1.9,noise(s+20,3,24,1.3)+.2*med); c=lerp(c,c*A(.70,.74,.58),al*.55); r+=.25*al*m
    li=sst(1.0,2.1,noise(s+21,8,110,1.)); c=lerp(c,solid('b0b0a2'),li*.4); r+=.2*li; b,rm=runs(s+61,14,.35,.010,.0); c=lerp(c,c*A(.60,.55,.42),b*.6); finish('BedTile',c,h,r)
def TideWall():   # 14 studs a tile: cast wall that stood in dirty water: silt bands, black slime low, lime beards
    s=3900; med,fine,big=gen.nz(s); row,col,fu,fv,dx,dy=grid(2,2); rr=np.random.default_rng(s); T=rr.normal(0,1,(2,2)).astype(np.float32)[row,col]; c=solid('77756c')*(1+.04*T+.05*big+.045*med+.03*fine)[...,None]; h=noise(s+6,3,20,1.5)*.6+med*.2+fine*.18
    pit=sst(1.9,2.5,noise(s+4,40,130,.5)); h-=pit*1.6; c=lerp(c,c*.55,pit*.6); j=np.exp(-((np.minimum(dx,dy)+noise(s+8,10,90,1.2)*.7)/2.8)**2); h-=j*2.2; c=lerp(c,c*.5,j*.7); r=.80+.03*med
    w=noise(s+15,3,26,1.3)*.010
    for k,y0 in enumerate((.12,.21,.34,.46,.63,.71,.86)):
        e=((Y+w-y0+.5)%1)-.5; f=rr.uniform(.35,.9); a=np.exp(-np.clip(-e,0,1)/.05)*(e<0); c=lerp(c,c*A(.80,.76,.66),a*.55*f); ln=np.exp(-(e/.0022)**2)*sst(-.8,.8,noise(s+16+k,10,200,1.)); c=lerp(c,solid('34312a'),ln*.75*f); h+=ln*.5
    sl=sst(.5,1.8,noise(s+22,4,60,1.2,ax=1.3,ay=.5)); c=lerp(c,solid('24261f')*(1+.1*med)[...,None],sl*.55); r-=.38*sl; h+=sl*.4
    b,rm=runs(s+61,16,.4,.009,.0); c=lerp(c,solid('aaa798'),b*.35); b,rm=runs(s+71,9,.5,.007,.3); c=lerp(c,c*A(.70,.48,.30),b*.7); finish('TideWall',c,h,r)
def PitFloor():   # 16 studs a tile: oil-soaked slab with a dull film, wiped paths, grit
    s=4000; med,fine,big=gen.nz(s); g=noise(s+4,150,400,.25); c=solid('57534c')*(1+.06*big+.05*med+.035*fine)[...,None]; c=lerp(c,c*.66,sst(1.,1.7,g)*.7); c=lerp(c,c*1.25,sst(1.3,1.9,-g)*.6); h=noise(s+6,4,26,1.4)*.6+med*.25+sst(1.,1.7,g)*.6+fine*.15; r=.78+.05*med
    oi=sst(.0,1.5,noise(s+20,3,18,1.4)+.25*noise(s+21,20,150,1.)); c=lerp(c,solid('1d1b18')*(1+.06*med)[...,None],oi*.62); r-=.45*oi; h=h*(1-.6*oi)
    ed=np.exp(-((oi-.5)/.16)**2); c=lerp(c,c*A(1.18,1.02,.80),ed*.25); cr=cracks(s+50,8,700,.4,.004,1.3); c=lerp(c,c*.4,cr*.8); h-=cr*1.6; ru=sst(1.2,2.3,noise(s+23,10,110,1.)); c=lerp(c,solid('5a3d28'),ru*.45); finish('PitFloor',c,h,r)
if __name__=='__main__':
    for f in _a: globals()[f]()
