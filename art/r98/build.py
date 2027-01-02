import sys,json,os; sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from kit import *
def build(names=None):
    bpy.ops.wm.read_factory_settings(use_empty=True); info={}; objs={}
    for n in names or R:
        for o in R[n]().finish():
            c=[v.co for v in o.data.vertices]; mn=[min(q[i] for q in c) for i in range(3)]; mx=[max(q[i] for q in c) for i in range(3)]
            # back to roblox axes: x, z, -y
            info[o.name]={'c':[round((mn[0]+mx[0])/2,4),round((mn[2]+mx[2])/2,4),round(-(mn[1]+mx[1])/2,4)],'s':[round(mx[0]-mn[0],4),round(mx[2]-mn[2],4),round(mx[1]-mn[1],4)],'t':len(o.data.polygons)}; objs[o.name]=o
    return info,objs
if __name__=='__main__':
    i,o=build(); json.dump(i,open('/tmp/r98_info.json','w')); t={}
    for k,v in i.items(): t[k.split('__')[0]]=t.get(k.split('__')[0],0)+v['t']
    print(t,sum(t.values()),max((v['t'],k) for k,v in i.items()),len(i))
