import json,re,os
src=open('/home/claude/blackwater/art/r101/Floor2Builder_R105.luau.bak').read()
i=src.index("local K={"); j=src.index("\nlocal C=",i); Kt=src[i:j].rstrip()
assert Kt.endswith('}}'); Kt=Kt[:-1]+',\n -- (R106) kit 6: the brick reservoir\n '+open('/tmp/r106_K.lua').read()+'}'
P='/tmp/fin6/'; B=[]
for n in sorted(os.listdir(P)):
    f=P+n+'/info.json'
    if os.path.exists(f):
        d=json.load(open(f)); a,b=d['min'],d['max']; B.append("%s={%s}"%(n,','.join(('%.3f'%x).rstrip('0').rstrip('.') or '0' for x in [*[(a[k]+b[k])/2 for k in range(3)],*[b[k]-a[k] for k in range(3)]])))
body=open('/home/claude/r106/builder_body.luau').read()
out=body.replace('--@K@',Kt).replace('--@B@','local B={'+','.join(B)+'}')
open('/home/claude/blackwater/art/r101/Floor2Builder.luau','w').write(out); print(len(out),len(B))
