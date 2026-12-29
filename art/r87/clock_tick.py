# one dry wall-clock tick, made from nothing: two tiny clicks of the escapement through a few wood and brass resonances (own work)
import numpy as np, sys
from scipy.io import wavfile
sr=44100; n=int(.32*sr); t=np.arange(n)/sr; rng=np.random.default_rng(87)
def hit(at,g):
    x=np.zeros(n); u=np.clip(t-at,0,None); on=t>=at
    for f,d,a in [(410,38,.5),(930,60,.55),(1780,95,.8),(2950,130,.55),(4600,190,.3),(6900,260,.16)]: x+=a*np.sin(2*np.pi*f*u+f)*np.exp(-u*d)*on
    x+=rng.normal(0,1,n)*np.exp(-u*900)*on*.7
    return x*g*np.clip(u*4000,0,1)
x=hit(.004,1)+hit(.021,.32)
k=int(.011*sr); x[k:]+=.12*x[:-k]; k=int(.027*sr); x[k:]+=.06*x[:-k]
x*=np.clip((t[-1]-t)*30,0,1); x*=.8/np.abs(x).max()
wavfile.write(sys.argv[1],sr,(x*32767).astype(np.int16))
