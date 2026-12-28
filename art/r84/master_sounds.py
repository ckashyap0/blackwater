import glob,os,numpy as np
from scipy.io import wavfile
from scipy.signal import butter,sosfilt,sosfiltfilt
SR=48000
F={os.path.basename(f)[:-4]:f for f in glob.glob('/tmp/snd/z*/**/*.wav',recursive=True)}
def load(n):
    sr,x=wavfile.read(F[n]);assert sr==SR;x=x.astype(float)/32768
    return x if x.ndim==1 else x.mean(1)
def band(x,lo,hi):
    s=butter(2,[lo,hi],'band',fs=SR,output='sos');return sosfiltfilt(s,x)
def high(x,f):return sosfiltfilt(butter(2,f,'high',fs=SR,output='sos'),x)
def low(x,f):return sosfiltfilt(butter(2,f,'low',fs=SR,output='sos'),x)
def excite(x,amt):
    # new upper harmonics from the voice itself (a real scream has its weight at 2 to 5 kHz)
    b=band(x,700,3200);b/=abs(b).max()+1e-9
    h=np.tanh(4*b)-b*1.0;h=band(h,2000,7500);h/=abs(h).max()+1e-9
    return x/abs(x).max()+amt*h
def loud(x,ms):
    w=min(len(x),int(ms*SR/1000));return np.sqrt(np.convolve(x**2,np.ones(w)/w,'valid').max())
def master(x,ms,target,ceil=.89):
    x=high(x,35)
    for _ in range(6):
        x=x*target/loud(x,ms)
        # soft knee limiter
        k=.6*ceil;a=abs(x);y=np.where(a>k,np.sign(x)*(k+(ceil-k)*np.tanh((a-k)/(ceil-k))),x);x=y
    n=int(.004*SR);m=int(.02*SR)
    x=x.copy();x[:int(.0015*SR)]*=np.linspace(0,1,int(.0015*SR));x[-m:]*=np.linspace(1,0,m)
    return x
G={ # sheet: [(pool, prefix, n, ms, target, treatment)]
 'steps':[('swalk','step_walk_concrete',6,40,.30,None),('sjog','step_jog_concrete',6,40,.30,None),('srun','step_run_concrete',8,40,.32,None),('smetal','step_run_metal',8,50,.28,None),('swet','step_wet',6,50,.28,None),('hand','crawl_hand',6,40,.30,None),('cloth','crawl_drag',4,150,.2,None)],
 'nails':[('nailm','scratch_metal',5,250,.2,.25),('nailw','scratch_wall',4,250,.2,None),('nailf','scratch_fast',3,250,.22,.25),('tap','nails_tap',3,60,.26,None),('pipe','pipe_grab',4,60,.28,None),('slam','door_slam_metal',3,100,.3,None)],
 'voice':[('face','scream_face',4,250,.27,.55),('afar','scream_far',3,300,.2,.15),('chase','scream_chase',3,250,.26,.5),('bark','shriek_short',4,150,.27,.55),('abreath','breath_close',4,300,.17,None),('hum','hum',2,400,.17,None),('roarc','roar_catch',2,250,.28,.4)],
 'fx':[('sting','sting_hit',5,200,.28,.3),('string','sting_violin',3,250,.2,.2),('riser','riser',3,400,.24,None),('gone','vanish',4,150,.27,None),('come','appear',3,150,.27,None),('alarm','hide_alarm',2,300,.24,None),('groan','plant_groan',5,400,.17,None),('knock','pipe_knock',4,150,.2,None)],
}
import json
out={}
os.makedirs('/mnt/user-data/outputs/snd',exist_ok=True)
for sheet,L in G.items():
    buf=[np.zeros(int(.1*SR))];pos=.1
    for pool,pre,n,ms,t,tr in L:
        for i in range(1,n+1):
            x=load(f'{pre}_{i:02d}')
            on=np.argmax(abs(x)>.02*abs(x).max());x=x[max(0,on-48):]
            if tr:x=excite(x,tr)
            if pool in('swalk','sjog','srun'):x=x+.35*high(x,1800) # the contact click carries on a phone
            x=master(x,ms,t)
            out[f'{pool}{i}']=[sheet,round(pos,4),round(len(x)/SR,3),round(float(abs(x).max()),3),round(loud(x,ms),3)]
            buf+= [x,np.zeros(int(.35*SR))];pos=sum(map(len,buf))/SR
    y=np.concatenate(buf);wavfile.write(f'/mnt/user-data/outputs/snd/bw_marty_{sheet}.wav',SR,(y*32767).astype(np.int16));print(sheet,round(len(y)/SR,1),'s',abs(y).max())
json.dump(out,open('/tmp/snd/takes.json','w'))
for k in('swalk1','srun3','smetal5','face1','face3','bark2','nailm1','sting1','gone1','groan2'):print(k,out[k])
