# the two talk portraits: photographs of our own models in the game under one dim lamp, cut out of the black and brought down
import numpy as np, sys
from PIL import Image, ImageFilter
from scipy import ndimage as nd
def cut(src,cx,top,size,out,gain,gamma=0):
    a=np.asarray(Image.open(src).convert('RGB')).astype(float)[top:top+size, cx-size//2:cx-size//2+size]/255
    lum=nd.gaussian_filter(a.max(2),.8)
    lab,_=nd.label(lum<.022)
    edge=set(lab[0])|set(lab[:,0])|set(lab[:,-1]); edge.discard(0)
    mask=nd.binary_fill_holes(~np.isin(lab,list(edge)))
    mask=nd.binary_opening(mask,iterations=2)
    al=nd.gaussian_filter(mask.astype(float),1.1)
    al=np.clip((al-.35)/.5,0,1)
    g=a.mean(2,keepdims=True); c=g+(a-g)*.8; c*=np.array([.97,1,1.05])*gain
    if gamma: c=np.clip(g+(a-g)*.72,0,1)**gamma*np.array([.95,1,1.07])*gain # (Marty was shot too hot: contrast instead of a knee)
    else: c=c/(1+np.clip(c-.45,0,9)*.75) # the lit side of the face comes down the most
    yy=np.linspace(0,1,size)[:,None,None]; c*=1-.28*np.clip((yy-.72)/.28,0,1)
    Image.fromarray((np.dstack([np.clip(c,0,1),al])*255).astype(np.uint8),'RGBA').resize((512,512),Image.LANCZOS).save(out)
if __name__=='__main__': cut(sys.argv[1],int(sys.argv[2]),int(sys.argv[3]),int(sys.argv[4]),sys.argv[5],*map(float,sys.argv[6:]))
