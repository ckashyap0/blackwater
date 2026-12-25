"""Waits for our place in the Blender order (lead, 25 December: floor4-build, yard, inside, floor3; one at a time, none while someone plays).
  python tools/studio/r65/blender_slot.py <minutes> [word word ...]     default words: floor4 yard. Exit 0 = ours, 4 = not yet
Ours when a Blender run of each word (part of its command line or folder) was seen and is over, or when nothing ran and nobody played for 12 minutes."""
import os, subprocess, sys, time
HERE, args = os.path.dirname(os.path.abspath(__file__)), sys.argv[1:]
code = open(os.path.join(HERE, 'pc_free.py'), encoding='utf-8').read().split('\nend, calm')[0]          # only its busy()
ns = {'__file__': os.path.join(HERE, 'pc_free.py'), '__name__': 'x'}; exec(compile(code, 'pc_free.py', 'exec'), ns); busy = ns['busy']
words, seen, quiet, end, said = args[1:] or ['floor4|f4_', 'yard'], set(), time.time(), time.time() + 60 * float(args[0]), None
while time.time() < end:
    why = busy()
    if why == 'Blender runs':
        t = subprocess.run(['powershell', '-NoProfile', '-Command', "Get-CimInstance Win32_Process -Filter \"name='blender.exe'\" | % { $_.CommandLine }"], capture_output=True, text=True).stdout.lower()
        for w in words:
            if any(q in t for q in w.split('|')) and w not in seen: seen.add(w); print(time.strftime('%H:%M'), 'saw a run of', w, flush=True)
    if why: quiet = time.time()
    if why != said: print(time.strftime('%H:%M'), why or 'free', flush=True); said = why
    calm = time.time() - quiet
    if not why and ((seen == set(words) and calm > 90) or calm > 720): print(time.strftime('%H:%M'), 'our turn', flush=True); sys.exit(0)
    time.sleep(15)
sys.exit(4)
