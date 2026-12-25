"""May a Blender job start on this PC right now? (lead's rule, 25 December: one Blender at a time, previews and dry runs count, none while someone plays in Studio)
  python tools/studio/r65/pc_free.py [minutes]      waits up to that long, exit 0 = free, 4 = still busy
Free means: no blender.exe, and the Game place is not in Play. Looked at twice, 10 s apart, so a job that starts between two others does not slip in."""
import json, os, subprocess, sys, time
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), '..'))
import studio_bridge as B


def busy():
    if 'blender.exe' in subprocess.run(['tasklist', '/fi', 'imagename eq blender.exe', '/nh'], capture_output=True, text=True).stdout.lower(): return 'Blender runs'
    b = B.Bridge(30)
    try: t = b.tool('list_roblox_studios', {})[1]
    except Exception as e: return 'Studio does not answer (%s)' % type(e).__name__   # not known counts as busy
    finally: b.close()
    return next(('Studio is in Play' for s in json.loads(t[t.find('{'):]).get('studios', []) if s['name'].startswith('Game ') and s.get('mode') != 'Edit'), None)


end, calm, said = time.time() + 60 * float(sys.argv[1] if len(sys.argv) > 1 else 0), 0, None
while True:
    why = busy(); calm = 0 if why else calm + 1
    if calm == 2: print('free'); sys.exit(0)
    if why and why != said: print(time.strftime('%H:%M'), why, flush=True); said = why
    if why and time.time() > end: sys.exit(4)
    time.sleep(20 if why else 10)
