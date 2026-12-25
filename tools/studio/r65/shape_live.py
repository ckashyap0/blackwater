"""Shape check of chrome and trim with every face counted, no bake: same call as bumper_look.py. Needs art/hq/shape.py of main (origin/main 3a4417d or later) as shape_main.py beside this file or on the path."""
import sys, bpy, re
sys.path.insert(0, __import__('os').path.dirname(__import__('os').path.abspath(__file__)))
import shape_main as sh
src=open([a for a in sys.argv if a.endswith('asm.py')][0],encoding='utf-8').read(); stud=eval(re.search(r'^STUD\s*=\s*([^#\n]+)',src,re.M).group(1))
import numpy as np
for o in bpy.context.scene.objects:
    if o.type=='MESH' and o.name.startswith(('Car_Chrome','Car_Trim')):
        v,t,k=sh.load(o,[],1/stud); r=sh.shape(v,t,k)
        print('LIVE %s size %s tris %d sharp %.1f of %.1f = %.0f%% coarse %.1f of %.1f = %.0f%% %s'%(o.name,np.round(np.ptp(v,axis=0),2),len(t),r[0],r[1],100*r[0]/max(r[1],1e-6),r[2],r[3],100*r[2]/max(r[3],1e-6),r[4]))
        # the bumpers alone: every triangle whose corners lie within the bumper's height and in front of or behind the body
        c=v[t]; y=c[...,1]; z=np.abs(c[...,2]); y0=y.min() if 0 else 0
        m=((y>1.05+y0)&(y<1.8+y0)&(z>6.8)).all(1); 
        if m.any(): r=sh.shape(v,t,k&m); print('LIVE   bumper part: tris %d sharp %.1f of %.1f coarse %.1f of %.1f %s'%((m.sum(),)+r))
