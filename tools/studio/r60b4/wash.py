"""Batches 3 and 4 of Floor 3 together, grey: in or out (Edit mode, Studio turn held).
  python tools/studio/r60b4/wash.py in|out     models and scripts of both. 'in' needs a clean commit: it reads the scripts from HEAD"""
import importlib.util, pathlib, sys
HERE = pathlib.Path(__file__).resolve(); mode = sys.argv[1]; assert mode in ('in', 'out')
sys.argv = ['stations.py', 'nothing']
spec = importlib.util.spec_from_file_location('stations', HERE.parents[1] / 'r60b3/stations.py'); st = importlib.util.module_from_spec(spec); spec.loader.exec_module(st)
U = 'ReplicatedStorage/Game/Shared/Utilities/'
st.FILES += [U + 'F3WashView', U + 'F3Beats/Numbers', 'ServerScriptService/GameServer/Floors/FilterWash']
wash = "local MODE='%s'\n" % mode + (HERE.parent / 'wash.luau').read_text(encoding='utf-8')
if mode == 'in':
    st.models('in'); r = st.run(wash)
    if 'wash in:' not in r: sys.exit('models failed, scripts NOT written')
    st.scripts(st.OLD, 'HEAD')
else:
    r = st.run(wash)
    if 'wash out:' not in r: sys.exit('stopped')
    st.models('out'); st.scripts('HEAD', st.OLD)
