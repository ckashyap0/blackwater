"""Pass or fail for a model delivery, against the table in tasks/R63_quality_bar.md. Run it before any upload.

  python art/hq/bar.py <delivery folder> [more folders]
  python art/hq/bar.py --only DeskLamp,OperatorMug <delivery folder>   some props of a kit
  python art/hq/bar.py --tile <Color.png> [more]         a tiling paint has no patch the eye can find twice
  python art/hq/bar.py --live <texel.csv> [name ...]     repeated pictures on models already in the game

Checks: listed in the table, sharpness class not lowered, sharpness, triangles, maps present, no repeated or stacked
texture, most of the surface really looked at, paint not near black, roughness not flat, sharp edges, coarse round parts, a second look for four copies or
more, moving parts that clear everything, and verify.py. The rest of the bar needs eyes: see the document.
Exit code 1 when anything fails. BLENDER overrides the Blender path.
"""
import csv
import json
import os
from pathlib import Path
import re
import subprocess
import sys

import numpy as np
from PIL import Image

HERE = Path(__file__).resolve().parent
DOC = HERE.parents[1] / 'tasks' / 'R63_quality_bar.md'
BLENDER = os.environ.get('BLENDER', r'C:\Program Files\Blender Foundation\Blender 5.2\blender.exe')
TARGET = {'hand': 256, 'machine': 128, 'large': 64}
OVERLAP, DARK, FLAT, PATCH = .05, 50, .15, .12
SHARP, COARSE, GAP, UNSEEN, BURIED = 2, 6, .02, 30, 60  # BURIED: limit for the named exceptions


def table():
    """Rows `| name | class | max triangles | colour test | ...` of the document's model table."""
    rows = {}
    for line in DOC.read_text(encoding='utf-8').splitlines():
        c = [x.strip(' `') for x in line.strip().strip('|').split('|')]
        if line.startswith('|') and len(c) > 4 and c[1] in TARGET:
            rows[c[0]] = dict(cls=c[1], tris=int(c[2].replace(',', '')), colour=c[3] == 'yes')
    return rows


def listed(code):
    """Names on the document's line `**<text> (<code>):** `A`, `B`` ."""
    found = re.search(r'^\*\*[^*]*\(%s\):\*\*(.*)$' % code, DOC.read_text(encoding='utf-8'), re.M)
    return set(re.findall(r'`(\w+)`', found[1])) if found else set()


def maps(folder, info):
    a = {}
    for key in ('Color', 'Normal', 'Rough', 'Metal'):
        path = folder / info['maps'][key]
        a[key] = np.asarray(Image.open(path).convert('RGB').resize((512, 512), 0), float) if path.is_file() else None
    return a


def check(folder, rows, only=None):
    out = []

    def add(ok, prop, what):
        out.append(('PASS' if ok else 'FAIL', prop, what))

    path = folder / 'manifest.json'
    if not path.is_file():
        return [('FAIL', folder.name, 'no manifest.json: build it with run_kit')]
    man = json.loads(path.read_text(encoding='utf-8'))
    tris, sets = {}, {}
    unknown = set(only or ()) - {m['prop'] for m in man['meshes']}
    if unknown:
        add(False, folder.name, 'not in this delivery: ' + ', '.join(sorted(unknown)))
    meshes = [m for m in man['meshes'] if not only or m['prop'] in only]
    for m in meshes:
        tris[m['prop']] = tris.get(m['prop'], 0) + m['tris']
        sets.setdefault(m['prop'], set()).add(m['texture_set'])
    for prop, n in tris.items():
        row = rows.get(prop) or (rows.get(prop[:-1]) if prop.endswith('B') and prop[:-1] in listed('M10') else None)
        d = man['density'][prop]
        add(row, prop, 'has a row in the table')
        want = TARGET[row['cls']] if row else d['target']
        add(d['visible_minimum'] >= want, prop, 'sharpness %.0f, needs %d px per stud' % (d['visible_minimum'], want))
        if row:
            add(n <= row['tris'], prop, 'triangles %d, at most %d' % (n, row['tris']))
        for name in sorted(sets[prop]):
            a = maps(folder, man['texture_sets'][name])
            missing = [k for k, v in a.items() if v is None]
            add(not missing, prop, '%s maps %s' % (name, 'missing: ' + ', '.join(missing) if missing else 'complete'))
            if a['Color'] is not None and (not row or row['colour']):
                mid = float(np.median(a['Color'] @ [.2126, .7152, .0722]))
                add(mid >= DARK, prop, '%s paint brightness %.0f, at least %d' % (name, mid, DARK))
            if a['Rough'] is not None and want < 256 and (not row or row['colour']):
                spread = float(np.ptp(np.percentile(a['Rough'][..., 0], [5, 95])) / 255)
                add(spread >= FLAT, prop, '%s roughness spread %.2f, at least %.2f' % (name, spread, FLAT))
    if not (folder / '_work').is_dir():
        add(False, folder.name, 'the _work folder is missing, verify.py cannot run: deliver it too')
        jobs = []
    else:
        jobs = [('verify.py', ['--python-exit-code', '1', '--python', str(HERE / 'verify.py'), '--', str(folder)])]
    twins, moving, cloth, sheet = listed('M10'), listed('M12'), listed('cloth'), listed('M14')
    for prop in sorted(set(tris) & twins):
        other = [m['texture_set'] for m in man['meshes'] if m['prop'] == prop + 'B']
        same = True
        if other:
            a, b = (maps(folder, man['texture_sets'][x])['Color'] for x in (sorted(sets[prop])[0], other[0]))
            same = a is None or b is None or a.shape != b.shape or np.abs(a - b).mean() < min(3, .1 * a.mean())  # a near-black paint differs by little
        add(not same, prop, 'second look %sB %s' % (prop, 'missing' if not other else 'is the same paint' if same else 'differs'))
    for prop in sorted(set(tris) & moving):
        add(any(m.get('moves') for m in man['meshes'] if m['prop'] == prop), prop, 'says how it moves ("moves" in the manifest)')
    fbx = folder / (man['kit'] + '.fbx')
    jobs.append(('overlap', ['--python-exit-code', '1', '--python', str(HERE / 'uv_overlap.py'), '--', str(fbx)]))
    jobs.append(('shape', ['--python-exit-code', '1', '--python', str(HERE / 'shape.py'), '--', str(folder)]))
    jobs.append(('inside', ['--python-exit-code', '1', '--python', str(HERE / 'inside_out.py'), '--', str(folder)]))
    run = [(k, subprocess.Popen([BLENDER, '-b', '--factory-startup', *a], stdout=subprocess.PIPE,
                                stderr=subprocess.STDOUT, text=True)) for k, a in jobs]
    for key, p in run:
        text = p.communicate()[0]
        if key == 'verify.py':
            why = [x for x in text.splitlines() if 'Error' in x]
            add(p.returncode == 0, folder.name, 'verify.py' + (': ' + why[0][:120] if p.returncode and why else ''))
            continue
        names = {m['name']: m['prop'] for m in meshes}
        if key == 'shape':
            add(p.returncode == 0, folder.name, 'shape.py ran')
            total = {}
            for name, *n, why in re.findall(r'^SHP (\S+) sharp (\S+) of (\S+) coarse (\S+) of (\S+) ?(.*)$', text, re.M):
                if name in names and names[name] not in cloth:
                    row = total.setdefault(names[name], [np.zeros(4), []])
                    row[0] += [float(x) for x in n]
                    row[1] += [why.strip()] if why.strip() else []
            for prop, (n, why) in total.items():
                sharp, coarse = 100 * n[0] / max(n[1], 1e-9), 100 * n[2] / max(n[3], 1e-9)
                add(sharp <= SHARP, prop, 'sharp edges %.1f%%, at most %d%%' % (sharp, SHARP))
                add(coarse <= COARSE, prop, 'coarse round parts %.1f%%, at most %d%%%s' % (coarse, COARSE, ' (%s)' % '; '.join(why) if coarse > COARSE else ''))
            add(set(total) == set(tris) - cloth, folder.name, 'shape read for %d of %d props' % (len(total), len(set(tris) - cloth)))
            left = dict(re.findall(r'^OUT (\S+) ([\d.]+)', text, re.M))
            for name, prop in names.items():
                share, known = float(left.get(name, 100)), prop in listed('hidden')
                top = BURIED if known else UNSEEN
                add(share <= top, name, 'left out of the checks as hidden: %.0f%% of its area, at most %d%%%s' % (share, top, ', a named exception' if known else ''))
            gaps = re.findall(r'^MOV (\S+) gap ([\d.]+) at (\S+)', text, re.M)
            for name, gap, at in gaps:
                if name in names:
                    add(float(gap) >= GAP, name, 'moving gap %s studs at %.0f, at least %.2f' % (gap, float(at) if at != 'None' else 0, GAP))
            continue
        if key == 'inside':
            add(p.returncode == 0, folder.name, 'inside_out.py ran')
            found = re.findall(r'^INS (\S+) bad (\d+) of (\d+) pieces (\d+) of \d+ at (\S+)', text, re.M)
            add({x[0] for x in found} >= set(names), folder.name, 'facing read for %d of %d meshes' % (len({x[0] for x in found} & set(names)), len(names)))
            for name, bad, of, pieces, at in found:
                if name in names and names[name] not in sheet:
                    ok = next((m['accepted_inside'] for m in meshes if m['name'] == name and m.get('accepted_inside')), None)  # {"faces": 84, "why": "..."}
                    if ok and 0 < int(bad) <= ok['faces']:
                        add(True, name, 'accepted, not a fault: %s marked faces, %s' % (bad, ok['why']))
                        continue
                    add(int(bad) == 0, name, 'faces outward' if bad == '0' else 'inside out: %s of %s faces in %s pieces, one at %s' % (bad, of, pieces, at))
            continue
        found = re.findall(r'^OVL (\S+)\s+used \S+ overlap ([\d.]+)%', text, re.M)
        add(len(found) == len(man['meshes']), folder.name, 'overlap read for %d of %d meshes' % (len(found), len(man['meshes'])))
        for name, v in found:
            if float(v) > OVERLAP and name in names:
                add(False, name, 'stacked texture %s%%, at most %.2f%%' % (v, OVERLAP))
    return out


def tile(path):
    """Largest difference between a patch (1/16 of the width) and the middle of the paint, in any colour channel."""
    a = np.asarray(Image.open(path).convert('RGB').resize((512, 512), Image.BOX), float)
    b = a.reshape(16, 32, 16, 32, 3).mean((1, 3)).reshape(-1, 3)
    worst = float(np.abs(b - np.median(b, 0)).max() / max(1, (a @ [.2126, .7152, .0722]).mean()))
    return 'PASS' if worst <= PATCH else 'FAIL', Path(path).stem[:24], 'patch differs %.0f%%, at most %.0f%%' % (worst * 100, PATCH * 100)


def live(path, names):
    out = []
    for r in csv.DictReader(open(path, encoding='utf-8'), delimiter='|'):
        size = re.match(r'SA (\d+)', r['finish'])
        if size and (not names or any(n in r['example'] for n in names)):
            n = (float(r['px_per_stud']) / float(size[1])) ** 2 * float(r['surface'])
            out.append(('PASS' if n <= 1.05 else 'FAIL', r['example'].split('.')[-1], 'picture repeats %.0f times' % max(1, n)))
    return out


if __name__ == '__main__':
    args = sys.argv[1:]
    if not args:
        sys.exit(__doc__)
    if args[0] == '--live':
        result = live(args[1], args[2:])
    elif args[0] == '--tile':
        result = [tile(a) for a in args[1:]]
    else:
        only = args[1].split(',') if args[0] == '--only' else None
        rows = table()
        result = [x for a in args[2 if only else 0:] for x in check(Path(a).resolve(), rows, only)]
    for x in result:
        print('%s  %-24s %s' % x)
    bad = sum(x[0] == 'FAIL' for x in result)
    print('%d checks, %d failed: %s' % (len(result), bad, 'NOT READY' if bad or not result else 'ready for the eye checks'))
    sys.exit(1 if bad or not result else 0)
