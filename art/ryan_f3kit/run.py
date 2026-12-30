# python/blender: run.py <names|all> <outdir> [--tex-scale f] [--samples n] [--view] [--nobake]
import sys,os,time,json
sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
a=sys.argv[sys.argv.index('--')+1:] if '--' in sys.argv else sys.argv[1:]
from f5lib import *; import f5lib, importlib, paint
bpy.ops.wm.read_factory_settings(use_empty=True)
R={}
for m in('props_a','props_b','props_c','props_d','props_e','props_f','props_g','props_h','props_i','props_j','props_k','props_l','props_m','props_n','props_o','props_q','props_r','props_s','props_t','props_u','props_v','props_w','props_x','props_y'):
    if not os.path.exists(os.path.join(HERE,m+'.py')): continue
    try: R.update(importlib.import_module(m).R)
    except Exception as e:
        if m not in('props_r','props_s','props_t','props_u','props_v','props_w','props_x','props_y'): raise
        print('SKIP',m,repr(e),flush=True); sys.modules.pop(m,None)
for m in('props_n','props_o','props_q','props_r','props_s','props_t','props_u','props_v','props_w','props_x','props_y'):
    if m in sys.modules: f5lib.NOTEXT|=set(sys.modules[m].R)
names=list(R) if a[0]=='all' else a[0].split(','); out=a[1]; os.makedirs(out,exist_ok=True)
g=lambda k,d: type(d)(a[a.index(k)+1]) if k in a else d
ts=g('--tex-scale',1.0); sm=g('--samples',6)
for n in names:
    t0=time.time(); f,k=R[n]; paint.apply(f5lib.F,n); p=Prop(n,**{q:v for q,v in k.items()}); f(p); tr=p.tris(); b=p.bounds()
    if '--count' in a: print('BW_P',n,tr,b,flush=True); continue
    o=finish(p,os.path.join(out,n),samples=sm,tex=max(128,int(p.tex*ts))); t1=time.time()
    export([o],os.path.join(out,n,'BW5_%s_Model.glb'%n))
    json.dump({'name':n,'tris':tr,'min':b[0],'max':b[1],'tex':p.tex},open(os.path.join(out,n,'info.json'),'w'))
    if '--view' in a and '/tmp/fin' not in a:
        yw=k.get('yaw',0); studio(); shot(o,os.path.join(out,n+'.png'),front=-1 if yw!=180 else 1)
    q=bpy.data.objects.get('gnd')
    if q: q.location.z=-900  # keep the preview floor out of the next bake
    if '--blend' in a: bpy.ops.wm.save_as_mainfile(filepath=os.path.join(out,n,'BW5_%s_Source.blend'%n),copy=True)
    print('BW_P',n,tr,b,'bake %.0f total %.0f'%(t1-t0,time.time()-t0),flush=True)
    bpy.data.objects.remove(o)
