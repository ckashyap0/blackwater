"""Paints the workbench without anybody watching. python tools/studio/r65/bench_unattended.py <HH:MM hard stop> [look,bake,shapes]
Steps: quick pictures, bake, bar.py, pictures of the baked bench, shapes of rack and lamp.
One Blender at a time, waits while someone plays, kills its own Blender at the stop time. Log: art/hq/out/inside/bench/unattended.log"""
import datetime, os, subprocess, sys, time
B, O, D = r'C:/Program Files/Blender Foundation/Blender 5.2/blender.exe', 'art/hq/out/inside', 'art/hq/out/inside/bench'
h, m = map(int, sys.argv[1].split(':'))
stop = datetime.datetime.now().replace(hour=h, minute=m, second=0).timestamp()
os.makedirs(D + '/_work', exist_ok=True)
log = open(D + '/unattended.log', 'w', buffering=1, encoding='utf-8')


def say(*a): print(time.strftime('%H:%M:%S'), *a, file=log, flush=True)


def run(name, cmd, need, free=True, **env):
    """need = minutes it takes at least: not started when less is left."""
    left = stop - time.time()
    if left < need * 60: say(name, 'NOT STARTED, too late'); return False
    if free and subprocess.run([sys.executable, 'tools/studio/r65/pc_free.py', str(max(1, int(left / 60 - need)))], stdout=log, stderr=log).returncode:
        say(name, 'NOT STARTED, the PC never got free'); return False
    say(name, 'starts')
    with open('%s/%s.log' % (D, name), 'w', encoding='utf-8') as out:
        p = subprocess.Popen(cmd, stdout=out, stderr=out, env={**os.environ, **env})
        try: code = p.wait(max(5, stop - time.time()))
        except subprocess.TimeoutExpired: p.kill(); p.wait(); say(name, 'KILLED at the stop time'); return False
    say(name, 'exit', code)
    return code == 0


def blender(name, script, folder, flags, need, **env):
    return run(name, [B, '-b', '--factory-startup', '--python-exit-code', '1', '--python', 'art/hq/out/%s.py' % script, '--', folder, *flags], need, **env)


for k in ('hall_lift_a', 'hall_bench_paint'):
    subprocess.run([sys.executable, 'art/hq/assemble.py', 'art/hq/kits/%s.py' % k, 'art/hq/out/%s.py' % k], check=True, stdout=log, stderr=log)
WHAT = sys.argv[2].split(',') if len(sys.argv) > 2 else ['look', 'bake', 'shapes']
if 'look' in WHAT: blender('look', 'hall_bench_paint', D, ['--look'], 4, BW_NOMAIN='1')
if 'bake' in WHAT and blender('bake', 'hall_bench_paint', D, [], 8, BW_NOMAIN='1'):
    run('bar', [sys.executable, 'art/hq/bar.py', D], 1, free=False)
    blender('show', 'hall_bench_paint', D, ['--show'], 3, BW_NOMAIN='1')
if 'shapes' in WHAT and blender('shapes', 'hall_lift_a', O, ['--clay'], 4, BW_SHAPES='1'):
    run('edges', [sys.executable, 'tools/studio/r65/shape_fbx.py', O + '/hall_grey.fbx'], 0, free=False)
say('END')
