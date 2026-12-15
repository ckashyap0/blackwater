"""BW_RETRO KIT A (R50 retro audit, 2026-12-14). Replaces two props a blind screenshot critic rated REBUILD:
  - Floor 5 electrical area: TransformerTank (1962 oil-filled 500 kVA 11 kV / 415 V distribution transformer) and
    TransformerPlinth (concrete plinth 10 x 0.4 x 14 studs with a low bund kerb, duct mouth and sump).
  - Floor 3: SlaveClock (1960s industrial slave clock; Clock_Landing, Clock_Office, Clock_Lab) with separate
    hands (HandHour, HandMinute, HandSecond) and a domed glass.

Headless (never opens or saves an existing .blend; the Blender MCP server is not used):
  "C:\\Program Files\\Blender Foundation\\Blender 5.2\\blender.exe" -b --factory-startup --python bw_retro_kitA.py -- <outdir> [--quick] [--norender]

Method: the framework of bw2_arrival.py (vault Art Pipeline/scripts), copied so this file runs on its own:
- Props built in METRES (1 stud = 0.3 m) from chamfered boxes, bevelled cylinders, lathes, sweeps and lofts,
  scaled to studs on export (S = 1/0.3).
- Every opaque mesh gets its own UV islands (smart project, area-true, weighted, packed into ONE 2048 atlas).
  Procedural Cycles shaders (noise, Bevel-node edge chips, AO grime, rust and oil runs, dust on up-facing
  faces) are BAKED into Retro_Atlas Color / Rough / Metal and a height map turned into a tangent-space normal
  map (OpenGL, +Y) in numpy. Plates, dials and the clock face are painted in numpy and fed in through a 2nd UV.
  Small surfaces that carry text (rating plate, dials, clock face) get extra texel weight (SURF_W).
- Axes exactly as bw2_arrival.py / bw3_lab.py: Blender X = width, -Y = the prop's front, Z = up. FBX
  axis_forward -Z, axis_up Y, apply_unit_scale: the kit arrives in Roblox at 100x, each MeshPart local Y up
  and local -Z the front (checked in Studio on the BW2 kit, 2026-12-14).
Outputs in <outdir>: Retro_KitA.fbx, Retro_Atlas_Color/Normal/Rough/Metal.png, Retro_ClockGlass_Color.png,
previews/*.png, Retro_KitA_previews.png (contact sheet), manifest.json, Retro_KitA_report.txt, Retro_KitA.blend.
"""
import bpy, bmesh, math, os, sys, json, time, random
import numpy as np
from mathutils import Matrix, Vector, Euler

S = 1 / 0.3                                   # studs per metre (1 stud = 0.3 m)
STUD = 0.3
ARGS = sys.argv[sys.argv.index('--') + 1:] if '--' in sys.argv else []
OUT = ARGS[0] if ARGS and not ARGS[0].startswith('--') else r'C:\Users\chinm\Downloads\BlackWaterModels\BW_Retro\kitA\out'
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

