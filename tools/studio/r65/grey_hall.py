"""R65 lift room, grey test (gate 2): the five grey models in a running playtest, in and out. Play started by us, Studio turn held.
  python tools/studio/r65/grey_hall.py upload            FBX to the group (no turn needed, changes nothing in the place)
  python tools/studio/r65/grey_hall.py grey|old [HallBench]   on the server of the playtest: new models shown, or the old ones again
Everything lives in Play only. Nothing is written into the place."""
import json, os, sys
HERE = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, os.path.join(HERE, '..'))
OUT = os.path.join(HERE, '..', '..', '..', 'art', 'hq', 'out', 'inside')
SHARED = 'C:/Users/chinm/Downloads/BlackWaterModels/BW3/r65_hall_grey'   # Studio may only read files from there
IDF = os.path.join(HERE, 'hall_grey_id.json')
mode = sys.argv[1]
if mode == 'upload':
    import shutil, kit_upload as K
    os.makedirs(SHARED, exist_ok=True)
    for f in ('hall_grey.fbx', 'hall_grey.json'): shutil.copy(os.path.join(OUT, f), SHARED)
    c = K.Client(timeout=180); t = c.tool('list_roblox_studios', {})[1]
    K.GAME = next(s['id'] for s in json.loads(t[t.find('{'):])['studios'] if s['name'].startswith('Game '))
    got = K.upload(c, SHARED + '/hall_grey.fbx', 'Model', 'R65 lift room grey'); c.close()
    if not got: raise SystemExit('upload failed')
    json.dump({'asset': int(got), 'meshes': json.load(open(os.path.join(OUT, 'hall_grey.json')))}, open(IDF, 'w'), indent=1); print('asset', got)
else:
    import studio_bridge as B
    d = json.load(open(IDF))
    vec = lambda v: '{%.5f,%.5f,%.5f}' % tuple(v)
    info = ','.join("['%s']={prop='%s',surf='%s',mid=%s,size=%s}" % (k, v['prop'], v['surf'], vec(v['mid']), vec(v['size'])) for k, v in d['meshes'].items())
    code = "local ID=%d local MODE='%s' local ONLY='%s' local INFO={%s}\n" % (d['asset'], mode, sys.argv[2] if len(sys.argv) > 2 else '', info) + open(os.path.join(HERE, 'grey_hall.luau'), encoding='utf-8').read()
    b = B.Bridge(120); r = b.tool('execute_luau', {'studio_id': b.studio_id('Game'), 'datamodel_type': 'Server', 'code': code}); print(r[1]); b.close()
