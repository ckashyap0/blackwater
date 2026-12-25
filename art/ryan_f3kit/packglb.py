# merge several single-mesh GLBs into packs (<= LIMIT bytes) so each upload carries a few props. packglb.py outdir name glb...
import json,struct,sys,os
def rd(f):
    b=open(f,'rb').read(); n=struct.unpack('<I',b[12:16])[0]; j=json.loads(b[20:20+n]); o=20+n; m=struct.unpack('<I',b[o:o+4])[0]; return j,b[o+8:o+8+m]
def merge(fs,out):
    J={'asset':{'version':'2.0','generator':'BW5 pack'},'scene':0,'scenes':[{'nodes':[]}],'nodes':[],'meshes':[],'materials':[],'textures':[],'images':[],'samplers':[],'accessors':[],'bufferViews':[],'buffers':[]}; B=bytearray(); ext=set()
    for f in fs:
        j,b=rd(f); o={k:len(J[k]) for k in('nodes','meshes','materials','textures','images','samplers','accessors','bufferViews')}
        while len(B)%4: B.append(0)
        base=len(B); B+=b; ext|=set(j.get('extensionsUsed',[]))
        for v in j['bufferViews']: v['buffer']=0; v['byteOffset']=v.get('byteOffset',0)+base; J['bufferViews'].append(v)
        for a in j['accessors']:
            if 'bufferView' in a: a['bufferView']+=o['bufferViews']
            J['accessors'].append(a)
        for i in j.get('images',[]): i['bufferView']+=o['bufferViews']; J['images'].append(i)
        J['samplers']+=j.get('samplers',[])
        for t in j.get('textures',[]):
            t['source']+=o['images']; 
            if 'sampler' in t: t['sampler']+=o['samplers']
            J['textures'].append(t)
        def fix(d):
            if isinstance(d,dict):
                for k,v in d.items():
                    if k.endswith('Texture') and isinstance(v,dict) and 'index' in v: v['index']+=o['textures']
                    else: fix(v)
        for m in j.get('materials',[]): fix(m); J['materials'].append(m)
        for m in j['meshes']:
            for p in m['primitives']: p['attributes']={k:v+o['accessors'] for k,v in p['attributes'].items()}; p['indices']+=o['accessors']; p.update(material=p['material']+o['materials']) if 'material' in p else None
            J['meshes'].append(m)
        for i in j['scenes'][0]['nodes']: J['scenes'][0]['nodes'].append(i+o['nodes'])
        for n in j['nodes']:
            if 'mesh' in n: n['mesh']+=o['meshes']
            if 'children' in n: n['children']=[c+o['nodes'] for c in n['children']]
            J['nodes'].append(n)
    J['buffers']=[{'byteLength':len(B)}]; 
    if ext: J['extensionsUsed']=sorted(ext)
    for k in ('samplers','materials','textures','images'):
        if not J[k]: del J[k]
    js=json.dumps(J,separators=(',',':')).encode(); js+=b' '*(-len(js)%4); B+=b'\0'*(-len(B)%4)
    open(out,'wb').write(struct.pack('<III',0x46546C67,2,12+8+len(js)+8+len(B))+struct.pack('<II',len(js),0x4E4F534A)+js+struct.pack('<II',len(B),0x004E4942)+bytes(B)); return os.path.getsize(out)
if __name__=='__main__':
    out,name=sys.argv[1],sys.argv[2]; os.makedirs(out,exist_ok=True); LIMIT=int(os.environ.get("LIM","17000000")); packs=[[]]; sz=0
    for f in sys.argv[3:]:
        s=os.path.getsize(f)
        if sz+s>LIMIT or len(packs[-1])>=8: packs.append([]); sz=0
        packs[-1].append(f); sz+=s
    for i,p in enumerate(packs):
        q=os.path.join(out,'%s_%02d.glb'%(name,i+1)); print(os.path.basename(q),merge(p,q),' '.join(x.split('/')[-2] for x in p))
