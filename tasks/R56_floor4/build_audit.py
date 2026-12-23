"""Builds tasks/R56_floor4_audit.md from audit_head.md, verdicts2.txt, inventory3.txt, texel2.csv and audit_tail.md."""
import os, collections
D = 'tasks/R56_floor4/'
rd = lambda p: [l.rstrip('\n') for l in open(p, encoding='utf-8')]
head = open(D + 'audit_head.md', encoding='utf-8').read().rstrip() + '\n'
tex = {r[0]: r for r in (l.split('|') for l in rd(D + 'texel2.csv')[1:])}
inv = {r[0]: r for r in (l.split('|') for l in rd(D + 'inventory3.txt') if l)}
alias = {'CeilingDrip (7)': 'CeilingDrip', 'VentRoute (5)': 'VentRoute', 'RoomPlate (10)': 'RoomPlate'}
item = {'repair': 'F1', 'move': 'E1'}
fixitem = {'CableReel': 'F3', 'F4DiskCabinet': 'F3', 'BulkheadRed': 'F3', 'VentRoute (5)': 'F3', 'CardReader': 'F3',
           'RadioSet': 'C2, F3', 'MainControlDesk': 'C1, F5', 'RebootConsole': 'A7, F1', 'BW5_RebootDeskR': 'F1, F5',
           'BreakerBank': 'A8, F5', 'BW5_RoomPipe': 'E4', 'BW5_RoomPipeHangerS': 'E4', 'F4Bottle': 'F3',
           'WirePanel': 'C3', 'UploadTerminal': 'C4'}
refs = [('ref_7', 'MainCore Core Eyewash Lockers Cot HoseReel'),
        ('ref_2', 'Shelf Archive Crate Sack Backflow Pump Tank Riser Pipe IBC Cylinders Compressor Generator Receiver Filter Flow Actuator Header Chlorine Hoist Drain ChemDosing Cans Jugs Toolbox ladder'),
        ('ref_3', 'Kitchen Table Mug Thermos Lunch Bottle Cooler Console Desk Radio Annunciator Gauge Analyser Upload Headset Clipboard PenCup Fan Reels TapeDrive Workstation Breaker Telephone PA Clock Chair'),
        ('ref_6', 'Reader Switch Keycard Lockout Meter Plate Reboot Extinguisher'),
        ('ref_4', 'Rack Frame MCC Vent Tray Wire Battery UPS Bulkhead Fluorescent Pendant Light Lantern AirHandler Cable Door'),
        ('ref_5', 'FloorMarks Barrier Cone Sheet WALLS Services')]


def ref(n):
    for r, ks in refs:
        if any(k in n for k in ks.split()):
            return r
    return 'ref_1'


pics = {f[5:-4]: f for f in os.listdir(D + 'props2') if f.endswith('.jpg')}
pic2 = lambda n: next((f for k, f in pics.items() if k == n), None) or next((f for k, f in pics.items() if k.startswith(n)), None)
extra = {'BreakerBank': 'shots2/breaker.jpg', 'WHITE WALLS AND FLOORS (10 of 20 surfaces)': 'shots2/hallA_E.jpg',
         'RoomPlate (10)': 'shots2/ecorr_S.jpg'}
rows, cnt = [], collections.Counter()
for l in rd(D + 'verdicts2.txt'):
    if not l or l.startswith('#'):
        continue
    n, v, why, bar = (l.split('|') + ['', '', ''])[:4]
    cnt[v] += 1
    r = inv.get(alias.get(n, n))
    if r:
        path, c, size, new, vm, vb, ids = r[1], r[2], r[3], r[4], int(r[5]), int(r[6]), r[7].split(',')
        px = sorted(float(tex[i][6]) for i in ids if i in tex and tex[i][6])
        if not px:
            pxs = 'not measured'
        elif round(px[0]) == round(px[-1]):
            pxs = f'{px[0]:.0f}'
        else:
            pxs = f'{px[0]:.0f} to {px[-1]:.0f}'
        kind = (f'{vm} mesh' + (f', {vb} block' if vb else '')) if vm else (f'{vb} block' if vb else 'effect')
        age = 'new' if new not in ('0', '') else 'old'
    else:
        path, c, size, pxs, kind, age = 'several', '', '', 'not measured', '', ''
    if n.startswith('Services'):
        path, kind, age = 'Services', 'mesh runs', 'new'
    if n.startswith('WHITE'):
        path, kind, age = 'MaterialService, BW4N_ variants', 'surface', 'new'
    p = pic2(alias.get(n, n))
    p = 'props2/' + p if p else extra.get(n, 'none')
    vv = {'no picture': 'not judged', 'repair': 'fix (texture)'}.get(v, v)
    if v == 'no picture':
        p = 'none usable'
    it = item.get(v) or (fixitem.get(n, 'MISSING') if v in ('fix', 'replace') else '')
    if n.startswith('WHITE'):
        it = 'F1'
    rows.append((path, f'| `{n}` | `{path}` | {c} | {size} | {age} | {kind} | {pxs} | {ref(n)} | **{vv}** | {why} | {bar if bar != "-" else ""} | {it} | {p} |'))
rows.sort(key=lambda t: t[0])
mid = f'''
## Every model
{len(rows)} kinds of object. The path starts at `Workspace.BlackwaterAuthoring.Level4.` and names the first copy. Size is in studs. "New" means the model carries the swap mark of 22 December. Parts are counted on the first copy. Sharpness is texture pixels per stud, worked out from the mesh and its map. The bar asks 256 for hero props and 128 for standard ones. Sharpness did not decide a verdict by itself, because most new models are under 128 (F4-59). The Plan column names the item in the action plan. Pictures are in `R56_floor4/`.

| Object | Path | Copies | Size | Age | Parts | px/stud | Closest ref | Verdict | Why | Bar line | Plan | Picture |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
'''
out = head + mid + '\n'.join(r[1] for r in rows) + '\n' + open(D + 'audit_tail.md', encoding='utf-8').read()
open('tasks/R56_floor4_audit.md', 'w', encoding='utf-8', newline='\n').write(out)
print(len(rows), dict(cnt), len(out))
print('not measured:', [r[1].split('`')[1] for r in rows if 'not measured' in r[1]])
print('no picture file:', [r[1].split('`')[1] for r in rows if r[1].endswith('| none |')])
print('missing plan item:', [r[1].split('`')[1] for r in rows if 'MISSING' in r[1]])
