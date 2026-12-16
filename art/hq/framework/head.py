"""BlackWater headless prop framework, Blender 5.2.

Assemble with one kit. Geometry is in metres until FBX export. Front is -Y and up is Z.
Each set uses its own Atlas UVs, with Design reserved for prints and surface detail.
The original Retro kit retains its single atlas, separate glass and custom previews.
"""
import bpy, bmesh, math, os, sys, json, time, random
import numpy as np
from mathutils import Matrix, Vector, Euler

S = 1 / 0.3                                   # studs per metre (1 stud = 0.3 m)
STUD = 0.3
ARGS = sys.argv[sys.argv.index('--') + 1:] if '--' in sys.argv else []
OUT = os.path.abspath(ARGS[0]) if ARGS and not ARGS[0].startswith('--') else r'C:\Users\chinm\Downloads\BlackWaterModels\BW_Retro\kitA\out'
QUICK = '--quick' in ARGS
NORENDER = '--norender' in ARGS
ATLAS = 1024 if QUICK else 2048
os.makedirs(OUT, exist_ok=True)
PREV = os.path.join(OUT, 'previews'); os.makedirs(PREV, exist_ok=True)
TMP = os.path.join(OUT, '_work'); os.makedirs(TMP, exist_ok=True)
FONT = r'C:\Windows\Fonts\arial.ttf'; FONTB = r'C:\Windows\Fonts\arialbd.ttf'
FONTN = r'C:\Windows\Fonts\ARIALN.TTF'
TAU = math.tau
T0 = time.time()
def log(*a): print('[%6.1f]' % (time.time() - T0), *a, flush=True)

bpy.ops.wm.read_factory_settings(use_empty=True)
SCN = bpy.context.scene
