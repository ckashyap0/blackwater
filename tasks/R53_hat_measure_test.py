from copy import deepcopy
import numpy as np
from R53_hat_measure import compare

# Wall along world Z. The expected pin axes lie along world X.
rot = [0,0,1, 0,1,0, -1,0,0]
def item(path, z, y=4):
    cf = [1,y,z]+rot
    return dict(path=path, size=[.8,1,.5], frame=cf, pivot=cf[:])


d=dict(place='96605018559143',version=1,utc=1,rail=item('rail',0),slots=[],parts=[])
for i in range(5):
    z=1.24*(2-i)
    slot={role:item('rail.'+role.title()+str(i+1),z) for role in ('hat','hook','wet')}
    slot['pin']=item(slot['hook']['path']+'.Joint.Pin',z)
    slot['wet']=item(slot['wet']['path'],z,0)
    for key in ('floor','forward','backward'):
        slot[key]=dict(status='unproven')
    d['slots'].append(slot)
    d['parts'].extend([slot[k] for k in ['hat','wet','pin']])
d['count']=len(d['parts'])
r=compare(d)['slots']
assert all(abs(x['pinAxisErrorDeg'])<1e-6 and np.linalg.norm(x['pinMinusPreview'])<1e-6 for x in r)
assert all(x['dripInsideHorizontalBounds'] and abs(x['dropHeight']-3.45)<1e-6 for x in r)
assert all(abs(x['pitch']-1.24)<1e-6 for x in r[1:])
case=deepcopy(d)
s=case['slots'][1]
s['pin']['frame'][3:]=np.eye(3).flatten().tolist()
s['wet']['frame'][0]=4
s['hat']['frame'][3:]=[0,-1,0,1,0,0,0,0,1]
r=compare(case)['slots'][1]
assert r['pinAxisErrorDeg']==90 and not r['dripInsideHorizontalBounds']
assert abs(r['dropBelowWorldBox']-.15)<1e-6
for change in [dict(place=1),dict(slots=d['slots'][:4]),dict(count=22),dict(parts=[],count=0)]:
    try:
        compare({**d,**change})
    except ValueError:
        continue
    raise AssertionError(change)
print('PASS rotated wall, pin mismatch, spacing, rotated hat, offset drip, invalid captures')

import json
import subprocess
live = json.loads(subprocess.check_output(['texlua','tasks/R53_hat_measure_test.lua','json']))
assert all(p['color']==[.9,.8,.7] and p['material']=='Metal' and p['variant']=='Rust'
           and p['reflectance']==.1 for p in live['parts'])
r = compare(live)
assert not r['warnings'] and r['hook1RoomSide']=='left' and r['railFacingDeg']==0
assert all(abs(s['gapMinusV3'])<1e-6 and s['floor']['minusWetY']==-.02
           and s['forward']['status']=='unproven' and np.allclose(s['hatFromPin'],[0,-.5,-.4])
           for s in r['slots'])
case=deepcopy(live)
for s in case['slots']:
    s['backward']['normal']=[-.8,0,.6]
assert any('skewed' in w for w in compare(case)['warnings'])
case=deepcopy(live)
for s in case['slots']:
    s['pin']['frame'][2]*=-1
r=compare(case)
assert r['hook1RoomSide']=='right' and any('Reversed' in w for w in r['warnings'])
case['slots'][0]['floor']=case['slots'][0]['backward']=dict(status='unproven')
case['parts'].pop()
case['count']-=1
r=compare(case)
assert r['hook1RoomSide']=='unproven' and r['slots'][0]['wall']=='unproven'
assert any('48' in w for w in r['warnings']) and any('Wet1' in w for w in r['warnings'])
print('PASS capture to report, appearance, 48 parts, skew, reversal, misses, count warning')

