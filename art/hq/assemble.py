"""Join the framework and one kit into a single script Blender runs headless.

  python art/hq/assemble.py art/hq/kits/<kit>.py <out_script.py>
  "C:\\Program Files\\Blender Foundation\\Blender 5.2\\blender.exe" -b --factory-startup --python <out_script.py> -- <outdir>

Framework fragments share a namespace. The kit defines main() and runs last.
A kit can reuse builders from other kits with a line `# kit-requires: other_kit.py` (same folder).
Required kits are joined first with BW_NOMAIN set, so their main() does not run.
"""
import os, re, sys

HERE = os.path.dirname(os.path.abspath(__file__))
PARTS = ['head.py', 'geom.py', 'surf.py', 'shape.py', 'cloth.py', 'bake.py', 'review.py', 'pipeline.py']
REQUIRES = re.compile(r'^#\s*kit-requires:\s*(\S+)\s*$', re.M)


def main():
    kit, out = sys.argv[1], sys.argv[2]
    os.makedirs(os.path.dirname(os.path.abspath(out)), exist_ok=True)
    with open(kit, encoding='utf-8') as r:
        source = r.read()
    libs = [os.path.join(os.path.dirname(os.path.abspath(kit)), name) for name in REQUIRES.findall(source)]
    with open(out, 'w', encoding='utf-8', newline='\n') as w:
        for p in PARTS:
            with open(os.path.join(HERE, 'framework', p), encoding='utf-8') as r:
                w.write(r.read())
                w.write('\n')
        for lib in libs:
            w.write("os.environ['BW_NOMAIN'] = '1'\n")
            with open(lib, encoding='utf-8') as r:
                w.write(r.read())
            w.write("\nos.environ.pop('BW_NOMAIN', None)\n")
        w.write(source)
    print('wrote', out, '(with %s)' % ', '.join(map(os.path.basename, libs)) if libs else '')

if __name__ == '__main__':
    main()
