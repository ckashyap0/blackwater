"""bar.py with its three Blender checks one after the other: for when other sessions need the PC. Same arguments, same result."""
import subprocess, sys
from pathlib import Path
class One:
    def __init__(self, a, **k):
        r = subprocess.run(a, **k); self.returncode = r.returncode; self._o = r.stdout
    def communicate(self): return self._o, None
here = Path(__file__).resolve().parent; sys.path.insert(0, str(here))
src = (here / 'bar.py').read_text(encoding='utf-8').replace('subprocess.Popen(', '_one(')
g = {'__name__': '__main__', '__file__': str(here / 'bar.py'), '_one': One}
exec(compile(src, str(here / 'bar.py'), 'exec'), g)
