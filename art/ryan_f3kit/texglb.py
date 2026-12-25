# planes carrying surface maps, so one upload brings many images
import json,struct,sys,io,numpy as np
from PIL import Image
P='/home/claude/f3m/surf/'; out=sys.argv[1]; names=sys.argv[2:]
J={'asset':{'version':'2.0','generator':'BW5 surf'},'scene':0,'scenes':[{'nodes':[]}],'nodes':[],'meshes':[],'materials':[],'textures':[],'images':[],'samplers':[{}],'accessors':[],'bufferViews':[],'buffers':[]}; B=bytearray()
def bv(b):
    while len(B)%4: B.append(0)
    J['bufferViews'].append({'buffer':0,'byteOffset':len(B),'byteLength':len(b)}); B.extend(b); return len(J['bufferViews'])-1
def img(im):
    f=io.BytesIO(); im.save(f,'PNG'); J['images'].append({'mimeType':'image/png','bufferView':bv(f.getvalue())}); J['textures'].append({'source':len(J['images'])-1,'sampler':0}); return len(J['textures'])-1
for i,n in enumerate(names):
    c=Image.open(P+n+'_Color.png').convert('RGB'); nm=Image.open(P+n+'_Normal.png').convert('RGB'); r=np.asarray(Image.open(P+n+'_Rough.png').convert('L')); orm=np.stack([np.full_like(r,255),r,np.zeros_like(r)],-1)
    a,b,d=img(c),img(nm),img(Image.fromarray(orm)); J['materials'].append({'name':'M_'+n,'pbrMetallicRoughness':{'baseColorTexture':{'index':a},'metallicRoughnessTexture':{'index':d},'metallicFactor':1,'roughnessFactor':1},'normalTexture':{'index':b}})
    v=np.array([[-2,0,-2],[2,0,-2],[2,0,2],[-2,0,2],[-2,-.5,-2],[2,-.5,-2],[2,-.5,2],[-2,-.5,2]],np.float32); nn=np.array([[0,1,0]]*4+[[0,-1,0]]*4,np.float32); uv=np.array([[0,0],[1,0],[1,1],[0,1]]*2,np.float32); t=np.array([0,2,1,0,3,2,4,5,6,4,6,7],np.uint16)
    k=len(J['accessors']); 
    J['accessors']+=[{'bufferView':bv(v.tobytes()),'componentType':5126,'count':8,'type':'VEC3','min':v.min(0).tolist(),'max':v.max(0).tolist()},{'bufferView':bv(nn.tobytes()),'componentType':5126,'count':8,'type':'VEC3'},{'bufferView':bv(uv.tobytes()),'componentType':5126,'count':8,'type':'VEC2'},{'bufferView':bv(t.tobytes()),'componentType':5123,'count':12,'type':'SCALAR'}]
    J['meshes'].append({'name':'Surf_'+n,'primitives':[{'attributes':{'POSITION':k,'NORMAL':k+1,'TEXCOORD_0':k+2},'indices':k+3,'material':i}]}); J['nodes'].append({'name':'Surf_'+n,'mesh':i,'translation':[i*5,0,0]}); J['scenes'][0]['nodes'].append(i)
while len(B)%4: B.append(0)
J['buffers']=[{'byteLength':len(B)}]; j=json.dumps(J).encode(); j+=b' '*(-len(j)%4)
open(out,'wb').write(struct.pack('<III',0x46546C67,2,12+8+len(j)+8+len(B))+struct.pack('<II',len(j),0x4E4F534A)+j+struct.pack('<II',len(B),0x004E4942)+B); print(out,len(B)/1e6)
